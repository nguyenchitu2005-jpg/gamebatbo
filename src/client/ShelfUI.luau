--!strict
-- A home and its shelves, screen M7. The player's own home comes from their profile; another player's
-- home from what the server built in it, with no buttons (BR7.2).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FeedUI = require("./FeedUI")
local HomeUI = require("./HomeUI")
local HomeWorld = require("./HomeWorld")
local Interface = require("./Interface")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Progression = require(ReplicatedStorage.Shared.Progression)
local Screen = require("./Screen")
local ShopUI = require("./ShopUI")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Types = require(ReplicatedStorage.Shared.Types)

local HOME_ORDER = 102
local GO_HOME_ORDER = 103
local CARDS_PER_ROW = 3
local CARD_HEIGHT = 132

local ShelfUI = {}

-- Shelves of the player's own home, from the profile, as beetleId and beetle by shelf number.
local function myShelves(profile: Types.ClientProfile): { [number]: { id: string, beetle: Types.Beetle } }
	local shelves = {}
	for beetleId, beetle in profile.beetles do
		if beetle.shelf then
			shelves[beetle.shelf] = { id = beetleId, beetle = beetle }
		end
	end
	return shelves
end

-- Another player's home: what stands on the shelves, nothing to press.
local function buildVisit(body: Frame, home: Model)
	local title = Screen.title(body)
	local area = Screen.scroll(body, nil)
	Screen.grid(area, CARDS_PER_ROW, CARD_HEIGHT)
	-- The owner can change their shelves or leave while this is open.
	local function redrawLater()
		task.defer(Screen.redraw)
	end
	local connections = {
		home.DescendantAdded:Connect(redrawLater),
		home.DescendantRemoving:Connect(redrawLater),
		home:GetAttributeChangedSignal("OwnerName"):Connect(redrawLater),
	}
	body.Destroying:Connect(function()
		for _, connection in connections do
			connection:Disconnect()
		end
	end)
	Screen.keepDrawn(body, function()
		local owner = HomeWorld.ownerName(home)
		title.Text = if owner then Strings.text("home.of", { name = owner }) else Strings.text("home.empty")
		Screen.clear(area)
		local shown = HomeWorld.shelvesOf(home)
		local numbers = {}
		for number in shown do
			table.insert(numbers, number)
		end
		table.sort(numbers)
		for index, number in numbers do
			local beetle = { speciesId = shown[number].speciesId, level = shown[number].level, xp = 0 }
			local card = Interface.beetleCard(`shelf{number}`, beetle)
			card.LayoutOrder = index
			card.Parent = area
		end
		if #numbers == 0 then
			Screen.text(area, 1, Strings.text("home.noBeetles"))
		end
	end)
end

-- The player's own home.
local function buildMine(body: Frame)
	local chosen: number? = nil
	local isMoving = false

	local title = Screen.title(body)
	title.Size = UDim2.fromScale(0.5, 0)
	local shopButton = Screen.button(body, 0, "home.coinShop", function()
		ShopUI.openShop("home")
	end)
	Screen.besideTitle(shopButton, body)

	local footer = Screen.footer(body)
	local chosenLabel = Screen.text(footer, 1, "")
	local income = Screen.text(footer, 2, "")
	local actions = Screen.row(footer, 3)
	local area = Screen.scroll(body, footer)
	Screen.grid(area, CARDS_PER_ROW, CARD_HEIGHT)

	local function chosenBeetle(): (string?, Types.Beetle?)
		local profile = Interface.profile()
		local there = if profile and chosen then myShelves(profile)[chosen] else nil
		if there then
			return there.id, there.beetle
		end
		return nil, nil
	end

	local function press(shelf: number)
		local beetleId = chosenBeetle()
		if isMoving and beetleId and shelf ~= chosen then
			isMoving = false
			if Screen.send("shelf.place", { beetleId = beetleId, shelf = shelf }) then
				chosen = shelf
			end
		else
			isMoving = false
			chosen = shelf
		end
		Screen.redraw()
	end

	local change = Screen.button(actions, 1, "home.change", function()
		if chosen then
			HomeUI.pickForShelf(chosen)
		end
	end)
	local move = Screen.button(actions, 2, "home.move", function()
		isMoving = not isMoving
		Screen.redraw()
	end)
	local store = Screen.button(actions, 3, "home.store", function()
		local beetleId = chosenBeetle()
		if beetleId then
			Screen.send("shelf.store", { beetleId = beetleId })
		end
	end)
	local feed = Screen.button(actions, 4, "bag.feed", function()
		local beetleId = chosenBeetle()
		if beetleId then
			FeedUI.open(beetleId, "home")
		end
	end)
	local decorate = Screen.button(actions, 5, "home.decorate", function()
		ShopUI.openPlacing("home")
	end)

	Screen.keepDrawn(body, function()
		local profile = Interface.profile()
		if not profile then
			return
		end
		local used, capacity = ProfileRules.shelfUsage(profile)
		title.Text =
			`{Strings.text("home.mine")}    {Strings.text("home.shelves", { used = used, capacity = capacity })}`
		local isAtHome = HomeWorld.isAtMine()
		local shelves = myShelves(profile)

		Screen.clear(area)
		for shelf = 1, capacity do
			local there = shelves[shelf]
			local cell: Frame
			if there then
				cell = Interface.beetleCard(there.id, there.beetle, function()
					press(shelf)
				end)
			elseif isMoving and chosen and shelves[chosen] then
				cell = Screen.emptyCell(
					Strings.text("home.shelf", { shelf = shelf }),
					Strings.text("home.moveHere"),
					function()
						press(shelf)
					end
				)
			else
				local text = Strings.text(if isAtHome then "home.placeBeetle" else "home.goHomeToShelve")
				cell = Screen.emptyCell(Strings.text("home.shelf", { shelf = shelf }), text, function()
					HomeUI.pickForShelf(shelf)
				end, isAtHome)
			end
			cell.LayoutOrder = shelf
			cell.Parent = area
			if shelf == chosen and there then
				Screen.markChosen(cell)
			end
		end

		local perMinute = 0
		for _, there in shelves do
			perMinute += Progression.coinsPerMinute(there.beetle)
		end
		income.Text = Strings.text("home.income", { coins = perMinute })

		local beetleId, beetle = chosenBeetle()
		local bagUsed, bagCapacity = ProfileRules.bagUsage(profile)
		chosenLabel.Text = if isMoving
			then Strings.text("home.pickTarget")
			elseif beetle then `{Screen.describe(beetle)}. {Strings.text("home.releaseHint")}`
			else Strings.text("home.pickShelf")
		local has = beetleId ~= nil
		Screen.setButton(
			change,
			Strings.text(if has and not isAtHome then "home.goHomeToShelve" else "home.change"),
			has and isAtHome
		)
		Screen.setButton(move, Strings.text(if isMoving then "home.cancelMove" else "home.move"), has and isAtHome)
		local isBagFull = bagUsed >= bagCapacity
		Screen.setButton(
			store,
			Strings.text(if has and isBagFull then "home.bagFull" else "home.store"),
			has and not isBagFull
		)
		Screen.setButton(feed, Strings.text("bag.feed"), has)
		Screen.setButton(
			decorate,
			Strings.text(if isAtHome then "home.decorate" else "home.goHomeToDecorate"),
			isAtHome
		)
	end)
end

-- Opens M7 for a home: the player's own one, or another player's to look at.
local function open(home: Model?)
	if Screen.isDuelling() then
		return
	end
	local mine = HomeWorld.mine()
	if home == nil or home == mine then
		if mine then
			Interface.openPanel("home", buildMine)
		else
			Interface.notify("home.none")
		end
	else
		Interface.openPanel("visit", function(body)
			buildVisit(body, home)
		end)
	end
end

function ShelfUI.start()
	HomeWorld.setOpener(open)
	Interface.addHudItem("homeButton", HOME_ORDER, function(slot)
		Screen.button(slot, 0, "home.open", function()
			open(nil)
		end)
	end)
	Interface.addHudItem("goHomeButton", GO_HOME_ORDER, function(slot)
		Screen.button(slot, 0, "home.goTo", HomeWorld.goHome)
	end)
end

return ShelfUI
