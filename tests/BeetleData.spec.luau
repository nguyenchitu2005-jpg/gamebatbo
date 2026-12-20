--!strict

local BeetleData = require("../src/shared/BeetleData")
local Check = require("./Check")

return {
	["BR1.1 there are 20 species, 6, 5, 4, 3 and 2 per tier"] = function()
		local counts: { [string]: number } = {}
		local total = 0
		for _, species in BeetleData.species do
			counts[species.tierId] = (counts[species.tierId] or 0) + 1
			total += 1
		end
		Check.equal(total, 20)
		Check.equal(counts, { common = 6, uncommon = 5, rare = 4, epic = 3, legendary = 2 })
	end,

	["every species is the one from the design, in its tier"] = function()
		local tiers = {}
		for id, species in BeetleData.species do
			tiers[id] = species.tierId
		end
		Check.equal(tiers, {
			ladybird = "common",
			dung = "common",
			click = "common",
			chafer = "common",
			longhorn = "uncommon",
			weevil = "uncommon",
			tiger = "uncommon",
			stag = "rare",
			jewel = "rare",
			rhino = "epic",
			atlas = "epic",
			hercules = "legendary",
			firefly = "common",
			ground = "common",
			leaf = "uncommon",
			blister = "uncommon",
			goliath = "rare",
			violin = "rare",
			giraffe = "epic",
			scarab = "legendary",
		})
	end,

	["the key of every entry is its own id, and a model is named after its species"] = function()
		local catalogues: { any } =
			{ BeetleData.tiers, BeetleData.species, BeetleData.rackets, BeetleData.foods, BeetleData.cosmetics }
		for _, catalogue in catalogues do
			for id, entry in catalogue do
				Check.equal(entry.id, id)
			end
		end
		for id, species in BeetleData.species do
			Check.equal(species.modelName, id)
		end
	end,

	["BR2.4 each species has the health and attack of the design, adding up by tier"] = function()
		local expected: { [string]: { number } } = {
			ladybird = { 110, 90 },
			dung = { 120, 80 },
			firefly = { 95, 105 },
			ground = { 105, 95 },
			leaf = { 105, 100 },
			blister = { 100, 105 },
			goliath = { 120, 90 },
			violin = { 95, 115 },
			giraffe = { 100, 115 },
			scarab = { 115, 105 },
			click = { 90, 110 },
			chafer = { 100, 100 },
			longhorn = { 95, 110 },
			weevil = { 115, 90 },
			tiger = { 90, 115 },
			stag = { 100, 110 },
			jewel = { 110, 100 },
			rhino = { 110, 105 },
			atlas = { 105, 110 },
			hercules = { 110, 110 },
		}
		local totals = { common = 200, uncommon = 205, rare = 210, epic = 215, legendary = 220 }
		for id, species in BeetleData.species do
			Check.equal(species.stats, { health = expected[id][1], attack = expected[id][2] }, id)
			Check.equal(species.stats.health + species.stats.attack, (totals :: any)[species.tierId], id)
		end
	end,

	["BR5.1 BR1.2 BR2.1 BR3.1 BR3.4 the duel numbers of the design"] = function()
		Check.equal(BeetleData.duel, {
			inviteSeconds = 15,
			reinviteSeconds = 15,
			pickSeconds = 20,
			turnSeconds = 8,
			lateSeconds = 0.25,
			revealSeconds = 2,
			turnLimit = 15,
			levelStep = 0.05,
			damageDivisor = 5,
			maxStamina = 5,
			tossCost = 3,
			rewards = {
				win = { coins = 80, xp = 60 },
				draw = { coins = 50, xp = 40 },
				lose = { coins = 30, xp = 25 },
			},
			rewardedDuels = 3,
			rewardWindowSeconds = 3600,
			leaveRewardSeconds = 2,
		})
	end,

	["tiers go from common to legendary with 1 to 5 stars"] = function()
		Check.equal(BeetleData.tierOrder, { "common", "uncommon", "rare", "epic", "legendary" })
		for index, tierId in BeetleData.tierOrder do
			Check.equal(BeetleData.tiers[tierId].stars, index, tierId)
		end
	end,

	["BR1.2 weights are 70, 20, 7, 2.5, 0.5 and luck doubles them from Rare up"] = function()
		local weights, luck = {}, {}
		for index, tierId in BeetleData.tierOrder do
			weights[index] = BeetleData.tiers[tierId].baseWeight
			luck[index] = BeetleData.tiers[tierId].luckMultiplier
		end
		Check.equal(weights, { 70, 20, 7, 2.5, 0.5 })
		Check.equal(luck, { 1, 1, 2, 2, 2 })
	end,

	["BR3.3 catch chances are 85, 70, 55, 40 and 25 percent"] = function()
		local chances = {}
		for index, tierId in BeetleData.tierOrder do
			chances[index] = BeetleData.tiers[tierId].catchChance
		end
		Check.equal(chances, { 0.85, 0.7, 0.55, 0.4, 0.25 })
	end,

	["BR3.3 the four rackets have the agreed prices and bonuses"] = function()
		local rackets = {}
		for id, racket in BeetleData.rackets do
			rackets[id] = { price = racket.coinPrice, bonus = racket.catchBonus }
		end
		Check.equal(rackets, {
			wood = { bonus = 0 },
			bamboo = { price = 300, bonus = 0.05 },
			iron = { price = 2000, bonus = 0.1 },
			silver = { price = 8000, bonus = 0.15 },
			gold = { price = 20000, bonus = 0.2 },
			diamond = { price = 50000, bonus = 0.25 },
		})
	end,

	["BR4.2 the three foods have the agreed prices and experience"] = function()
		local foods = {}
		for id, food in BeetleData.foods do
			foods[id] = { price = food.coinPrice, xp = food.xp }
		end
		Check.equal(foods, {
			small = { price = 20, xp = 10 },
			medium = { price = 90, xp = 50 },
			large = { price = 320, xp = 200 },
		})
	end,

	["BR6.1 the five decorations have the agreed coin prices"] = function()
		local prices = {}
		for id, cosmetic in BeetleData.cosmetics do
			if cosmetic.coinPrice then
				Check.equal(cosmetic.kind, "decor", id)
				prices[id] = cosmetic.coinPrice
			end
		end
		Check.equal(
			prices,
			{ lantern = 300, bench = 500, plant = 800, rug = 1200, well = 2500, bonsai = 1800, torii = 4000 }
		)
	end,

	["a cosmetic is sold for coins or for Robux, never both"] = function()
		for id, cosmetic in BeetleData.cosmetics do
			assert((cosmetic.coinPrice == nil) ~= (cosmetic.productKey == nil), `{id} needs exactly one way to buy it`)
		end
	end,

	["BR4.1 BR4.4 a beetle grows to level 20, 25 experience per step, 3 percent per level"] = function()
		Check.equal(BeetleData.growth, { maxLevel = 20, xpPerLevel = 25, sizePerLevel = 0.03 })
	end,

	["BR3.1 BR3.2 BR5.1 the coin numbers of shelves and of letting go"] = function()
		Check.equal(BeetleData.shelfIncome, {
			coinsPerMinute = { common = 2, uncommon = 3, rare = 4, epic = 6, legendary = 10 },
			perLevel = 0.1,
			tickSeconds = 10,
			maxTickSeconds = 30,
		})
		Check.equal(BeetleData.releaseIncome, {
			coins = { common = 5, uncommon = 10, rare = 20, epic = 40, legendary = 100 },
			perLevel = 0.25,
		})
	end,

	["BR6.3 a home has 8 places for decorations"] = function()
		Check.equal(BeetleData.decorSlotCount, 8)
	end,

	["US5.1 seven products: six passes, and the honey that adds 30 minutes"] = function()
		local products, listed = {}, {}
		for key, product in BeetleData.products do
			Check.equal(product.key, key)
			products[key] = { kind = product.kind, seconds = product.seconds }
		end
		for _, key in BeetleData.productOrder do
			listed[key] = products[key]
		end
		Check.equal(products, {
			extraSpace = { kind = "pass" },
			doubleXp = { kind = "pass" },
			luck30 = { kind = "luck", seconds = 1800 },
			goldTree = { kind = "pass" },
			fountain = { kind = "pass" },
			goldNet = { kind = "pass" },
			starNet = { kind = "pass" },
		})
		Check.equal(listed, products, "productOrder names every product")
		Check.equal(#BeetleData.productOrder, 7)
		Check.equal(BeetleData.maxReceipts, 100)
	end,

	["US5.5 the four Robux cosmetics are sold through their pass"] = function()
		local sold = {}
		for id, cosmetic in BeetleData.cosmetics do
			if cosmetic.productKey then
				Check.equal(cosmetic.productKey, id)
				Check.equal(BeetleData.products[id].kind, "pass", id)
				sold[id] = cosmetic.kind
			end
		end
		Check.equal(sold, { goldTree = "decor", fountain = "decor", goldNet = "racketSkin", starNet = "racketSkin" })
	end,

	["BR1.2 store ids name only known products, each with a positive whole number"] = function()
		for gameId, ids in BeetleData.storeIds do
			assert(gameId > 0, "a game id is positive")
			for key, id in ids do
				assert(BeetleData.products[key], `{key} is not a product`)
				assert(id > 0 and id % 1 == 0, `{key} needs a whole id`)
			end
		end
	end,

	["BR1.2 US6.1 there are six hint keys"] = function()
		Check.equal(BeetleData.hintKeys, { "forest", "beetle", "home", "feed", "duel", "shop" })
	end,

	["nothing in the catalogue can be changed"] = function()
		Check.throws(function()
			(BeetleData.tiers :: any).legendary.baseWeight = 50
		end, "changing a tier")
		Check.throws(function()
			(BeetleData.species :: any).extra = {}
		end, "adding a species")
	end,
}
