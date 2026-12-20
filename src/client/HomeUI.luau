--!strict
-- The bag, screen M4: every beetle that is not on a shelf. Picking one puts it on a shelf, feeds it or
-- lets it go (M6). M7 also opens it to pick a beetle for one shelf.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local FeedUI = require("./FeedUI")
local Interface = require("./Interface")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Progression = require(ReplicatedStorage.Shared.Progression)
local Screen = require("./Screen")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")
local Types = require(ReplicatedStorage.Shared.Types)

type Row = { beetleId: string, beetle: Types.Beetle, number: number, stars: number }

local CELL_HEIGHT = 104
local CELLS_PER_ROW = 6
local RACKETS = { "wood", "bamboo", "iron", "silver", "gold", "diamond" }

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

-- One square of the bag: only the picture, with the weight and the heart of a beetle under and over it.
local function newCell(order: number, isChosen: boolean, onPress: () -> ()): TextButton
	local cell = Instance.new("TextButton")
	cell.Name = `Item{order}`
	cell.LayoutOrder = order
	cell.Text = ""
	cell.BackgroundColor3 = if isChosen then Theme.colors.highlight else Theme.colors.white
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Theme.corner)
	corner.Parent = cell
	local edge = Instance.new("UIStroke")
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Color = Theme.wood
	edge.Thickness = if isChosen then 4 else 2
	edge.Parent = cell
	cell.Activated:Connect(onPress)
	return cell
end

local function caption(cell: Instance, text: string, atTop: boolean?): TextLabel
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0, if atTop then 0 else 1)
	label.Position = UDim2.fromScale(0, if atTop then 0 else 1)
	label.Size = UDim2.new(1, 0, 0, 18)
	label.BackgroundTransparency = 1
	label.Font = Theme.boldFont
	label.TextSize = 13
	label.TextColor3 = Theme.colors.ink
	label.Text = text
	label.ZIndex = 3
	label.Parent = cell
	return label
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
		local favorite = Screen.button(actions, 5, "bag.favorite", function()
			local beetle, beetleId = selected()
			if beetle and beetleId then
				Screen.send("beetle.favorite", { beetleId = beetleId, on = not beetle.favorite })
			end
		end)
		local function slotOfSelected(): number?
			local profile = Interface.profile()
			return if profile and selectedId then table.find(profile.hotbar, selectedId) else nil
		end
		local toSlot = Screen.button(actions, 6, "bag.slot", function()
			local profile = Interface.profile()
			local item = selectedId
			if not profile or not item then
				return
			end
			local at = slotOfSelected()
			if at then
				Screen.send("hotbar.set", { slot = at, item = "" })
				return
			end
			local free = table.find(profile.hotbar, "")
			if free then
				Screen.send("hotbar.set", { slot = free, item = item })
			else
				Interface.notify("bag.slotsFull")
			end
		end)
		footer.Visible = forShelf == nil

		local area = Screen.scroll(body, if forShelf then nil else footer)
		Screen.grid(area, CELLS_PER_ROW, CELL_HEIGHT)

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
				-- A press takes it in hand; the buttons below then act on it.
				selectedId = beetleId
				Screen.send("beetle.hold", { beetleId = beetleId })
				Screen.redraw()
			end
		end
		local function pressNet(racketId: string)
			selectedId = racketId
			Screen.send("beetle.hold", {})
			Screen.send("racket.use", { itemId = racketId })
			Screen.redraw()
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
			Screen.clear(area)
			local order = 0
			if not forShelf then
				for _, racketId in RACKETS do
					if profile.ownedRackets[racketId] then
						order += 1
						local cell = newCell(order, selectedId == racketId, function()
							pressNet(racketId)
						end)
						local picture = caption(cell, "🥅", true)
						picture.Size = UDim2.new(1, 0, 1, -18)
						picture.TextSize = 44
						caption(cell, Strings.text(BeetleData.rackets[racketId].nameKey))
						cell.Parent = area
					end
				end
			end
			for _, row in sortedBag(profile) do
				order += 1
				local cell = newCell(order, selectedId == row.beetleId, function()
					press(row.beetleId)
				end)
				local species = BeetleData.species[row.beetle.speciesId]
				if species then
					local view = Interface.beetlePicture(species.modelName)
					view.Size = UDim2.new(1, 0, 1, -16)
					view.Parent = cell
				end
				if row.beetle.weight then
					caption(cell, Strings.text("beetle.weight", { kg = string.format("%.2f", row.beetle.weight) }))
				end
				if row.beetle.favorite then
					caption(cell, "♥", true).TextColor3 = Color3.fromRGB(214, 40, 60)
				end
				cell.Parent = area
			end

			local beetle = selected()
			selectedLabel.Text = if beetle
				then Strings.text("bag.selected", { beetle = Screen.describe(beetle) })
				else Strings.text("bag.chooseOne")
			Screen.setButton(feed, Strings.text("bag.feed"), beetle ~= nil)
			Screen.setButton(letGo, Strings.text("bag.release"), beetle ~= nil)
			Screen.setButton(
				favorite,
				Strings.text(if beetle and beetle.favorite then "bag.unfavorite" else "bag.favorite"),
				beetle ~= nil
			)
			Screen.setButton(
				toSlot,
				Strings.text(if slotOfSelected() then "bag.unslot" else "bag.slot"),
				selectedId ~= nil and (beetle ~= nil or profile.ownedRackets[selectedId] == true)
			)
		end)
	end, if forShelf then "home" else nil)
end

-- M7's [Place] and [Change]: pick a beetle from the bag for this shelf.
function HomeUI.pickForShelf(shelf: number)
	openBag(shelf)
end

-- The bag, for the hotbar.
function HomeUI.openBag()
	openBag(nil)
end

return HomeUI
