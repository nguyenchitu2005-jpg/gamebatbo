--!strict
-- The shops and placing decorations: screens M8, M14, M15, M17 and M18. In one file because each opens
-- the others.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Hints = require("./Hints")
local HomeWorld = require("./HomeWorld")
local Interface = require("./Interface")
local Network = require("./Network")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Screen = require("./Screen")
local Spawn = require(ReplicatedStorage.Shared.Spawn)
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")
local Types = require(ReplicatedStorage.Shared.Types)

type Item = { id: string, nameKey: string, coinPrice: number? }

local RACKET_ORDER = { "wood", "bamboo", "iron", "silver", "gold", "diamond" }
local DECOR_ORDER = { "lantern", "bench", "plant", "rug", "well", "bonsai", "torii", "goldTree", "fountain" }
local SKIN_ORDER = { "goldNet", "starNet" }
local SHOP_HUD_ORDER = 3
local LUCK_HUD_ORDER = 4

local ShopUI = {}

-- Robux

local prices: { [string]: number | false } = {} -- false: Roblox says it is not for sale
local askingPrice: { [string]: boolean } = {}
local pending: { [string]: boolean } = {} -- a payment box is open or being checked
local isLuckAllowed = false -- hidden until the server says it may be sold (BR4.3)

local function storeId(productKey: string): number?
	local ids = BeetleData.storeIds[game.GameId]
	return if ids then ids[productKey] else nil
end

-- The price comes from Roblox (BR6.1). A failed question is asked again when a shop is next opened.
local function askPrice(productKey: string)
	local id = storeId(productKey)
	if not id or prices[productKey] ~= nil or askingPrice[productKey] then
		return
	end
	askingPrice[productKey] = true
	task.spawn(function()
		local isLuck = BeetleData.products[productKey].kind == "luck"
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfoAsync(
				id,
				if isLuck then Enum.InfoType.Product else Enum.InfoType.GamePass
			)
		end)
		askingPrice[productKey] = nil
		if ok then
			prices[productKey] = if info.IsForSale and info.PriceInRobux then info.PriceInRobux else false
			Screen.redraw()
		else
			warn(`[priceFailed] {productKey}: {tostring(info)}`)
		end
	end)
end

local function refreshShop()
	for _, productKey in BeetleData.productOrder do
		askPrice(productKey)
	end
	task.spawn(function()
		local result = Network.request("shop.status", nil)
		if result and result.ok then
			isLuckAllowed = result.value.luckAllowed
			table.clear(pending)
			for _, productKey in result.value.pending do
				pending[productKey] = true
			end
			Screen.redraw()
		end
	end)
end

-- [Buy R$ n], or why it cannot be bought right now.
local function robuxButton(row: Instance, order: number, productKey: string)
	local button = Screen.button(row, order, "cosmetics.buy", function()
		pending[productKey] = true -- before asking, so a quick result is not overwritten
		if not Screen.send("shop.buy", { productKey = productKey }) then
			pending[productKey] = nil
		end
		Screen.redraw()
	end)
	local price = prices[productKey]
	if not storeId(productKey) or price == false then
		Screen.setButton(button, Strings.text("shop.notYet"), false)
	elseif pending[productKey] then
		Screen.setButton(button, Strings.text("button.loading"), false)
	elseif not price then
		Screen.setButton(button, Strings.text("shop.loadingPrice"), false)
	else
		button.Text = Strings.text("shop.buyRobux", { price = price })
	end
end

local function clockText(seconds: number): string
	local whole = math.ceil(seconds)
	return string.format("%d:%02d", whole // 60, whole % 60)
end

local function percentText(percent: number): string
	local text = string.format("%.4f%%", percent)
	if Strings.languageOf(Players.LocalPlayer.LocaleId) == "vi" then
		text = (string.gsub(text, "%.", ","))
	end
	return text
end

local function oddsRow(parent: Instance, order: number, name: string, base: string, boosted: string): TextLabel
	local row = Screen.row(parent, order)
	Screen.text(row, 1, name).Size = UDim2.fromScale(0.36, 0)
	Screen.text(row, 2, base).Size = UDim2.fromScale(0.28, 0)
	local last = Screen.text(row, 3, boosted)
	last.Size = UDim2.fromScale(0.28, 0)
	return last
end

-- M15. The only screen that sells lucky honey, so the odds are always seen first (BR4.4).
function ShopUI.openLuck(returnTo: string?)
	Interface.openPanel("luck", function(body)
		local title = Screen.title(body)
		local footer = Screen.footer(body)
		local area = Screen.scroll(body, footer)
		Screen.list(area, Enum.FillDirection.Vertical, Theme.gapSmall)
		local table_ = Screen.column(area, 1)
		for order, key in { "luck.explain", "luck.stacks", "luck.rounded" } do
			Screen.text(area, order + 1, Strings.text(key)).TextColor3 = Theme.colors.inkSoft
		end

		Screen.keepDrawn(body, function()
			local profile = Interface.profile()
			if not profile then
				return
			end
			local left = profile.luckSecondsLeft
			title.Text = if left > 0
				then `{Strings.text("luck.title")}    {Strings.text("luck.timeLeft", { time = clockText(left) })}`
				else Strings.text("luck.title")

			Screen.clear(table_)
			oddsRow(table_, 0, Strings.text("luck.species"), Strings.text("luck.base"), Strings.text("luck.boosted"))
			local boosted: { [string]: number } = {}
			for _, row in Spawn.speciesOdds(true, workspace:GetAttribute("Weather") :: string?) do
				boosted[row.speciesId] = row.percent
			end
			local tierId = ""
			for index, row in Spawn.speciesOdds(false, workspace:GetAttribute("Weather") :: string?) do
				if row.tierId ~= tierId then
					tierId = row.tierId
					local tag = Interface.rarityTag(tierId)
					tag.LayoutOrder = index * 2 - 1
					tag.Parent = table_
				end
				local cell = oddsRow(
					table_,
					index * 2,
					Strings.text(BeetleData.species[row.speciesId].nameKey),
					percentText(row.percent),
					percentText(boosted[row.speciesId])
				)
				if left > 0 then
					cell.BackgroundTransparency = 0
					cell.BackgroundColor3 = Theme.colors.highlight
				end
			end

			Screen.clear(footer)
			local actions = Screen.row(footer, 1)
			Screen.button(actions, 1, "luck.cancel", Interface.closePanel)
			if isLuckAllowed then
				robuxButton(actions, 2, "luck30")
			end
		end)
	end, returnTo)
	refreshShop()
end

-- The picture before each name in the Robux shop, by text key.
local SHOP_PICTURES: { [string]: string } = {
	["product.extraSpace"] = "📦",
	["product.doubleXp"] = "⭐",
	["product.luck30"] = "🍯",
	["shop.cosmeticsRow"] = "🎨",
}

-- The picture before each item's name, by item id.
local ITEM_PICTURES: { [string]: string } = {
	wood = "🥅",
	bamboo = "🎋",
	iron = "⚙️",
	silver = "🥈",
	gold = "🥇",
	diamond = "💎",
	lantern = "🏮",
	bench = "🪑",
	plant = "🪴",
	rug = "🍃",
	well = "⛲",
	bonsai = "🌳",
	torii = "⛩️",
	goldTree = "✨",
	fountain = "💧",
	goldNet = "🏆",
	starNet = "🌟",
}

local function pictured(id: string, nameKey: string): string
	return `{ITEM_PICTURES[id] or "🎁"}  {Strings.text(nameKey)}`
end

-- One line of a list: name, detail, status. Returns the row so the caller can add the status.
local function itemRow(area: Instance, order: number, name: string, detail: string): Frame
	local row = Screen.row(area, order)
	row.BackgroundTransparency = 0
	row.BackgroundColor3 = Theme.colors.white
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Theme.corner)
	corner.Parent = row
	local edge = Instance.new("UIStroke")
	edge.Color = Theme.wood
	edge.Thickness = 2
	edge.Parent = row
	local padding = Instance.new("UIPadding")
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.Parent = row
	local title = Screen.text(row, 1, name)
	title.Size = UDim2.fromScale(0.3, 0)
	title.TextSize = Theme.bodySize + 4
	Screen.text(row, 2, detail).Size = UDim2.fromScale(0.3, 0)
	return row
end

-- M14
function ShopUI.openRobux()
	Hints.show("shop")
	Interface.openPanel("robuxShop", function(body)
		local title = Screen.title(body)
		title.Text = Strings.text("shop.robux")
		local area = Screen.scroll(body, nil)
		Screen.list(area, Enum.FillDirection.Vertical, Theme.gapSmall)
		local list = Screen.column(area, 1)

		local function line(order: number, nameKey: string, infoKey: string): Frame
			local picture = SHOP_PICTURES[nameKey] or "✨"
			return itemRow(list, order, `{picture}  {Strings.text(nameKey)}`, Strings.text(infoKey))
		end

		Screen.keepDrawn(body, function()
			local profile = Interface.profile()
			if not profile then
				return
			end
			Screen.clear(list)
			for order, productKey in { "extraSpace", "doubleXp" } do
				local row = line(order, BeetleData.products[productKey].nameKey, `shop.{productKey}Info`)
				if profile.ownedPasses[productKey] then
					Screen.text(row, 3, Strings.text("shop.owned")).Size = UDim2.fromScale(0.3, 0)
				else
					robuxButton(row, 3, productKey)
				end
			end
			if isLuckAllowed then
				local row = line(3, "product.luck30", "shop.luckInfo")
				Screen.button(row, 3, "shop.odds", function()
					ShopUI.openLuck("robuxShop")
				end)
			end
			local row = line(4, "shop.cosmeticsRow", "shop.cosmeticsInfo")
			local open = Screen.button(row, 3, "shop.cosmeticsOpen", function()
				ShopUI.openCosmetics("robuxShop")
			end)
			local count = 0
			for _, cosmetic in BeetleData.cosmetics do
				if cosmetic.productKey then
					count += 1
				end
			end
			open.Text = Strings.text("shop.cosmeticsOpen", { count = count })
		end)
	end)
	refreshShop()
end

-- The shop button and the honey clock of M1. The HUD is hidden during a duel (BR6.2).
function ShopUI.start()
	Interface.addHudItem("shopButton", SHOP_HUD_ORDER, function(slot)
		local button = Screen.button(slot, 0, "shop.hud", function()
			ShopUI.openShop(nil)
		end)
		Interface.compactHud(button)
	end)
	Interface.addHudItem("luckClock", LUCK_HUD_ORDER, function(slot)
		local clock = Screen.button(slot, 0, "luck.hud", function()
			ShopUI.openLuck(nil)
		end)
		clock.Visible = false
		Interface.onProfile(function(profile)
			clock.Visible = profile.luckSecondsLeft > 0
			clock.Text = Strings.text("luck.hud", { time = clockText(profile.luckSecondsLeft) })
		end)
	end)

	Network.on("shop.result", function(payload: { productKey: string, granted: boolean, reason: string? })
		pending[payload.productKey] = nil
		local product = BeetleData.products[payload.productKey]
		if payload.granted then
			Interface.notify("shop.granted", { item = Strings.text(product.nameKey) })
		else
			Interface.notify(if payload.reason then `reason.{payload.reason}` else "shop.unconfirmed")
		end
		Screen.redraw()
	end)
end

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
		Screen.button(tabs, 3, "shop.tabRobux", ShopUI.openRobux)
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
				local zone = if racket.catchBonus > 0
					then Strings.text("shop.zoneBonus", { percent = math.round(racket.catchBonus * 100) })
					else Strings.text("shop.zoneBase")
				local row = itemRow(list, index, pictured(id, racket.nameKey), zone)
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
			-- "1250 coins", or "R$ 99" once Roblox told the price of the pass.
			local function priceText(item: BeetleData.Cosmetic): string
				if item.coinPrice then
					return Strings.text("cosmetics.price", { price = item.coinPrice })
				end
				local price = prices[item.productKey :: string]
				return if price then Strings.text("cosmetics.robuxPrice", { price = price }) else ""
			end
			if tab == "skins" then
				for index, id in SKIN_ORDER do
					local item = BeetleData.cosmetics[id]
					local row = itemRow(list, index, pictured(id, item.nameKey), priceText(item))
					if not ProfileRules.ownsCosmetic(profile, id) then
						robuxButton(row, 3, item.productKey :: string)
					elseif profile.activeRacketSkin == id then
						Screen.text(row, 3, Strings.text("shop.inUse")).Size = UDim2.fromScale(0.3, 0)
					else
						Screen.button(row, 3, "shop.use", function()
							Screen.send("skin.use", { itemId = id })
						end)
					end
				end
				local plain = itemRow(list, #SKIN_ORDER + 1, Strings.text("cosmetics.plainSkin"), "")
				if profile.activeRacketSkin == nil then
					Screen.text(plain, 3, Strings.text("shop.inUse")).Size = UDim2.fromScale(0.3, 0)
				else
					Screen.button(plain, 3, "shop.use", function()
						Screen.send("skin.use", {})
					end)
				end
				Screen.text(list, #SKIN_ORDER + 2, Strings.text("shop.skinNote")).TextColor3 = Theme.colors.inkSoft
				return
			end
			for index, id in DECOR_ORDER do
				local item = BeetleData.cosmetics[id]
				local row = itemRow(list, index, pictured(id, item.nameKey), priceText(item))
				if not ProfileRules.ownsCosmetic(profile, id) then
					if item.productKey then
						robuxButton(row, 3, item.productKey)
					else
						addPrice(row, item, "cosmetic", profile.coins)
					end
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
	refreshShop()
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
