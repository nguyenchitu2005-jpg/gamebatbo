local Check = require("./Check")
local ProfileRules = require("../src/shared/ProfileRules")
local Trade = require("../src/shared/Trade")

local function with(...: string)
	local profile = ProfileRules.newProfile()
	for _, speciesId in { ... } do
		ProfileRules.addBeetle(profile, speciesId)
	end
	return profile
end

local function refused(a, b, fromA, fromB, reason: string, lockedA: string?)
	local beforeA, beforeB = Check.copy(a), Check.copy(b)
	Check.equal(Trade.apply(a, b, fromA, fromB, lockedA), { ok = false, reason = reason })
	Check.equal(a, beforeA)
	Check.equal(b, beforeB)
end

return {
	["a gift moves the beetle with its level under the receiver's next number"] = function()
		local a, b = with("stag", "dung"), with("ladybird")
		a.beetles.b1.level, a.beetles.b1.xp = 4, 7
		local quest = Check.copy(b.quest)
		Check.equal(Trade.apply(a, b, { "b1" }, {}), { ok = true })
		Check.equal(a.beetles, { b2 = { speciesId = "dung", level = 1, xp = 0 } })
		Check.equal(b.beetles.b2, { speciesId = "stag", level = 4, xp = 7 })
		Check.equal(b.nextBeetleNumber, 3)
		Check.equal(b.quest, quest, "a gift is not a catch")
	end,

	["a swap moves both offers at once"] = function()
		local a, b = with("stag"), with("ladybird")
		Check.equal(Trade.apply(a, b, { "b1" }, { "b1" }), { ok = true })
		Check.equal(a.beetles, { b2 = { speciesId = "ladybird", level = 1, xp = 0 } })
		Check.equal(b.beetles, { b2 = { speciesId = "stag", level = 1, xp = 0 } })
	end,

	["nothing moves when any part of the trade is wrong"] = function()
		local a, b = with("stag"), with("ladybird")
		refused(a, b, {}, {}, "badRequest")
		refused(a, b, { "b1", "b1" }, {}, "badRequest")
		refused(a, b, { "b1" }, { "b9" }, "notFound")
		refused(a, b, { "b1" }, {}, "busy", "b1")
		a.beetles.b1.shelf = 1
		refused(a, b, { "b1" }, {}, "notFound")
	end,

	["a full bag cannot receive, but can swap"] = function()
		local a, b = with("stag"), ProfileRules.newProfile()
		for _ = 1, 30 do
			ProfileRules.addBeetle(b, "ladybird")
		end
		refused(a, b, { "b1" }, {}, "bagFull")
		Check.equal(Trade.apply(a, b, { "b1" }, { "b1" }), { ok = true })
	end,
}
