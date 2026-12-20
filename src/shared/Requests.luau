--!strict
-- What a client may ask the server, and the checks every request passes before it is handled.
-- Each unit adds its own rows to `rules`.

local BeetleData = require("./BeetleData")
local Types = require("./Types")

-- "string?" may be left out; "hintKey" is one of BeetleData.hintKeys.
export type FieldType = "string" | "number" | "boolean" | "string?" | "hintKey"
export type Rule = { fields: { [string]: FieldType }, perSecond: number }

-- The times of the latest requests of one player, oldest first, at most as many as the limit.
export type Limiter = { shared: { number }, byName: { [string]: { number } } }

local SHARED_PER_SECOND = 30
local WINDOW_SECONDS = 1
local MAX_TEXT_LENGTH = 100

local Requests = {}

Requests.rules = {
	["profile.get"] = { fields = {}, perSecond = 2 },
	["profile.retry"] = { fields = {}, perSecond = 1 },
	["catch.swing"] = { fields = { wildId = "string" }, perSecond = 5 },
	-- Which of the own beetles is in the hand; none puts it away.
	["beetle.hold"] = { fields = { beetleId = "string?" }, perSecond = 5 },
	-- U3. None names another player or home, and none carries a price, an amount or a level (BR2.5).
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
	-- U4. None carries a result, damage or a reward; the server works those out.
	["duel.players"] = { fields = {}, perSecond = 1 },
	["duel.invite"] = { fields = { toUserId = "number" }, perSecond = 1 },
	["duel.cancel"] = { fields = { inviteId = "string" }, perSecond = 2 },
	["duel.answer"] = { fields = { inviteId = "string", accept = "boolean" }, perSecond = 2 },
	["duel.pick"] = { fields = { duelId = "string", beetleId = "string" }, perSecond = 2 },
	["duel.move"] = { fields = { duelId = "string", turn = "number", move = "string" }, perSecond = 5 },
	["duel.leave"] = { fields = { duelId = "string" }, perSecond = 2 },
	["duel.closeResult"] = { fields = { duelId = "string" }, perSecond = 2 },
	["duel.state"] = { fields = {}, perSecond = 1 },
	-- U5. A product is named, never a price or an id; what was paid is only heard from Roblox.
	["shop.status"] = { fields = {}, perSecond = 1 },
	["shop.buy"] = { fields = { productKey = "string" }, perSecond = 1 },
	-- U6.
	-- The quest and its reward are known to the server.
	-- Gifts and trades. The server holds the offers and checks every beetle in them.
	["trade.invite"] = { fields = { toUserId = "number" }, perSecond = 1 },
	["trade.answer"] = { fields = { accept = "boolean" }, perSecond = 2 },
	["trade.offer"] = { fields = { beetleId = "string" }, perSecond = 5 },
	["trade.confirm"] = { fields = { version = "number" }, perSecond = 2 },
	["trade.cancel"] = { fields = {}, perSecond = 2 },
	["beetle.favorite"] = { fields = { beetleId = "string", on = "boolean" }, perSecond = 5 },
	["hotbar.set"] = { fields = { slot = "number", item = "string" }, perSecond = 5 },
	["quest.claim"] = { fields = {}, perSecond = 1 },
	["hint.seen"] = { fields = { hintKey = "hintKey" }, perSecond = 5 },
} :: { [string]: Rule }

-- One per player.
function Requests.newLimiter(): Limiter
	return { shared = {}, byName = {} }
end

-- Counts this request, rejected ones included, and tells whether it is over the limit.
local function isTooFast(times: { number }, perSecond: number, now: number): boolean
	local tooFast = #times >= perSecond and now - times[1] < WINDOW_SECONDS
	table.insert(times, now)
	if #times > perSecond then
		table.remove(times, 1)
	end
	return tooFast
end

local function isValid(value: unknown, fieldType: FieldType): boolean
	if fieldType == "string?" then
		return value == nil or isValid(value, "string")
	end
	if fieldType == "hintKey" then
		return table.find(BeetleData.hintKeys, value :: any) ~= nil
	end
	if type(value) ~= fieldType then
		return false
	end
	if type(value) == "number" then
		return value - value == 0 -- false for infinity and NaN
	elseif type(value) == "string" then
		local length = utf8.len(value) -- nil when the bytes are not valid text
		return length ~= nil and length <= MAX_TEXT_LENGTH
	end
	return true
end

-- True when `payload` has every field, of the right type, and nothing else.
function Requests.matchesFields(fields: { [string]: FieldType }, payload: unknown): boolean
	if payload == nil then
		return next(fields) == nil
	end
	if type(payload) ~= "table" then
		return false
	end
	for key in payload :: { [unknown]: unknown } do
		if fields[key :: any] == nil then
			return false
		end
	end
	for name, fieldType in fields do
		if not isValid((payload :: any)[name], fieldType) then
			return false
		end
	end
	return true
end

-- Returns why the request must be refused, or nil when it may be handled. The order matters: the
-- shared limit comes first, so a flood of unknown or broken requests is stopped as well.
function Requests.reject(limiter: Limiter, name: unknown, payload: unknown, now: number): Types.Reason?
	if isTooFast(limiter.shared, SHARED_PER_SECOND, now) then
		return "tooFast"
	end
	local rule = if type(name) == "string" then Requests.rules[name] else nil
	if type(name) ~= "string" or not rule then
		return "badRequest"
	end
	local times = limiter.byName[name]
	if not times then
		times = {}
		limiter.byName[name] = times
	end
	if isTooFast(times, rule.perSecond, now) then
		return "tooFast"
	end
	return if Requests.matchesFields(rule.fields, payload) then nil else "badRequest"
end

return Requests
