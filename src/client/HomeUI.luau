--!strict
-- The bag, screen M4: every beetle that is not on a shelf. Looking and sorting only; U3 adds the rest.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local ForestArrow = require("./ForestArrow")
local Interface = require("./Interface")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")
local Types = require(ReplicatedStorage.Shared.Types)

type Row = { beetleId: string, beetle: Types.Beetle, number: number, stars: number }

local HUD_ORDER = 100
local CARDS_PER_ROW = 4
local CARD_HEIGHT = 132

local sortBy: "tier" | "level" = "tier"
local refresh: (() -> ())? = nil -- redraws the open bag

local HomeUI = {}

-- The bag in the chosen order. Among equals the newer beetle, with the higher number, comes first.
local function sortedBag(profile: Types.ClientProfile): { Row }
	local rows: { Row } = {}
	for beetleId, beetle in profile.beetles do
		if beetle.shelf == nil then
			local species = BeetleData.species[beetle.speciesId]
			table.insert(rows, {
				beetleId = beetleId,
				beetle = beetle,
				number = tonumber(string.match(beetleId, "%d+")) or 0,
				stars = if species then BeetleData.tiers[species.tierId].stars else 0,
			})
		end
	end
	table.sort(rows, function(a: Row, b: Row)
		local rankA = if sortBy == "tier" then a.stars else a.beetle.level
		local rankB = if sortBy == "tier" then b.stars else b.beetle.level
		if rankA ~= rankB then
			return rankA > rankB
		end
		return a.number > b.number
	end)
	return rows
end

local function showForestWay()
	Interface.closePanel()
	ForestArrow.show()
end

local function buildEmpty(parent: Instance): Frame
	local empty = Instance.new("Frame")
	empty.Name = "Empty"
	empty.Size = UDim2.fromScale(1, 1)
	empty.BackgroundTransparency = 1
	empty.Parent = parent
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, Theme.gap)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Parent = empty
	local label = Interface.label(Strings.text("bag.empty"))
	label.LayoutOrder = 1
	label.Parent = empty
	local button = Interface.button({ textKey = "bag.showForest", style = "primary", onPress = showForestWay })
	button.LayoutOrder = 2
	button.Parent = empty
	return empty
end

local function buildBag(body: Frame)
	local title = Interface.label("", true)
	title.Size = UDim2.fromScale(0.5, 0)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = body

	local sortButton: TextButton
	sortButton = Interface.button({
		textKey = "bag.sortTier",
		style = "normal",
		onPress = function()
			sortBy = if sortBy == "tier" then "level" else "tier"
			if refresh then
				refresh()
			end
		end,
	})
	sortButton.AnchorPoint = Vector2.new(1, 0)
	sortButton.Position = UDim2.new(1, -Theme.minTouch, 0, -Theme.gapSmall) -- left of the X, at its height
	sortButton.Parent = body

	local area = Instance.new("ScrollingFrame")
	area.Name = "Beetles"
	area.Position = UDim2.fromOffset(0, Theme.minTouch)
	area.Size = UDim2.new(1, 0, 1, -Theme.minTouch)
	area.BackgroundTransparency = 1
	area.BorderSizePixel = 0
	area.CanvasSize = UDim2.fromScale(0, 0)
	area.AutomaticCanvasSize = Enum.AutomaticSize.Y
	area.ScrollingDirection = Enum.ScrollingDirection.Y
	area.ScrollBarImageColor3 = Theme.colors.inkSoft
	area.Parent = body
	local grid = Instance.new("UIGridLayout")
	grid.CellPadding = UDim2.fromOffset(Theme.gapSmall, Theme.gapSmall)
	grid.CellSize = UDim2.new(1 / CARDS_PER_ROW, -Theme.gapSmall, 0, CARD_HEIGHT)
	grid.FillDirectionMaxCells = CARDS_PER_ROW
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = area
	local padding = Instance.new("UIPadding") -- room for the outline of the first cards
	padding.PaddingTop = UDim.new(0, Theme.gapSmall)
	padding.PaddingLeft = UDim.new(0, 2)
	padding.Parent = area
	local empty = buildEmpty(body)

	local function draw()
		local profile = Interface.profile()
		if not profile or not body:IsDescendantOf(game) then
			return
		end
		local used, capacity = ProfileRules.bagUsage(profile)
		title.Text = Strings.text("bag.title", { used = used, capacity = capacity })
		sortButton.Text = Strings.text(if sortBy == "tier" then "bag.sortTier" else "bag.sortLevel")
		sortButton.Interactable = true
		sortButton.Visible = used > 0
		area.Visible = used > 0
		empty.Visible = used == 0
		for _, child in area:GetChildren() do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		for index, row in sortedBag(profile) do
			local card = Interface.beetleCard(row.beetleId, row.beetle)
			card.LayoutOrder = index
			card.Parent = area
		end
	end
	refresh = draw
	draw()
end

function HomeUI.start()
	Interface.addHudItem("bagButton", HUD_ORDER, function(slot)
		local button = Interface.button({
			textKey = "bag.open",
			style = "normal",
			onPress = function()
				Interface.openPanel("bag", buildBag)
			end,
		})
		button.Parent = slot
	end)
	Interface.onProfile(function()
		if refresh then
			refresh()
		end
	end)
end

return HomeUI
