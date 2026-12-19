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
		for _, catalogue in { BeetleData.tiers, BeetleData.species, BeetleData.rackets } :: { any } do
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

	["nothing in the catalogue can be changed"] = function()
		Check.throws(function()
			(BeetleData.tiers :: any).legendary.baseWeight = 50
		end, "changing a tier")
		Check.throws(function()
			(BeetleData.species :: any).extra = {}
		end, "adding a species")
	end,
}
