--!strict

local Check = require("./Check")
local Requests = require("../src/shared/Requests")

local SAMPLE_FIELDS: { [string]: Requests.FieldType } = {
	beetleId = "string",
	shelf = "number",
	accept = "boolean",
}

local function samplePayload(): any
	return { beetleId = "7", shelf = 2, accept = true }
end

-- How many of `count` requests sent at `now` get through.
local function countAdmitted(limiter: Requests.Limiter, name: any, count: number, now: number): number
	local admitted = 0
	for _ = 1, count do
		if Requests.reject(limiter, name, nil, now) == nil then
			admitted += 1
		end
	end
	return admitted
end

return {
	["the U1 requests carry no content and have the agreed limits"] = function()
		Check.equal(Requests.rules["profile.get"], { fields = {}, perSecond = 2 })
		Check.equal(Requests.rules["profile.retry"], { fields = {}, perSecond = 1 })
	end,

	["BR3.5 a swing names one wild beetle and nothing else"] = function()
		Check.equal(Requests.rules["catch.swing"], { fields = { wildId = "string" }, perSecond = 5 })
		Check.equal(Requests.reject(Requests.newLimiter(), "catch.swing", { wildId = "w1" }, 0), nil)
		-- What a changed client might add: a place, a time, a speed, another player.
		for _, extra in { "position", "at", "speed", "userId" } do
			local payload = { wildId = "w1", [extra] = 1 }
			Check.equal(Requests.reject(Requests.newLimiter(), "catch.swing", payload, 0), "badRequest", extra)
		end
		for _, payload in { {}, { wildId = 1 }, { wildId = {} }, "w1" } :: { any } do
			Check.equal(Requests.reject(Requests.newLimiter(), "catch.swing", payload, 0), "badRequest")
		end
	end,

	["BR3.5 100 swings in a second get through 5 times"] = function()
		local limiter = Requests.newLimiter()
		local admitted = 0
		for index = 0, 99 do
			if not Requests.reject(limiter, "catch.swing", { wildId = "w1" }, index / 100) then
				admitted += 1
			end
		end
		Check.equal(admitted, 5)
	end,

	["the U3 requests have the agreed content and limits"] = function()
		local expected: { [string]: Requests.Rule } = {
			["home.goTo"] = { fields = {}, perSecond = 1 },
			["shelf.place"] = { fields = { beetleId = "string", shelf = "number" }, perSecond = 5 },
			["shelf.store"] = { fields = { beetleId = "string" }, perSecond = 5 },
			["beetle.feed"] = { fields = { beetleId = "string", foodId = "string" }, perSecond = 5 },
			["beetle.release"] = { fields = { beetleId = "string" }, perSecond = 5 },
			["coins.buy"] = { fields = { kind = "string", itemId = "string" }, perSecond = 5 },
			["racket.use"] = { fields = { itemId = "string" }, perSecond = 5 },
			["skin.use"] = { fields = { itemId = "string?" }, perSecond = 5 },
			["decor.place"] = { fields = { slot = "number", cosmeticId = "string" }, perSecond = 5 },
			["decor.clear"] = { fields = { slot = "number" }, perSecond = 5 },
		}
		for name, rule in expected do
			Check.equal(Requests.rules[name], rule, name)
		end
	end,

	["BR2.5 no U3 request can name a player, a home, a price, an amount or a level"] = function()
		local payloads: { [string]: any } = {
			["shelf.place"] = { beetleId = "b1", shelf = 1 },
			["beetle.feed"] = { beetleId = "b1", foodId = "small" },
			["coins.buy"] = { kind = "racket", itemId = "iron" },
			["decor.place"] = { slot = 1, cosmeticId = "lantern" },
		}
		for name, payload in payloads do
			Check.equal(Requests.reject(Requests.newLimiter(), name, payload, 0), nil, name)
			for _, extra in { "userId", "homeNumber", "price", "coins", "amount", "level" } do
				local changed = table.clone(payload)
				changed[extra] = 1
				Check.equal(
					Requests.reject(Requests.newLimiter(), name, changed, 0),
					"badRequest",
					`{name} with {extra}`
				)
			end
		end
	end,

	["BR6.2 skin.use may leave its item out, but not send another type"] = function()
		Check.equal(Requests.reject(Requests.newLimiter(), "skin.use", {}, 0), nil)
		Check.equal(Requests.reject(Requests.newLimiter(), "skin.use", { itemId = "gold" }, 0), nil)
		Check.equal(Requests.reject(Requests.newLimiter(), "skin.use", { itemId = 5 }, 0), "badRequest")
		Check.equal(Requests.reject(Requests.newLimiter(), "skin.use", nil, 0), "badRequest")
	end,

	["NFR4 going home is allowed once a second"] = function()
		local limiter = Requests.newLimiter()
		Check.equal(countAdmitted(limiter, "home.goTo", 10, 0), 1)
	end,

	["the U4 requests have the agreed content and limits"] = function()
		local expected: { [string]: Requests.Rule } = {
			["duel.players"] = { fields = {}, perSecond = 1 },
			["duel.invite"] = { fields = { toUserId = "number" }, perSecond = 1 },
			["duel.cancel"] = { fields = { inviteId = "string" }, perSecond = 2 },
			["duel.answer"] = { fields = { inviteId = "string", accept = "boolean" }, perSecond = 2 },
			["duel.pick"] = { fields = { duelId = "string", beetleId = "string" }, perSecond = 2 },
			["duel.move"] = { fields = { duelId = "string", turn = "number", move = "string" }, perSecond = 5 },
			["duel.leave"] = { fields = { duelId = "string" }, perSecond = 2 },
			["duel.closeResult"] = { fields = { duelId = "string" }, perSecond = 2 },
			["duel.state"] = { fields = {}, perSecond = 1 },
		}
		for name, rule in expected do
			Check.equal(Requests.rules[name], rule, name)
		end
	end,

	["BR3.3 US7.1 no duel request can carry a result, a reward or the sender"] = function()
		local payload = { duelId = "d", turn = 1, move = "ram" }
		Check.equal(Requests.reject(Requests.newLimiter(), "duel.move", payload, 0), nil)
		for _, extra in { "userId", "damage", "health", "stamina", "coins", "outcome" } do
			local changed: { [string]: any } = table.clone(payload)
			changed[extra] = 1
			Check.equal(Requests.reject(Requests.newLimiter(), "duel.move", changed, 0), "badRequest", extra)
		end
		local answer = { inviteId = "i", accept = "yes" }
		Check.equal(Requests.reject(Requests.newLimiter(), "duel.answer", answer, 0), "badRequest")
	end,

	["BR1.2 shop.status carries nothing and shop.buy names one product only"] = function()
		Check.equal(Requests.rules["shop.status"], { fields = {}, perSecond = 1 })
		Check.equal(Requests.rules["shop.buy"], { fields = { productKey = "string" }, perSecond = 1 })
		Check.equal(Requests.reject(Requests.newLimiter(), "shop.buy", { productKey = "luck30" }, 0), nil)
		-- What a changed client might add: a price, a time, an id, a buyer, a claim of having paid.
		for _, extra in { "price", "seconds", "productId", "userId", "purchased" } do
			local payload = { productKey = "luck30", [extra] = 1 }
			Check.equal(Requests.reject(Requests.newLimiter(), "shop.buy", payload, 0), "badRequest", extra)
		end
		Check.equal(Requests.reject(Requests.newLimiter(), "shop.buy", { productKey = 5 }, 0), "badRequest")
		Check.equal(countAdmitted(Requests.newLimiter(), "shop.status", 5, 0), 1)
	end,

	["BR1.2 hint.seen takes one of the six keys and nothing else"] = function()
		Check.equal(Requests.rules["hint.seen"], { fields = { hintKey = "hintKey" }, perSecond = 5 })
		for _, key in { "forest", "beetle", "home", "feed", "duel", "shop" } do
			Check.equal(Requests.reject(Requests.newLimiter(), "hint.seen", { hintKey = key }, 0), nil, key)
		end
		for _, payload in { {}, { hintKey = "other" }, { hintKey = 1 }, { hintKey = "forest", userId = 1 } } :: { any } do
			Check.equal(Requests.reject(Requests.newLimiter(), "hint.seen", payload, 0), "badRequest")
		end
	end,

	["the U1 test request is gone"] = function()
		Check.equal(Requests.reject(Requests.newLimiter(), "test.add", nil, 0), "badRequest")
	end,

	["BR3.1 a registered request without content passes"] = function()
		Check.equal(Requests.reject(Requests.newLimiter(), "profile.get", nil, 0), nil)
		Check.equal(Requests.reject(Requests.newLimiter(), "profile.get", {}, 0), nil)
	end,

	["BR3.1 unknown names are rejected"] = function()
		for _, name in { "coins.give", "", 5, {}, false } :: { any } do
			Check.equal(Requests.reject(Requests.newLimiter(), name, nil, 0), "badRequest")
		end
		Check.equal(Requests.reject(Requests.newLimiter(), nil, nil, 0), "badRequest")
	end,

	["BR3.1 BR3.3 extra content is rejected, a sender id included"] = function()
		for _, payload in { { userId = 1 }, { 1 }, "text", 5, true } :: { any } do
			Check.equal(Requests.reject(Requests.newLimiter(), "profile.get", payload, 0), "badRequest")
		end
	end,

	["BR3.1 content must match the fields exactly"] = function()
		assert(Requests.matchesFields(SAMPLE_FIELDS, samplePayload()), "the sample must be valid")
		assert(not Requests.matchesFields(SAMPLE_FIELDS, nil), "no content")

		local changes: { [string]: (payload: any) -> () } = {
			missing = function(payload)
				payload.shelf = nil
			end,
			extra = function(payload)
				payload.userId = 1
			end,
			wrongType = function(payload)
				payload.shelf = "2"
			end,
			table = function(payload)
				payload.beetleId = {}
			end,
			infinite = function(payload)
				payload.shelf = math.huge
			end,
			negativeInfinite = function(payload)
				payload.shelf = -math.huge
			end,
			notANumber = function(payload)
				payload.shelf = 0 / 0
			end,
			brokenText = function(payload)
				payload.beetleId = "\xff"
			end,
		}
		for name, change in changes do
			local payload = samplePayload()
			change(payload)
			assert(not Requests.matchesFields(SAMPLE_FIELDS, payload), `{name} must be rejected`)
		end
	end,

	["BR3.1 text may have 100 characters, counted as characters"] = function()
		local payload = samplePayload()
		payload.beetleId = string.rep("ệ", 100)
		assert(Requests.matchesFields(SAMPLE_FIELDS, payload), "100 characters must pass")
		payload.beetleId = string.rep("ệ", 101)
		assert(not Requests.matchesFields(SAMPLE_FIELDS, payload), "101 characters must be rejected")
	end,

	["BR3.2 100 requests in a second get through only up to the limit"] = function()
		local limiter = Requests.newLimiter()
		local admitted = 0
		for index = 0, 99 do
			admitted += countAdmitted(limiter, "profile.get", 1, index / 100)
		end
		Check.equal(admitted, 2)
		Check.equal(Requests.reject(limiter, "profile.get", nil, 0.995), "tooFast")
	end,

	["BR3.2 the limit frees up after one quiet second"] = function()
		local limiter = Requests.newLimiter()
		Check.equal(countAdmitted(limiter, "profile.get", 2, 10), 2)
		Check.equal(countAdmitted(limiter, "profile.get", 1, 10.99), 0)
		Check.equal(countAdmitted(limiter, "profile.get", 1, 11), 1)
	end,

	["BR3.2 each request type has its own count"] = function()
		local limiter = Requests.newLimiter()
		Check.equal(countAdmitted(limiter, "profile.get", 10, 0), 2)
		Check.equal(countAdmitted(limiter, "profile.retry", 10, 0), 1)
	end,

	["BR3.2 the shared limit comes before the name, so junk is stopped too"] = function()
		local limiter = Requests.newLimiter()
		for _ = 1, 30 do
			Check.equal(Requests.reject(limiter, "junk", nil, 0), "badRequest")
		end
		Check.equal(Requests.reject(limiter, "junk", nil, 0), "tooFast")
		Check.equal(Requests.reject(limiter, "profile.get", nil, 0.5), "tooFast")
	end,

	["BR3.2 badly formed requests use up the request's own limit"] = function()
		local limiter = Requests.newLimiter()
		for _ = 1, 2 do
			Check.equal(Requests.reject(limiter, "profile.get", { amount = 1000 }, 0), "badRequest")
		end
		Check.equal(Requests.reject(limiter, "profile.get", nil, 0), "tooFast")
	end,

	["BR3.2 one player's flood does not touch another player"] = function()
		local flooder, other = Requests.newLimiter(), Requests.newLimiter()
		countAdmitted(flooder, "profile.get", 1000, 0)
		Check.equal(Requests.reject(other, "profile.get", nil, 0), nil)
	end,
}
