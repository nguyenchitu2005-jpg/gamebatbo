--!strict
-- The numbers of raising beetles: levels, experience, size and coins. The server uses them to decide and
-- the screens to show what will happen, so both always agree (C6).

local BeetleData = require("./BeetleData")
local Types = require("./Types")

-- A fraction this close to a whole number is that number, so ticks of a third add up to one coin.
local ROUNDING = 1e-6

local growth = BeetleData.growth

local Progression = {}

-- The experience from level `level` to the next one, or nil at the maximum (BR4.1).
function Progression.xpToNext(level: number): number?
	if level >= growth.maxLevel then
		return nil
	end
	return growth.xpPerLevel * (level + 1)
end

-- The new level and the experience left after gaining `gained`. Above level 20 the rest is dropped.
function Progression.addXp(level: number, xp: number, gained: number): (number, number)
	xp += gained
	local step = Progression.xpToNext(level)
	while step and xp >= step do
		level += 1
		xp -= step
		step = Progression.xpToNext(level)
	end
	return level, if step then xp else 0
end

-- Every gain of experience goes through here, so the pass doubles all of them (BR4.3).
function Progression.gainedXp(baseXp: number, hasDoubleXp: boolean): number
	return if hasDoubleXp then baseXp * 2 else baseXp
end

-- Lucky honey bought on top of what is left is added to it (BR4.1 of U5).
function Progression.addLuck(secondsLeft: number, seconds: number): number
	return secondsLeft + seconds
end

-- Before the double experience pass, which ProfileRules.applyDuelReward adds (BR5.1).
function Progression.duelReward(outcome: "win" | "lose" | "draw"): { coins: number, xp: number }
	return BeetleData.duel.rewards[outcome]
end

-- How many duels against this player are still paid, going by one profile's records (BR5.2). The pair's
-- number is the smaller of the two. `now` is UTC seconds.
function Progression.rewardsLeft(records: { Types.RewardedDuel }, opponentUserId: number, now: number): number
	local used = 0
	for _, record in records do
		if
			record.opponentUserId == opponentUserId
			and now - record.rewardedAt < BeetleData.duel.rewardWindowSeconds
		then
			used += 1
		end
	end
	return math.max(BeetleData.duel.rewardedDuels - used, 0)
end

-- A tier's number at level 1, raised by `perLevel` of it for each level above. Zero for a species
-- this version does not know.
local function byTierAndLevel(beetle: Types.Beetle, values: { [string]: number }, perLevel: number): number
	local species = BeetleData.species[beetle.speciesId]
	if not species then
		return 0
	end
	return values[species.tierId] * (1 + perLevel * (beetle.level - 1))
end

function Progression.coinsPerMinute(beetle: Types.Beetle): number
	local income = BeetleData.shelfIncome
	return byTierAndLevel(beetle, income.coinsPerMinute, income.perLevel)
end

-- Whole coins earned by `shelved` in `seconds`, and the fraction left for next time (BR3.1).
function Progression.shelfCoins(shelved: { Types.Beetle }, seconds: number, remainder: number): (number, number)
	local perMinute = 0
	for _, beetle in shelved do
		perMinute += Progression.coinsPerMinute(beetle)
	end
	local total = remainder + perMinute * seconds / 60
	local nearest = math.round(total)
	if math.abs(total - nearest) < ROUNDING then
		return nearest, 0
	end
	local whole = math.floor(total)
	return whole, total - whole
end

function Progression.releaseCoins(beetle: Types.Beetle): number
	local income = BeetleData.releaseIncome
	return math.floor(byTierAndLevel(beetle, income.coins, income.perLevel))
end

-- How big a beetle is built: 1 at level 1 (BR4.4).
function Progression.sizeOf(level: number): number
	return 1 + growth.sizePerLevel * (math.min(level, growth.maxLevel) - 1)
end

return Progression
