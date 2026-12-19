--!strict
-- What the home screens share: their layout, sending a request, and drawing again when anything changed.

local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Interface = require("./Interface")
local Network = require("./Network")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")
local Types = require(ReplicatedStorage.Shared.Types)

local drawers: { [Instance]: () -> () } = {}

local Screen = {}

-- Drawing

-- Draws now, and again after each `redraw`, until `body` is gone.
function Screen.keepDrawn(body: Instance, draw: () -> ())
	drawers[body] = draw
	body.Destroying:Connect(function()
		drawers[body] = nil
	end)
	draw()
end

-- Draws every open screen again: the profile, or the world around the player, changed.
function Screen.redraw()
	for _, draw in table.clone(drawers) do
		task.spawn(draw)
	end
end

-- Requests

-- Sends a request and tells the player when it did not work. Returns whether it did, and its value.
function Screen.send(name: string, payload: any): (boolean, any)
	local result = Network.request(name, payload)
	if not result then
		Interface.notify("request.noReply")
		return false, nil
	end
	if not result.ok then
		-- A beetle refused as busy is in a duel (BR5.3).
		local isBeetleBusy = result.reason == "busy" and type(payload) == "table" and payload.beetleId ~= nil
		Interface.notify(if isBeetleBusy then "beetle.inDuel" else `reason.{result.reason}`)
		return false, nil
	end
	return true, result.value
end

-- Texts

-- Name, tier with stars, and level, as one line.
function Screen.describe(beetle: Types.Beetle): string
	local species = BeetleData.species[beetle.speciesId]
	local tier = if species then BeetleData.tiers[species.tierId] else nil
	return Strings.text("beetle.describe", {
		name = if species then Strings.text(species.nameKey) else beetle.speciesId,
		tier = if tier then `{Strings.text(tier.nameKey)} {string.rep("★", tier.stars)}` else "?",
		level = beetle.level,
	})
end

-- Layout

function Screen.list(parent: Instance, direction: Enum.FillDirection, gap: number): UIListLayout
	local list = Instance.new("UIListLayout")
	list.FillDirection = direction
	list.Padding = UDim.new(0, gap)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = parent
	return list
end

-- The top line of a panel, left of the X. Make it narrower to put something beside it.
function Screen.title(body: Frame): TextLabel
	local title = Interface.label("", true)
	title.Size = UDim2.new(1, -Theme.minTouch, 0, 0)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = body
	return title
end

-- Puts `object` at the right of the title line, left of the X.
function Screen.besideTitle(object: GuiObject, body: Frame)
	object.AnchorPoint = Vector2.new(1, 0)
	object.Position = UDim2.new(1, -Theme.minTouch, 0, -Theme.gapSmall)
	object.Parent = body
end

-- A left-aligned line of text. `text` is already translated.
function Screen.text(parent: Instance, order: number, text: string, isTitle: boolean?): TextLabel
	local label = Interface.label(text, isTitle)
	label.LayoutOrder = order
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

-- As wide as its parent and as high as its content. A long row wraps onto the next line.
function Screen.row(parent: Instance, order: number): Frame
	local row = Instance.new("Frame")
	row.Name = "Row"
	row.LayoutOrder = order
	row.Size = UDim2.fromScale(1, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.BackgroundTransparency = 1
	row.Parent = parent
	local list = Screen.list(row, Enum.FillDirection.Horizontal, Theme.gapSmall)
	list.Wraps = true
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	return row
end

-- As wide as its parent and as high as its content, one thing under another.
function Screen.column(parent: Instance, order: number): Frame
	local column = Instance.new("Frame")
	column.Name = "Column"
	column.LayoutOrder = order
	column.Size = UDim2.fromScale(1, 0)
	column.AutomaticSize = Enum.AutomaticSize.Y
	column.BackgroundTransparency = 1
	column.Parent = parent
	Screen.list(column, Enum.FillDirection.Vertical, Theme.gapSmall)
	return column
end

function Screen.button(parent: Instance, order: number, textKey: string, onPress: () -> ()): TextButton
	local button = Interface.button({ textKey = textKey, style = "normal", onPress = onPress })
	button.LayoutOrder = order
	button.Parent = parent
	return button
end

-- One tab of a row of tabs: the current one is a bold label, the others are buttons.
function Screen.tab(row: Instance, order: number, textKey: string, isCurrent: boolean, onPress: () -> ())
	if isCurrent then
		local label = Screen.text(row, order, `▸ {Strings.text(textKey)}`, true)
		label.Size = UDim2.fromOffset(0, Theme.minTouch)
		label.AutomaticSize = Enum.AutomaticSize.X
	else
		Screen.button(row, order, textKey, onPress)
	end
end

-- Fixed to the bottom of the panel, always in view, growing upwards with its content.
function Screen.footer(body: Frame): Frame
	local footer = Instance.new("Frame")
	footer.Name = "Footer"
	footer.AnchorPoint = Vector2.new(0, 1)
	footer.Position = UDim2.fromScale(0, 1)
	footer.Size = UDim2.fromScale(1, 0)
	footer.AutomaticSize = Enum.AutomaticSize.Y
	footer.BackgroundTransparency = 1
	footer.Parent = body
	Screen.list(footer, Enum.FillDirection.Vertical, Theme.gapSmall)
	return footer
end

-- Scrolls what is between the title line and the footer, whatever the footer's height.
function Screen.scroll(body: Frame, footer: Frame?): ScrollingFrame
	local area = Instance.new("ScrollingFrame")
	area.Name = "Scroll"
	area.Position = UDim2.fromOffset(0, Theme.minTouch)
	area.BackgroundTransparency = 1
	area.BorderSizePixel = 0
	area.CanvasSize = UDim2.fromScale(0, 0)
	area.AutomaticCanvasSize = Enum.AutomaticSize.Y
	area.ScrollingDirection = Enum.ScrollingDirection.Y
	area.ScrollBarImageColor3 = Theme.colors.inkSoft
	area.Parent = body
	local function fit()
		local bottom = if footer then footer.AbsoluteSize.Y + Theme.gapSmall else 0
		area.Size = UDim2.new(1, 0, 1, -Theme.minTouch - bottom)
	end
	if footer then
		footer:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	end
	fit()
	return area
end

-- Lays the cards in `area` out, `perRow` to a row.
function Screen.grid(area: ScrollingFrame, perRow: number, height: number)
	local grid = Instance.new("UIGridLayout")
	grid.CellPadding = UDim2.fromOffset(Theme.gapSmall, Theme.gapSmall)
	grid.CellSize = UDim2.new(1 / perRow, -Theme.gapSmall, 0, height)
	grid.FillDirectionMaxCells = perRow
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = area
	local padding = Instance.new("UIPadding") -- room for the outline of the first cards
	padding.PaddingTop = UDim.new(0, Theme.gapSmall)
	padding.PaddingLeft = UDim.new(0, 2)
	padding.Parent = area
end

-- Removes what the last drawing put in `parent`; its layout stays.
function Screen.clear(parent: Instance)
	for _, child in parent:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- A disabled button says why in its text (BR7.1).
function Screen.setButton(button: TextButton, text: string, isEnabled: boolean)
	button.Text = text
	button.Interactable = isEnabled
end

-- A thick outline and a tick on the chosen card.
function Screen.markChosen(card: Frame)
	local outline = card:FindFirstChildOfClass("UIStroke")
	if outline then
		outline.Thickness = 3
		outline.Color = Theme.colors.ink
	end
	local tick = Interface.label("✓", true)
	tick.Name = "Chosen"
	tick.AnchorPoint = Vector2.new(1, 0)
	tick.Position = UDim2.fromScale(1, 0)
	tick.Size = UDim2.fromOffset(Theme.titleSize, Theme.titleSize)
	tick.AutomaticSize = Enum.AutomaticSize.None
	tick.Parent = card
end

-- An empty place in a grid of cards, with an optional button in it.
function Screen.emptyCell(heading: string, buttonText: string?, onPress: (() -> ())?, isEnabled: boolean?): Frame
	local cell = Instance.new("Frame")
	cell.Name = "Empty"
	cell.BackgroundColor3 = Theme.colors.paper
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Theme.corner)
	corner.Parent = cell
	local outline = Instance.new("UIStroke")
	outline.Color = Theme.colors.inkSoft
	outline.Parent = cell
	local list = Screen.list(cell, Enum.FillDirection.Vertical, Theme.gapSmall)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	Interface.label(heading).Parent = cell
	if buttonText and onPress then
		local button = Interface.button({ textKey = "slot.empty", style = "normal", onPress = onPress })
		Screen.setButton(button, buttonText, isEnabled ~= false)
		button.LayoutOrder = 2
		button.Parent = cell
	else
		local label = Interface.label(Strings.text("slot.empty"))
		label.LayoutOrder = 2
		label.TextColor3 = Theme.colors.inkSoft
		label.Parent = cell
	end
	return cell
end

Interface.onProfile(function()
	Screen.redraw()
end)

-- For actions that leave the screens for the world.
function Screen.closeAll()
	while Interface.isPanelOpen() do
		Interface.closePanel()
	end
end

-- Duels

local isDuelling = false

-- From picking a beetle until the result is closed, no other screen opens and no beetle is touched (BR6.3).
function Screen.setDuelling(value: boolean)
	isDuelling = value
	ProximityPromptService.Enabled = not value
	if value then
		Screen.closeAll()
	end
end

-- What can open a panel without a HUD button checks this.
function Screen.isDuelling(): boolean
	return isDuelling
end

return Screen
