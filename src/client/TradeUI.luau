--!strict
-- Gifts and trades: the prompt on a player standing near, the invite, and the two offers side by side.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interface = require("./Interface")
local Network = require("./Network")
local Screen = require("./Screen")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")

local PROMPT_DISTANCE = 12
local CARD_HEIGHT = 190

local localPlayer = Players.LocalPlayer
local state: any = nil -- the latest offers from the server, while a trade is open
local isPanelShown = false

local TradeUI = {}

local function offerGrid(parent: Instance, order: number, heading: string, list: { any }, press: ((string) -> ())?)
	local column = Screen.column(parent, order)
	Screen.text(column, 0, heading, true)
	if #list == 0 then
		Screen.text(column, 1, Strings.text("trade.nothing")).TextColor3 = Theme.colors.inkSoft
	end
	local row = Screen.row(column, 2)
	for index, offered in list do
		local card = Interface.beetleCard(
			offered.beetleId,
			{ speciesId = offered.speciesId, level = offered.level, xp = 0 },
			if press
				then function()
					press(offered.beetleId)
				end
				else nil
		)
		card.LayoutOrder = index
		card.Size = UDim2.fromOffset(130, CARD_HEIGHT)
		card.Parent = row
	end
end

local function toggle(beetleId: string)
	Screen.send("trade.offer", { beetleId = beetleId })
end

local function open()
	isPanelShown = true
	Interface.openPanel("trade", function(body)
		local title = Screen.title(body)
		local footer = Screen.footer(body)
		local status = Screen.text(footer, 1, "")
		local actions = Screen.row(footer, 2)
		local confirm = Screen.button(actions, 1, "trade.confirm", function()
			if state then
				Screen.send("trade.confirm", { version = state.version })
			end
		end)
		Screen.button(actions, 2, "trade.cancel", function()
			Screen.send("trade.cancel", {})
		end)
		local area = Screen.scroll(body, footer)
		Screen.list(area, Enum.FillDirection.Vertical, Theme.gap)
		body.Destroying:Connect(function()
			isPanelShown = false
			-- Closed with the X: the trade is off.
			if state then
				state = nil
				task.spawn(Network.request, "trade.cancel", {})
			end
		end)
		Screen.keepDrawn(body, function()
			local profile = Interface.profile()
			if not profile or not state then
				return
			end
			title.Text = Strings.text("trade.title", { name = state.partner })
			status.Text = Strings.text(
				if state.youConfirmed
					then "trade.waiting"
					elseif state.theyConfirmed then "trade.theyReady"
					else "trade.hint"
			)
			Screen.setButton(
				confirm,
				Strings.text("trade.confirm"),
				not state.youConfirmed and (#state.yours > 0 or #state.theirs > 0)
			)
			Screen.clear(area)
			offerGrid(area, 1, Strings.text("trade.youGive"), state.yours, toggle)
			offerGrid(area, 2, Strings.text("trade.youGet"), state.theirs, nil)
			local offeredIds: { [string]: boolean } = {}
			for _, offered in state.yours do
				offeredIds[offered.beetleId] = true
			end
			local bag = {}
			for beetleId, beetle in profile.beetles do
				if beetle.shelf == nil and not offeredIds[beetleId] then
					table.insert(bag, { beetleId = beetleId, speciesId = beetle.speciesId, level = beetle.level })
				end
			end
			table.sort(bag, function(a, b)
				return a.beetleId < b.beetleId
			end)
			offerGrid(area, 3, Strings.text("trade.yourBag"), bag, toggle)
		end)
	end)
end

local function addPrompt(player: Player)
	if player == localPlayer then
		return
	end
	local function onCharacter(character: Model)
		local root = character:WaitForChild("HumanoidRootPart", 10)
		if not root then
			return
		end
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "TradePrompt"
		prompt.ActionText = Strings.text("trade.prompt")
		prompt.ObjectText = player.DisplayName
		prompt.KeyboardKeyCode = Enum.KeyCode.F -- E is the duel prompt
		prompt.GamepadKeyCode = Enum.KeyCode.ButtonY
		prompt.UIOffset = Vector2.new(0, 80)
		prompt.MaxActivationDistance = PROMPT_DISTANCE
		prompt.RequiresLineOfSight = false
		prompt.Triggered:Connect(function()
			if Screen.send("trade.invite", { toUserId = player.UserId }) then
				Interface.notify("trade.sent")
			end
		end)
		prompt.Parent = root
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
end

function TradeUI.start()
	for _, player in Players:GetPlayers() do
		addPrompt(player)
	end
	Players.PlayerAdded:Connect(addPrompt)
	Network.on("trade.invited", function(payload: { name: string })
		local accept = Interface.confirm({
			titleKey = "trade.invitedTitle",
			bodyKey = "trade.invitedBody",
			safeKey = "trade.no",
			dangerKey = "trade.yes",
			values = { name = payload.name },
		})
		Screen.send("trade.answer", { accept = accept })
	end)
	Network.on("trade.state", function(payload: any)
		if Screen.isDuelling() then
			return
		end
		state = payload
		if isPanelShown then
			Screen.redraw()
		else
			open()
		end
	end)
	Network.on("trade.closed", function(payload: { messageKey: string })
		state = nil
		Interface.cancelConfirm()
		if isPanelShown then
			Screen.closeAll()
		end
		Interface.notify(payload.messageKey)
	end)
end

return TradeUI
