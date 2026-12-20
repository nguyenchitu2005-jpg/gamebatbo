--!strict
-- Moving beetles between two players. Everything is checked before anything changes, on both sides.

local ProfileRules = require("./ProfileRules")
local Types = require("./Types")

local Trade = {}

Trade.MAX_OFFER = 4

local function check(profile: Types.Profile, offer: { string }, locked: string?): Types.Reason?
	if #offer > Trade.MAX_OFFER then
		return "badRequest"
	end
	local seen: { [string]: boolean } = {}
	for _, beetleId in offer do
		local beetle = profile.beetles[beetleId]
		if seen[beetleId] then
			return "badRequest"
		elseif not beetle or beetle.shelf ~= nil then
			return "notFound" -- a beetle on a shelf is not for trade
		elseif beetle.favorite then
			return "favorite"
		elseif beetleId == locked then
			return "busy"
		end
		seen[beetleId] = true
	end
	return nil
end

local function take(profile: Types.Profile, offer: { string }): { Types.Beetle }
	local taken = {}
	for _, beetleId in offer do
		table.insert(taken, profile.beetles[beetleId])
		profile.beetles[beetleId] = nil
	end
	return taken
end

-- A received beetle keeps its species, level and experience, under a number of the new owner. It is not
-- a catch, so it counts for no quest.
local function give(profile: Types.Profile, beetles: { Types.Beetle })
	for _, beetle in beetles do
		profile.beetles[`b{profile.nextBeetleNumber}`] =
			{ speciesId = beetle.speciesId, level = beetle.level, xp = beetle.xp, weight = beetle.weight }
		profile.nextBeetleNumber += 1
	end
end

-- One side may offer nothing: that is a gift.
function Trade.apply(
	a: Types.Profile,
	b: Types.Profile,
	fromA: { string },
	fromB: { string },
	lockedA: string?,
	lockedB: string?
): Types.Result<nil>
	if #fromA == 0 and #fromB == 0 then
		return { ok = false, reason = "badRequest" }
	end
	local reason = check(a, fromA, lockedA) or check(b, fromB, lockedB)
	if reason then
		return { ok = false, reason = reason }
	end
	local usedA, capacityA = ProfileRules.bagUsage(a)
	local usedB, capacityB = ProfileRules.bagUsage(b)
	if usedA - #fromA + #fromB > capacityA or usedB - #fromB + #fromA > capacityB then
		return { ok = false, reason = "bagFull" }
	end
	local outOfA, outOfB = take(a, fromA), take(b, fromB)
	give(a, outOfB)
	give(b, outOfA)
	return { ok = true }
end

return Trade
