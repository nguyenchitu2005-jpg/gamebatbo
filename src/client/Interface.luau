--!strict
-- The shared look and behaviour of every screen: HUD, panels, questions, notices, buttons, bars.
-- Later units add their screens through these functions instead of editing this file.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Network = require("./Network")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")
local Types = require(ReplicatedStorage.Shared.Types)

type Panel = { name: string, frame: Frame }
type ButtonOptions = { textKey: string, style: "primary" | "normal" | "danger", onPress: () -> () }
type ConfirmOptions = {
	titleKey: string,
	bodyKey: string,
	safeKey: string,
	dangerKey: string,
	values: Strings.Values?,
}

local NOTICE_SECONDS = 4
local BOTTOM_ROW_ORDER = 100
local CLOSE_KEY = Enum.KeyCode.B

local BUTTON_COLORS = {
	primary = { background = Theme.colors.primary, text = Theme.colors.white },
	normal = { background = Theme.colors.paper, text = Theme.colors.ink },
	danger = { background = Theme.colors.danger, text = Theme.colors.white },
}

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local Interface = {}

-- Building blocks

local function newScreen(name: string, order: number): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = name
	screen.DisplayOrder = order
	screen.ResetOnSpawn = false
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = playerGui
	return screen
end

local function addCorner(parent: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Theme.corner)
	corner.Parent = parent
end

local function addPadding(parent: GuiObject, distance: number)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, distance)
	padding.PaddingBottom = UDim.new(0, distance)
	padding.PaddingLeft = UDim.new(0, distance)
	padding.PaddingRight = UDim.new(0, distance)
	padding.Parent = parent
end

local function addList(parent: GuiObject, direction: Enum.FillDirection, gap: number): UIListLayout
	local list = Instance.new("UIListLayout")
	list.FillDirection = direction
	list.Padding = UDim.new(0, gap)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Parent = parent
	return list
end

-- An invisible frame that grows with what is inside it.
local function newSlot(name: string, order: number, parent: Instance): Frame
	local slot = Instance.new("Frame")
	slot.Name = name
	slot.LayoutOrder = order
	slot.AutomaticSize = Enum.AutomaticSize.XY
	slot.BackgroundTransparency = 1
	slot.Parent = parent
	return slot
end

-- A paper card in the middle of a dark layer that lets no press through.
local function newDialog(parent: Instance): (Frame, Frame)
	local shade = Instance.new("Frame")
	shade.Name = "Shade"
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Theme.colors.ink
	shade.BackgroundTransparency = 0.5
	shade.Active = true
	shade.Parent = parent

	local card = Instance.new("Frame")
	card.Name = "Card"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromScale(0.9, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = Theme.colors.paper
	card.Parent = shade
	addCorner(card)
	addPadding(card, Theme.gap)
	addList(card, Enum.FillDirection.Vertical, Theme.gap)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(480, math.huge)
	limit.Parent = card
	return shade, card
end

-- A wrapped line of text as wide as its parent. `text` is already translated.
function Interface.label(text: string, isTitle: boolean?): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.BackgroundTransparency = 1
	label.Font = if isTitle then Theme.boldFont else Theme.font
	label.TextSize = if isTitle then Theme.titleSize else Theme.bodySize
	label.TextColor3 = Theme.colors.ink
	label.TextWrapped = true
	label.Text = text
	return label
end

-- Screens, lowest first. Notices stay above the loading screen, which uses order 40.

local hudScreen = newScreen("Hud", 1)
local panelScreen = newScreen("Panels", 10)
local confirmScreen = newScreen("Confirm", 20)
local noticeScreen = newScreen("Notices", 50)

local topRow = newSlot("TopRow", 0, hudScreen)
topRow.Position = UDim2.fromOffset(Theme.gapSmall, Theme.gapSmall)
addList(topRow, Enum.FillDirection.Horizontal, Theme.gapSmall)

-- Status controls that must stay out of the player's view of the world.
local bottomRight = newSlot("BottomRight", 0, hudScreen)
bottomRight.AnchorPoint = Vector2.new(1, 1)
bottomRight.Position = UDim2.new(1, -Theme.gapSmall, 1, -Theme.gapSmall)
addList(bottomRight, Enum.FillDirection.Vertical, Theme.gapSmall).HorizontalAlignment = Enum.HorizontalAlignment.Right

-- In the middle, so it never covers Roblox's thumbstick (left) or jump button (right).
local bottomRow = newSlot("BottomRow", 0, hudScreen)
bottomRow.AnchorPoint = Vector2.new(0.5, 1)
bottomRow.Position = UDim2.new(0.5, 0, 1, -(Theme.gapSmall + 80)) -- above the hotbar
addList(bottomRow, Enum.FillDirection.Horizontal, Theme.gapSmall)

local menuColumn = newSlot("Menu", 0, hudScreen)
menuColumn.AnchorPoint = Vector2.new(1, 0)
menuColumn.Position = UDim2.new(1, -Theme.gapSmall, 0, Theme.gapSmall)
menuColumn.Visible = false -- until something is in the menu
addList(menuColumn, Enum.FillDirection.Vertical, Theme.gapSmall).HorizontalAlignment = Enum.HorizontalAlignment.Right

local noticeColumn = Instance.new("Frame")
noticeColumn.Name = "Column"
noticeColumn.AnchorPoint = Vector2.new(0.5, 0)
noticeColumn.Position = UDim2.new(0.5, 0, 0, Theme.mainButtonHeight + Theme.gap)
noticeColumn.Size = UDim2.fromScale(0.8, 0)
noticeColumn.AutomaticSize = Enum.AutomaticSize.Y
noticeColumn.BackgroundTransparency = 1
noticeColumn.Parent = noticeScreen
addList(noticeColumn, Enum.FillDirection.Vertical, Theme.gapSmall)

-- Notices

function Interface.notify(key: string, values: Strings.Values?)
	local notice = Interface.label(Strings.text(key, values))
	notice.Name = key
	notice.Size = UDim2.fromScale(0, 0)
	notice.AutomaticSize = Enum.AutomaticSize.XY
	notice.BackgroundTransparency = 0
	notice.BackgroundColor3 = Theme.colors.highlight
	addCorner(notice)
	addPadding(notice, Theme.gapSmall)
	notice.Parent = noticeColumn
	task.delay(NOTICE_SECONDS, notice.Destroy, notice)
end

-- Buttons and bars

-- A button that turns itself off and says "Working on it" until `onPress` returns (BR8.2).
-- To disable it yourself, set `Interactable` to false and `Text` to the reason.
function Interface.button(options: ButtonOptions): TextButton
	local colors = BUTTON_COLORS[options.style]
	local button = Instance.new("TextButton")
	button.Name = options.textKey
	button.AutomaticSize = Enum.AutomaticSize.XY
	button.Size =
		UDim2.fromOffset(Theme.minTouch, if options.style == "primary" then Theme.mainButtonHeight else Theme.minTouch)
	button.AutoButtonColor = false
	button.Font = Theme.boldFont
	button.TextSize = Theme.bodySize
	button.Text = Strings.text(options.textKey)
	addCorner(button)
	addPadding(button, Theme.gapSmall)
	local shine = Instance.new("UIGradient")
	shine.Rotation = 90
	shine.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(214, 204, 188))
	shine.Parent = button
	local icon = Theme.icons[options.textKey]
	if icon then
		-- In the room the top padding makes, so a new text on the button leaves it alone.
		local padding = button:FindFirstChildOfClass("UIPadding") :: UIPadding
		padding.PaddingTop = UDim.new(0, 28)
		local picture = Instance.new("TextLabel")
		picture.Name = "Icon"
		picture.AnchorPoint = Vector2.new(0.5, 1)
		picture.Position = UDim2.fromScale(0.5, 0)
		picture.Size = UDim2.fromOffset(28, 26)
		picture.BackgroundTransparency = 1
		picture.TextScaled = true
		picture.Text = icon
		picture.Parent = button
	end

	local scale = Instance.new("UIScale")
	scale.Parent = button
	local outline = Instance.new("UIStroke")
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outline.Color = Theme.wood
	outline.Thickness = 2
	outline.Parent = button

	local function setPressed(isPressed: boolean)
		scale.Scale = if isPressed then 0.96 else 1
	end
	local function setHighlighted(isHighlighted: boolean)
		outline.Thickness = if isHighlighted then 4 else 2
	end
	local function showEnabled()
		button.BackgroundColor3 = if button.Interactable then colors.background else Theme.colors.track
		button.TextColor3 = if button.Interactable then colors.text else Theme.colors.inkSoft
	end
	button.MouseEnter:Connect(function()
		setHighlighted(true)
	end)
	button.MouseLeave:Connect(function()
		setHighlighted(false)
		setPressed(false)
	end)
	button.SelectionGained:Connect(function()
		setHighlighted(true)
	end)
	button.SelectionLost:Connect(function()
		setHighlighted(false)
	end)
	button.MouseButton1Down:Connect(function()
		setPressed(true)
	end)
	button.MouseButton1Up:Connect(function()
		setPressed(false)
	end)
	button:GetPropertyChangedSignal("Interactable"):Connect(showEnabled)
	showEnabled()

	local isBusy = false
	button.Activated:Connect(function()
		if isBusy then
			return
		end
		isBusy = true
		local label, loadingLabel = button.Text, Strings.text("button.loading")
		button.Interactable = false
		button.Text = loadingLabel
		setPressed(false)

		local ok, message = pcall(options.onPress)
		if not ok then
			warn(`[buttonFailed] {options.textKey}: {tostring(message)}`)
			Interface.notify("reason.serverError")
		end

		isBusy = false
		-- Another text means the screen gave the button a new state meanwhile. Keep that one.
		if button.Text == loadingLabel then
			button.Text = label
			button.Interactable = true
		end
	end)
	return button
end

-- A bar that always shows its number too. Change it with the attributes `Value` and `Max`:
-- `bar:SetAttribute("Value", 45)`. `colorName` is a name from Theme.colors.
function Interface.bar(options: { colorName: string, textFor: (value: number, max: number) -> string }): Frame
	local color = assert(Theme.colors[options.colorName], `unknown colour {options.colorName}`)
	local bar = Instance.new("Frame")
	bar.Name = `Bar_{options.colorName}`
	bar.Size = UDim2.new(1, 0, 0, Theme.bodySize + Theme.gapSmall)
	bar.BackgroundTransparency = 1

	local track = Instance.new("Frame")
	track.Name = "Track"
	track.Size = UDim2.fromScale(0.65, 1)
	track.BackgroundColor3 = Theme.colors.track
	track.ClipsDescendants = true
	track.Parent = bar
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = track

	-- Beside the track, not on it: the text must stay readable whatever the fill is.
	local label = Interface.label("")
	label.AutomaticSize = Enum.AutomaticSize.None
	label.Position = UDim2.new(0.65, Theme.gapSmall, 0, 0)
	label.Size = UDim2.new(0.35, -Theme.gapSmall, 1, 0)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextWrapped = false
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Parent = bar

	local function show()
		local value = bar:GetAttribute("Value") :: number
		local max = bar:GetAttribute("Max") :: number
		fill.Size = UDim2.fromScale(if max > 0 then math.clamp(value / max, 0, 1) else 0, 1)
		label.Text = options.textFor(value, max)
	end
	bar:SetAttribute("Value", 0)
	bar:SetAttribute("Max", 100)
	bar.AttributeChanged:Connect(show)
	show()
	return bar
end

-- Beetles

local function newRarityTag(tierId: string): Frame
	local tier, colors = BeetleData.tiers[tierId], Theme.tierColors[tierId]
	local tag = Instance.new("Frame")
	tag.Name = "RarityTag"
	tag.AutomaticSize = Enum.AutomaticSize.XY
	tag.BackgroundColor3 = colors.background
	addCorner(tag)
	addPadding(tag, Theme.gapSmall / 2)
	local label = Interface.label(Strings.text(tier.nameKey))
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.Size = UDim2.fromOffset(0, 0)
	label.TextWrapped = false
	label.TextColor3 = colors.text
	label.Parent = tag
	return tag
end

-- The colour and name of a tier, always together.
function Interface.rarityTag(tierId: string): Frame
	return newRarityTag(tierId)
end

-- The beetle itself, seen from above. It takes what height the card has left.
function Interface.beetlePicture(modelName: string): ViewportFrame
	local view = Instance.new("ViewportFrame")
	view.Name = "Picture"
	view.Size = UDim2.fromScale(1, 0)
	view.BackgroundTransparency = 1
	view.Ambient = Color3.fromRGB(190, 190, 190)
	view.LightDirection = Vector3.new(-1, -1, -2)
	local flex = Instance.new("UIFlexItem")
	flex.FlexMode = Enum.UIFlexMode.Fill
	flex.Parent = view
	local models = ReplicatedStorage:FindFirstChild("BeetleModels")
	local template = if models then models:FindFirstChild(modelName) else nil
	if template and template:IsA("Model") then
		local model = template:Clone()
		model:RemoveTag("AnimatedBeetle")
		model:PivotTo(CFrame.identity)
		model.Parent = view
		local camera = Instance.new("Camera")
		camera.FieldOfView = 30
		local _, size = model:GetBoundingBox()
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 0, math.max(size.X, size.Y) * 2), Vector3.zero)
		camera.Parent = view
		view.CurrentCamera = camera
	end
	return view
end

-- One beetle: name, tier, stars and level. With `onPress` the whole card can be pressed.
function Interface.beetleCard(beetleId: string, beetle: Types.Beetle, onPress: (() -> ())?): Frame
	-- Nil for a species of a newer version. The card then shows its id, so the beetle is not hidden.
	local species = BeetleData.species[beetle.speciesId]
	local card = Instance.new("Frame")
	card.Name = beetleId
	card.Size = UDim2.fromOffset(140, 132)
	card.BackgroundColor3 = Theme.colors.white
	addCorner(card)
	local rarity = if species then Theme.tierColors[species.tierId].background else Theme.colors.inkSoft
	local outline = Instance.new("UIStroke")
	outline.Color = rarity
	outline.Thickness = 3
	outline.Parent = card
	local tint = Instance.new("UIGradient")
	tint.Rotation = 90
	tint.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1):Lerp(rarity, 0.25))
	tint.Parent = card

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.fromScale(1, 1)
	content.BackgroundTransparency = 1
	content.Parent = card
	addPadding(content, Theme.gapSmall)
	addList(content, Enum.FillDirection.Vertical, Theme.gapSmall)

	local name = Interface.label(if species then Strings.text(species.nameKey) else beetle.speciesId)
	name.LayoutOrder = 1
	name.TextWrapped = false
	name.TextTruncate = Enum.TextTruncate.AtEnd
	name.Parent = content
	if species then
		local tag = newRarityTag(species.tierId)
		tag.LayoutOrder = 2
		tag.Parent = content
	end
	if species then
		local picture = Interface.beetlePicture(species.modelName)
		picture.LayoutOrder = 0
		picture.Parent = content
	end
	local weight = if beetle.weight
		then ` · {Strings.text("beetle.weight", { kg = string.format("%.2f", beetle.weight) })}`
		else ""
	local heart = if beetle.favorite then " ♥" else ""
	local level = Interface.label(Strings.text("beetle.level", { level = beetle.level }) .. weight .. heart)
	level.LayoutOrder = 3
	level.Parent = content

	if onPress then
		local cover = Instance.new("TextButton")
		cover.Name = "Press"
		cover.Size = UDim2.fromScale(1, 1)
		cover.BackgroundTransparency = 1
		cover.Text = ""
		cover.ZIndex = 2
		cover.Activated:Connect(onPress)
		cover.Parent = card
	end
	return card
end

-- HUD

function Interface.setHudVisible(visible: boolean)
	hudScreen.Enabled = visible
end

-- Orders below 100 go to the top row (coins, bag), 100 and above to the bottom row (action buttons).
function Interface.addHudItem(
	name: string,
	order: number,
	build: (slot: Frame) -> (),
	position: "topLeft" | "bottomRight"?
)
	local parent = if position == "bottomRight"
		then bottomRight
		elseif order < BOTTOM_ROW_ORDER then topRow
		else bottomRow
	build(newSlot(name, order, parent))
end

-- Compact, slightly see-through HUD controls leave more of the game visible.
function Interface.compactHud(object: GuiObject)
	object.BackgroundTransparency = 0.28
	if object:IsA("TextLabel") or object:IsA("TextButton") then
		object.TextSize = 15
	end
	local padding = object:FindFirstChildOfClass("UIPadding")
	if padding then
		padding.PaddingLeft = UDim.new(0, 5)
		padding.PaddingRight = UDim.new(0, 5)
		padding.PaddingTop = UDim.new(0, 5)
		padding.PaddingBottom = UDim.new(0, 5)
	end
	local icon = object:FindFirstChild("Icon")
	if icon and icon:IsA("TextLabel") then
		icon.Size = UDim2.fromOffset(20, 19)
		local iconPadding = object:FindFirstChildOfClass("UIPadding")
		if iconPadding then
			iconPadding.PaddingTop = UDim.new(0, 21)
		end
	end
	local outline = object:FindFirstChildOfClass("UIStroke")
	if outline then
		outline.Transparency = 0.35
		outline.Thickness = 1.5
	end
end

local menuItems: Frame? = nil

-- Adds to the small menu in the top right corner. The menu button appears with the first item.
function Interface.addMenuItem(name: string, order: number, build: (slot: Frame) -> ())
	local items = menuItems
	if not items then
		items = newSlot("Items", 2, menuColumn)
		local frame = items :: Frame
		frame.Visible = false
		frame.BackgroundTransparency = 0
		frame.BackgroundColor3 = Theme.colors.paper
		addCorner(frame)
		addPadding(frame, Theme.gapSmall)
		addList(frame, Enum.FillDirection.Vertical, Theme.gapSmall)
		menuItems = frame

		local toggle = Interface.button({
			textKey = "hud.menu",
			style = "normal",
			onPress = function()
				frame.Visible = not frame.Visible
			end,
		})
		toggle.LayoutOrder = 1
		toggle.Parent = menuColumn
		menuColumn.Visible = true
	end
	build(newSlot(name, order, items :: Frame))
end

-- Questions

local pendingConfirm: ((answer: boolean) -> ())? = nil

-- Asks and waits. The safe button comes first and is preselected. Closing the question is false, and
-- so is asking another one meanwhile. Pressing outside the card does nothing.
function Interface.confirm(options: ConfirmOptions): boolean
	if pendingConfirm then
		pendingConfirm(false)
	end
	local thread = coroutine.running()
	local shade, card = newDialog(confirmScreen)

	local function answer(isConfirmed: boolean)
		if pendingConfirm ~= answer then
			return
		end
		pendingConfirm = nil
		shade:Destroy()
		task.defer(thread, isConfirmed)
	end
	pendingConfirm = answer

	local title = Interface.label(Strings.text(options.titleKey, options.values), true)
	title.LayoutOrder = 1
	title.Parent = card
	local body = Interface.label(Strings.text(options.bodyKey, options.values))
	body.LayoutOrder = 2
	body.Parent = card
	local row = newSlot("Buttons", 3, card)
	addList(row, Enum.FillDirection.Horizontal, Theme.gap)
	local safeButton = Interface.button({
		textKey = options.safeKey,
		style = "normal",
		onPress = function()
			answer(false)
		end,
	})
	safeButton.LayoutOrder = 1
	safeButton.Parent = row
	local dangerButton = Interface.button({
		textKey = options.dangerKey,
		style = "danger",
		onPress = function()
			answer(true)
		end,
	})
	dangerButton.LayoutOrder = 2
	dangerButton.Parent = row
	GuiService.SelectedObject = safeButton
	return coroutine.yield()
end

-- For a screen that takes over: a question still open is answered with no.
function Interface.cancelConfirm()
	if pendingConfirm then
		pendingConfirm(false)
	end
end

-- Panels

local panels: { Panel } = {} -- the last one is on screen, the others wait underneath to return to

-- Opens a panel in place of the current one. With `returnTo`, the panel of that name is kept as it is
-- and comes back when this one closes. `body` is the whole card: keep its top right 52 x 52 free for X.
function Interface.openPanel(name: string, build: (body: Frame) -> (), returnTo: string?)
	while #panels > 0 and panels[#panels].name ~= returnTo do
		local old = table.remove(panels) :: Panel
		old.frame:Destroy()
	end
	if #panels > 0 then
		panels[#panels].frame.Visible = false
	end

	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(0.94, 0.9)
	frame.BackgroundColor3 = Theme.colors.paper
	frame.Active = true
	addCorner(frame)
	local border = Instance.new("UIStroke")
	border.Color = Theme.wood
	border.Thickness = 6
	border.Parent = frame
	local paper = Instance.new("UIGradient")
	paper.Rotation = 90
	paper.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(236, 224, 198))
	paper.Parent = frame
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(900, 600)
	limit.Parent = frame

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.fromScale(1, 1)
	body.BackgroundTransparency = 1
	body.Parent = frame
	addPadding(body, Theme.gap)

	local closeButton = Interface.button({ textKey = "button.close", style = "normal", onPress = Interface.closePanel })
	closeButton.AnchorPoint = Vector2.new(1, 0)
	closeButton.Position = UDim2.new(1, -Theme.gapSmall, 0, Theme.gapSmall)
	closeButton.ZIndex = 2
	closeButton.Parent = frame

	table.insert(panels, { name = name, frame = frame })
	frame.Parent = panelScreen
	build(body)
end

function Interface.closePanel()
	local top = table.remove(panels)
	if top then
		top.frame:Destroy()
	end
	if #panels > 0 then
		panels[#panels].frame.Visible = true
	end
end

-- For screens under the panels that listen to keys.
function Interface.isPanelOpen(): boolean
	return #panels > 0
end

UserInputService.InputBegan:Connect(function(input, isHandled)
	if isHandled or input.KeyCode ~= CLOSE_KEY then
		return
	end
	if pendingConfirm then
		pendingConfirm(false)
	else
		Interface.closePanel()
	end
end)

-- Profile

local currentProfile: Types.ClientProfile? = nil
local profileListeners: { (profile: Types.ClientProfile) -> () } = {}

-- The latest profile from the server, or nil before the first one.
function Interface.profile(): Types.ClientProfile?
	return currentProfile
end

-- Calls back now when there is a profile already, and again for each new one.
function Interface.onProfile(callback: (profile: Types.ClientProfile) -> ())
	table.insert(profileListeners, callback)
	if currentProfile then
		task.spawn(callback, currentProfile)
	end
end

-- Numbers on screen only ever come from here (BR8.1).
Network.on("profile.changed", function(profile: Types.ClientProfile)
	currentProfile = profile
	for _, listener in profileListeners do
		task.spawn(listener, profile)
	end
end)

return Interface
