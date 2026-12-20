--!strict

local BeetleData = require("../src/shared/BeetleData")
local Check = require("./Check")
local ProfileRules = require("../src/shared/ProfileRules")
local Spawn = require("../src/shared/Spawn")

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
		quest = { index = 1, progress = 0 },
		hotbar = { "", "", "", "" },
		journal = {},
	}
end

-- Every ProfileRules function must be listed here or in NEVER_REJECTS, so a new one cannot skip the check.
local REJECTIONS: { [string]: { { arguments: { any }, reason: string } } } = {
	setFavorite = { { arguments = { "99", true }, reason = "notFound" } },
	setSlot = { { arguments = { 1, "99" }, reason = "notFound" }, { arguments = { 9, "" }, reason = "badRequest" } },
	claimQuest = { { arguments = {}, reason = "notFinished" } },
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
	placeBeetle = {
		{ arguments = { "b99", 1 }, reason = "notFound" },
		{ arguments = { "7", 0 }, reason = "noSuchShelf" },
		{ arguments = { "7", 7 }, reason = "noSuchShelf" },
		{ arguments = { "7", 1.5 }, reason = "noSuchShelf" },
		{ arguments = { "7", 0 / 0 }, reason = "noSuchShelf" },
		{ arguments = { "7", 1, "7" }, reason = "busy" },
	},
	storeBeetle = {
		{ arguments = { "b99" }, reason = "notFound" },
		{ arguments = { "7", "7" }, reason = "busy" },
	},
	feed = {
		{ arguments = { "b99", "small" }, reason = "notFound" },
		{ arguments = { "7", "cake" }, reason = "notFound" },
		{ arguments = { "7", "small", "7" }, reason = "busy" },
		{ arguments = { "7", "large" }, reason = "notEnoughCoins" },
	},
	release = {
		{ arguments = { "b99" }, reason = "notFound" },
		{ arguments = { "7", "7" }, reason = "busy" },
		{ arguments = { "7" }, reason = "shelfTaken" },
	},
	buyRacket = {
		{ arguments = { "platinum" }, reason = "notFound" },
		{ arguments = { "wood" }, reason = "notFound" },
		{ arguments = { "bamboo" }, reason = "alreadyOwned" },
		{ arguments = { "iron" }, reason = "notEnoughCoins" },
	},
	buyCosmetic = {
		{ arguments = { "gold" }, reason = "notFound" },
		{ arguments = { "bamboo" }, reason = "notFound" },
		{ arguments = { "lantern" }, reason = "alreadyOwned" },
		{ arguments = { "bench" }, reason = "notEnoughCoins" },
	},
	useRacket = {
		{ arguments = { "iron" }, reason = "notOwner" },
		{ arguments = { "gold" }, reason = "notOwner" },
	},
	useSkin = {
		{ arguments = { "lantern" }, reason = "notOwner" },
		{ arguments = { "gold" }, reason = "notOwner" },
	},
	placeDecor = {
		{ arguments = { 0, "lantern" }, reason = "badRequest" },
		{ arguments = { 9, "lantern" }, reason = "badRequest" },
		{ arguments = { 1.5, "lantern" }, reason = "badRequest" },
		{ arguments = { 0 / 0, "lantern" }, reason = "badRequest" },
		{ arguments = { "2", "lantern" }, reason = "badRequest" },
		{ arguments = { 2, "bench" }, reason = "notOwner" },
		{ arguments = { 2, "bamboo" }, reason = "notOwner" },
	},
	clearDecor = {
		{ arguments = { 0 }, reason = "badRequest" },
		{ arguments = { 9 }, reason = "badRequest" },
		{ arguments = { 1.5 }, reason = "badRequest" },
	},
	applyDuelReward = {
		{
			arguments = { { duelId = "d9", opponentUserId = 2, beetleId = "b99", coins = 80, xp = 60, now = 9000 } },
			reason = "notFound",
		},
	},
}
local NEVER_REJECTS = {
	newProfile = true,
	upgrade = true,
	toClient = true,
	currentQuest = true,
	sawSpecies = true,
	autoSlot = true,
	bagUsage = true,
	shelfUsage = true,
	earnShelfCoins = true,
	ownsCosmetic = true,
	applyReceipt = true,
	grantPass = true,
	useLuck = true,
	markHint = true,
	markStep = true,
	reachedSteps = true,
}

local function receipt(profile: any, purchaseId: string): any
	local record = { purchaseId = purchaseId, productKey = "luck30", grantedAt = 100 }
	return ProfileRules.applyReceipt(profile, record, { kind = "luck", seconds = 1800 })
end

local function feed(profile: any, beetleId: string, foodId: string): any
	return ProfileRules.feed(profile, beetleId, foodId)
end

-- Beetle a in the bag, beetle b on shelf 1, and `extra` more beetles in the bag.
local function homeProfile(extra: number): any
	local profile = ProfileRules.newProfile()
	profile.coins = 1000
	profile.beetles.a = { speciesId = "stag", level = 1, xp = 0 }
	profile.beetles.b = { speciesId = "ladybird", level = 1, xp = 0, shelf = 1 }
	for index = 1, extra do
		profile.beetles[`x{index}`] = { speciesId = "ladybird", level = 1, xp = 0 }
	end
	return profile
end

local function shelfOf(profile: any): { [string]: number }
	local shelves = {}
	for beetleId, beetle in profile.beetles do
		if beetle.shelf then
			shelves[beetleId] = beetle.shelf
		end
	end
	return shelves
end

local function place(profile: any, beetleId: string, shelf: number, locked: string?)
	Check.equal(ProfileRules.placeBeetle(profile, beetleId, shelf, locked), { ok = true }, `{beetleId} on {shelf}`)
end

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

local function reward(profile: any, duelId: string, now: number, coins: number?, xp: number?): any
	return ProfileRules.applyDuelReward(profile, {
		duelId = duelId,
		opponentUserId = 2,
		beetleId = "a",
		coins = coins or 80,
		xp = xp or 60,
		now = now,
	})
end

return {
	["BR1.1 a hint marked twice changes nothing the second time"] = function()
		local profile = ProfileRules.newProfile()
		Check.equal(ProfileRules.markHint(profile, "forest"), { ok = true, value = true })
		Check.equal(profile.seenHints, { forest = true })
		local once = Check.copy(profile)
		Check.equal(ProfileRules.markHint(profile, "forest"), { ok = true, value = false })
		Check.equal(profile, once)
	end,

	["BR2.1 a first step is new only once"] = function()
		local profile = ProfileRules.newProfile()
		Check.equal(ProfileRules.markStep(profile, "firstDuel"), { ok = true, value = true })
		Check.equal(profile.funnelSteps, { firstDuel = true })
		local once = Check.copy(profile)
		Check.equal(ProfileRules.markStep(profile, "firstDuel"), { ok = true, value = false })
		Check.equal(profile, once)
	end,

	["US6.6 the steps a profile shows: join, then the catch, the shelf and the purchase"] = function()
		local profile = ProfileRules.newProfile()
		Check.equal(ProfileRules.reachedSteps(profile), { "join" })
		ProfileRules.addBeetle(profile, "stag")
		Check.equal(ProfileRules.reachedSteps(profile), { "join", "firstCatch" })
		ProfileRules.placeBeetle(profile, "b1", 1)
		Check.equal(ProfileRules.reachedSteps(profile), { "join", "firstCatch", "firstShelve" })
		ProfileRules.grantPass(profile, "doubleXp")
		Check.equal(ProfileRules.reachedSteps(profile), { "join", "firstCatch", "firstShelve", "firstPurchase" })
	end,

	["US6.6 honey bought is a purchase too"] = function()
		local profile = ProfileRules.newProfile()
		receipt(profile, "p1")
		Check.equal(ProfileRules.reachedSteps(profile), { "join", "firstPurchase" })
	end,

	["BR2.2 the same receipt twice adds the honey once"] = function()
		local profile = ProfileRules.newProfile()
		Check.equal(receipt(profile, "p1"), { ok = true, value = true })
		Check.equal(receipt(profile, "p1"), { ok = true, value = false })
		Check.equal(profile.luckSecondsLeft, 1800)
		Check.equal(profile.receipts, { { purchaseId = "p1", productKey = "luck30", grantedAt = 100 } })
	end,

	["BR4.1 with 10 minutes left one more honey makes 40 minutes"] = function()
		local profile = ProfileRules.newProfile()
		profile.luckSecondsLeft = 600
		receipt(profile, "p1")
		Check.equal(profile.luckSecondsLeft, 2400)
	end,

	["BR2.2 at most 100 receipts are kept, the oldest dropped first"] = function()
		local profile = ProfileRules.newProfile()
		for index = 1, 105 do
			receipt(profile, `p{index}`)
		end
		Check.equal(#profile.receipts, 100)
		Check.equal(profile.receipts[1].purchaseId, "p6")
		Check.equal(profile.receipts[100].purchaseId, "p105")
	end,

	["BR3.3 BR5.1 a pass granted twice changes nothing more, and space counts at once"] = function()
		local profile = ProfileRules.newProfile()
		Check.equal(ProfileRules.grantPass(profile, "extraSpace"), { ok = true })
		local once = Check.copy(profile)
		Check.equal(ProfileRules.grantPass(profile, "extraSpace"), { ok = true })
		Check.equal(profile, once)
		Check.equal(select(2, ProfileRules.shelfUsage(profile)), 12)
		Check.equal(select(2, ProfileRules.bagUsage(profile)), 80)
	end,

	["BR4.2 honey runs down by the time in game, at most 30 seconds a tick, never below 0"] = function()
		local profile = ProfileRules.newProfile()
		profile.luckSecondsLeft = 100
		Check.equal(ProfileRules.useLuck(profile, 10), 90)
		Check.equal(ProfileRules.useLuck(profile, 500), 60)
		Check.equal(ProfileRules.useLuck(profile, -20), 60)
		profile.luckSecondsLeft = 4
		Check.equal(ProfileRules.useLuck(profile, 10), 0)
		Check.equal(profile.luckSecondsLeft, 0)
	end,

	["BR5.2 a Robux net skin changes only the look"] = function()
		local profile = ProfileRules.newProfile()
		Check.equal(ProfileRules.useSkin(profile, "goldNet"), { ok = false, reason = "notOwner" })
		ProfileRules.grantPass(profile, "goldNet")
		Check.equal(ProfileRules.useSkin(profile, "goldNet"), { ok = true })
		Check.equal(profile.activeRacket, "wood")
		Check.equal(profile.ownedRackets, { wood = true })
		Check.equal(profile.luckSecondsLeft, 0)
	end,

	["BR5.2 a Robux decoration can be placed once its pass is owned, and never costs coins"] = function()
		local profile = ProfileRules.newProfile()
		Check.equal(ProfileRules.placeDecor(profile, 1, "goldTree"), { ok = false, reason = "notOwner" })
		Check.equal(ProfileRules.buyCosmetic(profile, "goldTree"), { ok = false, reason = "notFound" })
		ProfileRules.grantPass(profile, "goldTree")
		Check.equal(ProfileRules.placeDecor(profile, 1, "goldTree"), { ok = true })
	end,

	["AC4.5.1 BR5.1 BR5.3 coins, experience and the record come in one change"] = function()
		local profile = homeProfile(0)
		Check.equal(reward(profile, "d1", 100), {
			ok = true,
			value = { coins = 80, xp = 60, level = 2, leveledUp = true },
		})
		Check.equal(profile.coins, 1080)
		Check.equal(profile.beetles.a, { speciesId = "stag", level = 2, xp = 10 })
		Check.equal(profile.rewardedDuels, { { duelId = "d1", opponentUserId = 2, rewardedAt = 100 } })
		Check.equal(reward(profile, "d2", 101, 30, 25).value, { coins = 30, xp = 25, level = 2, leveledUp = false })
	end,

	["BR5.1 the double experience pass doubles it once"] = function()
		local profile = homeProfile(0)
		profile.ownedPasses.doubleXp = true
		Check.equal(reward(profile, "d1", 100).value, { coins = 80, xp = 120, level = 2, leveledUp = true })
		Check.equal(profile.beetles.a, { speciesId = "stag", level = 2, xp = 70 })
	end,

	["BR5.3 the same duel is not paid twice"] = function()
		local profile = homeProfile(0)
		reward(profile, "d1", 100)
		local after = Check.copy(profile)
		Check.equal(reward(profile, "d1", 200).value, { coins = 0, xp = 0, level = 2, leveledUp = false })
		Check.equal(profile, after)
	end,

	["BR5.3 duels older than 60 minutes are dropped"] = function()
		local profile = homeProfile(0)
		reward(profile, "old", 100)
		reward(profile, "newer", 200)
		reward(profile, "now", 3700)
		local ids = {}
		for _, entry in profile.rewardedDuels do
			table.insert(ids, entry.duelId)
		end
		Check.equal(ids, { "newer", "now" })
	end,

	["BR5.1 a beetle at the top level gains coins but no experience"] = function()
		local profile = homeProfile(0)
		profile.beetles.a.level = 20
		Check.equal(reward(profile, "d1", 100).value, { coins = 80, xp = 0, level = 20, leveledUp = false })
		Check.equal(profile.beetles.a, { speciesId = "stag", level = 20, xp = 0 })
	end,

	["AC4.5.3 BR5.4 a reward changes only coins, the fighting beetle and the record"] = function()
		local profile = homeProfile(2)
		profile.ownedCosmetics.lantern = true
		local expected = Check.copy(profile)
		reward(profile, "d1", 100, 30, 25)
		expected.coins += 30
		expected.beetles.a.xp = 25
		expected.rewardedDuels = { { duelId = "d1", opponentUserId = 2, rewardedAt = 100 } }
		Check.equal(profile, expected)
	end,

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
			quest = { index = 1, progress = 0 },
			hotbar = { "", "", "", "" },
			journal = {},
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
			quest = { index = 1, progress = 0 },
			hotbar = { "", "", "", "" },
			journal = {},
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
		expected.quest = { index = 1, progress = 1 }
		expected.journal = { hercules = 1 }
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

	["BR2.2 shelf table row 1: from the bag onto an empty shelf"] = function()
		local profile = homeProfile(0)
		profile.beetles.b.shelf = nil
		place(profile, "a", 1)
		Check.equal(shelfOf(profile), { a = 1 })
	end,

	["BR2.1 shelf table row 2: to another shelf, the old one is left empty"] = function()
		local profile = homeProfile(0)
		profile.beetles.b.shelf = nil
		profile.beetles.a.shelf = 1
		place(profile, "a", 2)
		Check.equal(shelfOf(profile), { a = 2 })
	end,

	["BR2.2 shelf table row 3: onto a taken shelf from a full bag, the two swap"] = function()
		local profile = homeProfile(29)
		Check.equal(usage(profile), { 30, 30 })
		place(profile, "a", 1)
		Check.equal(shelfOf(profile), { a = 1 })
		Check.equal(usage(profile), { 30, 30 })
	end,

	["BR2.2 shelf table row 4: from one taken shelf to another, the two swap"] = function()
		local profile = homeProfile(0)
		profile.beetles.a.shelf = 1
		profile.beetles.b.shelf = 2
		place(profile, "a", 2)
		Check.equal(shelfOf(profile), { a = 2, b = 1 })
	end,

	["BR2.4 shelf table row 5: storing into a full bag is refused"] = function()
		local profile = homeProfile(29)
		profile.beetles.a.shelf = 2
		Check.equal(usage(profile), { 29, 30 })
		profile.beetles.x30 = { speciesId = "ladybird", level = 1, xp = 0 }
		Check.rejects(profile, "bagFull", function(target)
			return ProfileRules.storeBeetle(target, "a")
		end, "storing a")
	end,

	["BR2.4 storing moves a beetle into the bag, and one already there stays"] = function()
		local profile = homeProfile(0)
		Check.equal(ProfileRules.storeBeetle(profile, "b"), { ok = true })
		Check.equal(shelfOf(profile), {})
		local before = Check.copy(profile)
		Check.equal(ProfileRules.storeBeetle(profile, "a"), { ok = true })
		Check.equal(profile, before)
	end,

	["BR2.2 placing a beetle on its own shelf changes nothing"] = function()
		local profile = homeProfile(0)
		local before = Check.copy(profile)
		place(profile, "b", 1)
		Check.equal(profile, before)
	end,

	["BR2.3 six shelves, or twelve with the pass"] = function()
		local profile = homeProfile(0)
		Check.equal({ ProfileRules.shelfUsage(profile) }, { 1, 6 })
		place(profile, "a", 6)
		Check.rejects(profile, "noSuchShelf", function(target)
			return ProfileRules.placeBeetle(target, "a", 7)
		end, "shelf 7")
		profile.ownedPasses.extraSpace = true
		Check.equal({ ProfileRules.shelfUsage(profile) }, { 2, 12 })
		place(profile, "a", 12)
		Check.rejects(profile, "noSuchShelf", function(target)
			return ProfileRules.placeBeetle(target, "a", 13)
		end, "shelf 13")
	end,

	["BR5.3 a locked beetle cannot be moved, nor be swapped out of its shelf"] = function()
		local profile = homeProfile(0)
		Check.rejects(profile, "busy", function(target)
			return ProfileRules.placeBeetle(target, "a", 1, "b")
		end, "a swap that moves the locked b")
		Check.rejects(profile, "busy", function(target)
			return ProfileRules.storeBeetle(target, "b", "b")
		end, "storing the locked b")
		place(profile, "a", 2, "b")
		Check.equal(shelfOf(profile), { a = 2, b = 1 })
	end,

	["BR2.5 a beetle that is not in this profile is not found"] = function()
		local profile = homeProfile(0)
		Check.rejects(profile, "notFound", function(target)
			return ProfileRules.placeBeetle(target, "b2", 2)
		end, "placing another player's beetle")
		Check.rejects(profile, "notFound", function(target)
			return ProfileRules.storeBeetle(target, "b2")
		end, "storing another player's beetle")
	end,

	["AC3.2.5 36 beetles without the pass and 92 with it"] = function()
		for _, hasPass in { false, true } do
			local profile = ProfileRules.newProfile()
			profile.ownedPasses.extraSpace = hasPass or nil
			local _, shelves = ProfileRules.shelfUsage(profile)
			local _, bag = ProfileRules.bagUsage(profile)
			for shelf = 1, shelves do
				local beetleId = (ProfileRules.addBeetle(profile, "stag") :: any).value
				place(profile, beetleId, shelf)
			end
			for _ = 1, bag do
				assert(ProfileRules.addBeetle(profile, "stag").ok, "the bag must have room")
			end
			Check.equal(ProfileRules.addBeetle(profile, "stag"), { ok = false, reason = "bagFull" })
			Check.rejects(profile, "noSuchShelf", function(target)
				return ProfileRules.placeBeetle(target, "b1", shelves + 1)
			end, "one shelf more")
			local count = 0
			for _ in profile.beetles do
				count += 1
			end
			Check.equal(count, if hasPass then 92 else 36)
		end
	end,

	["BR3.1 shelves pay their coins and keep the fraction"] = function()
		local profile = homeProfile(0) -- one common beetle on a shelf: 2 coins a minute
		Check.equal(ProfileRules.earnShelfCoins(profile, 10), 0)
		Check.equal(profile.coins, 1000)
		assert(math.abs(profile.coinRemainder - 1 / 3) < 1e-9, "a third of a coin must be kept")
		Check.equal(ProfileRules.earnShelfCoins(profile, 20), 1)
		Check.equal(profile.coins, 1001)
		Check.equal(profile.coinRemainder, 0)
	end,

	["BR3.1 beetles in the bag earn nothing"] = function()
		local profile = homeProfile(5)
		profile.beetles.b.shelf = nil
		Check.equal(ProfileRules.earnShelfCoins(profile, 30), 0)
		Check.equal(profile.coinRemainder, 0)
	end,

	["BR3.2 a gap between ticks counts at most 30 seconds, and never backwards"] = function()
		local profile = homeProfile(0)
		profile.beetles.b.speciesId = "hercules" -- 10 coins a minute
		Check.equal(ProfileRules.earnShelfCoins(profile, 3600), 5)
		Check.equal(ProfileRules.earnShelfCoins(profile, -60), 0)
		Check.equal(profile.coins, 1005)
	end,

	["BR3.1 shelf coins stop at the maximum"] = function()
		local profile = homeProfile(0)
		profile.coins = BeetleData.maxCoins
		profile.beetles.b.speciesId = "hercules"
		ProfileRules.earnShelfCoins(profile, 30)
		Check.equal(profile.coins, BeetleData.maxCoins)
	end,

	["BR4.2 feeding takes the price and gives the experience in one go"] = function()
		local profile = homeProfile(0)
		profile.beetles.a.level = 3
		profile.beetles.a.xp = 50
		Check.equal(feed(profile, "a", "medium"), { ok = true, value = 4 })
		Check.equal(profile.beetles.a, { speciesId = "stag", level = 4, xp = 0 })
		Check.equal(profile.coins, 910)
		Check.equal(feed(profile, "a", "small"), { ok = true, value = 4 })
		Check.equal(profile.beetles.a.xp, 10)
	end,

	["BR4.2 a beetle on a shelf can be fed too"] = function()
		local profile = homeProfile(0)
		Check.equal(feed(profile, "b", "large"), { ok = true, value = 3 })
		Check.equal(profile.beetles.b, { speciesId = "ladybird", level = 3, xp = 75, shelf = 1 })
	end,

	["BR4.3 the pass doubles the experience of food"] = function()
		local profile = homeProfile(0)
		profile.ownedPasses.doubleXp = true
		feed(profile, "a", "small")
		Check.equal(profile.beetles.a.xp, 20)
	end,

	["BR4.2 the checks come in order: found, not locked, below level 20, coins"] = function()
		local profile = homeProfile(0)
		profile.beetles.a.level = 20
		profile.coins = 0
		Check.rejects(profile, "busy", function(target)
			return ProfileRules.feed(target, "a", "small", "a")
		end, "locked at level 20 without coins")
		Check.rejects(profile, "maxLevel", function(target)
			return ProfileRules.feed(target, "a", "small")
		end, "level 20 without coins")
	end,

	["FR4.5 coins never go below zero, however often one feeds"] = function()
		local profile = homeProfile(0)
		profile.coins = 100
		Check.equal(feed(profile, "a", "medium").ok, true)
		Check.equal(profile.coins, 10)
		Check.rejects(profile, "notEnoughCoins", function(target)
			return ProfileRules.feed(target, "a", "small")
		end, "10 coins for food of 20")
		profile.coins = 20
		Check.equal(feed(profile, "a", "small").ok, true)
		Check.equal(profile.coins, 0)
	end,

	["BR5.1 releasing from the bag removes the beetle and pays once"] = function()
		local profile = homeProfile(0)
		profile.beetles.a.speciesId = "weevil"
		profile.beetles.a.level = 3
		Check.equal(ProfileRules.release(profile, "a"), { ok = true, value = 15 })
		Check.equal(profile.beetles.a, nil)
		Check.equal(profile.coins, 1015)
		Check.rejects(profile, "notFound", function(target)
			return ProfileRules.release(target, "a")
		end, "the same beetle again")
	end,

	["BR5.1 a beetle of a newer version is never released"] = function()
		local profile = homeProfile(0)
		profile.beetles.a.speciesId = "dragon"
		Check.rejects(profile, "notFound", function(target)
			return ProfileRules.release(target, "a")
		end, "an unknown species")
	end,

	["BR6.1 buying twice in a row takes the coins once"] = function()
		local profile = homeProfile(0)
		profile.coins = 2500
		Check.equal(ProfileRules.buyRacket(profile, "iron"), { ok = true })
		Check.equal(ProfileRules.buyRacket(profile, "iron"), { ok = false, reason = "alreadyOwned" })
		Check.equal(profile.coins, 500)
		Check.equal(profile.ownedRackets, { wood = true, iron = true })
		Check.equal(profile.activeRacket, "wood", "buying does not switch")
		Check.equal(ProfileRules.buyCosmetic(profile, "bench"), { ok = true })
		Check.equal(ProfileRules.buyCosmetic(profile, "bench"), { ok = false, reason = "alreadyOwned" })
		Check.equal(profile.coins, 0)
		Check.equal(profile.ownedCosmetics, { bench = true })
		Check.equal(ProfileRules.buyCosmetic(profile, "lantern"), { ok = false, reason = "notEnoughCoins" })
	end,

	["BR6.2 only one racket is used at a time, and only an owned one"] = function()
		local profile = homeProfile(0)
		profile.coins = 300
		ProfileRules.buyRacket(profile, "bamboo")
		Check.equal(ProfileRules.useRacket(profile, "bamboo"), { ok = true })
		Check.equal(profile.activeRacket, "bamboo")
		Check.equal(ProfileRules.useRacket(profile, "wood"), { ok = true })
		Check.equal(profile.activeRacket, "wood")
	end,

	["BR6.5 AC3.7.7 every racket catches at least as well as the plain one, rarer still harder"] = function()
		local profile = homeProfile(0)
		profile.coins = 10300
		for _, racketId in { "wood", "bamboo", "iron", "silver" } do
			if racketId ~= "wood" then
				Check.equal(ProfileRules.buyRacket(profile, racketId), { ok = true }, racketId)
			end
			ProfileRules.useRacket(profile, racketId)
			local previous = 1
			for _, tierId in BeetleData.tierOrder do
				local chance = Spawn.catchChance(tierId, profile.activeRacket, 0)
				assert(
					chance >= BeetleData.tiers[tierId].catchChance - 1e-9,
					`{tierId} with {racketId} must not be worse`
				)
				assert(chance < previous, `{tierId} with {racketId} must be harder than the tier before`)
				previous = chance
			end
		end
		Check.equal(profile.coins, 0)
	end,

	["BR6.2 skin.use takes no decoration, and an empty id goes back to the plain net"] = function()
		local profile = homeProfile(0)
		profile.ownedCosmetics.lantern = true
		profile.activeRacketSkin = "gold"
		Check.rejects(profile, "notOwner", function(target)
			return ProfileRules.useSkin(target, "lantern")
		end, "a decoration as a skin")
		Check.equal(ProfileRules.useSkin(profile, nil), { ok = true })
		Check.equal(profile.activeRacketSkin, nil)
	end,

	["BR6.3 a decoration is in one place at most, and the one it replaces is unplaced"] = function()
		local profile = homeProfile(0)
		profile.ownedCosmetics = { lantern = true, bench = true }
		Check.equal(ProfileRules.placeDecor(profile, 1, "lantern"), { ok = true })
		Check.equal(ProfileRules.placeDecor(profile, 8, "lantern"), { ok = true })
		Check.equal(profile.decorSlots, { ["8"] = "lantern" })
		Check.equal(ProfileRules.placeDecor(profile, 8, "bench"), { ok = true })
		Check.equal(profile.decorSlots, { ["8"] = "bench" })
	end,

	["BR6.4 clearing a place keeps the decoration, and an empty place stays empty"] = function()
		local profile = homeProfile(0)
		profile.ownedCosmetics = { lantern = true }
		ProfileRules.placeDecor(profile, 3, "lantern")
		Check.equal(ProfileRules.clearDecor(profile, 3), { ok = true })
		Check.equal(profile.decorSlots, {})
		Check.equal(profile.ownedCosmetics, { lantern = true })
		Check.equal(ProfileRules.clearDecor(profile, 3), { ok = true })
		Check.equal(profile.decorSlots, {})
	end,

	["ownsCosmetic answers from the coins bought, for the server and the client copy"] = function()
		local profile = homeProfile(0)
		profile.ownedCosmetics.lantern = true
		Check.equal(ProfileRules.ownsCosmetic(profile, "lantern"), true)
		Check.equal(ProfileRules.ownsCosmetic(profile, "bench"), false)
		Check.equal(ProfileRules.ownsCosmetic(profile, "dragon"), false)
		Check.equal(ProfileRules.ownsCosmetic(ProfileRules.toClient(profile), "lantern"), true)
	end,

	["BeetleData holds the capacities and cannot be changed"] = function()
		Check.equal(BeetleData.bagCapacity, { base = 30, withPass = 80 })
		Check.equal(BeetleData.shelfCount, { base = 6, withPass = 12 })
		assert(BeetleData.rackets[BeetleData.startingRacketId], "the starting racket must exist")
		Check.throws(function()
			(BeetleData.rackets :: any).wood.catchBonus = 1
		end, "changing a racket")
	end,

	["a quest counts its own event up to the target, pays once and moves on"] = function()
		local profile = ProfileRules.newProfile()
		Check.rejects(profile, "notFinished", function(target)
			return ProfileRules.claimQuest(target)
		end, "before any catch")
		for _ = 1, 5 do
			ProfileRules.addBeetle(profile, "ladybird")
		end
		Check.equal(profile.quest, { index = 1, progress = 3 })
		Check.equal(ProfileRules.claimQuest(profile), { ok = true, value = 100 })
		Check.equal(profile.coins, 100)
		Check.equal(profile.quest, { index = 2, progress = 0 })
		ProfileRules.addBeetle(profile, "ladybird")
		Check.equal(profile.quest.progress, 0, "a catch does not feed")
	end,

	["the last quest is followed by the first"] = function()
		local profile = ProfileRules.newProfile()
		local last = #BeetleData.quests
		profile.quest = { index = last, progress = BeetleData.quests[last].target }
		ProfileRules.claimQuest(profile)
		Check.equal(profile.quest, { index = 1, progress = 0 })
	end,

	["an item stands in one slot, and a fresh catch takes the first free one"] = function()
		local profile = ProfileRules.newProfile()
		ProfileRules.addBeetle(profile, "stag", 1.25)
		Check.equal(profile.beetles.b1.weight, 1.25)
		ProfileRules.setSlot(profile, 2, "wood")
		ProfileRules.autoSlot(profile, "b1")
		Check.equal(profile.hotbar, { "b1", "wood", "", "" })
		ProfileRules.setSlot(profile, 3, "b1")
		Check.equal(profile.hotbar, { "", "wood", "b1", "" })
		profile.beetles.b1 = nil
		ProfileRules.addBeetle(profile, "dung")
		ProfileRules.autoSlot(profile, "b2")
		ProfileRules.addBeetle(profile, "dung")
		ProfileRules.autoSlot(profile, "b3")
		Check.equal(profile.hotbar, { "b2", "wood", "b3", "" }, "the slot of a gone beetle is free again")
	end,

	["a favourite cannot be let go until it is unmarked"] = function()
		local profile = ProfileRules.newProfile()
		ProfileRules.addBeetle(profile, "stag")
		ProfileRules.setFavorite(profile, "b1", true)
		Check.rejects(profile, "favorite", function(target)
			return ProfileRules.release(target, "b1")
		end, "release")
		ProfileRules.setFavorite(profile, "b1", false)
		assert(ProfileRules.release(profile, "b1").ok, "unmarked beetle")
	end,

	["the journal remembers what was seen and counts what was caught"] = function()
		local profile = ProfileRules.newProfile()
		Check.equal(ProfileRules.sawSpecies(profile, "stag"), { ok = true, value = true })
		Check.equal(profile.journal, { stag = 0 })
		ProfileRules.addBeetle(profile, "stag")
		ProfileRules.addBeetle(profile, "stag")
		Check.equal(ProfileRules.sawSpecies(profile, "stag"), { ok = true, value = false })
		Check.equal(profile.journal, { stag = 2 })
	end,
}
