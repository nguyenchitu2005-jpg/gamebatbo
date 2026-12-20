--!strict
-- The only functions that create or change a profile. Each one checks everything before it
-- changes anything, so a rejected operation leaves the profile exactly as it was.

local BeetleData = require("./BeetleData")
local Progression = require("./Progression")
local Types = require("./Types")
local frozenCopy = require("./FrozenCopy")

local SCHEMA_VERSION = 1

local ProfileRules = {}

function ProfileRules.newProfile(): Types.Profile
	return {
		schemaVersion = SCHEMA_VERSION,
		coins = 0,
		coinRemainder = 0,
		beetles = {},
		nextBeetleNumber = 1,
		ownedRackets = { [BeetleData.startingRacketId] = true },
		activeRacket = BeetleData.startingRacketId,
		ownedCosmetics = {},
		activeRacketSkin = nil,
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
	}
end

-- Adds missing fields to `raw` in place. Existing values and unknown fields stay, and a newer
-- schema version is never lowered, so an older build can open a newer profile.
function ProfileRules.upgrade(raw: { [string]: any }): Types.Profile
	for field, default in ProfileRules.newProfile() :: any do
		if raw[field] == nil then
			raw[field] = default
		end
	end
	raw.schemaVersion = math.max(raw.schemaVersion, SCHEMA_VERSION)
	return raw :: any
end

function ProfileRules.toClient(profile: Types.Profile): Types.ClientProfile
	return frozenCopy({
		coins = profile.coins,
		beetles = profile.beetles,
		ownedRackets = profile.ownedRackets,
		activeRacket = profile.activeRacket,
		ownedCosmetics = profile.ownedCosmetics,
		activeRacketSkin = profile.activeRacketSkin,
		decorSlots = profile.decorSlots,
		ownedPasses = profile.ownedPasses,
		luckSecondsLeft = profile.luckSecondsLeft,
		seenHints = profile.seenHints,
		quest = profile.quest,
		hotbar = profile.hotbar,
		journal = profile.journal,
	})
end

-- `% 1 == 0` is false for fractions, infinity and NaN.
local function isPositiveInteger(amount: unknown): boolean
	return type(amount) == "number" and amount > 0 and amount % 1 == 0
end

-- Returns the new coin total, which stops at the maximum.
function ProfileRules.addCoins(profile: Types.Profile, amount: number): Types.Result<number>
	if not isPositiveInteger(amount) then
		return { ok = false, reason = "badRequest" }
	end
	profile.coins = math.min(profile.coins + amount, BeetleData.maxCoins)
	return { ok = true, value = profile.coins }
end

-- Returns the new coin total.
function ProfileRules.spendCoins(profile: Types.Profile, amount: number): Types.Result<number>
	if not isPositiveInteger(amount) then
		return { ok = false, reason = "badRequest" }
	end
	if amount > profile.coins then
		return { ok = false, reason = "notEnoughCoins" }
	end
	profile.coins -= amount
	return { ok = true, value = profile.coins }
end

-- How many beetles are in the bag and how many fit. Beetles on a shelf do not count. Takes the server's
-- profile or the client's copy.
function ProfileRules.bagUsage(
	profile: { beetles: { [string]: Types.Beetle }, ownedPasses: { [string]: boolean } }
): (number, number)
	local used = 0
	for _, beetle in profile.beetles do
		if beetle.shelf == nil then
			used += 1
		end
	end
	local capacity = BeetleData.bagCapacity
	return used, if profile.ownedPasses.extraSpace then capacity.withPass else capacity.base
end

-- Puts a newly caught beetle in the bag and returns its beetleId.
-- The quest the profile is on. An index past the list, from a newer version, starts over.
function ProfileRules.currentQuest(profile: Types.Profile | Types.ClientProfile): BeetleData.Quest
	return BeetleData.quests[profile.quest.index] or BeetleData.quests[1]
end

local function countForQuest(profile: Types.Profile, event: string)
	local quest = ProfileRules.currentQuest(profile)
	if quest.event == event then
		profile.quest.progress = math.min(profile.quest.progress + 1, quest.target)
	end
end

-- The player has come close to one of this species. Returns whether it is new to the journal.
function ProfileRules.sawSpecies(profile: Types.Profile, speciesId: string): Types.Result<boolean>
	if profile.journal[speciesId] or not BeetleData.species[speciesId] then
		return { ok = true, value = false }
	end
	local journal = table.clone(profile.journal)
	journal[speciesId] = 0
	profile.journal = journal
	return { ok = true, value = true }
end

-- A favourite cannot be let go or traded away by mistake.
function ProfileRules.setFavorite(profile: Types.Profile, beetleId: string, isFavorite: boolean): Types.Result<nil>
	local beetle = profile.beetles[beetleId]
	if not beetle then
		return { ok = false, reason = "notFound" }
	end
	beetle.favorite = if isFavorite then true else nil
	return { ok = true }
end

-- Puts a racket or a beetle of the player into a slot, or empties it with "". An item is in one slot only.
function ProfileRules.setSlot(profile: Types.Profile, slot: number, item: string): Types.Result<nil>
	if slot % 1 ~= 0 or slot < 1 or slot > BeetleData.hotbarSlots then
		return { ok = false, reason = "badRequest" }
	end
	if item ~= "" and not profile.beetles[item] and not profile.ownedRackets[item] then
		return { ok = false, reason = "notFound" }
	end
	-- A new table, so the client copy taken before this keeps the old one.
	local slots = table.clone(profile.hotbar)
	for index = 1, BeetleData.hotbarSlots do
		if item ~= "" and slots[index] == item then
			slots[index] = ""
		end
	end
	slots[slot] = item
	profile.hotbar = slots
	return { ok = true }
end

-- A fresh catch takes the first free slot, if there is one. A slot whose beetle is gone is free.
function ProfileRules.autoSlot(profile: Types.Profile, beetleId: string): Types.Result<nil>
	for slot = 1, BeetleData.hotbarSlots do
		local item = profile.hotbar[slot]
		if item == "" or (not profile.beetles[item] and not profile.ownedRackets[item]) then
			return ProfileRules.setSlot(profile, slot, beetleId)
		end
	end
	return { ok = true }
end

-- Pays the finished quest and moves on to the next one. Returns the coins paid.
function ProfileRules.claimQuest(profile: Types.Profile): Types.Result<number>
	local quest = ProfileRules.currentQuest(profile)
	if profile.quest.progress < quest.target then
		return { ok = false, reason = "notFinished" }
	end
	ProfileRules.addCoins(profile, quest.coins)
	-- A new table, so the client copy taken before this keeps the old one.
	profile.quest = { index = profile.quest.index % #BeetleData.quests + 1, progress = 0 }
	return { ok = true, value = quest.coins }
end

function ProfileRules.addBeetle(profile: Types.Profile, speciesId: string, weight: number?): Types.Result<string>
	if not speciesId or not BeetleData.species[speciesId] then
		return { ok = false, reason = "notFound" }
	end
	local used, capacity = ProfileRules.bagUsage(profile)
	if used >= capacity then
		return { ok = false, reason = "bagFull" }
	end
	local beetleId = `b{profile.nextBeetleNumber}`
	profile.nextBeetleNumber += 1
	profile.beetles[beetleId] = { speciesId = speciesId, level = 1, xp = 0, weight = weight }
	-- A new table, so the client copy taken before this keeps the old one.
	local journal = table.clone(profile.journal)
	journal[speciesId] = (journal[speciesId] or 0) + 1
	profile.journal = journal
	countForQuest(profile, "catch")
	if BeetleData.tiers[BeetleData.species[speciesId].tierId].stars >= 3 then
		countForQuest(profile, "catchRare")
	end
	return { ok = true, value = beetleId }
end

-- How many shelves hold a beetle and how many there are. Takes the server's profile or the client's copy.
function ProfileRules.shelfUsage(
	profile: { beetles: { [string]: Types.Beetle }, ownedPasses: { [string]: boolean } }
): (number, number)
	local used = 0
	for _, beetle in profile.beetles do
		if beetle.shelf ~= nil then
			used += 1
		end
	end
	local count = BeetleData.shelfCount
	return used, if profile.ownedPasses.extraSpace then count.withPass else count.base
end

-- `lockedBeetleId` is the beetle the player has in a duel right now, from PlayerData.activityOf (BR5.3).
function ProfileRules.placeBeetle(
	profile: Types.Profile,
	beetleId: string,
	shelf: number,
	lockedBeetleId: string?
): Types.Result<nil>
	local beetle = profile.beetles[beetleId]
	if not beetle then
		return { ok = false, reason = "notFound" }
	end
	local _, shelfCount = ProfileRules.shelfUsage(profile)
	if not isPositiveInteger(shelf) or shelf > shelfCount then
		return { ok = false, reason = "noSuchShelf" }
	end
	local otherId: string? = nil
	for id, candidate in profile.beetles do
		if candidate.shelf == shelf then
			otherId = id
		end
	end
	if beetleId == lockedBeetleId or (otherId ~= nil and otherId == lockedBeetleId) then
		return { ok = false, reason = "busy" }
	end
	-- The beetle on the target shelf takes the place this one leaves, the bag included (BR2.2).
	if otherId then
		profile.beetles[otherId].shelf = beetle.shelf
	end
	beetle.shelf = shelf
	return { ok = true }
end

function ProfileRules.storeBeetle(profile: Types.Profile, beetleId: string, lockedBeetleId: string?): Types.Result<nil>
	local beetle = profile.beetles[beetleId]
	if not beetle then
		return { ok = false, reason = "notFound" }
	end
	if beetleId == lockedBeetleId then
		return { ok = false, reason = "busy" }
	end
	if beetle.shelf == nil then
		return { ok = true }
	end
	local used, capacity = ProfileRules.bagUsage(profile)
	if used >= capacity then
		return { ok = false, reason = "bagFull" }
	end
	beetle.shelf = nil
	return { ok = true }
end

-- Returns the new level. The checks come in the order of BR4.2.
function ProfileRules.feed(
	profile: Types.Profile,
	beetleId: string,
	foodId: string,
	lockedBeetleId: string?
): Types.Result<number>
	local beetle = profile.beetles[beetleId]
	local food = BeetleData.foods[foodId]
	if not beetle or not food then
		return { ok = false, reason = "notFound" }
	end
	if beetleId == lockedBeetleId then
		return { ok = false, reason = "busy" }
	end
	if not Progression.xpToNext(beetle.level) then
		return { ok = false, reason = "maxLevel" }
	end
	local spent = ProfileRules.spendCoins(profile, food.coinPrice)
	if not spent.ok then
		return spent
	end
	local gained = Progression.gainedXp(food.xp, profile.ownedPasses.doubleXp == true)
	beetle.level, beetle.xp = Progression.addXp(beetle.level, beetle.xp, gained)
	countForQuest(profile, "feed")
	return { ok = true, value = beetle.level }
end

-- Lets a beetle from the bag go and returns the coins paid for it (BR5.1). A species this version does
-- not know is never deleted.
function ProfileRules.release(profile: Types.Profile, beetleId: string, lockedBeetleId: string?): Types.Result<number>
	local beetle = profile.beetles[beetleId]
	if not beetle or not BeetleData.species[beetle.speciesId] then
		return { ok = false, reason = "notFound" }
	end
	if beetleId == lockedBeetleId then
		return { ok = false, reason = "busy" }
	end
	if beetle.shelf ~= nil then
		return { ok = false, reason = "shelfTaken" }
	end
	if beetle.favorite then
		return { ok = false, reason = "favorite" }
	end
	local coins = Progression.releaseCoins(beetle)
	profile.beetles[beetleId] = nil
	if coins > 0 then
		ProfileRules.addCoins(profile, coins)
	end
	return { ok = true, value = coins }
end

-- True when the player has the cosmetic: bought for coins, or through its Robux pass. Takes the server's
-- profile or the client's copy.
function ProfileRules.ownsCosmetic(
	profile: { ownedCosmetics: { [string]: boolean }, ownedPasses: { [string]: boolean } },
	cosmeticId: string
): boolean
	if profile.ownedCosmetics[cosmeticId] then
		return true
	end
	local cosmetic = BeetleData.cosmetics[cosmeticId]
	return cosmetic ~= nil and cosmetic.productKey ~= nil and profile.ownedPasses[cosmetic.productKey] == true
end

-- What buying an item for coins checks, in the order of BR6.1. Items sold only for Robux are not found.
local function buyForCoins(profile: Types.Profile, coinPrice: number?, isOwned: boolean): Types.Result<nil>
	if not coinPrice then
		return { ok = false, reason = "notFound" }
	end
	if isOwned then
		return { ok = false, reason = "alreadyOwned" }
	end
	local spent = ProfileRules.spendCoins(profile, coinPrice)
	return if spent.ok then { ok = true } else spent
end

-- Buying does not switch to the new racket (BR6.2).
function ProfileRules.buyRacket(profile: Types.Profile, racketId: string): Types.Result<nil>
	local racket = BeetleData.rackets[racketId]
	local result = buyForCoins(profile, racket and racket.coinPrice, profile.ownedRackets[racketId] == true)
	if result.ok then
		profile.ownedRackets[racketId] = true
	end
	return result
end

function ProfileRules.buyCosmetic(profile: Types.Profile, cosmeticId: string): Types.Result<nil>
	local cosmetic = BeetleData.cosmetics[cosmeticId]
	local result = buyForCoins(profile, cosmetic and cosmetic.coinPrice, ProfileRules.ownsCosmetic(profile, cosmeticId))
	if result.ok then
		profile.ownedCosmetics[cosmeticId] = true
	end
	return result
end

function ProfileRules.useRacket(profile: Types.Profile, racketId: string): Types.Result<nil>
	if not profile.ownedRackets[racketId] then
		return { ok = false, reason = "notOwner" }
	end
	profile.activeRacket = racketId
	return { ok = true }
end

-- Nil goes back to the plain net. Only a racket skin the player has can be used (BR6.2).
function ProfileRules.useSkin(profile: Types.Profile, cosmeticId: string?): Types.Result<nil>
	if cosmeticId ~= nil then
		local cosmetic = BeetleData.cosmetics[cosmeticId]
		if not cosmetic or cosmetic.kind ~= "racketSkin" or not ProfileRules.ownsCosmetic(profile, cosmeticId) then
			return { ok = false, reason = "notOwner" }
		end
	end
	profile.activeRacketSkin = cosmeticId
	return { ok = true }
end

local function isDecorSlot(slot: unknown): boolean
	return isPositiveInteger(slot) and (slot :: number) <= BeetleData.decorSlotCount
end

-- A decoration already placed elsewhere moves here; the one that was here is no longer placed (BR6.3).
function ProfileRules.placeDecor(profile: Types.Profile, slot: number, cosmeticId: string): Types.Result<nil>
	if not isDecorSlot(slot) then
		return { ok = false, reason = "badRequest" }
	end
	local cosmetic = BeetleData.cosmetics[cosmeticId]
	if not cosmetic or cosmetic.kind ~= "decor" or not ProfileRules.ownsCosmetic(profile, cosmeticId) then
		return { ok = false, reason = "notOwner" }
	end
	for key, placedId in profile.decorSlots do
		if placedId == cosmeticId then
			profile.decorSlots[key] = nil
		end
	end
	profile.decorSlots[tostring(slot)] = cosmeticId
	return { ok = true }
end

-- The decoration stays owned (BR6.4).
function ProfileRules.clearDecor(profile: Types.Profile, slot: number): Types.Result<nil>
	if not isDecorSlot(slot) then
		return { ok = false, reason = "badRequest" }
	end
	profile.decorSlots[tostring(slot)] = nil
	return { ok = true }
end

export type DuelRewardInput = {
	duelId: string,
	opponentUserId: number,
	beetleId: string, -- the one that fought
	coins: number,
	xp: number, -- before the pass
	now: number, -- UTC seconds
}
export type DuelRewardGiven = { coins: number, xp: number, level: number, leveledUp: boolean }

-- Coins, experience and the record of a paid duel, all in one change (BR5.3). A duel already recorded
-- gives nothing. Nothing else of the profile is touched (BR5.4).
function ProfileRules.applyDuelReward(profile: Types.Profile, input: DuelRewardInput): Types.Result<DuelRewardGiven>
	local beetle = profile.beetles[input.beetleId]
	if not beetle then
		return { ok = false, reason = "notFound" }
	end
	local records, isPaid = {}, false
	for _, record in profile.rewardedDuels do
		if input.now - record.rewardedAt < BeetleData.duel.rewardWindowSeconds then
			table.insert(records, record)
			isPaid = isPaid or record.duelId == input.duelId
		end
	end
	profile.rewardedDuels = records

	local coins, xp, levelBefore = profile.coins, 0, beetle.level
	if not isPaid then
		table.insert(records, {
			duelId = input.duelId,
			opponentUserId = input.opponentUserId,
			rewardedAt = input.now,
		})
		if input.coins > 0 then
			ProfileRules.addCoins(profile, input.coins)
		end
		if Progression.xpToNext(beetle.level) then
			xp = Progression.gainedXp(input.xp, profile.ownedPasses.doubleXp == true)
			beetle.level, beetle.xp = Progression.addXp(beetle.level, beetle.xp, xp)
		end
	end
	return {
		ok = true,
		value = {
			coins = profile.coins - coins,
			xp = xp,
			level = beetle.level,
			leveledUp = beetle.level > levelBefore,
		},
	}
end

-- Pays the shelves for the seconds since the last tick and returns the whole coins added (BR3.1, BR3.2).
function ProfileRules.earnShelfCoins(profile: Types.Profile, seconds: number): number
	local shelved = {}
	for _, beetle in profile.beetles do
		if beetle.shelf ~= nil then
			table.insert(shelved, beetle)
		end
	end
	local paid = math.clamp(seconds, 0, BeetleData.shelfIncome.maxTickSeconds)
	local coins, remainder = Progression.shelfCoins(shelved, paid, profile.coinRemainder)
	profile.coinRemainder = remainder
	if coins > 0 then
		ProfileRules.addCoins(profile, coins)
	end
	return coins
end

-- Adds a paid honey once. False means this receipt was added before (BR2.2 of U5).
function ProfileRules.applyReceipt(
	profile: Types.Profile,
	record: Types.ReceiptRecord,
	grant: { kind: "luck", seconds: number }
): Types.Result<boolean>
	for _, existing in profile.receipts do
		if existing.purchaseId == record.purchaseId then
			return { ok = true, value = false }
		end
	end
	table.insert(profile.receipts, table.clone(record))
	while #profile.receipts > BeetleData.maxReceipts do
		table.remove(profile.receipts, 1)
	end
	profile.luckSecondsLeft = Progression.addLuck(profile.luckSecondsLeft, grant.seconds)
	return { ok = true, value = true }
end

-- A pass is never taken away again (BR3.3 of U5).
function ProfileRules.grantPass(profile: Types.Profile, productKey: string): Types.Result<nil>
	profile.ownedPasses[productKey] = true
	return { ok = true }
end

-- Adds `key` to a set of the profile. The value says whether it was new.
local function mark(set: { [string]: boolean }, key: string): Types.Result<boolean>
	local isNew = not set[key]
	set[key] = true
	return { ok = true, value = isNew }
end

-- `hintKey` was checked against BeetleData.hintKeys by Requests (BR1.2 of U6).
function ProfileRules.markHint(profile: Types.Profile, hintKey: string): Types.Result<boolean>
	return mark(profile.seenHints, hintKey)
end

function ProfileRules.markStep(profile: Types.Profile, step: string): Types.Result<boolean>
	return mark(profile.funnelSteps, step)
end

-- The first steps the profile shows as taken. A duel leaves no mark, so Duels records that one itself.
function ProfileRules.reachedSteps(profile: Types.Profile): { string }
	local steps = { "join" }
	if profile.nextBeetleNumber > 1 then
		table.insert(steps, "firstCatch")
	end
	if ProfileRules.shelfUsage(profile) > 0 then
		table.insert(steps, "firstShelve")
	end
	if next(profile.ownedPasses) ~= nil or #profile.receipts > 0 then
		table.insert(steps, "firstPurchase")
	end
	return steps
end

-- Takes the time of one tick off the honey and returns what is left (BR4.2 of U5).
function ProfileRules.useLuck(profile: Types.Profile, seconds: number): number
	local used = math.clamp(seconds, 0, BeetleData.shelfIncome.maxTickSeconds)
	profile.luckSecondsLeft = math.max(profile.luckSecondsLeft - used, 0)
	return profile.luckSecondsLeft
end

return ProfileRules
