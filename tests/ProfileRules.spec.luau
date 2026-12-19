--!strict

local BeetleData = require("../src/shared/BeetleData")
local Check = require("./Check")
local ProfileRules = require("../src/shared/ProfileRules")

-- Every field set to something other than its default.
local function fullProfile(): any
	return {
		schemaVersion = 1,
		coins = 250,
		coinRemainder = 0.5,
		beetles = { ["7"] = { speciesId = "stag", level = 3, xp = 12, shelf = 2 } },
		nextBeetleNumber = 8,
		ownedRackets = { wood = true, bamboo = true },
		activeRacket = "bamboo",
		ownedCosmetics = { lantern = true },
		activeRacketSkin = "gold",
		decorSlots = { ["1"] = "lantern" },
		ownedPasses = { doubleXp = true },
		luckSecondsLeft = 90.25,
		receipts = { { purchaseId = "p1", productKey = "luck30", grantedAt = 100 } },
		rewardedDuels = { { duelId = "d1", opponentUserId = 2, rewardedAt = 200 } },
		seenHints = { forest = true },
		funnelSteps = { joined = true },
	}
end

-- Every ProfileRules function must be listed here or in NEVER_REJECTS, so a new one cannot skip the check.
local REJECTIONS: { [string]: { { arguments: { any }, reason: string } } } = {
	addCoins = {
		{ arguments = { 0 }, reason = "badRequest" },
		{ arguments = { -5 }, reason = "badRequest" },
		{ arguments = { 1.5 }, reason = "badRequest" },
		{ arguments = { math.huge }, reason = "badRequest" },
		{ arguments = { 0 / 0 }, reason = "badRequest" },
		{ arguments = { "5" }, reason = "badRequest" },
		{ arguments = {}, reason = "badRequest" },
	},
	spendCoins = {
		{ arguments = { 0 }, reason = "badRequest" },
		{ arguments = { -5 }, reason = "badRequest" },
		{ arguments = { 0.5 }, reason = "badRequest" },
		{ arguments = { math.huge }, reason = "badRequest" },
		{ arguments = { 251 }, reason = "notEnoughCoins" },
	},
	addBeetle = {
		{ arguments = { "dragon" }, reason = "notFound" },
		{ arguments = {}, reason = "notFound" },
	},
}
local NEVER_REJECTS = { newProfile = true, upgrade = true, toClient = true, bagUsage = true }

-- A new profile that caught `count` beetles.
local function profileWith(count: number): any
	local profile = ProfileRules.newProfile()
	for _ = 1, count do
		assert(ProfileRules.addBeetle(profile, "stag").ok, "the bag must have room")
	end
	return profile
end

local function usage(profile: any): { number }
	return { ProfileRules.bagUsage(profile) }
end

return {
	["BR2.2 a rejected operation leaves the profile unchanged"] = function()
		for name, operation: any in ProfileRules :: any do
			if NEVER_REJECTS[name] then
				continue
			end
			local cases = REJECTIONS[name]
			assert(cases, `ProfileRules.{name} has no rejection cases`)
			for index, case in cases do
				Check.rejects(fullProfile(), case.reason, function(profile)
					return operation(profile, table.unpack(case.arguments))
				end, `{name} case {index}`)
			end
		end
	end,

	["a new profile has exactly the C1 fields and their defaults"] = function()
		Check.equal(ProfileRules.newProfile(), {
			schemaVersion = 1,
			coins = 0,
			coinRemainder = 0,
			beetles = {},
			nextBeetleNumber = 1,
			ownedRackets = { wood = true },
			activeRacket = "wood",
			ownedCosmetics = {},
			decorSlots = {},
			ownedPasses = {},
			luckSecondsLeft = 0,
			receipts = {},
			rewardedDuels = {},
			seenHints = {},
			funnelSteps = {},
		})
	end,

	["new profiles share no tables"] = function()
		local first: any = ProfileRules.newProfile()
		first.ownedRackets.gold = true
		first.beetles["1"] = { speciesId = "stag", level = 1, xp = 0 }
		Check.equal(ProfileRules.newProfile().ownedRackets, { wood = true })
		Check.equal(ProfileRules.newProfile().beetles, {})
	end,

	["BR1.3 upgrade fills an empty profile with the defaults"] = function()
		Check.equal(ProfileRules.upgrade({}), ProfileRules.newProfile())
	end,

	["BR1.3 upgrade adds only what is missing"] = function()
		local old = fullProfile()
		old.seenHints = nil
		old.luckSecondsLeft = nil
		local expected = fullProfile()
		expected.seenHints = {}
		expected.luckSecondsLeft = 0
		Check.equal(ProfileRules.upgrade(old), expected)
	end,

	["BR1.3 upgrade raises an older schema version"] = function()
		local old = fullProfile()
		old.schemaVersion = 0
		Check.equal(ProfileRules.upgrade(old), fullProfile())
	end,

	["BR1.3 upgrade keeps a newer version and its unknown fields"] = function()
		local newer = fullProfile()
		newer.schemaVersion = 99
		newer.eggs = { ["1"] = { kind = "unknown" } }
		local expected = Check.copy(newer)
		Check.equal(ProfileRules.upgrade(newer), expected)
	end,

	["BR2.3 the client copy has only the ClientProfile fields"] = function()
		Check.equal(ProfileRules.toClient(fullProfile()), {
			coins = 250,
			beetles = { ["7"] = { speciesId = "stag", level = 3, xp = 12, shelf = 2 } },
			ownedRackets = { wood = true, bamboo = true },
			activeRacket = "bamboo",
			ownedCosmetics = { lantern = true },
			activeRacketSkin = "gold",
			decorSlots = { ["1"] = "lantern" },
			ownedPasses = { doubleXp = true },
			luckSecondsLeft = 90.25,
			seenHints = { forest = true },
		})
	end,

	["BR2.3 the client copy does not follow later changes"] = function()
		local profile = fullProfile()
		local copy = ProfileRules.toClient(profile)
		profile.beetles["7"].level = 4
		Check.equal((copy.beetles :: any)["7"].level, 3)
	end,

	["BR2.1 addCoins adds and returns the new total"] = function()
		local profile = fullProfile()
		Check.equal(ProfileRules.addCoins(profile, 1), { ok = true, value = 251 })
		local expected = fullProfile()
		expected.coins = 251
		Check.equal(profile, expected)
	end,

	["BR2.1 addCoins stops at one billion"] = function()
		local profile = fullProfile()
		profile.coins = 999999999
		Check.equal(ProfileRules.addCoins(profile, 5), { ok = true, value = 1000000000 })
		Check.equal(profile.coins, 1000000000)
		Check.equal(ProfileRules.addCoins(profile, 1), { ok = true, value = 1000000000 })
	end,

	["BR2.1 spendCoins can spend everything but no more"] = function()
		local profile = fullProfile()
		Check.equal(ProfileRules.spendCoins(profile, 250), { ok = true, value = 0 })
		Check.equal(profile.coins, 0)
		Check.rejects(profile, "notEnoughCoins", function(target)
			return ProfileRules.spendCoins(target, 1)
		end, "spending from zero")
	end,

	["BR4.2 a caught beetle starts at level 1 in the bag, under the next number"] = function()
		local profile = fullProfile()
		Check.equal(ProfileRules.addBeetle(profile, "hercules"), { ok = true, value = "b8" })
		local expected = fullProfile()
		expected.beetles.b8 = { speciesId = "hercules", level = 1, xp = 0 }
		expected.nextBeetleNumber = 9
		Check.equal(profile, expected)
	end,

	["BR4.2 the number of a beetle that is gone is never used again"] = function()
		local profile = profileWith(2)
		profile.beetles.b2 = nil
		Check.equal(ProfileRules.addBeetle(profile, "stag"), { ok = true, value = "b3" })
	end,

	["BR4.1 the bag takes a 30th beetle but not a 31st"] = function()
		local profile = profileWith(29)
		Check.equal(usage(profile), { 29, 30 })
		Check.equal(ProfileRules.addBeetle(profile, "stag"), { ok = true, value = "b30" })
		Check.equal(usage(profile), { 30, 30 })
		Check.rejects(profile, "bagFull", function(target)
			return ProfileRules.addBeetle(target, "stag")
		end, "the 31st")
	end,

	["BR4.1 a beetle on a shelf leaves room in the bag"] = function()
		local profile = profileWith(30)
		profile.beetles.b1.shelf = 1
		Check.equal(usage(profile), { 29, 30 })
		Check.equal(ProfileRules.addBeetle(profile, "stag"), { ok = true, value = "b31" })
	end,

	["BR4.1 the pass raises the bag to 80"] = function()
		local profile = profileWith(30)
		profile.ownedPasses.extraSpace = true
		Check.equal(usage(profile), { 30, 80 })
		for _ = 31, 80 do
			assert(ProfileRules.addBeetle(profile, "stag").ok, "there must be room up to 80")
		end
		Check.rejects(profile, "bagFull", function(target)
			return ProfileRules.addBeetle(target, "stag")
		end, "the 81st")
	end,

	["BR4.1 the client counts its own copy the same way"] = function()
		Check.equal(usage(ProfileRules.toClient(profileWith(3))), { 3, 30 })
	end,

	["BeetleData holds the capacities and cannot be changed"] = function()
		Check.equal(BeetleData.bagCapacity, { base = 30, withPass = 80 })
		Check.equal(BeetleData.shelfCount, { base = 6, withPass = 12 })
		assert(BeetleData.rackets[BeetleData.startingRacketId], "the starting racket must exist")
		Check.throws(function()
			(BeetleData.rackets :: any).wood.hitZoneBonus = 1
		end, "changing a racket")
	end,
}
