--!strict
-- Gifts and trades between two players who stand near each other. Both must confirm the same offers:
-- any change takes both confirmations back.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gateway = require("./Gateway")
local PlayerData = require("./PlayerData")
local Telemetry = require("./Telemetry")
local Trade = require(ReplicatedStorage.Shared.Trade)
local Types = require(ReplicatedStorage.Shared.Types)

local NEAR = 30
local INVITE_SECONDS = 20

type Session = {
	id: string,
	players: { Player },
	offers: { { string } },
	confirmed: { boolean },
	version: number, -- of the offers; a confirmation names the one it saw
	isOpen: boolean, -- false while the invite waits for its answer
}

local sessions: { [Player]: Session } = {}

local Trades = {}

local function refuse(reason: Types.Reason): Types.Result<any>
	return { ok = false, reason = reason }
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	return if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

local function isNear(a: Player, b: Player): boolean
	local first, second = rootOf(a), rootOf(b)
	return first ~= nil and second ~= nil and (first.Position - second.Position).Magnitude <= NEAR
end

-- Beetles can be caught with a paid boost, so Roblox's rule on trading paid items applies. No answer
-- means no.
local function mayTrade(player: Player): boolean
	local ok, info = pcall(PolicyService.GetPolicyInfoForPlayerAsync, PolicyService, player)
	if not ok then
		Telemetry.report("callbackFailed", "Trades.policy", tostring(info))
		return false
	end
	return (info :: any).IsPaidItemTradingAllowed == true
end

local function indexOf(session: Session, player: Player): number
	return if session.players[1] == player then 1 else 2
end

local function offered(session: Session, index: number): { any }
	local profile = PlayerData.read(session.players[index])
	local list = {}
	for _, beetleId in session.offers[index] do
		local beetle = if profile then profile.beetles[beetleId] else nil
		if beetle then
			table.insert(list, { beetleId = beetleId, speciesId = beetle.speciesId, level = beetle.level })
		end
	end
	return list
end

local function send(session: Session)
	for index, player in session.players do
		Gateway.notify(player, "trade.state", {
			version = session.version,
			partner = session.players[3 - index].DisplayName,
			yours = offered(session, index),
			theirs = offered(session, 3 - index),
			youConfirmed = session.confirmed[index],
			theyConfirmed = session.confirmed[3 - index],
		})
	end
end

local function close(session: Session, messageKey: string)
	for _, player in session.players do
		if sessions[player] == session then
			sessions[player] = nil
			if player.Parent then
				Gateway.notify(player, "trade.closed", { messageKey = messageKey })
			end
		end
	end
end

local function invite(player: Player, payload: { toUserId: number }): Types.Result<any>
	local target = Players:GetPlayerByUserId(payload.toUserId)
	if not target or target == player then
		return refuse("left")
	end
	if not PlayerData.isReady(player) or not PlayerData.isReady(target) then
		return refuse("notReady")
	end
	if not isNear(player, target) then
		return refuse("tooFar")
	end
	if not mayTrade(player) or not mayTrade(target) then
		return refuse("notAllowed")
	end
	-- Checked after the policy calls, which wait.
	if sessions[player] or sessions[target] or PlayerData.activityOf(player) or PlayerData.activityOf(target) then
		return refuse("busy")
	end
	local session: Session = {
		id = HttpService:GenerateGUID(false),
		players = { player, target },
		offers = { {}, {} },
		confirmed = { false, false },
		version = 1,
		isOpen = false,
	}
	sessions[player], sessions[target] = session, session
	Gateway.notify(target, "trade.invited", { name = player.DisplayName })
	task.delay(INVITE_SECONDS, function()
		if not session.isOpen then
			close(session, "trade.expired")
		end
	end)
	return { ok = true }
end

local function answer(player: Player, payload: { accept: boolean }): Types.Result<any>
	local session = sessions[player]
	if not session or session.isOpen or indexOf(session, player) ~= 2 then
		return refuse("notFound")
	end
	if not payload.accept then
		close(session, "trade.declined")
		return { ok = true }
	end
	session.isOpen = true
	send(session)
	return { ok = true }
end

-- Puts a beetle into the own offer, or takes it out again.
local function offer(player: Player, payload: { beetleId: string }): Types.Result<any>
	local session = sessions[player]
	local profile = PlayerData.read(player)
	if not session or not session.isOpen or not profile then
		return refuse("notFound")
	end
	local mine = session.offers[indexOf(session, player)]
	local at = table.find(mine, payload.beetleId)
	if at then
		table.remove(mine, at)
	else
		local beetle = profile.beetles[payload.beetleId]
		if not beetle or beetle.shelf ~= nil then
			return refuse("notFound")
		end
		if #mine >= Trade.MAX_OFFER then
			return refuse("badRequest")
		end
		table.insert(mine, payload.beetleId)
	end
	session.version += 1
	session.confirmed = { false, false }
	send(session)
	return { ok = true }
end

-- Both confirmed: the beetles move. Nothing here waits.
local function complete(session: Session): Types.Result<nil>
	local a, b = session.players[1], session.players[2]
	if PlayerData.activityOf(a) or PlayerData.activityOf(b) then
		return { ok = false, reason = "busy" }
	end
	if not isNear(a, b) then
		return { ok = false, reason = "tooFar" }
	end
	return PlayerData.update(a, function(first)
		return PlayerData.update(b, function(second)
			return Trade.apply(first, second, session.offers[1], session.offers[2])
		end)
	end)
end

local function confirm(player: Player, payload: { version: number }): Types.Result<any>
	local session = sessions[player]
	if not session or not session.isOpen or payload.version ~= session.version then
		return refuse("notFound")
	end
	session.confirmed[indexOf(session, player)] = true
	if not (session.confirmed[1] and session.confirmed[2]) then
		send(session)
		return { ok = true }
	end
	local result = complete(session)
	if not result.ok then
		session.confirmed = { false, false }
		send(session)
		return result
	end
	-- shortcut: the two profiles are saved one after the other, so a server that dies between them can
	-- keep a beetle twice or not at all; move to a receipt kept in both profiles if that is ever seen.
	for _, each in session.players do
		task.spawn(PlayerData.updateAndSave, each, function()
			return { ok = true }
		end)
	end
	close(session, "trade.done")
	return { ok = true }
end

local function cancel(player: Player, _payload: nil): Types.Result<any>
	local session = sessions[player]
	if session then
		close(session, "trade.cancelled")
	end
	return { ok = true }
end

Trades.handlers = {
	["trade.invite"] = invite,
	["trade.answer"] = answer,
	["trade.offer"] = offer,
	["trade.confirm"] = confirm,
	["trade.cancel"] = cancel,
} :: { [string]: Gateway.Handler }

function Trades.start()
	PlayerData.onLeaving(function(player)
		local session = sessions[player]
		if session then
			close(session, "trade.cancelled")
		end
	end)
end

return Trades
