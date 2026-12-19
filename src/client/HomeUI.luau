--!strict
-- The bag, screen M4: every beetle that is not on a shelf. Picking one puts it on a shelf, feeds it or
-- lets it go (M6). M7 also opens it to pick a beetle for one shelf.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local FeedUI = require("./FeedUI")
local ForestArrow = require("./ForestArrow")
local HomeWorld = require("./HomeWorld")
local Interface = require("./Interface")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Progression = require(ReplicatedStorage.Shared.Progression)
local Screen = require("./Screen")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")
local Types = require(ReplicatedStorage.Shared.Types)

type Row = { beetleId: string, beetle: Types.Beetle, number: number, stars: number }

local HUD_ORDER = 100
local CARDS_PER_ROW = 4
local CARD_HEIGHT = 132

local sortBy: "tier" | "level" = "tier"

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
	local list = Screen.list(empty, Enum.FillDirection.Vertical, Theme.gap)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	local label = Interface.label(Strings.text("bag.empty"))
	label.LayoutOrder = 1
	label.Parent = empty
	local button = Interface.button({ textKey = "bag.showForest", style = "primary", onPress = showForestWay })
	button.LayoutOrder = 2
	button.Parent = empty
	return empty
end

-- Which shelf a bag beetle goes on. A taken shelf swaps the two beetles (BR2.2).
local function chooseShelf(beetleId: string)
	Interface.openPanel("pickShelf", function(body)
		Screen.title(body).Text = Strings.text("home.pickShelf")
		local area = Screen.scroll(body, nil)
		Screen.list(area, Enum.FillDirection.Vertical, Theme.gapSmall)
		Screen.keepDrawn(body, function()
			local profile = Interface.profile()
			if not profile then
				return
			end
			local onShelf: { [number]: Types.Beetle } = {}
			for _, beetle in profile.beetles do
				if beetle.shelf then
					onShelf[beetle.shelf] = beetle
				end
			end
			local _, shelfCount = ProfileRules.shelfUsage(profile)
			Screen.clear(area)
			for shelf = 1, shelfCount do
				local there = onShelf[shelf]
				local button = Screen.button(area, shelf, "bag.toShelf", function()
					if Screen.send("shelf.place", { beetleId = beetleId, shelf = shelf }) then
						Interface.closePanel()
					end
				end)
				local what = if there then Screen.describe(there) else Strings.text("slot.empty")
				button.Text = `{Strings.text("home.shelf", { shelf = shelf })}: {what}`
			end
		end)
	end, "bag")
end

-- M6: asks first, with the beetle and the coins, and lets go only on yes (BR5.2).
local function release(beetleId: string, beetle: Types.Beetle)
	local isConfirmed = Interface.confirm({
		titleKey = "release.title",
		bodyKey = "release.body",
		safeKey = "release.keep",
		dangerKey = "bag.release",
		values = { beetle = Screen.describe(beetle), coins = Progression.releaseCoins(beetle) },
	})
	if not isConfirmed then
		return
	end
	local ok, value = Screen.send("beetle.release", { beetleId = beetleId })
	if ok then
		Interface.notify("release.done", { coins = value.coins })
	end
end

-- Opens M4. With `forShelf`, pressing a beetle puts it on that shelf and goes back to M7.
local function openBag(forShelf: number?)
	local selectedId: string? = nil
	Interface.openPanel("bag", function(body)
		local title = Screen.title(body)
		title.Size = UDim2.fromScale(0.5, 0)
		local sortButton = Screen.button(body, 0, "bag.sortTier", function()
			sortBy = if sortBy == "tier" then "level" else "tier"
			Screen.redraw()
		end)
		Screen.besideTitle(sortButton, body)

		local footer = Screen.footer(body)
		local selectedLabel = Screen.text(footer, 1, "")
		local actions = Screen.row(footer, 2)
		local function selected(): (Types.Beetle?, string?)
			local profile = Interface.profile()
			local beetle = if profile and selectedId then profile.beetles[selectedId] else nil
			if beetle and beetle.shelf == nil then
				return beetle, selectedId
			end
			return nil, nil
		end
		local toShelf = Screen.button(actions, 1, "bag.toShelf", function()
			local _, beetleId = selected()
			if beetleId then
				chooseShelf(beetleId)
			end
		end)
		local feed = Screen.button(actions, 2, "bag.feed", function()
			local _, beetleId = selected()
			if beetleId then
				FeedUI.open(beetleId, "bag")
			end
		end)
		local letGo = Screen.button(actions, 3, "bag.release", function()
			local beetle, beetleId = selected()
			if beetle and beetleId then
				release(beetleId, beetle)
			end
		end)
		footer.Visible = forShelf == nil

		local area = Screen.scroll(body, if forShelf then nil else footer)
		Screen.grid(area, CARDS_PER_ROW, CARD_HEIGHT)
		local empty = buildEmpty(body)

		local isPlacing = false -- a second tap while waiting would close the panel underneath too
		local function press(beetleId: string)
			if forShelf then
				if isPlacing then
					return
				end
				isPlacing = true
				if Screen.send("shelf.place", { beetleId = beetleId, shelf = forShelf }) then
					Interface.closePanel()
				else
					isPlacing = false
				end
			else
				selectedId = beetleId
				Screen.redraw()
			end
		end

		Screen.keepDrawn(body, function()
			local profile = Interface.profile()
			if not profile then
				return
			end
			local used, capacity = ProfileRules.bagUsage(profile)
			title.Text = if forShelf
				then Strings.text("bag.pickTitle", { shelf = forShelf })
				else Strings.text("bag.title", { used = used, capacity = capacity })
			Screen.setButton(
				sortButton,
				Strings.text(if sortBy == "tier" then "bag.sortTier" else "bag.sortLevel"),
				true
			)
			sortButton.Visible = used > 0
			area.Visible = used > 0
			empty.Visible = used == 0
			Screen.clear(area)
			for index, row in sortedBag(profile) do
				local card = Interface.beetleCard(row.beetleId, row.beetle, function()
					press(row.beetleId)
				end)
				card.LayoutOrder = index
				card.Parent = area
				if row.beetleId == selectedId then
					Screen.markChosen(card)
				end
			end

			local beetle = selected()
			selectedLabel.Text = if beetle
				then Strings.text("bag.selected", { beetle = Screen.describe(beetle) })
				else Strings.text("bag.chooseOne")
			local isAtHome = HomeWorld.isAtMine()
			Screen.setButton(
				toShelf,
				Strings.text(if beetle and not isAtHome then "home.goHomeToShelve" else "bag.toShelf"),
				beetle ~= nil and isAtHome
			)
			Screen.setButton(feed, Strings.text("bag.feed"), beetle ~= nil)
			Screen.setButton(letGo, Strings.text("bag.release"), beetle ~= nil)
		end)
	end, if forShelf then "home" else nil)
end

-- M7's [Place] and [Change]: pick a beetle from the bag for this shelf.
function HomeUI.pickForShelf(shelf: number)
	openBag(shelf)
end

function HomeUI.start()
	Interface.addHudItem("bagButton", HUD_ORDER, function(slot)
		Screen.button(slot, 0, "bag.open", function()
			openBag(nil)
		end)
	end)
end

return HomeUI
