--!strict
-- Buying with coins and placing decorations: screens M8, M17 and M18. In one file because each opens
-- the others. No Robux here: U5 adds Robux items to the same lists.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local HomeWorld = require("./HomeWorld")
local Interface = require("./Interface")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Screen = require("./Screen")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")
local Types = require(ReplicatedStorage.Shared.Types)

type Item = { id: string, nameKey: string, coinPrice: number? }

local RACKET_ORDER = { "wood", "bamboo", "iron", "silver" }
local DECOR_ORDER = { "lantern", "bench", "plant", "rug", "well" }

local ShopUI = {}

-- The status column of an item that costs coins: the price and how many are missing, or [Buy].
local function addPrice(row: Frame, item: Item, kind: string, coins: number)
	local price = item.coinPrice :: number
	if coins < price then
		Screen.text(row, 3, Strings.text("shop.priceShort", { price = price, short = price - coins })).Size =
			UDim2.fromScale(0.4, 0)
		return
	end
	local button = Screen.button(row, 3, "cosmetics.buy", function()
		Screen.send("coins.buy", { kind = kind, itemId = item.id })
	end)
	button.Text = Strings.text("shop.buy", { price = price })
end

-- One line of a list: name, detail, status. Returns the row so the caller can add the status.
local function itemRow(area: Instance, order: number, name: string, detail: string): Frame
	local row = Screen.row(area, order)
	Screen.text(row, 1, name).Size = UDim2.fromScale(0.3, 0)
	Screen.text(row, 2, detail).Size = UDim2.fromScale(0.3, 0)
	return row
end

-- Where in the home a decoration stands, or nil.
local function slotOf(profile: Types.ClientProfile, cosmeticId: string): number?
	for slot, id in profile.decorSlots do
		if id == cosmeticId then
			return tonumber(slot)
		end
	end
	return nil
end

-- M8
function ShopUI.openShop(returnTo: string?)
	Interface.openPanel("coinShop", function(body)
		local title = Screen.title(body)
		local area = Screen.scroll(body, nil)
		Screen.list(area, Enum.FillDirection.Vertical, Theme.gapSmall)
		local tabs = Screen.row(area, 0)
		Screen.tab(tabs, 1, "shop.tabRackets", true, function() end)
		Screen.button(tabs, 2, "shop.tabDecor", function()
			ShopUI.openCosmetics("coinShop")
		end)
		local list = Screen.column(area, 1)
		Screen.text(area, 2, Strings.text("shop.rarityNote")).TextColor3 = Theme.colors.inkSoft

		Screen.keepDrawn(body, function()
			local profile = Interface.profile()
			if not profile then
				return
			end
			title.Text = `{Strings.text("home.coinShop")}    {Strings.text("hud.coins", { coins = profile.coins })}`
			Screen.clear(list)
			for index, id in RACKET_ORDER do
				local racket = BeetleData.rackets[id]
				local zone = if racket.hitZoneBonus > 0
					then Strings.text("shop.zoneBonus", { percent = math.round(racket.hitZoneBonus * 100) })
					else Strings.text("shop.zoneBase")
				local row = itemRow(list, index, Strings.text(racket.nameKey), zone)
				if profile.activeRacket == id then
					Screen.text(row, 3, Strings.text("shop.inUse")).Size = UDim2.fromScale(0.3, 0)
				elseif racket.coinPrice == nil or profile.ownedRackets[id] then
					local label = Strings.text(if racket.coinPrice == nil then "shop.free" else "shop.owned")
					Screen.text(row, 3, label).Size = UDim2.fromScale(0.15, 0)
					Screen.button(row, 4, "shop.use", function()
						Screen.send("racket.use", { itemId = id })
					end)
				else
					addPrice(row, racket, "racket", profile.coins)
				end
			end
		end)
	end, returnTo)
end

-- M17
function ShopUI.openCosmetics(returnTo: string?)
	local tab: "decor" | "skins" = "decor"
	Interface.openPanel("cosmetics", function(body)
		local title = Screen.title(body)
		local area = Screen.scroll(body, nil)
		Screen.list(area, Enum.FillDirection.Vertical, Theme.gapSmall)
		local tabs = Screen.row(area, 0)
		local list = Screen.column(area, 1)

		Screen.keepDrawn(body, function()
			local profile = Interface.profile()
			if not profile then
				return
			end
			title.Text = `{Strings.text("cosmetics.title")}    {Strings.text("hud.coins", { coins = profile.coins })}`
			Screen.clear(tabs)
			Screen.tab(tabs, 1, "shop.tabDecor", tab == "decor", function()
				tab = "decor"
				Screen.redraw()
			end)
			Screen.tab(tabs, 2, "cosmetics.tabSkins", tab == "skins", function()
				tab = "skins"
				Screen.redraw()
			end)
			Screen.clear(list)
			if tab == "skins" then
				Screen.text(list, 1, Strings.text("cosmetics.noSkins")) -- U5 sells the first skins
				return
			end
			for index, id in DECOR_ORDER do
				local item = BeetleData.cosmetics[id]
				local price = Strings.text("cosmetics.price", { price = item.coinPrice })
				local row = itemRow(list, index, Strings.text(item.nameKey), price)
				if not ProfileRules.ownsCosmetic(profile, id) then
					addPrice(row, item, "cosmetic", profile.coins)
				elseif slotOf(profile, id) then
					Screen.text(row, 3, Strings.text("cosmetics.placed")).Size = UDim2.fromScale(0.3, 0)
				else
					Screen.text(row, 3, Strings.text("shop.owned")).Size = UDim2.fromScale(0.15, 0)
					local place = Screen.button(row, 4, "cosmetics.place", function()
						ShopUI.openPlacing("cosmetics")
					end)
					if not HomeWorld.isAtMine() then
						Screen.setButton(place, Strings.text("home.goHomeToDecorate"), false)
					end
				end
			end
		end)
	end, returnTo)
end

-- Lights the decor place up in the world while its item is being chosen.
local function lightUp(slot: number): Highlight?
	local place = HomeWorld.decorPlace(slot)
	if not place then
		return nil
	end
	local light = Instance.new("Highlight")
	light.FillColor = Theme.colors.highlight
	light.OutlineColor = Theme.colors.ink
	light.Adornee = place
	light.Parent = place
	return light
end

-- The list of owned decorations for one place. Picking one moves it there from wherever it was (BR6.4).
local function pickFor(slot: number)
	local light = lightUp(slot)
	Interface.openPanel("pickDecor", function(body)
		if light then
			body.Destroying:Connect(function()
				light:Destroy()
			end)
		end
		local title = Screen.title(body)
		title.Text = Strings.text("placing.pickTitle", { slot = slot })
		local area = Screen.scroll(body, nil)
		Screen.list(area, Enum.FillDirection.Vertical, Theme.gapSmall)
		Screen.keepDrawn(body, function()
			local profile = Interface.profile()
			if not profile then
				return
			end
			Screen.clear(area)
			for index, id in DECOR_ORDER do
				if ProfileRules.ownsCosmetic(profile, id) then
					local name = Strings.text(BeetleData.cosmetics[id].nameKey)
					local at = slotOf(profile, id)
					local button = Screen.button(area, index, "cosmetics.place", function()
						if Screen.send("decor.place", { slot = slot, cosmeticId = id }) then
							Interface.closePanel()
						end
					end)
					button.Text = if at then Strings.text("placing.placedAt", { item = name, slot = at }) else name
				end
			end
		end)
	end, "placing")
end

-- M18. Only at the player's own home.
function ShopUI.openPlacing(returnTo: string)
	Interface.openPanel("placing", function(body)
		local title = Screen.title(body)
		local area = Screen.scroll(body, nil)
		Screen.list(area, Enum.FillDirection.Vertical, Theme.gapSmall)

		Screen.keepDrawn(body, function()
			local profile = Interface.profile()
			if not profile then
				return
			end
			local placed = 0
			for _ in profile.decorSlots do
				placed += 1
			end
			title.Text = `{Strings.text("placing.title")}    {Strings.text("placing.count", {
				placed = placed,
				total = BeetleData.decorSlotCount,
			})}`
			Screen.clear(area)
			local ownsAny = false
			for _, id in DECOR_ORDER do
				ownsAny = ownsAny or ProfileRules.ownsCosmetic(profile, id)
			end
			if not ownsAny then
				Screen.text(area, 1, Strings.text("placing.none"))
				Screen.button(area, 2, "placing.openShop", function()
					ShopUI.openCosmetics("placing")
				end)
				return
			end
			for slot = 1, BeetleData.decorSlotCount do
				local id = profile.decorSlots[tostring(slot)]
				local cosmetic = if id then BeetleData.cosmetics[id] else nil
				local item = if cosmetic
					then Strings.text(cosmetic.nameKey)
					elseif id then id -- a decoration of a newer version
					else Strings.text("slot.empty")
				local row = Screen.row(area, slot)
				Screen.text(row, 1, Strings.text("placing.slot", { slot = slot, item = item })).Size =
					UDim2.fromScale(0.45, 0)
				Screen.button(row, 2, if id then "placing.change" else "cosmetics.place", function()
					pickFor(slot)
				end)
				if id then
					Screen.button(row, 3, "placing.clear", function()
						Screen.send("decor.clear", { slot = slot })
					end)
				end
			end
		end)
	end, returnTo)
end

return ShopUI
