--!strict
-- Catching: shows the player's own wild beetles, the alert bar and the swing button (M2) and the catch (M3).
-- Draws what the server says and sends swings. It never decides whether a swing hits.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Interface = require("./Interface")
local Network = require("./Network")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Screen = require("./Screen")
local Sounds = require("./Sounds")
local Spawn = require(ReplicatedStorage.Shared.Spawn)
local Strings = require(ReplicatedStorage.Shared.Strings)
local SwingAnimation = require("./SwingAnimation")
local Theme = require("./Theme")

type Wild = {
	wildId: string,
	speciesId: string,
	position: Vector3,
	model: Model?,
	alertLevel: number,
	canSwing: boolean, -- the server says the net reaches
	isInReach: boolean,
	isCaught: boolean,
}

local DISPLAY_ORDER = 5 -- above the HUD, below panels
local HUD_ROW_HEIGHT = 60
local MESSAGE_SECONDS = 2
local FLY_SECONDS = 1.2

local SWING_ACTION = "Swing"
local SWING_KEYS = { Enum.KeyCode.Space, Enum.KeyCode.ButtonR2 }
local INPUT_PRIORITY = 2000 -- Roblox's own character controls use 150

-- How far Roblox's jump button reaches up from the bottom of the screen, in its largest layout.
local JUMP_BUTTON_TOP_SMALL = 136 -- screens up to 500 high or wide
local JUMP_BUTTON_TOP_LARGE = 232

local FLED_MESSAGES: { [string]: string } = {
	misses = "catch.fledMiss",
}

local noticeDistance = BeetleData.alert.noticeDistance
local swinging = BeetleData.swinging

local wilds: { [string]: Wild } = {}
local target: Wild? = nil -- the beetle M2 shows
local swungAt: Wild? = nil -- the beetle of the swing that waits for its answer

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

-- Swinging

-- Not under an open panel, or a click beside the bag would swing.
local function canSwing(): boolean
	return target ~= nil
		and target.canSwing
		and target.isInReach
		and not Interface.isPanelOpen()
		and not Screen.isDuelling()
end

local function swing()
	local wild = target
	if not wild or not canSwing() or swungAt or isBagFull() then
		return
	end
	swungAt = wild
	SwingAnimation.swing(wild.position)
	task.wait(SwingAnimation.HIT_SECONDS)
	local result = Network.request("catch.swing", { wildId = wild.wildId })
	swungAt = nil

	if wild.isCaught or (result and result.ok and result.value.hit) then
		Sounds.play("caught")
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

-- While a beetle is in reach, the swing keys swing and do nothing else, so Space does not jump.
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
		if distance <= nearestDistance then
			nearest, nearestDistance = wild, distance
		end
	end
	if swungAt and wilds[swungAt.wildId] then
		return swungAt
	end
	return nearest
end

local function drawSwingButton(wild: Wild)
	local profile = Interface.profile()
	local used, capacity = bagState()
	local isFull = used >= capacity
	local racketId = if profile then profile.activeRacket else BeetleData.startingRacketId
	swingButton.Interactable = not isFull and swungAt == nil
	swingButton.Text = if isFull
		then Strings.text("hud.bagFull", { used = used, capacity = capacity })
		elseif swungAt then Strings.text("button.loading")
		else Strings.text("catch.chance", {
			percent = math.round(Spawn.catchChance(tierOf(wild), racketId, wild.alertLevel) * 100),
		})
end

local function draw()
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	target = findTarget(if root then root.Position else nil)
	screen.Enabled = not Screen.isDuelling()

	local isShown = canSwing()
	swingButton.Visible = isShown
	takeKeys(isShown)
	if target then
		if isShown then
			drawSwingButton(target)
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
		canSwing = false,
		isInReach = false,
		isCaught = false,
	}
end

-- Up and off, then gone.
local function flyAway(model: Model)
	task.spawn(function()
		local start = model:GetPivot()
		local passed = 0
		while passed < FLY_SECONDS and model.Parent do
			passed += RunService.PreRender:Wait()
			local share = passed / FLY_SECONDS
			model:PivotTo(start + Vector3.new(math.sin(share * 12) * 2, share * share * 25, share * 12))
		end
		model:Destroy()
	end)
end

local function onRemoved(payload: { wildId: string, cause: string })
	local wild = wilds[payload.wildId]
	if not wild then
		return
	end
	wilds[payload.wildId] = nil
	local model = wild.model
	if model then
		if payload.cause == "caught" then
			model:Destroy()
		else
			flyAway(model)
		end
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
	Network.on("wild.ready", function(payload: { wildId: string, ready: boolean })
		local wild = wilds[payload.wildId]
		if wild then
			wild.canSwing = payload.ready
		end
	end)
	RunService.RenderStepped:Connect(draw)
end

return CatchUI
