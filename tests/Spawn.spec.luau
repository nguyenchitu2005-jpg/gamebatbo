--!strict

local BeetleData = require("../src/shared/BeetleData")
local Check = require("./Check")
local Spawn = require("../src/shared/Spawn")

local ROLLS = 1_000_000
local MAX_DEVIATION = 0.2 -- percentage points
local START = 1_800_000_000 -- a real clock value, so rounding errors are realistic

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

-- When the marker is at the middle of the hit zone for the first time.
local function firstCenter(): number
	return START + BeetleData.swinging.hitZoneCenter * BeetleData.swinging.sweepSeconds
end

return {
	["BR1.2 the odds table shows the published percentages"] = function()
		local function rounded(hasLuck: boolean): { string }
			local rows = {}
			for _, row in Spawn.oddsTable(hasLuck) do
				table.insert(rows, string.format("%s %.2f", row.tierId, row.percent))
			end
			return rows
		end
		Check.equal(rounded(false), { "common 60.00", "uncommon 25.00", "rare 10.00", "epic 4.00", "legendary 1.00" })
		Check.equal(rounded(true), { "common 52.17", "uncommon 21.74", "rare 17.39", "epic 6.96", "legendary 1.74" })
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
				near((bySpecies[id] or 0) / 200_000 * 100, 15, 0.5, id)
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

	["BR2.2 being nearer than 4 alerts even when slow, and adds to speed"] = function()
		near(Spawn.nextAlert(0, 0, 3.9, 1), 0.5, 1e-9, "standing too near")
		near(Spawn.nextAlert(0, 16, 3.9, 0.5), 0.75, 1e-9, "running too near")
		near(Spawn.nextAlert(0.5, 0, 4, 1), 0.35, 1e-9, "at exactly 4")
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

	["BR3.2 the marker goes back and forth, 1.5 seconds each way"] = function()
		local expectations: { [number]: number } =
			{ [0] = 0, [0.75] = 0.5, [1.5] = 1, [2.25] = 0.5, [3] = 0, [3.75] = 0.5, [4.5] = 1 }
		for seconds, expected in expectations do
			near(Spawn.barPosition(START, START + seconds), expected, 1e-6, `after {seconds}`)
		end
	end,

	["BR3.3 the rarer the tier the narrower the zone, with every racket"] = function()
		for racketId, racket in BeetleData.rackets do
			local previous = math.huge
			for _, tierId in BeetleData.tierOrder do
				local left, right = Spawn.hitZone(tierId, racketId)
				local width, base = right - left, BeetleData.tiers[tierId].hitZoneWidth
				near((left + right) / 2, 0.65, 1e-9, "centre")
				near(width, base * (1 + racket.hitZoneBonus), 1e-9, `{tierId} with {racketId}`)
				assert(width <= base * 1.15 + 1e-9, "at most 115 percent")
				assert(width < previous, `{tierId} with {racketId} must be narrower than the tier before`)
				assert(left > 0 and right < 1, "the zone must be on the bar")
				previous = width
			end
		end
	end,

	["BR3.3 a racket this version does not know counts as the plain one"] = function()
		local left, right = Spawn.hitZone("rare", "fromANewerVersion")
		near(right - left, 0.18, 1e-9, "width")
	end,

	["BR3.4 in the zone hits on the way there and on the way back, outside misses"] = function()
		local forth = firstCenter()
		local back = START + 2 * BeetleData.swinging.sweepSeconds - (forth - START)
		for tierId in BeetleData.tiers do
			assert(Spawn.isHit(START, forth, 0, tierId, "wood"), `{tierId} on the way there`)
			assert(Spawn.isHit(START, back, 0, tierId, "wood"), `{tierId} on the way back`)
			assert(not Spawn.isHit(START, START, 0, tierId, "wood"), `{tierId} at the start`)
			assert(not Spawn.isHit(START, START + 1.5, 0, tierId, "wood"), `{tierId} at the far end`)
		end
	end,

	-- The worked example of the design: the legendary zone takes 135 ms to cross, plus 50 ms at each edge.
	["BR3.4 the narrowest zone can be hit with a ping of 200 ms"] = function()
		local halfZone = 0.09 * 1.5 / 2
		local arrival = 0.1 -- half of the round trip
		local function swing(pressedAt: number, measurementError: number): boolean
			return Spawn.isHit(START, pressedAt + arrival + measurementError, 0.2, "legendary", "wood")
		end
		for _, side in { -1, 1 } do
			assert(swing(firstCenter(), 0), "pressed at the centre")
			assert(swing(firstCenter(), side * 0.117), "at the centre, 117 ms measured wrong")
			assert(not swing(firstCenter(), side * 0.118), "118 ms is just outside")
			local edge = firstCenter() + side * halfZone
			assert(swing(edge, side * 0.049), "at the drawn edge, 49 ms measured wrong")
			assert(not swing(edge, side * 0.051), "51 ms past the drawn edge")
		end
	end,

	["BR3.4 at most 0.2 seconds of lag are made up for"] = function()
		local late = firstCenter() + 0.5
		assert(not Spawn.isHit(START, late, 1, "legendary", "wood"), "a ping of 1 s must not count in full")
		assert(Spawn.isHit(START, firstCenter() + 0.2, 1, "legendary", "wood"), "0.2 s count")
		assert(Spawn.isHit(START, firstCenter() + 0.2, 0.4, "legendary", "wood"), "a ping of 0.4 s is just covered")
	end,
}
