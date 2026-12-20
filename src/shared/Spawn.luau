--!strict
-- The rules of catching: which beetle appears, how alert it gets, and how likely a swing is to hit.
-- Time and random numbers are passed in, so every result can be tested.

local BeetleData = require("./BeetleData")

export type OddsRow = { tierId: string, percent: number }
export type SpeciesOddsRow = { speciesId: string, tierId: string, percent: number }

local ODDS_UNITS = 1_000_000 -- 100 percent in steps of 0.0001

local alert = BeetleData.alert
local swinging = BeetleData.swinging

-- Sorted, as the order of a table's keys may differ between runs.
local speciesByTier: { [string]: { string } } = {}
for id, species in BeetleData.species do
	local ids = speciesByTier[species.tierId] or {}
	speciesByTier[species.tierId] = ids
	table.insert(ids, id)
end
for _, ids in speciesByTier do
	table.sort(ids)
end

local Spawn = {}

-- The only source of the odds: both the table players see and the rolls use it (BR1.2).
function Spawn.weights(hasLuck: boolean): { [string]: number }
	local weights = {}
	for id, tier in BeetleData.tiers do
		weights[id] = tier.baseWeight * (if hasLuck then tier.luckMultiplier else 1)
	end
	return weights
end

local function sum(weights: { [string]: number }): number
	local total = 0
	for _, weight in weights do
		total += weight
	end
	return total
end

function Spawn.oddsTable(hasLuck: boolean): { OddsRow }
	local weights = Spawn.weights(hasLuck)
	local total = sum(weights)
	local rows = {}
	for _, tierId in BeetleData.tierOrder do
		table.insert(rows, { tierId = tierId, percent = weights[tierId] / total * 100 })
	end
	return rows
end

-- How often a species comes against the others of its tier: the weather's favourites come more often.
local function shareOf(speciesId: string, weather: string?): number
	local favourites = if weather then BeetleData.weathers[weather] else nil
	return if favourites and table.find(favourites, speciesId) then BeetleData.weatherBoost else 1
end

local function tierShares(ids: { string }, weather: string?): number
	local total = 0
	for _, id in ids do
		total += shareOf(id, weather)
	end
	return total
end

-- The odds of every species for the honey table, from common up (BR4.4 of U5). Each has 4 decimals, as
-- Roblox's rules for paid random items ask, and the column adds to exactly 100: the parts lost by rounding
-- down go to the largest remainders.
function Spawn.speciesOdds(hasLuck: boolean, weather: string?): { SpeciesOddsRow }
	local weights = Spawn.weights(hasLuck)
	local total = sum(weights)
	local rows: { SpeciesOddsRow } = {}
	local remainders: { number } = {}
	local order: { number } = {}
	local left = ODDS_UNITS
	for _, tierId in BeetleData.tierOrder do
		local ids = speciesByTier[tierId]
		for _, id in ids do
			local exact = weights[tierId] * shareOf(id, weather) * ODDS_UNITS / (total * tierShares(ids, weather))
			local units = math.floor(exact)
			left -= units
			table.insert(rows, { speciesId = id, tierId = tierId, percent = units })
			table.insert(remainders, exact - units)
			table.insert(order, #rows)
		end
	end
	table.sort(order, function(a, b)
		if remainders[a] ~= remainders[b] then
			return remainders[a] > remainders[b]
		end
		return a < b
	end)
	for index = 1, left do
		rows[order[index]].percent += 1
	end
	for _, row in rows do
		row.percent /= ODDS_UNITS / 100
	end
	return rows
end

-- `random` returns a number from 0 up to 1, without 1.
function Spawn.rollSpecies(hasLuck: boolean, random: () -> number, weather: string?): string
	local weights = Spawn.weights(hasLuck)
	local left = random() * sum(weights)
	local rolledTierId = BeetleData.tierOrder[1]
	for _, tierId in BeetleData.tierOrder do
		if weights[tierId] > 0 then
			rolledTierId = tierId
			left -= weights[tierId]
			if left < 0 then
				break
			end
		end
	end
	local ids = speciesByTier[rolledTierId]
	local pick = random() * tierShares(ids, weather)
	for _, id in ids do
		pick -= shareOf(id, weather)
		if pick < 0 then
			return id
		end
	end
	return ids[#ids]
end

-- Kilograms with two decimals.
function Spawn.rollWeight(tierId: string, random: () -> number): number
	local range = BeetleData.weights[tierId]
	return math.floor((range[1] + (range[2] - range[1]) * random()) * 100 + 0.5) / 100
end

-- The alert level after `seconds` at this speed and distance (BR2.1 to BR2.3).
function Spawn.nextAlert(level: number, speed: number, distance: number, seconds: number): number
	local rate = 0
	if distance <= alert.noticeDistance and speed > alert.calmSpeed then
		rate += math.min((speed - alert.calmSpeed) / alert.speedForFullRate, alert.maxSpeedRate)
	end
	if distance < alert.nearDistance then
		rate += alert.nearRate
	end
	if rate == 0 then
		rate = -alert.calmingRate
	end
	return math.clamp(level + rate * seconds, 0, 1)
end

-- The chance that one swing catches: rarer is harder, a better net and a calmer beetle make it easier.
-- A net from a newer version adds nothing.
function Spawn.catchChance(tierId: string, racketId: string, alertLevel: number): number
	local racket = BeetleData.rackets[racketId]
	local chance = BeetleData.tiers[tierId].catchChance * (1 + (if racket then racket.catchBonus else 0))
	return math.min(chance * (1 - swinging.alertPenalty * math.clamp(alertLevel, 0, 1)), swinging.maxChance)
end

return Spawn
