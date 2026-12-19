--!strict
-- The rules of catching: which beetle appears, how alert it gets, and whether a swing hits.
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

-- The odds of every species for the honey table, from common up (BR4.4 of U5). Each has 4 decimals, as
-- Roblox's rules for paid random items ask, and the column adds to exactly 100: the parts lost by rounding
-- down go to the largest remainders.
function Spawn.speciesOdds(hasLuck: boolean): { SpeciesOddsRow }
	local weights = Spawn.weights(hasLuck)
	local total = sum(weights)
	local rows: { SpeciesOddsRow } = {}
	local remainders: { number } = {}
	local order: { number } = {}
	local left = ODDS_UNITS
	for _, tierId in BeetleData.tierOrder do
		local ids = speciesByTier[tierId]
		for _, id in ids do
			local exact = weights[tierId] * ODDS_UNITS / (total * #ids)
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
function Spawn.rollSpecies(hasLuck: boolean, random: () -> number): string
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
	return ids[math.floor(random() * #ids) + 1]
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

-- Where the marker is, from 0 at the left end to 1 at the right end.
function Spawn.barPosition(startedAt: number, at: number): number
	local sweeps = (at - startedAt) / swinging.sweepSeconds % 2
	return if sweeps <= 1 then sweeps else 2 - sweeps
end

-- The left and right edge of the zone as it is drawn. A racket from a newer version adds nothing.
function Spawn.hitZone(tierId: string, racketId: string): (number, number)
	local racket = BeetleData.rackets[racketId]
	local width = BeetleData.tiers[tierId].hitZoneWidth * (1 + (if racket then racket.hitZoneBonus else 0))
	return swinging.hitZoneCenter - width / 2, swinging.hitZoneCenter + width / 2
end

-- Judges a swing at the moment the player pressed, as the server best knows it (BR3.4). `ping` is the
-- round trip in seconds, which is what Player:GetNetworkPing returns; a request takes half of it.
function Spawn.isHit(startedAt: number, receivedAt: number, ping: number, tierId: string, racketId: string): boolean
	local lag = math.min(ping / 2, swinging.maxLagSeconds)
	local position = Spawn.barPosition(startedAt, math.max(startedAt, receivedAt - lag))
	local left, right = Spawn.hitZone(tierId, racketId)
	local margin = swinging.edgeSeconds / swinging.sweepSeconds
	return position >= left - margin and position <= right + margin
end

return Spawn
