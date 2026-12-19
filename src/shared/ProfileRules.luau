--!strict
-- The only functions that create or change a profile. Each one checks everything before it
-- changes anything, so a rejected operation leaves the profile exactly as it was.

local BeetleData = require("./BeetleData")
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
function ProfileRules.addBeetle(profile: Types.Profile, speciesId: string): Types.Result<string>
	if not speciesId or not BeetleData.species[speciesId] then
		return { ok = false, reason = "notFound" }
	end
	local used, capacity = ProfileRules.bagUsage(profile)
	if used >= capacity then
		return { ok = false, reason = "bagFull" }
	end
	local beetleId = `b{profile.nextBeetleNumber}`
	profile.nextBeetleNumber += 1
	profile.beetles[beetleId] = { speciesId = speciesId, level = 1, xp = 0 }
	return { ok = true, value = beetleId }
end

return ProfileRules
