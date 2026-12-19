--!strict
-- Catching: shows the player's own wild beetles, the alert and timing bars (M2) and the catch (M3).
-- Draws what the server says and sends swings. It never decides whether a swing hits.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Hints = require("./Hints")
local HomeWorld = require("./HomeWorld")
local Interface = require("./Interface")
local Network = require("./Network")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Screen = require("./Screen")
local Sounds = require("./Sounds")
local Spawn = require(ReplicatedStorage.Shared.Spawn)
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")

type Wild = {
	wildId: string,
	speciesId: string,
	position: Vector3,
	model: Model?,
	alertLevel: number,
	startedAt: number?, -- when the timing bar started, in synchronised time
	isInReach: boolean,
	isDismissed: boolean, -- [Leave] was pressed; until the player is out of range
	isCaught: boolean,
}

local DISPLAY_ORDER = 5 -- above the HUD, below panels
local HUD_ROW_HEIGHT = 60
local MESSAGE_SECONDS = 2
local MARKER_STOP_SECONDS = 5 -- how long the marker waits for an answer
local ALERT_SMOOTHING = 10
local ALERT_WARNING_PERCENT = 70

local SWING_ACTION = "Swing"
local SWING_KEYS = { Enum.KeyCode.Space, Enum.KeyCode.ButtonR2 }
local INPUT_PRIORITY = 2000 -- Roblox's own character controls use 150

-- How far Roblox's jump button reaches up from the bottom of the screen, in its largest layout.
local JUMP_BUTTON_TOP_SMALL = 136 -- screens up to 500 high or wide
local JUMP_BUTTON_TOP_LARGE = 232

local FLED_MESSAGES: { [string]: string } = {
	fast = "catch.fledFast",
	near = "catch.fledNear",
	misses = "catch.fledMiss",
}

local noticeDistance = BeetleData.alert.noticeDistance
local swinging = BeetleData.swinging

local wilds: { [string]: Wild } = {}
local target: Wild? = nil -- the beetle M2 shows
local swungAt: Wild? = nil -- the beetle of the swing that waits for its answer
local stoppedAt = 0 -- when that swing was made
local shownAlert = 0

local CatchUI = {}

-- Building M2

local screen = Instance.new("ScreenGui")
screen.Name = "Catch"
screen.DisplayOrder = DISPLAY_ORDER
screen.ResetOnSpawn = false
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local function addPadding(parent: GuiObject)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, Theme.gapSmall)
	padding.PaddingBottom = UDim.new(0, Theme.gapSmall)
	padding.PaddingLeft = UDim.new(0, Theme.gapSmall)
	padding.PaddingRight = UDim.new(0, Theme.gapSmall)
	padding.Parent = parent
end

local function newCard(name: string, parent: Instance): Frame
	local card = Instance.new("Frame")
	card.Name = name
	card.BackgroundColor3 = Theme.colors.paper
	card.Visible = false
	card.Parent = parent
	addPadding(card)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Theme.corner)
	corner.Parent = card
	return card
end

local column = Instance.new("Frame")
column.Name = "Column"
column.AnchorPoint = Vector2.new(0.5, 0)
column.Position = UDim2.new(0.5, 0, 0, HUD_ROW_HEIGHT)
column.Size = UDim2.fromScale(0.7, 0)
column.AutomaticSize = Enum.AutomaticSize.Y
column.BackgroundTransparency = 1
column.Parent = screen
local columnLimit = Instance.new("UISizeConstraint")
columnLimit.MaxSize = Vector2.new(480, math.huge)
columnLimit.Parent = column
local columnList = Instance.new("UIListLayout")
columnList.Padding = UDim.new(0, Theme.gapSmall)
columnList.SortOrder = Enum.SortOrder.LayoutOrder
columnList.HorizontalAlignment = Enum.HorizontalAlignment.Center
columnList.Parent = column

local infoCard = newCard("Info", column)
infoCard.LayoutOrder = 1
infoCard.Size = UDim2.new(1, 0, 0, Theme.minTouch + Theme.bodySize + 4 * Theme.gapSmall)
local tagSlot = Instance.new("Frame")
tagSlot.Name = "Tag"
tagSlot.AutomaticSize = Enum.AutomaticSize.XY
tagSlot.BackgroundTransparency = 1
tagSlot.Parent = infoCard

-- What just happened, for two seconds.
local message = Interface.label("")
message.Name = "Message"
message.LayoutOrder = 2
message.Size = UDim2.fromScale(0, 0)
message.AutomaticSize = Enum.AutomaticSize.XY
message.BackgroundTransparency = 0
message.BackgroundColor3 = Theme.colors.highlight
message.Visible = false
message.Parent = column
addPadding(message)

local timingCard = newCard("Timing", screen)
timingCard.AnchorPoint = Vector2.new(0.5, 1)
timingCard.Position = UDim2.new(0.5, 0, 1, -HUD_ROW_HEIGHT)
timingCard.Size = UDim2.new(0.4, 0, 0, 80)
local timingLabel = Interface.label("")
timingLabel.Parent = timingCard
local track = Instance.new("Frame")
track.Name = "Track"
track.AnchorPoint = Vector2.new(0, 1)
track.Position = UDim2.fromScale(0, 1)
track.Size = UDim2.new(1, 0, 0, 32)
track.BackgroundColor3 = Theme.colors.track
track.BorderSizePixel = 0
track.Parent = timingCard

local function buildStripes(): UIGradient
	local points, isDark = {}, false
	for index = 0, 8 do
		local color = if isDark then Theme.colors.ink else Theme.colors.hitZone
		table.insert(points, ColorSequenceKeypoint.new(index / 9 + (if index > 0 then 0.001 else 0), color))
		table.insert(points, ColorSequenceKeypoint.new((index + 1) / 9, color))
		isDark = not isDark
	end
	local stripes = Instance.new("UIGradient")
	stripes.Color = ColorSequence.new(points)
	stripes.Rotation = 45
	return stripes
end

-- Outlined and striped, so it does not depend on its colour.
local zone = Instance.new("Frame")
zone.Name = "HitZone"
zone.BackgroundColor3 = Theme.colors.white -- the stripes colour it
zone.BorderSizePixel = 0
zone.Parent = track
buildStripes().Parent = zone
local zoneOutline = Instance.new("UIStroke")
zoneOutline.Color = Theme.colors.ink
zoneOutline.Thickness = 2
zoneOutline.Parent = zone

local marker = Instance.new("Frame")
marker.Name = "Marker"
marker.AnchorPoint = Vector2.new(0.5, 0.5)
marker.Size = UDim2.new(0, 6, 1, Theme.gapSmall)
marker.BackgroundColor3 = Theme.colors.danger
marker.BorderSizePixel = 0
marker.ZIndex = 2
marker.Parent = track
local markerOutline = Instance.new("UIStroke")
markerOutline.Color = Theme.colors.white
markerOutline.Thickness = 1
markerOutline.Parent = marker

local alertBar: Frame
local swingButton: TextButton

-- State

local function tierOf(wild: Wild): string
	return BeetleData.species[wild.speciesId].tierId
end

local function bagState(): (number, number)
	local profile = Interface.profile()
	if not profile then
		return 0, BeetleData.bagCapacity.base
	end
	return ProfileRules.bagUsage(profile)
end

local function isBagFull(): boolean
	local used, capacity = bagState()
	return used >= capacity
end

local messageNumber = 0

local function showMessage(key: string)
	messageNumber += 1
	local number = messageNumber
	message.Text = Strings.text(key)
	message.Visible = true
	task.delay(MESSAGE_SECONDS, function()
		if messageNumber == number then
			message.Visible = false
		end
	end)
end

-- M3

local refreshCaught: (() -> ())? = nil -- the bag may change a moment after the panel opens

local function showCaught(speciesId: string)
	if Screen.isDuelling() then
		return -- the beetle is in the bag already
	end
	local species = BeetleData.species[speciesId]
	Interface.openPanel("caught", function(body)
		local list = Instance.new("UIListLayout")
		list.Padding = UDim.new(0, Theme.gap)
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		list.Parent = body

		local function add(object: GuiObject, order: number)
			object.LayoutOrder = order
			object.Parent = body
		end
		add(Interface.label(Strings.text("catch.success"), true), 1)
		add(Interface.label(`{Strings.text(species.nameKey)}, {Strings.text("beetle.level", { level = 1 })}`), 2)
		add(Interface.rarityTag(species.tierId), 3)
		local bagLabel = Interface.label("")
		add(bagLabel, 4)
		local row = Instance.new("Frame")
		row.Name = "Buttons"
		row.AutomaticSize = Enum.AutomaticSize.XY
		row.BackgroundTransparency = 1
		add(row, 5)
		local rowList = Instance.new("UIListLayout")
		rowList.FillDirection = Enum.FillDirection.Horizontal
		rowList.Padding = UDim.new(0, Theme.gap)
		rowList.SortOrder = Enum.SortOrder.LayoutOrder
		rowList.Parent = row
		local function newButton(order: number, textKey: string, style: "primary" | "normal", onPress: () -> ())
			local button = Interface.button({ textKey = textKey, style = style, onPress = onPress })
			button.LayoutOrder = order
			button.Parent = row
			return button
		end
		-- Two of each, one shown: a full bag makes [Go home] the main button (M3).
		local nextButton = newButton(1, "catch.next", "primary", Interface.closePanel)
		local fullButton = newButton(2, "bag.full", "normal", function() end)
		fullButton.Interactable = false
		local homeButton = newButton(3, "home.goTo", "normal", HomeWorld.goHome)
		local mainHomeButton = newButton(4, "home.goTo", "primary", HomeWorld.goHome)

		local function refresh()
			local used, capacity = bagState()
			local isFull = used >= capacity
			bagLabel.Text =
				Strings.text(if isFull then "catch.bagNowFull" else "catch.bag", { used = used, capacity = capacity })
			nextButton.Visible = not isFull
			homeButton.Visible = not isFull
			fullButton.Visible = isFull
			mainHomeButton.Visible = isFull
		end
		refreshCaught = refresh
		refresh()
	end)
end

-- Swinging

-- Not under an open panel, or a click beside the bag would swing.
local function isBarShown(): boolean
	return target ~= nil
		and target.startedAt ~= nil
		and target.isInReach
		and not Interface.isPanelOpen()
		and not Screen.isDuelling()
end

local function swing()
	local wild = target
	if not wild or not isBarShown() or swungAt or isBagFull() then
		return
	end
	swungAt = wild
	stoppedAt = workspace:GetServerTimeNow()
	local result = Network.request("catch.swing", { wildId = wild.wildId })
	swungAt = nil

	if wild.isCaught or (result and result.ok and result.value.hit) then
		Sounds.play("caught")
		showCaught(wild.speciesId)
	elseif not result then
		showMessage("request.noReply")
	elseif not result.ok then
		showMessage(`reason.{result.reason}`)
	elseif wilds[wild.wildId] then -- else it just flew, and that message says more
		Sounds.play("miss")
		showMessage("catch.miss")
	end
end

-- Only Begin is kept from the other controls: they must still hear a key that was held before go up.
local function onSwingKey(_: string, state: Enum.UserInputState): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin then
		task.spawn(swing) -- waits for the server, and this function must answer at once
		return Enum.ContextActionResult.Sink
	end
	return Enum.ContextActionResult.Pass
end

-- Roblox has two versions of its character controls. The newer one reads keys through input contexts
-- and the older one through ContextActionService, so Space has to be taken from both. If both report
-- one press, `swungAt` stops the second.
local swingContext = Instance.new("InputContext")
swingContext.Name = "SwingContext"
swingContext.Priority = INPUT_PRIORITY
swingContext.Sink = true
swingContext.Enabled = false
local swingAction = Instance.new("InputAction")
swingAction.Name = SWING_ACTION
swingAction.Parent = swingContext
for _, key in SWING_KEYS do
	local binding = Instance.new("InputBinding")
	binding.KeyCode = key
	binding.Parent = swingAction
end

local areKeysTaken = false

-- While the timing bar shows, the swing keys swing and do nothing else, so Space does not jump.
local function takeKeys(isTaken: boolean)
	if isTaken == areKeysTaken then
		return
	end
	areKeysTaken = isTaken
	swingContext.Enabled = isTaken
	if isTaken then
		ContextActionService:BindActionAtPriority(
			SWING_ACTION,
			onSwingKey,
			false,
			Enum.ContextActionPriority.High.Value,
			table.unpack(SWING_KEYS)
		)
	else
		ContextActionService:UnbindAction(SWING_ACTION)
	end
end

-- Drawing

local function setTarget(wild: Wild?)
	if wild == target then
		return
	end
	target = wild
	infoCard.Visible = wild ~= nil
	tagSlot:ClearAllChildren()
	if wild then
		shownAlert = wild.alertLevel
		Interface.rarityTag(tierOf(wild)).Parent = tagSlot
	end
end

-- The nearest beetle in range that was not dismissed. A swing keeps its beetle until the answer.
local function findTarget(position: Vector3?): Wild?
	local nearest: Wild? = nil
	local nearestDistance = noticeDistance
	for _, wild in wilds do
		local distance = if position then (position - wild.position).Magnitude else math.huge
		if distance <= swinging.startDistance then
			wild.isInReach = true
		elseif distance > swinging.stopDistance then
			wild.isInReach = false
		end
		if distance > noticeDistance then
			wild.isDismissed = false
		elseif not wild.isDismissed and distance <= nearestDistance then
			nearest, nearestDistance = wild, distance
		end
	end
	if swungAt and wilds[swungAt.wildId] then
		return swungAt
	end
	return nearest
end

local function drawTimingBar(wild: Wild, startedAt: number)
	local profile = Interface.profile()
	local left, right =
		Spawn.hitZone(tierOf(wild), if profile then profile.activeRacket else BeetleData.startingRacketId)
	zone.Position = UDim2.fromScale(left, 0)
	zone.Size = UDim2.fromScale(right - left, 1)

	local now = workspace:GetServerTimeNow()
	local isStopped = swungAt ~= nil and now - stoppedAt < MARKER_STOP_SECONDS
	marker.Position = UDim2.fromScale(Spawn.barPosition(startedAt, if isStopped then stoppedAt else now), 0.5)

	local used, capacity = bagState()
	local isFull = used >= capacity
	timingLabel.Text = Strings.text(if isFull then "bag.full" else "catch.timing")
	swingButton.Interactable = not isFull and swungAt == nil
	swingButton.Text = if isFull
		then Strings.text("hud.bagFull", { used = used, capacity = capacity })
		else Strings.text(if swungAt then "button.loading" else "catch.swing")
end

local function draw(elapsed: number)
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	setTarget(findTarget(if root then root.Position else nil))
	screen.Enabled = not Screen.isDuelling()

	local isShown = isBarShown()
	local forest = workspace:FindFirstChild("Forest")
	local entrance = if forest then forest:FindFirstChild("Entrance") :: BasePart? else nil
	local isNearForest = root ~= nil
		and entrance ~= nil
		and (root.Position - entrance.Position).Magnitude <= noticeDistance
	if not Screen.isDuelling() and (target ~= nil or isNearForest) then
		Hints.show("forest")
	end
	if isShown then
		Hints.show("beetle")
	end
	timingCard.Visible = isShown
	swingButton.Visible = isShown
	takeKeys(isShown)
	if target then
		shownAlert += (target.alertLevel - shownAlert) * math.min(1, elapsed * ALERT_SMOOTHING)
		alertBar:SetAttribute("Value", shownAlert * 100)
		if isShown then
			drawTimingBar(target, target.startedAt :: number)
		end
	end
end

-- Notices from the server

local function onAdded(payload: { wildId: string, speciesId: string, position: Vector3 })
	local modelName = BeetleData.species[payload.speciesId].modelName
	local models = ReplicatedStorage:FindFirstChild("BeetleModels")
	local template = if models then models:FindFirstChild(modelName) :: Model? else nil
	local model: Model? = nil
	if template then
		local copy = template:Clone()
		copy:PivotTo(CFrame.new(payload.position))
		copy.Parent = workspace
		model = copy
	else
		warn(`[modelMissing] {modelName}`)
	end
	wilds[payload.wildId] = {
		wildId = payload.wildId,
		speciesId = payload.speciesId,
		position = payload.position,
		model = model,
		alertLevel = 0,
		startedAt = nil,
		isInReach = false,
		isDismissed = false,
		isCaught = false,
	}
end

local function onRemoved(payload: { wildId: string, cause: string })
	local wild = wilds[payload.wildId]
	if not wild then
		return
	end
	wilds[payload.wildId] = nil
	if wild.model then
		wild.model:Destroy()
	end
	wild.isCaught = payload.cause == "caught"
	local fledMessage = FLED_MESSAGES[payload.cause]
	if fledMessage then
		Sounds.play("fled")
		showMessage(fledMessage)
	end
end

-- Keeps the swing button clear of Roblox's jump button (NFR10).
local function placeSwingButton()
	local bottom = HUD_ROW_HEIGHT
	if UserInputService.TouchEnabled then
		local isSmall = math.min(screen.AbsoluteSize.X, screen.AbsoluteSize.Y) <= 500
		bottom = (if isSmall then JUMP_BUTTON_TOP_SMALL else JUMP_BUTTON_TOP_LARGE) + Theme.gapSmall
	end
	swingButton.Position = UDim2.new(1, -Theme.gap, 1, -bottom)
end

function CatchUI.start()
	alertBar = Interface.bar({
		colorName = "alert",
		textFor = function(value)
			local percent = math.round(value)
			local key = if percent >= ALERT_WARNING_PERCENT then "catch.alertHigh" else "catch.alert"
			return Strings.text(key, { percent = percent })
		end,
	})
	alertBar.AnchorPoint = Vector2.new(0, 1)
	alertBar.Position = UDim2.fromScale(0, 1)
	alertBar.Parent = infoCard

	local leaveButton = Interface.button({
		textKey = "catch.leave",
		style = "normal",
		onPress = function()
			if target then
				target.isDismissed = true
			end
		end,
	})
	leaveButton.AnchorPoint = Vector2.new(1, 0)
	leaveButton.Position = UDim2.fromScale(1, 0)
	leaveButton.Parent = infoCard

	swingButton = Interface.button({ textKey = "catch.swing", style = "primary", onPress = swing })
	swingButton.AnchorPoint = Vector2.new(1, 1)
	swingButton.Visible = false
	swingButton.Parent = screen

	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeSwingButton)
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	placeSwingButton()

	swingAction.Pressed:Connect(swing)
	swingContext.Parent = ReplicatedStorage
	UserInputService.InputBegan:Connect(function(input, isHandled)
		if not isHandled and input.UserInputType == Enum.UserInputType.MouseButton1 then
			swing()
		end
	end)

	Network.on("wild.added", onAdded)
	Network.on("wild.removed", onRemoved)
	Network.on("wild.alert", function(payload: { wildId: string, level: number })
		local wild = wilds[payload.wildId]
		if wild then
			wild.alertLevel = payload.level
		end
	end)
	Network.on("wild.bar", function(payload: { wildId: string, startedAt: number? })
		local wild = wilds[payload.wildId]
		if wild then
			wild.startedAt = payload.startedAt
		end
	end)
	Interface.onProfile(function()
		if refreshCaught then
			refreshCaught()
		end
	end)
	RunService.RenderStepped:Connect(draw)
end

return CatchUI
