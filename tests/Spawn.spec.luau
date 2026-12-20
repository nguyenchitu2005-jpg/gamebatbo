--!strict

local BeetleData = require("../src/shared/BeetleData")
local Check = require("./Check")
local Spawn = require("../src/shared/Spawn")

local ROLLS = 1_000_000
local MAX_DEVIATION = 0.2 -- percentage points

-- A Park-Miller generator. The seed is fixed, so every run rolls the same numbers.
local function seededRandom(seed: number): () -> number
	local state = seed
	return function()
		state = state * 48271 % 2147483647
		return (state - 1) / 2147483646
	end
end

local function near(actual: number, expected: number, tolerance: number, label: string)
	if not (math.abs(actual - expected) <= tolerance) then
		error(`{label}: expected {expected}, got {actual}`, 2)
	end
end

local function shown(hasLuck: boolean): { [string]: number }
	local percents = {}
	for _, row in Spawn.oddsTable(hasLuck) do
		percents[row.tierId] = row.percent
	end
	return percents
end

local function rolled(hasLuck: boolean, count: number): ({ [string]: number }, { [string]: number })
	local random = seededRandom(20261219)
	local bySpecies: { [string]: number } = {}
	for _ = 1, count do
		local id = Spawn.rollSpecies(hasLuck, random)
		bySpecies[id] = (bySpecies[id] or 0) + 1
	end
	local byTier: { [string]: number } = {}
	for id, times in bySpecies do
		local tierId = BeetleData.species[id].tierId
		byTier[tierId] = (byTier[tierId] or 0) + times / count * 100
	end
	return byTier, bySpecies
end

-- Walks straight at a beetle from where it first notices. Returns the alert level and the distance at
-- which the walk ended: at `stopAt`, or when the beetle flew.
local function approach(speed: number, stopAt: number): (number, number)
	local level, distance = 0, BeetleData.alert.noticeDistance
	while distance > stopAt and level < 1 do
		level = Spawn.nextAlert(level, speed, distance, 0.1)
		distance -= speed * 0.1
	end
	return level, distance
end

return {
	["BR4.4 the odds of all 20 species have 4 decimals and add to exactly 100 percent"] = function()
		for _, hasLuck in { false, true } do
			local weights = Spawn.weights(hasLuck)
			local total = 0
			for _, weight in weights do
				total += weight
			end
			local inTier: { [string]: number } = {}
			for _, species in BeetleData.species do
				inTier[species.tierId] = (inTier[species.tierId] or 0) + 1
			end

			local rows = Spawn.speciesOdds(hasLuck)
			Check.equal(#rows, 20)
			local units, seen, lastStars = 0, {}, 0
			for _, row in rows do
				assert(not seen[row.speciesId], `{row.speciesId} is listed twice`)
				seen[row.speciesId] = true
				Check.equal(row.tierId, BeetleData.species[row.speciesId].tierId)
				assert(BeetleData.tiers[row.tierId].stars >= lastStars, "grouped by tier, from common up")
				lastStars = BeetleData.tiers[row.tierId].stars
				local exact = weights[row.tierId] / total / inTier[row.tierId] * 100
				near(row.percent, exact, 0.0001, row.speciesId)
				near(row.percent * 10_000, math.round(row.percent * 10_000), 1e-6, "4 decimals")
				units += math.round(row.percent * 10_000)
			end
			Check.equal(units, 1_000_000, `luck {hasLuck}`)
		end
	end,

	["BR4.4 the species table is what rollSpecies really does"] = function()
		for _, hasLuck in { false, true } do
			-- An even grid over both random numbers. 1100 and 1200 are multiples of the totals, 60 of every tier size.
			local tierSteps, speciesSteps = if hasLuck then 1100 else 1200, 60
			local counts: { [string]: number } = {}
			for i = 0, tierSteps - 1 do
				for j = 0, speciesSteps - 1 do
					local values = { (i + 0.5) / tierSteps, (j + 0.5) / speciesSteps }
					local index = 0
					local id = Spawn.rollSpecies(hasLuck, function()
						index += 1
						return values[index]
					end)
					counts[id] = (counts[id] or 0) + 1
				end
			end
			for _, row in Spawn.speciesOdds(hasLuck) do
				local rolledPercent = counts[row.speciesId] / (tierSteps * speciesSteps) * 100
				near(rolledPercent, row.percent, 0.0001, row.speciesId)
			end
		end
	end,

	["BR1.2 the odds table shows the published percentages"] = function()
		local function rounded(hasLuck: boolean): { string }
			local rows = {}
			for _, row in Spawn.oddsTable(hasLuck) do
				table.insert(rows, string.format("%s %.2f", row.tierId, row.percent))
			end
			return rows
		end
		Check.equal(rounded(false), { "common 70.00", "uncommon 20.00", "rare 7.00", "epic 2.50", "legendary 0.50" })
		Check.equal(rounded(true), { "common 63.64", "uncommon 18.18", "rare 12.73", "epic 4.55", "legendary 0.91" })
	end,

	["BR1.2 the shown percentages add up to 100"] = function()
		for _, hasLuck in { false, true } do
			local total = 0
			for _, percent in shown(hasLuck) do
				total += percent
			end
			near(total, 100, 1e-9, "total")
		end
	end,

	["BR1.2 a million rolls match the odds table, with and without luck"] = function()
		for _, hasLuck in { false, true } do
			local byTier = rolled(hasLuck, ROLLS)
			for tierId, percent in shown(hasLuck) do
				near(byTier[tierId] or 0, percent, MAX_DEVIATION, `{tierId}, luck {hasLuck}`)
			end
		end
	end,

	["BR1.2 the species of a tier are equally likely"] = function()
		local _, bySpecies = rolled(false, 200_000)
		for id, species in BeetleData.species do
			if species.tierId == "common" then
				near((bySpecies[id] or 0) / 200_000 * 100, 70 / 6, 0.5, id)
			end
		end
	end,

	["BR1.2 table and rolls follow the same weights when the numbers change"] = function()
		local original = Spawn.weights
		Spawn.weights = function()
			return { common = 1, uncommon = 0, rare = 0, epic = 0, legendary = 3 }
		end
		local ok, message = pcall(function()
			local percents, byTier = shown(false), rolled(false, 100_000)
			Check.equal(percents, { common = 25, uncommon = 0, rare = 0, epic = 0, legendary = 75 })
			near(byTier.common, 25, 0.5, "common")
			near(byTier.legendary, 75, 0.5, "legendary")
		end)
		Spawn.weights = original
		assert(ok, message)
	end,

	["BR1.2 the smallest and the largest random number both give a species"] = function()
		for _, value in { 0, 1 - 2 ^ -53 } do
			local id = Spawn.rollSpecies(true, function()
				return value
			end)
			assert(BeetleData.species[id], `no species for {value}`)
		end
	end,

	["BR2.1 speed above 9 alerts, up to 1 per second"] = function()
		near(Spawn.nextAlert(0, 16, 20, 0.5), 0.5, 1e-9, "running")
		near(Spawn.nextAlert(0, 12.5, 20, 0.5), 0.25, 1e-9, "half as fast")
		near(Spawn.nextAlert(0, 100, 20, 0.5), 0.5, 1e-9, "the rate has a limit")
		near(Spawn.nextAlert(0.5, 16, 30, 0.1), 0.6, 1e-9, "at exactly 30")
	end,

	["BR2.1 BR2.3 speed 9 and speed beyond 30 studs do not alert"] = function()
		near(Spawn.nextAlert(0.5, 9, 20, 1), 0.35, 1e-9, "speed 9")
		near(Spawn.nextAlert(0.5, 16, 30.01, 1), 0.35, 1e-9, "out of range")
		near(Spawn.nextAlert(0.5, 0, math.huge, 1), 0.35, 1e-9, "no character")
	end,

	["BR2.2 coming nearer than 5 sends a beetle off at once, even when slow"] = function()
		near(Spawn.nextAlert(0, 0, 4.9, 0.1), 1, 1e-9, "one step too near")
		near(Spawn.nextAlert(0.5, 0, 5, 1), 0.35, 1e-9, "at exactly 5")
	end,

	["BR2.3 the level stays between 0 and 1"] = function()
		Check.equal(Spawn.nextAlert(0.1, 0, 20, 10), 0)
		Check.equal(Spawn.nextAlert(0.9, 16, 20, 10), 1)
	end,

	["AC2.2.1 running never gets within reach"] = function()
		local level, distance = approach(16, BeetleData.swinging.startDistance)
		Check.equal(level, 1)
		near(distance, 14, 1.7, "where the beetle flew")
	end,

	["AC2.2.2 sneaking gets within reach with a calm beetle"] = function()
		local level, distance = approach(BeetleData.walking.sneakSpeed, BeetleData.swinging.startDistance)
		Check.equal(level, 0)
		assert(distance <= BeetleData.swinging.startDistance, "must arrive")
	end,

	["BR2.1 walking at 12 gets within reach with about 71 percent"] = function()
		local level = approach(12, BeetleData.swinging.startDistance)
		near(level, 0.71, 0.04, "level")
	end,

	["BR3.3 the rarer the tier the harder to catch, with every net, never certain"] = function()
		for racketId, racket in BeetleData.rackets do
			local previous = 1
			for _, tierId in BeetleData.tierOrder do
				local chance = Spawn.catchChance(tierId, racketId, 0)
				local base = BeetleData.tiers[tierId].catchChance
				near(chance, math.min(base * (1 + racket.catchBonus), 0.95), 1e-9, `{tierId} with {racketId}`)
				assert(chance < previous, `{tierId} with {racketId} must be harder than the tier before`)
				previous = chance
			end
		end
	end,

	["BR3.3 an alert beetle is harder to catch, and alert outside 0 to 1 is clamped"] = function()
		near(Spawn.catchChance("rare", "wood", 0.5), 0.55 * 0.7, 1e-9, "half alert")
		near(Spawn.catchChance("rare", "wood", 1), 0.55 * 0.4, 1e-9, "fully alert")
		near(Spawn.catchChance("rare", "wood", 5), 0.55 * 0.4, 1e-9, "over")
		near(Spawn.catchChance("rare", "wood", -1), 0.55, 1e-9, "under")
	end,

	["BR3.3 a net this version does not know counts as the plain one"] = function()
		near(Spawn.catchChance("rare", "fromANewerVersion", 0), 0.55, 1e-9, "chance")
	end,

	["weather changes which species of a tier comes, never how often the tier does"] = function()
		for _, weather in BeetleData.weatherOrder do
			local total, byTier, plain = 0, {}, {}
			for _, row in Spawn.speciesOdds(false, weather) do
				total += row.percent
				byTier[row.tierId] = (byTier[row.tierId] or 0) + row.percent
			end
			for _, row in Spawn.speciesOdds(false) do
				plain[row.tierId] = (plain[row.tierId] or 0) + row.percent
			end
			near(total, 100, 1e-6, weather)
			for tierId, percent in plain do
				near(byTier[tierId], percent, 1e-3, `{weather} {tierId}`)
			end
		end
	end,

	["a favourite of the weather comes three times as often as another of its tier"] = function()
		local percent = {}
		for _, row in Spawn.speciesOdds(false, "rain") do
			percent[row.speciesId] = row.percent
		end
		near(percent.dung, percent.ladybird * 3, 1e-3, "dung against ladybird in rain")
	end,

	["every species has a habitat, and weights stay inside the range of the tier"] = function()
		for id, species in BeetleData.species do
			assert(BeetleData.habitats[id], `{id} has no habitat`)
			local range = BeetleData.weights[species.tierId]
			near(
				Spawn.rollWeight(species.tierId, function()
					return 0
				end),
				range[1],
				1e-9,
				"lightest"
			)
			near(
				Spawn.rollWeight(species.tierId, function()
					return 1
				end),
				range[2],
				1e-9,
				"heaviest"
			)
		end
	end,
}
