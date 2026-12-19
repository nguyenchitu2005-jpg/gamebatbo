--!strict

local BeetleData = require("../src/shared/BeetleData")
local Check = require("./Check")

return {
	["BR1.1 there are 12 species, 4, 3, 2, 2 and 1 per tier"] = function()
		local counts: { [string]: number } = {}
		local total = 0
		for _, species in BeetleData.species do
			counts[species.tierId] = (counts[species.tierId] or 0) + 1
			total += 1
		end
		Check.equal(total, 12)
		Check.equal(counts, { common = 4, uncommon = 3, rare = 2, epic = 2, legendary = 1 })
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

	["all species share the same provisional stats"] = function()
		for id, species in BeetleData.species do
			Check.equal(species.stats, BeetleData.species.ladybird.stats, id)
			assert(species.stats.health > 0 and species.stats.attack > 0, `{id} must have stats`)
		end
	end,

	["tiers go from common to legendary with 1 to 5 stars"] = function()
		Check.equal(BeetleData.tierOrder, { "common", "uncommon", "rare", "epic", "legendary" })
		for index, tierId in BeetleData.tierOrder do
			Check.equal(BeetleData.tiers[tierId].stars, index, tierId)
		end
	end,

	["BR1.2 weights are 60, 25, 10, 4, 1 and luck doubles them from Rare up"] = function()
		local weights, luck = {}, {}
		for index, tierId in BeetleData.tierOrder do
			weights[index] = BeetleData.tiers[tierId].baseWeight
			luck[index] = BeetleData.tiers[tierId].luckMultiplier
		end
		Check.equal(weights, { 60, 25, 10, 4, 1 })
		Check.equal(luck, { 1, 1, 2, 2, 2 })
	end,

	["BR3.3 hit zones are 30, 24, 18, 13 and 9 percent"] = function()
		local widths = {}
		for index, tierId in BeetleData.tierOrder do
			widths[index] = BeetleData.tiers[tierId].hitZoneWidth
		end
		Check.equal(widths, { 0.3, 0.24, 0.18, 0.13, 0.09 })
	end,

	["BR3.3 the four rackets have the agreed prices and bonuses"] = function()
		local rackets = {}
		for id, racket in BeetleData.rackets do
			rackets[id] = { price = racket.coinPrice, bonus = racket.hitZoneBonus }
		end
		Check.equal(rackets, {
			wood = { bonus = 0 },
			bamboo = { price = 300, bonus = 0.05 },
			iron = { price = 2000, bonus = 0.1 },
			silver = { price = 8000, bonus = 0.15 },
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
			Check.equal(cosmetic.kind, "decor", id)
			prices[id] = cosmetic.coinPrice
		end
		Check.equal(prices, { lantern = 300, bench = 500, plant = 800, rug = 1200, well = 2500 })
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

	["nothing in the catalogue can be changed"] = function()
		Check.throws(function()
			(BeetleData.tiers :: any).legendary.baseWeight = 50
		end, "changing a tier")
		Check.throws(function()
			(BeetleData.species :: any).extra = {}
		end, "adding a species")
	end,
}
