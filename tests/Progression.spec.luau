--!strict

local BeetleData = require("../src/shared/BeetleData")
local Check = require("./Check")
local Progression = require("../src/shared/Progression")

local function near(actual: number, expected: number, label: string)
	if not (math.abs(actual - expected) <= 1e-9) then
		error(`{label}: expected {expected}, got {actual}`, 2)
	end
end

local function beetle(speciesId: string, level: number): any
	return { speciesId = speciesId, level = level, xp = 0, shelf = 1 }
end

-- One species of each tier.
local SPECIES_OF_TIER =
	{ common = "ladybird", uncommon = "weevil", rare = "stag", epic = "rhino", legendary = "hercules" }

local function record(opponentUserId: number, rewardedAt: number): any
	return { duelId = `d{opponentUserId}-{rewardedAt}`, opponentUserId = opponentUserId, rewardedAt = rewardedAt }
end

-- Pays `ticks` ticks of 10 seconds, carrying the fraction along as the server does.
local function payTicks(shelved: { any }, ticks: number): (number, number)
	local total, remainder = 0, 0
	for _ = 1, ticks do
		local coins
		coins, remainder = Progression.shelfCoins(shelved, 10, remainder)
		total += coins
	end
	return total, remainder
end

return {
	["BR4.1 honey time adds up"] = function()
		Check.equal(Progression.addLuck(0, 1800), 1800)
		Check.equal(Progression.addLuck(600, 1800), 2400)
	end,

	["BR5.1 the winner gets more than a draw, a draw more than the loser"] = function()
		Check.equal(Progression.duelReward("win"), { coins = 80, xp = 60 })
		Check.equal(Progression.duelReward("draw"), { coins = 50, xp = 40 })
		Check.equal(Progression.duelReward("lose"), { coins = 30, xp = 25 })
	end,

	["AC4.5.2 BR5.2 the 3rd duel of a pair is paid, the 4th is not"] = function()
		local records = { record(2, 100), record(2, 200) }
		Check.equal(Progression.rewardsLeft(records, 2, 300), 1)
		table.insert(records, record(2, 300))
		Check.equal(Progression.rewardsLeft(records, 2, 400), 0)
		table.insert(records, record(2, 400))
		Check.equal(Progression.rewardsLeft(records, 2, 400), 0, "never below 0")
		Check.equal(Progression.rewardsLeft({}, 2, 400), 3)
	end,

	["BR5.2 a duel stops counting after 60 minutes"] = function()
		local records = { record(2, 100), record(2, 200), record(2, 300) }
		Check.equal(Progression.rewardsLeft(records, 2, 3699), 0)
		Check.equal(Progression.rewardsLeft(records, 2, 3700), 1)
		Check.equal(Progression.rewardsLeft(records, 2, 3900), 3)
	end,

	["AC4.5.5 BR5.2 only duels against that player count"] = function()
		local records = { record(2, 100), record(2, 100), record(2, 100), record(3, 100) }
		Check.equal(Progression.rewardsLeft(records, 3, 200), 2)
		Check.equal(Progression.rewardsLeft(records, 4, 200), 3)
	end,

	["BR4.1 the step to the next level is 25 times the next level, none at 20"] = function()
		Check.equal(Progression.xpToNext(1), 50)
		Check.equal(Progression.xpToNext(3), 100)
		Check.equal(Progression.xpToNext(19), 500)
		Check.equal(Progression.xpToNext(20), nil)
		Check.equal(Progression.xpToNext(25), nil, "a level from a newer version")
	end,

	["BR4.1 the four feeding examples of the design"] = function()
		Check.equal({ Progression.addXp(3, 50, 50) }, { 4, 0 }, "exactly at the step")
		Check.equal({ Progression.addXp(3, 50, 49) }, { 3, 99 }, "just below the step")
		Check.equal({ Progression.addXp(1, 0, 200) }, { 3, 75 }, "two levels at once")
		Check.equal({ Progression.addXp(19, 490, 200) }, { 20, 0 }, "the rest above level 20 is dropped")
	end,

	["BR4.1 level 1 to 20 takes 5225 experience"] = function()
		Check.equal({ Progression.addXp(1, 0, 5225) }, { 20, 0 })
		Check.equal({ Progression.addXp(1, 0, 5224) }, { 19, 499 })
	end,

	["BR4.1 at level 20 experience stays 0 and a newer level is never lowered"] = function()
		Check.equal({ Progression.addXp(20, 0, 200) }, { 20, 0 })
		Check.equal({ Progression.addXp(25, 0, 200) }, { 25, 0 })
	end,

	["BR4.3 the pass doubles experience"] = function()
		Check.equal(Progression.gainedXp(50, false), 50)
		Check.equal(Progression.gainedXp(50, true), 100)
	end,

	["BR3.1 coins per minute by tier at level 1, plus 10 percent per level"] = function()
		local perMinute = {}
		for tierId, speciesId in SPECIES_OF_TIER do
			perMinute[tierId] = Progression.coinsPerMinute(beetle(speciesId, 1))
		end
		Check.equal(perMinute, { common = 2, uncommon = 3, rare = 4, epic = 6, legendary = 10 })
		near(Progression.coinsPerMinute(beetle("hercules", 20)), 29, "legendary at level 20")
		near(Progression.coinsPerMinute(beetle("stag", 5)), 5.6, "rare at level 5")
	end,

	["BR3.1 six common beetles earn 12 coins a minute, the bamboo net in 25 minutes"] = function()
		local shelved = {}
		for index = 1, 6 do
			shelved[index] = beetle("ladybird", 1)
		end
		Check.equal({ Progression.shelfCoins(shelved, 60, 0) }, { 12, 0 })
		Check.equal({ payTicks(shelved, 150) }, { 300, 0 })
	end,

	["BR3.1 fractions are kept, and three thirds make exactly one coin"] = function()
		local coins, remainder = Progression.shelfCoins({ beetle("ladybird", 1) }, 10, 0)
		Check.equal(coins, 0)
		near(remainder, 1 / 3, "a third")
		Check.equal({ payTicks({ beetle("ladybird", 1) }, 3) }, { 1, 0 })
	end,

	["BR3.1 a legendary at level 20 earns 29 coins a minute in ticks of 10 seconds"] = function()
		Check.equal({ payTicks({ beetle("hercules", 20) }, 6) }, { 29, 0 })
	end,

	["BR3.1 empty shelves earn nothing and keep the fraction"] = function()
		Check.equal({ Progression.shelfCoins({}, 10, 0.5) }, { 0, 0.5 })
	end,

	["BR5.1 release coins by tier, plus 25 percent per level, rounded down"] = function()
		local coins = {}
		for tierId, speciesId in SPECIES_OF_TIER do
			coins[tierId] = Progression.releaseCoins(beetle(speciesId, 1))
		end
		Check.equal(coins, { common = 5, uncommon = 10, rare = 20, epic = 40, legendary = 100 })
		Check.equal(Progression.releaseCoins(beetle("weevil", 3)), 15, "the example of M6")
		Check.equal(Progression.releaseCoins(beetle("ladybird", 2)), 6, "6.25 rounded down")
		Check.equal(Progression.releaseCoins(beetle("hercules", 20)), 575, "far less than feeding it cost")
	end,

	["a species from a newer version earns and returns nothing"] = function()
		Check.equal(Progression.coinsPerMinute(beetle("dragon", 5)), 0)
		Check.equal(Progression.releaseCoins(beetle("dragon", 5)), 0)
	end,

	["BR4.4 size grows 3 percent per level up to 1.57"] = function()
		Check.equal(Progression.sizeOf(1), 1)
		near(Progression.sizeOf(11), 1.3, "level 11")
		near(Progression.sizeOf(BeetleData.growth.maxLevel), 1.57, "level 20")
		near(Progression.sizeOf(25), 1.57, "a level from a newer version")
	end,
}
