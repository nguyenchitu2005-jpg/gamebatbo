--!strict
-- Duels, screens M9 to M13: the invites, picking a beetle, the fight and its result. Shows only what the
-- server said and sends choices; it never works out damage, a winner or a reward (BR6.1).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Battle = require(ReplicatedStorage.Shared.Battle)
local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Hints = require("./Hints")
local Interface = require("./Interface")
local Network = require("./Network")
local Screen = require("./Screen")
local Sounds = require("./Sounds")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")
local Types = require(ReplicatedStorage.Shared.Types)

type Outgoing = { inviteId: string?, name: string, expiresAt: number }
type Incoming = { inviteId: string, name: string, expiresAt: number, rewardsLeft: number }
type Listed = { userId: number, busy: boolean, rewardsLeft: number }

type Duel = {
	duelId: string,
	opponentUserId: number,
	phase: "picking" | "fighting" | "ended",
	turn: number,
	endsAt: number,
	-- Picking
	chosenId: string?,
	hasPicked: boolean,
	opponentPicked: boolean,
	-- Fighting
	you: Battle.Fighter?,
	opponent: Battle.Fighter?,
	locked: Battle.Move?, -- also while the server has not answered yet
	opponentLocked: boolean,
	isRevealing: boolean,
	lastTurn: Battle.TurnResult?,
	-- Ended
	ending: Battle.DuelEnd?,
}

local DUEL_ORDER = 15 -- above panels, below questions and notices
local MENU_ORDER = 2
local SIDE_ROOM = 110 -- left free on each side, so Roblox's jump button stays clear
local PLAYERS_POLL_SECONDS = 3
local SILENCE_SECONDS = 5 -- past the deadline with no news, ask for the state
local WARNING_SECONDS = 3
local RESULT_SECONDS = 30 -- the server frees the player then
local PROMPT_DISTANCE = 8

local MOVES: { Battle.Move } = { "ram", "grab", "guard", "toss" }
local MOVE_KEYS = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }

local localPlayer = Players.LocalPlayer
local rules = BeetleData.duel

local duel: Duel? = nil
local outgoing: Outgoing? = nil
local incoming: Incoming? = nil
local card: Frame? = nil -- M11, M12 or M13
local cardPhase: string? = nil
local update: (() -> ())? = nil -- of the card
local tick: (() -> ())? = nil -- every frame, for the clocks
local lastAskedAt = 0

local screen = Instance.new("ScreenGui")
screen.Name = "Duel"
screen.DisplayOrder = DUEL_ORDER
screen.ResetOnSpawn = false
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local DuelUI = {}

local function now(): number
	return workspace:GetServerTimeNow()
end

local function secondsTo(at: number): number
	return math.max(math.ceil(at - now()), 0)
end

local function nameOf(userId: number): string
	local player = Players:GetPlayerByUserId(userId)
	return if player then player.DisplayName else "?"
end

local function speciesName(speciesId: string): string
	local species = BeetleData.species[speciesId]
	return if species then Strings.text(species.nameKey) else speciesId
end

local function newPaper(name: string, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = Theme.colors.paper
	frame.Active = true
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Theme.corner)
	corner.Parent = frame
	local outline = Instance.new("UIStroke")
	outline.Color = Theme.colors.ink
	outline.Parent = frame
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, Theme.gapSmall)
	padding.PaddingBottom = UDim.new(0, Theme.gapSmall)
	padding.PaddingLeft = UDim.new(0, Theme.gap)
	padding.PaddingRight = UDim.new(0, Theme.gap)
	padding.Parent = frame
	frame.Parent = parent
	return frame
end

-- M9

local openInvites: () -> ()

local function invite(userId: number): (boolean, Types.Reason?)
	if outgoing then
		return false, nil -- one invite at a time; a second press would forget the first
	end
	outgoing = { inviteId = nil, name = nameOf(userId), expiresAt = now() + rules.inviteSeconds }
	local result = Network.request("duel.invite", { toUserId = userId })
	if result and result.ok then
		if outgoing then
			outgoing.inviteId = result.value.inviteId
			outgoing.expiresAt = result.value.expiresAt
		end
		Screen.redraw()
		return true, nil
	end
	local name = if outgoing then outgoing.name else "?"
	outgoing = nil
	Screen.redraw()
	local reason = if result and not result.ok then result.reason else nil
	if reason == "busy" then
		Interface.notify("invite.busy", { name = name })
	elseif reason == "left" then
		Interface.notify("invite.left", { name = name })
	elseif reason == "notFound" then
		Interface.notify("duel.noBeetles")
	else
		Interface.notify(if reason then `reason.{reason}` else "request.noReply")
	end
	return false, reason
end

function openInvites()
	if duel then
		return
	end
	Interface.openPanel("duel", function(body)
		Screen.title(body).Text = Strings.text("duel.menu")
		local footer = Screen.footer(body)
		local waiting = Screen.text(footer, 1, "")
		local cancel = Screen.button(footer, 2, "duel.cancelInvite", function()
			local open = outgoing
			if open and open.inviteId then
				-- Forgotten first, so the notice that it closed is not told back to the one who closed it.
				outgoing = nil
				local result = Network.request("duel.cancel", { inviteId = open.inviteId })
				if not result or not result.ok then
					local reason = if result and not result.ok then result.reason else nil
					Interface.notify(if reason then `reason.{reason}` else "request.noReply")
					-- Put back only while the server can still have it open.
					local isGone = reason == "expired" or reason == "notFound"
					if not isGone and outgoing == nil and duel == nil and open.expiresAt > now() then
						outgoing = open
					end
				end
				Screen.redraw()
			end
		end)
		local area = Screen.scroll(body, footer)
		Screen.list(area, Enum.FillDirection.Vertical, Theme.gapSmall)

		local listed: { Listed }? = nil
		local drawnAs: string? = nil -- rows are rebuilt only when they change, so presses are not lost
		local function draw()
			local open = outgoing
			waiting.Text = if open
				then Strings.text("duel.waitingAnswer", { name = open.name, seconds = secondsTo(open.expiresAt) })
				else ""
			waiting.Visible = open ~= nil
			cancel.Visible = open ~= nil

			local rows = listed
			if not rows then
				return
			end
			local parts = { tostring(open ~= nil) }
			for _, row in rows do
				table.insert(parts, `{row.userId} {row.busy} {row.rewardsLeft}`)
			end
			local signature = table.concat(parts, ",")
			if signature == drawnAs then
				return
			end
			drawnAs = signature
			Screen.clear(area)
			if #rows == 0 then
				Screen.text(area, 1, Strings.text("duel.alone"))
			end
			for index, row in rows do
				local line = Screen.row(area, index)
				local text = nameOf(row.userId)
				if row.rewardsLeft == 0 then
					text ..= `   {Strings.text("duel.noRewardTag")}`
				end
				local label = Screen.text(line, 1, text)
				label.Size = UDim2.new(1, -180, 0, 0)
				local button = Screen.button(line, 2, "duel.invite", function()
					invite(row.userId)
				end)
				if row.busy then
					Screen.setButton(button, Strings.text("duel.busyTag"), false)
				elseif open then
					button.Interactable = false
				end
			end
		end
		Screen.keepDrawn(body, draw)
		task.spawn(function()
			local seconds = 0
			while body.Parent do
				if seconds % PLAYERS_POLL_SECONDS == 0 then
					local result = Network.request("duel.players", nil)
					if result and result.ok then
						listed = result.value
					end
				end
				if not body.Parent then
					return
				end
				draw()
				seconds += 1
				task.wait(1)
			end
		end)
	end)
end

-- M10

local incomingCard: Frame? = nil
local incomingClock: TextLabel? = nil

local function closeIncoming()
	incoming = nil
	if incomingCard then
		incomingCard:Destroy()
		incomingCard, incomingClock = nil, nil
	end
end

local function answer(accept: boolean)
	local open = incoming
	if not open then
		return
	end
	local ok = Screen.send("duel.answer", { inviteId = open.inviteId, accept = accept })
	if ok and incoming == open then
		closeIncoming()
	end
end

local function showIncoming(invitation: Incoming)
	closeIncoming()
	incoming = invitation
	local frame = newPaper("Invite", screen)
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, Theme.gapSmall)
	frame.Size = UDim2.fromScale(0.7, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.ZIndex = 2
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(480, math.huge)
	limit.Parent = frame
	Screen.list(frame, Enum.FillDirection.Vertical, Theme.gapSmall)
	incomingCard = frame

	Screen.text(frame, 1, Strings.text("duel.invited", { name = invitation.name }), true)
	incomingClock = Screen.text(frame, 2, "")
	if invitation.rewardsLeft == 0 then
		Screen.text(frame, 3, Strings.text("duel.noReward"))
	end
	local row = Screen.row(frame, 4)
	Screen.button(row, 1, "duel.decline", function()
		answer(false)
	end)
	local accept = Screen.button(row, 2, "duel.accept", function()
		answer(true)
	end)
	local profile = Interface.profile()
	if not profile or next(profile.beetles) == nil then
		Screen.setButton(accept, Strings.text("duel.noBeetles"), false)
	end
end

-- The card of M11 to M13

local function closeDuel()
	Interface.cancelConfirm()
	duel = nil
	if card then
		card:Destroy()
	end
	card, cardPhase, update, tick = nil, nil, nil, nil
	Screen.setDuelling(false)
	Interface.setHudVisible(true)
end

-- Frees the player on the server and takes the card away.
local function closeResult(duelId: string)
	closeDuel()
	Network.request("duel.closeResult", { duelId = duelId })
end

local function healthPercent(fighter: Battle.Fighter?): number
	return if fighter then math.ceil(fighter.health * 100 / fighter.maxHealth) else 0
end

-- M11
local function buildPicking(body: Frame, state: Duel)
	Screen.title(body).Text = Strings.text("duel.pickTitle")
	local footer = Screen.footer(body)
	Screen.text(footer, 1, Strings.text("duel.equalLevel"))
	Hints.show("duel")
	local opponentLabel = Screen.text(footer, 3, "")
	local clock = Screen.text(footer, 4, "", true)
	local fight: TextButton = Screen.button(footer, 5, "duel.fight", function()
		local beetleId = state.chosenId
		if beetleId and Screen.send("duel.pick", { duelId = state.duelId, beetleId = beetleId }) then
			state.hasPicked = true
			if duel == state and update then
				update()
			end
		end
	end)
	local area = Screen.scroll(body, footer)
	Screen.list(area, Enum.FillDirection.Vertical, Theme.gapSmall)

	update = function()
		opponentLabel.Text =
			Strings.text(if state.opponentPicked then "duel.opponentPicked" else "duel.opponentPicking")
		local profile = Interface.profile()
		local beetles = if profile then profile.beetles else {}
		local ids = {}
		for beetleId in beetles do
			table.insert(ids, beetleId)
		end
		table.sort(ids, function(a, b)
			return beetles[a].level > beetles[b].level
		end)
		Screen.clear(area)
		for index, beetleId in ids do
			local beetle = beetles[beetleId]
			local option = Screen.button(area, index, "duel.fight", function()
				state.chosenId = beetleId
				if update then
					update()
				end
			end)
			local mark = if state.chosenId == beetleId then "(•)" else "( )"
			local where = Strings.text(if beetle.shelf then "duel.onShelf" else "duel.inBag")
			option.Text = `{mark} {Screen.describe(beetle)}, {where}`
			option.Interactable = not state.hasPicked
		end
		if #ids == 0 then
			Screen.setButton(fight, Strings.text("duel.noBeetles"), false)
		elseif state.hasPicked then
			Screen.setButton(fight, Strings.text("duel.waiting"), false)
		else
			Screen.setButton(fight, Strings.text("duel.fight"), state.chosenId ~= nil)
		end
	end
	tick = function()
		clock.Text = Strings.text("duel.secondsLeft", { seconds = secondsTo(state.endsAt) })
	end
end

-- M12

local function isLocked(state: Duel): boolean
	return state.locked ~= nil or state.isRevealing
end

local function choose(move: Battle.Move)
	local state = duel
	if not state or state.phase ~= "fighting" or isLocked(state) or not state.you then
		return
	end
	if move == "toss" and state.you.stamina < rules.tossCost then
		return
	end
	local turn = state.turn
	state.locked = move
	if update then
		update()
	end
	local sent = Screen.send("duel.move", { duelId = state.duelId, turn = turn, move = move })
	if not sent and duel == state and state.turn == turn then
		state.locked = nil
		if update then
			update()
		end
	end
end

local function quit()
	local state = duel
	if not state then
		return
	end
	local isSure = Interface.confirm({
		titleKey = "duel.leaveTitle",
		bodyKey = "duel.leaveBody",
		safeKey = "duel.leaveStay",
		dangerKey = "duel.leaveGo",
	})
	-- A duel that ended meanwhile keeps its result on screen.
	if isSure and duel == state and state.phase == "fighting" then
		Screen.send("duel.leave", { duelId = state.duelId })
	end
end

local function portrait(parent: Instance, order: number, speciesId: string)
	local view = Instance.new("ViewportFrame")
	view.Name = "Portrait"
	view.LayoutOrder = order
	view.Size = UDim2.new(1, 0, 0, 72)
	view.BackgroundTransparency = 1
	view.Parent = parent
	local species = BeetleData.species[speciesId]
	local models = ReplicatedStorage:FindFirstChild("BeetleModels")
	local template = if models and species then models:FindFirstChild(species.modelName) else nil
	if not template then
		return
	end
	local model = template:Clone() :: Model
	model.Parent = view
	local box, size = model:GetBoundingBox()
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(box.Position + Vector3.new(1, 0.7, 1).Unit * size.Magnitude * 1.8, box.Position)
	camera.Parent = view
	view.CurrentCamera = camera
end

-- One side's column. Returns what draws it again.
local function buildSide(row: Frame, order: number, titleKey: string, fighter: Battle.Fighter): (Battle.Fighter) -> ()
	local column = Screen.column(row, order)
	column.Size = UDim2.new(0.5, -Theme.gapSmall, 0, 0)
	Screen.text(column, 1, Strings.text(titleKey, { name = speciesName(fighter.speciesId) }), true)
	Screen.text(column, 2, Strings.text("beetle.level", { level = fighter.level }))
	portrait(column, 3, fighter.speciesId)
	local health = Interface.bar({
		colorName = "primary",
		textFor = function(value)
			return Strings.text("duel.health", { percent = value })
		end,
	})
	health.LayoutOrder = 4
	health.Parent = column
	local stamina = Interface.bar({
		colorName = "energy",
		textFor = function(value, max)
			return Strings.text("duel.stamina", { value = value, max = max })
		end,
	})
	stamina.LayoutOrder = 5
	stamina:SetAttribute("Max", rules.maxStamina)
	stamina.Parent = column
	return function(latest: Battle.Fighter)
		health:SetAttribute("Value", healthPercent(latest))
		stamina:SetAttribute("Value", latest.stamina)
	end
end

local function buildFighting(body: Frame, state: Duel)
	local you, opponent = state.you :: Battle.Fighter, state.opponent :: Battle.Fighter
	local title = Screen.title(body)
	title.Size = UDim2.fromScale(0.5, 0)
	Screen.besideTitle(Screen.button(body, 0, "duel.quit", quit), body)

	local footer = Screen.footer(body)
	local status = Screen.text(footer, 1, "")
	local moveRow = Screen.row(footer, 2)
	local area = Screen.scroll(body, footer)
	Screen.list(area, Enum.FillDirection.Vertical, Theme.gapSmall)
	local clock = Screen.text(area, 1, "", true)
	clock.TextXAlignment = Enum.TextXAlignment.Center
	clock.TextSize = Theme.titleSize * 1.5
	local track = Instance.new("Frame")
	track.Name = "TimeTrack"
	track.LayoutOrder = 2
	track.Size = UDim2.new(1, 0, 0, Theme.gapSmall)
	track.BackgroundColor3 = Theme.colors.track
	track.BorderSizePixel = 0
	track.Parent = area
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BorderSizePixel = 0
	fill.Parent = track
	local sides = Screen.row(area, 3)
	local drawYou = buildSide(sides, 1, "duel.you", you)
	local drawOpponent = buildSide(sides, 2, "duel.opponent", opponent)
	local lastTurn = Screen.text(area, 4, "")

	local info: Battle.Move? = nil -- the move the pointer or finger is on
	local buttons: { [Battle.Move]: TextButton } = {}
	local wasTimeUp = false
	for index, move in MOVES do
		local button = Screen.button(moveRow, index, `move.{move}`, function()
			choose(move)
		end)
		buttons[move] = button
		local function show()
			info = move
			if update then
				update()
			end
		end
		button.MouseEnter:Connect(show)
		button.MouseButton1Down:Connect(show)
		button.SelectionGained:Connect(show)
	end

	update = function()
		title.Text = Strings.text("duel.turn", { turn = state.turn, total = rules.turnLimit })
		drawYou(state.you :: Battle.Fighter)
		drawOpponent(state.opponent :: Battle.Fighter)
		local result = state.lastTurn
		lastTurn.Text = if result
			then Strings.text("duel.lastTurn", {
				turn = result.turn,
				yours = Strings.text(`move.{result.you.move}`),
				yourDamage = result.you.damageTaken,
				theirs = Strings.text(`move.{result.opponent.move}`),
				theirDamage = result.opponent.damageTaken,
			})
			else ""

		local stamina = (state.you :: Battle.Fighter).stamina
		local isTimeUp = not isLocked(state) and now() >= state.endsAt
		wasTimeUp = isTimeUp
		local marked: Battle.Move? = state.locked or (if isTimeUp then "guard" else nil)
		for index, move in MOVES do
			local button = buttons[move]
			local canPay = move ~= "toss" or stamina >= rules.tossCost
			local text = `{index} {Strings.text(`move.{move}`)}`
			if move == "toss" then
				text ..= `, {Strings.text(if canPay then "duel.tossCost" else "duel.needStamina")}`
			end
			local isMarked = marked == move
			Screen.setButton(
				button,
				if isMarked then `✓ {text}` else text,
				canPay and not isLocked(state) and not isTimeUp
			)
			local outline = button:FindFirstChildOfClass("UIStroke")
			if outline then
				outline.Thickness = if isMarked then 4 else 1
			end
		end

		local parts = {}
		if isTimeUp then
			table.insert(parts, Strings.text("duel.timedOut"))
		elseif state.locked and not state.isRevealing then
			table.insert(parts, Strings.text("duel.waiting"))
		elseif info then
			table.insert(parts, Strings.text(`moveInfo.{info}`))
		end
		if state.opponentLocked and not state.isRevealing then
			table.insert(parts, Strings.text("duel.opponentLocked"))
		end
		status.Text = table.concat(parts, "   ")
	end
	tick = function()
		if state.isRevealing then
			clock.Text = ""
			fill.Size = UDim2.fromScale(0, 1)
			return
		end
		local seconds = secondsTo(state.endsAt)
		local isWarning = seconds <= WARNING_SECONDS
		local text = Strings.text("duel.clock", { seconds = seconds })
		clock.Text = if isWarning then `🔔 {text}` else text
		clock.TextColor3 = if isWarning then Theme.colors.danger else Theme.colors.ink
		fill.BackgroundColor3 = if isWarning then Theme.colors.danger else Theme.colors.energy
		fill.Size = UDim2.fromScale(math.clamp((state.endsAt - now()) / rules.turnSeconds, 0, 1), 1)
		if not wasTimeUp and not isLocked(state) and now() >= state.endsAt and update then
			update()
		end
	end
end

-- M13
local function buildResult(body: Frame, state: Duel)
	local ending = state.ending :: Battle.DuelEnd
	local footer = Screen.footer(body)
	local area = Screen.scroll(body, footer)
	Screen.list(area, Enum.FillDirection.Vertical, Theme.gapSmall)

	local order = 0
	local function line(text: string, isTitle: boolean?)
		order += 1
		local label = Screen.text(area, order, text, isTitle)
		label.TextXAlignment = Enum.TextXAlignment.Center
	end
	line(Strings.text(`duel.{ending.outcome}`), true)
	if ending.cause == "opponentLeft" then
		line(Strings.text("duel.opponentLeft"))
	elseif ending.cause == "youLeft" then
		line(Strings.text("duel.youLeft"))
	end
	if state.you and state.opponent then
		line(Strings.text("duel.healthLeft", {
			yours = healthPercent(state.you),
			theirs = healthPercent(state.opponent),
		}))
	end
	if ending.coins > 0 or ending.xp > 0 then
		local profile = Interface.profile()
		local isDouble = profile ~= nil and profile.ownedPasses.doubleXp == true
		line(Strings.text(if isDouble then "duel.rewardDouble" else "duel.reward", {
			coins = ending.coins,
			xp = ending.xp,
		}))
	elseif ending.cause ~= "youLeft" and ending.rewardsLeft == 0 then
		line(Strings.text("duel.noReward"))
	end
	if ending.newLevel and state.you then
		line(Strings.text("duel.levelUp", { name = speciesName(state.you.speciesId), level = ending.newLevel }))
	end
	if ending.cause ~= "youLeft" then
		line(Strings.text("duel.rewardCount", {
			used = rules.rewardedDuels - ending.rewardsLeft,
			total = rules.rewardedDuels,
		}))
	end

	local row = Screen.row(footer, 1)
	local again: TextButton = Screen.button(row, 1, "duel.again", function()
		-- The server takes a new invite only from one who closed the result; the card stays for now.
		Network.request("duel.closeResult", { duelId = state.duelId })
		if duel ~= state then
			return
		end
		local ok, reason = invite(state.opponentUserId)
		if duel ~= state then
			return
		end
		if ok then
			closeDuel()
			openInvites()
		elseif reason == "busy" or reason == "left" then
			state.opponentPicked = false
			local button = row:FindFirstChild("duel.again") :: TextButton
			Screen.setButton(button, Strings.text(`invite.{reason}`, { name = nameOf(state.opponentUserId) }), false)
		end
	end)
	Screen.button(row, 2, "duel.done", function()
		closeResult(state.duelId)
	end)
	update = function()
		if not Players:GetPlayerByUserId(state.opponentUserId) then
			Screen.setButton(again, Strings.text("reason.left"), false)
		end
	end
	tick = nil
end

-- Builds the card when the phase changed, then draws what the state says now.
local function render()
	local state = duel
	if not state then
		return
	end
	if cardPhase ~= state.phase then
		if card then
			card:Destroy()
		end
		local frame = newPaper("Card", screen)
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(0.5, 0.5)
		frame.Size = UDim2.new(1, -2 * SIDE_ROOM, 1, -2 * Theme.gapSmall)
		local limit = Instance.new("UISizeConstraint")
		limit.MaxSize = Vector2.new(900, 600)
		limit.Parent = frame
		card, cardPhase, update, tick = frame, state.phase, nil, nil
		if state.phase == "picking" then
			buildPicking(frame, state)
		elseif state.phase == "fighting" then
			buildFighting(frame, state)
		else
			buildResult(frame, state)
		end
	end
	if update then
		update()
	end
	if tick then
		tick()
	end
end

-- Notices from the server

local function onPicking(payload: { duelId: string, opponentUserId: number, endsAt: number, opponentPicked: boolean })
	local state = duel
	if state and state.duelId == payload.duelId then
		state.opponentPicked = payload.opponentPicked
		render()
		return
	end
	closeIncoming()
	outgoing = nil
	if state then
		closeDuel()
	end
	Interface.cancelConfirm()
	Screen.setDuelling(true)
	Interface.setHudVisible(false)
	duel = {
		duelId = payload.duelId,
		opponentUserId = payload.opponentUserId,
		phase = "picking",
		turn = 0,
		endsAt = payload.endsAt,
		chosenId = nil,
		hasPicked = false,
		opponentPicked = payload.opponentPicked,
		you = nil,
		opponent = nil,
		locked = nil,
		opponentLocked = false,
		isRevealing = false,
		lastTurn = nil,
		ending = nil,
	}
	render()
end

-- A view of an earlier turn, another duel or a finished one is left alone.
local function onTurn(view: Battle.DuelView)
	local state = duel
	if not state or state.duelId ~= view.duelId or state.phase == "ended" or view.turn < state.turn then
		return
	end
	if view.phase ~= "fighting" or not view.you or not view.opponent then
		return
	end
	local isNewTurn = view.turn > state.turn
	state.phase = "fighting"
	state.turn = view.turn
	state.endsAt = view.endsAt
	state.you, state.opponent = view.you, view.opponent
	state.opponentLocked = view.opponentLocked
	if isNewTurn then
		state.locked = view.youLocked
		state.isRevealing = false
	end
	render()
end

local function onTurnResult(result: Battle.TurnResult)
	local state = duel
	if
		not state
		or state.duelId ~= result.duelId
		or result.turn < state.turn
		or not state.you
		or not state.opponent
	then
		return
	end
	Sounds.play(result.you.move) -- only this player's own move
	state.lastTurn = result
	state.isRevealing = true
	state.you.health = result.you.healthLeft
	state.opponent.health = result.opponent.healthLeft
	state.locked = result.you.move
	render()
end

local function onEnded(ending: Battle.DuelEnd)
	local state = duel
	if not state or state.duelId ~= ending.duelId then
		return
	end
	Interface.cancelConfirm() -- "leave the duel?" no longer makes sense
	if ending.outcome == "cancelled" then
		-- Nobody won or lost, so there is no result to look at (BR6.2).
		if ending.cause == "pickTimeout" then
			Interface.notify("duel.pickTimeout")
		else
			Interface.notify("duel.cancelled")
		end
		closeResult(state.duelId)
		return
	end
	state.phase = "ended"
	state.ending = ending
	Sounds.play(ending.outcome) -- a draw has no sound of its own
	if ending.newLevel then
		Sounds.play("levelUp")
	end
	render()
	task.delay(RESULT_SECONDS, function()
		if duel == state then
			closeDuel()
		end
	end)
end

local function onInvited(payload: { inviteId: string, fromUserId: number, expiresAt: number, rewardsLeft: number })
	-- Only a rematch reaches a player who still looks at a result.
	if duel and duel.phase == "ended" then
		closeDuel()
	end
	showIncoming({
		inviteId = payload.inviteId,
		name = nameOf(payload.fromUserId),
		expiresAt = payload.expiresAt,
		rewardsLeft = payload.rewardsLeft,
	})
end

local function onInviteClosed(payload: { inviteId: string, reason: string })
	local mine, theirs = outgoing, incoming
	if theirs and theirs.inviteId == payload.inviteId then
		closeIncoming()
		if payload.reason == "duelCancelled" then
			Interface.notify("invite.cancelled", { name = theirs.name })
		elseif payload.reason == "left" then
			Interface.notify("invite.left", { name = theirs.name })
		elseif payload.reason == "expired" then
			Interface.notify("reason.expired")
		end
	elseif mine and (mine.inviteId == nil or mine.inviteId == payload.inviteId) then
		outgoing = nil
		if payload.reason == "duelCancelled" then
			Interface.notify("reason.duelCancelled")
		else
			Interface.notify(`invite.{payload.reason}`, { name = mine.name })
		end
		Screen.redraw()
	end
end

-- Asks what is going on when the server has been quiet long past a deadline (C3).
local function askState(state: Duel)
	lastAskedAt = now()
	local result = Network.request("duel.state", nil)
	if not result or not result.ok or duel ~= state or state.phase == "ended" then
		return
	end
	if not result.value then
		closeDuel()
		Network.request("duel.closeResult", { duelId = state.duelId })
	else
		onTurn(result.value)
	end
end

local function onFrame()
	if incoming and incomingClock then
		incomingClock.Text = Strings.text("duel.secondsLeft", { seconds = secondsTo(incoming.expiresAt) })
	end
	local state = duel
	if not state then
		return
	end
	if tick then
		tick()
	end
	local at = now()
	if state.phase ~= "ended" and at > state.endsAt + SILENCE_SECONDS and at > lastAskedAt + SILENCE_SECONDS then
		task.spawn(askState, state)
	end
end

-- The prompt on every other player, to invite the one standing near.
local function watchPlayer(player: Player)
	if player == localPlayer then
		return
	end
	local function addPrompt(character: Model)
		local root = character:WaitForChild("HumanoidRootPart", 10)
		if not root then
			return
		end
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "DuelPrompt"
		prompt.ActionText = Strings.text("duel.menu")
		prompt.ObjectText = player.DisplayName
		prompt.MaxActivationDistance = PROMPT_DISTANCE
		prompt.RequiresLineOfSight = false
		prompt.Triggered:Connect(openInvites)
		prompt.Parent = root
	end
	player.CharacterAdded:Connect(addPrompt)
	if player.Character then
		task.spawn(addPrompt, player.Character)
	end
end

-- The table by the gate opens the same list as the menu.
local function watchTable()
	local tableModel = workspace:WaitForChild("DuelTable", 15)
	local top = if tableModel then tableModel:WaitForChild("Top", 15) else nil
	if not top then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = Strings.text("duel.menu")
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(openInvites)
	prompt.Parent = top
end

function DuelUI.start()
	task.spawn(watchTable)
	screen.Parent = localPlayer:WaitForChild("PlayerGui")
	Interface.addMenuItem("duel", MENU_ORDER, function(slot)
		Screen.button(slot, 0, "duel.menu", openInvites)
	end)

	Network.on("duel.invited", onInvited)
	Network.on("duel.inviteClosed", onInviteClosed)
	Network.on("duel.picking", onPicking)
	Network.on("duel.turn", onTurn)
	Network.on("duel.opponentLocked", function(payload: { duelId: string, turn: number })
		local state = duel
		if state and state.duelId == payload.duelId and state.turn == payload.turn then
			state.opponentLocked = true
			render()
		end
	end)
	Network.on("duel.turnResult", onTurnResult)
	Network.on("duel.ended", onEnded)

	UserInputService.InputBegan:Connect(function(input, isHandled)
		local index = table.find(MOVE_KEYS, input.KeyCode)
		if not isHandled and index then
			choose(MOVES[index])
		end
	end)
	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerRemoving:Connect(function()
		task.defer(render)
	end)
	RunService.Heartbeat:Connect(onFrame)
end

return DuelUI
