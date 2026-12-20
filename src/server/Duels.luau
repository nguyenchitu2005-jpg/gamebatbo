--!strict
-- Invites and duels, kept in memory only (ADR-006). Battle has the rules of a duel; this decides who may
-- start one, passes the time in, tells both players and pays them.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Battle = require(ReplicatedStorage.Shared.Battle)
local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local DuelTable = require("./DuelTable")
local Gateway = require("./Gateway")
local PlayerData = require("./PlayerData")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Progression = require(ReplicatedStorage.Shared.Progression)
local Telemetry = require("./Telemetry")
local Types = require(ReplicatedStorage.Shared.Types)

type Invite = { inviteId: string, from: Player, to: Player, expiresAt: number }

type Match = {
	duel: Battle.Duel,
	players: { Player }, -- in the order of the duel's sides
	beetles: { string }, -- beetleId by side, once picked
	isFinished: boolean,
}

local TICK_SECONDS = 0.1
local CLOSED_INVITE_SECONDS = 60 -- how long a late answer still hears "expired"

local rules = BeetleData.duel

local invites: { [string]: Invite } = {}
local closedInvites: { [string]: Invite } = {}
local inviteOf: { [Player]: Invite } = {} -- at most one open invite per player, either way (BR1.1)
local cooling: { [string]: boolean } = {} -- "from:to" after an invite that came to nothing (BR1.4)
local matches: { [string]: Match } = {} -- the duels still running, by duelId
local matchOf: { [Player]: Match } = {} -- until the player was told how it ended
local lastDuel: { [Player]: { duelId: string, opponent: Player } } = {} -- for a rematch
local isClosing = false

local Duels = {}

local function refuse(reason: Types.Reason): Types.Result<any>
	return { ok = false, reason = reason }
end

local function notify(player: Player, name: string, payload: any)
	if player.Parent then
		Gateway.notify(player, name, payload)
	end
end

local function hasBeetle(player: Player): boolean
	local profile = PlayerData.read(player)
	return profile ~= nil and next(profile.beetles) ~= nil
end

-- The smaller of what the two profiles say (BR5.2). A profile that is gone is left out.
local function rewardsLeft(a: Player, b: Player): number
	local now = os.time()
	local left = rules.rewardedDuels
	for _, pair in { { a, b }, { b, a } } do
		local profile = PlayerData.read(pair[1])
		if profile then
			left = math.min(left, Progression.rewardsLeft(profile.rewardedDuels, pair[2].UserId, now))
		end
	end
	return left
end

-- Invites

local function closeInvite(invite: Invite, reason: Types.Reason)
	if invites[invite.inviteId] ~= invite then
		return
	end
	invites[invite.inviteId] = nil
	inviteOf[invite.from] = nil
	inviteOf[invite.to] = nil
	closedInvites[invite.inviteId] = invite
	task.delay(CLOSED_INVITE_SECONDS, function()
		closedInvites[invite.inviteId] = nil
	end)
	if reason ~= "left" then
		local key = `{invite.from.UserId}:{invite.to.UserId}`
		cooling[key] = true
		task.delay(rules.reinviteSeconds, function()
			cooling[key] = nil
		end)
	end
	local notice = { inviteId = invite.inviteId, reason = reason }
	notify(invite.from, "duel.inviteClosed", notice)
	notify(invite.to, "duel.inviteClosed", notice)
end

local function listPlayers(player: Player, _payload: nil): Types.Result<any>
	if not PlayerData.isReady(player) then
		return refuse("notReady")
	end
	local list = {}
	for _, other in Players:GetPlayers() do
		if other ~= player and PlayerData.isReady(other) then
			table.insert(list, {
				userId = other.UserId,
				busy = PlayerData.activityOf(other) ~= nil or inviteOf[other] ~= nil,
				rewardsLeft = rewardsLeft(player, other),
			})
		end
	end
	return { ok = true, value = list }
end

local function sendInvite(player: Player, payload: { toUserId: number }): Types.Result<any>
	if isClosing or not PlayerData.isReady(player) then
		return refuse("notReady")
	end
	if payload.toUserId == player.UserId then
		return refuse("badRequest")
	end
	local target = Players:GetPlayerByUserId(payload.toUserId)
	if not target then
		return refuse("left")
	end
	if not PlayerData.isReady(target) then
		return refuse("notReady")
	end
	if not hasBeetle(player) then
		return refuse("notFound")
	end
	-- One who still looks at the result of the duel just fought with this player is not busy to them.
	local theirs, last = PlayerData.activityOf(target), lastDuel[target]
	local isRematch = theirs ~= nil
		and last ~= nil
		and theirs.state == "viewingResult"
		and theirs.duelId == last.duelId
		and last.opponent == player
	if PlayerData.activityOf(player) or (theirs and not isRematch) or inviteOf[player] or inviteOf[target] then
		return refuse("busy")
	end
	if cooling[`{player.UserId}:{target.UserId}`] then
		return refuse("tooFast")
	end
	if theirs then
		PlayerData.clearActivity(target, theirs.duelId)
	end

	local invite: Invite = {
		inviteId = HttpService:GenerateGUID(false),
		from = player,
		to = target,
		expiresAt = workspace:GetServerTimeNow() + rules.inviteSeconds,
	}
	invites[invite.inviteId] = invite
	inviteOf[player] = invite
	inviteOf[target] = invite
	task.delay(rules.inviteSeconds, closeInvite, invite, "expired")
	notify(target, "duel.invited", {
		inviteId = invite.inviteId,
		fromUserId = player.UserId,
		expiresAt = invite.expiresAt,
		rewardsLeft = rewardsLeft(player, target),
	})
	return { ok = true, value = { inviteId = invite.inviteId, expiresAt = invite.expiresAt } }
end

-- The open invite this player has in this role, or why there is none (BR1.3, BR1.5).
local function openInvite(player: Player, inviteId: string, role: "from" | "to"): (Invite?, Types.Reason?)
	local invite = invites[inviteId]
	if invite and invite[role] == player then
		if workspace:GetServerTimeNow() < invite.expiresAt then
			return invite, nil
		end
		closeInvite(invite, "expired")
		return nil, "expired"
	end
	local closed = closedInvites[inviteId]
	return nil, if closed and closed[role] == player then "expired" else "notFound"
end

local function cancelInvite(player: Player, payload: { inviteId: string }): Types.Result<any>
	local invite, reason = openInvite(player, payload.inviteId, "from")
	if not invite then
		return refuse(reason :: Types.Reason)
	end
	closeInvite(invite, "duelCancelled")
	return { ok = true }
end

local function startMatch(from: Player, to: Player, duelId: string)
	local match: Match = {
		duel = Battle.new(duelId, from.UserId, to.UserId, workspace:GetServerTimeNow()),
		players = { from, to },
		beetles = {},
		isFinished = false,
	}
	matches[duelId] = match
	for index, player in match.players do
		matchOf[player] = match
		notify(player, "duel.picking", {
			duelId = duelId,
			opponentUserId = match.players[3 - index].UserId,
			endsAt = match.duel.endsAt,
			opponentPicked = false,
		})
		PlayerData.recordStep(player, "firstDuel") -- a duel changes no profile, so it is recorded here
	end
end

local function answerInvite(player: Player, payload: { inviteId: string, accept: boolean }): Types.Result<any>
	local invite, reason = openInvite(player, payload.inviteId, "to")
	if not invite then
		return refuse(reason :: Types.Reason)
	end
	if not payload.accept then
		closeInvite(invite, "declined")
		return { ok = true }
	end
	if not hasBeetle(player) then
		return refuse("notFound") -- the invite stays open (BR1.6)
	end
	local duelId = HttpService:GenerateGUID(false)
	local started = PlayerData.startDuel(invite.from, player, duelId)
	if not started.ok then
		closeInvite(invite, "duelCancelled")
		return started
	end
	invites[invite.inviteId] = nil
	inviteOf[invite.from] = nil
	inviteOf[player] = nil
	startMatch(invite.from, player, duelId)
	return { ok = true }
end

-- Duels

-- Tells one side how it ended and pays it.
local function conclude(match: Match, index: number, isPaid: boolean)
	local duel = match.duel
	local player, opponent = match.players[index], match.players[3 - index]
	if matchOf[player] == match then
		matchOf[player] = nil
	end
	if not player.Parent or not PlayerData.isReady(player) then
		return
	end
	local outcome, cause = Battle.endFor(duel, index)
	local coins, xp, newLevel = 0, 0, nil
	if isPaid and not isClosing and outcome ~= "cancelled" then
		local reward = Progression.duelReward(outcome)
		local given = PlayerData.update(player, function(profile)
			return ProfileRules.applyDuelReward(profile, {
				duelId = duel.duelId,
				opponentUserId = opponent.UserId,
				beetleId = match.beetles[index],
				coins = reward.coins,
				xp = reward.xp,
				now = os.time(),
			})
		end)
		if given.ok then
			coins, xp = given.value.coins, given.value.xp
			newLevel = if given.value.leveledUp then given.value.level else nil
		else
			Telemetry.report("callbackFailed", "Duels.reward", given.reason)
		end
	end
	notify(player, "duel.ended", {
		duelId = duel.duelId,
		outcome = outcome,
		cause = cause,
		coins = coins,
		xp = xp,
		newLevel = newLevel,
		rewardsLeft = rewardsLeft(player, opponent),
	})
end

-- Every way of ending frees the players and their beetles (BR4.4). Nothing here waits.
local function finish(match: Match)
	if match.isFinished then
		return
	end
	match.isFinished = true
	local duel = match.duel
	matches[duel.duelId] = nil
	DuelTable.clear(duel.duelId)
	local isPaid = not duel.isCancelled and rewardsLeft(match.players[1], match.players[2]) > 0
	for index, player in match.players do
		PlayerData.showResult(player, duel.duelId)
		lastDuel[player] = { duelId = duel.duelId, opponent = match.players[3 - index] }
		local _, cause = Battle.endFor(duel, index)
		if cause == "opponentLeft" and not duel.isCancelled then
			-- A closing server drops players one by one, so the one who stayed is paid a little later,
			-- and only when the server is still up and they are still here (BR4.3).
			task.delay(rules.leaveRewardSeconds, conclude, match, index, isPaid)
		else
			-- Spawned so an error for one side cannot leave the other one busy.
			task.spawn(conclude, match, index, isPaid and cause ~= "youLeft")
		end
	end
end

local function sendViews(match: Match)
	for index, player in match.players do
		notify(player, "duel.turn", Battle.view(match.duel, index))
	end
end

local function step(match: Match)
	local duel = match.duel
	local event, sides = Battle.advance(duel, workspace:GetServerTimeNow())
	if event == "turn" then
		sendViews(match)
	elseif event == "result" and sides then
		DuelTable.strike(duel.duelId)
		for index, player in match.players do
			notify(player, "duel.turnResult", {
				duelId = duel.duelId,
				turn = duel.turn,
				you = sides[index],
				opponent = sides[3 - index],
			})
		end
	end
	if duel.phase == "ended" then
		finish(match)
	end
end

local function advance(match: Match)
	local ok, message = pcall(step, match)
	if not ok then
		Telemetry.report("callbackFailed", "Duels.step", tostring(message))
		Battle.cancel(match.duel, "serverError")
		finish(match)
	end
end

-- The match of this player with this duelId, and their side in it.
local function matchFor(player: Player, duelId: string): (Match?, number)
	local match = matchOf[player]
	if not match or match.duel.duelId ~= duelId then
		return nil, 0
	end
	return match, if match.players[1] == player then 1 else 2
end

local function pickBeetle(player: Player, payload: { duelId: string, beetleId: string }): Types.Result<any>
	local match, index = matchFor(player, payload.duelId)
	local profile = PlayerData.read(player)
	local beetle = if profile then profile.beetles[payload.beetleId] else nil
	if not match or not beetle then
		return refuse("notFound")
	end
	-- Nothing waits between here and the lock, so the beetle cannot go away in between.
	local reason = Battle.pick(match.duel, index, beetle.speciesId, beetle.level, workspace:GetServerTimeNow())
	if reason then
		return refuse(reason)
	end
	local locked = PlayerData.lockBeetle(player, payload.duelId, payload.beetleId)
	if not locked.ok then
		return locked
	end
	match.beetles[index] = payload.beetleId
	if match.duel.phase == "fighting" then
		for _, each in match.players do
			PlayerData.beginFight(each, payload.duelId)
		end
		local species = {}
		for side, each in match.players do
			local mine = PlayerData.read(each)
			local fighter = if mine then mine.beetles[match.beetles[side] :: string] else nil
			if fighter then
				species[side] = fighter.speciesId
			end
		end
		if species[1] and species[2] then
			DuelTable.show(payload.duelId, species)
		end
		sendViews(match)
	else
		notify(match.players[3 - index], "duel.picking", {
			duelId = payload.duelId,
			opponentUserId = player.UserId,
			endsAt = match.duel.endsAt,
			opponentPicked = true,
		})
	end
	return { ok = true }
end

local function makeMove(player: Player, payload: { duelId: string, turn: number, move: string }): Types.Result<any>
	local match, index = matchFor(player, payload.duelId)
	if not match then
		return refuse("notFound")
	end
	local reason =
		Battle.move(match.duel, index, payload.turn, payload.move :: Battle.Move, workspace:GetServerTimeNow())
	if reason then
		return refuse(reason)
	end
	notify(match.players[3 - index], "duel.opponentLocked", { duelId = payload.duelId, turn = payload.turn })
	advance(match) -- the second move ends the turn at once
	return { ok = true }
end

-- Only a result can be closed, never a running duel, which would unlock the beetle.
local function closeResult(player: Player, payload: { duelId: string }): Types.Result<any>
	local activity = PlayerData.activityOf(player)
	if not activity or activity.duelId ~= payload.duelId or activity.state ~= "viewingResult" then
		return refuse("notFound")
	end
	PlayerData.clearActivity(player, payload.duelId)
	return { ok = true }
end

local function leaveDuel(player: Player, payload: { duelId: string }): Types.Result<any>
	local match, index = matchFor(player, payload.duelId)
	if match and Battle.leave(match.duel, index) then
		finish(match)
		return { ok = true }
	end
	return closeResult(player, payload) -- it ended just before (C3)
end

local function duelState(player: Player, _payload: nil): Types.Result<any>
	local match = matchOf[player]
	if not match then
		return { ok = true }
	end
	return { ok = true, value = Battle.view(match.duel, if match.players[1] == player then 1 else 2) }
end

Duels.handlers = {
	["duel.players"] = listPlayers,
	["duel.invite"] = sendInvite,
	["duel.cancel"] = cancelInvite,
	["duel.answer"] = answerInvite,
	["duel.pick"] = pickBeetle,
	["duel.move"] = makeMove,
	["duel.leave"] = leaveDuel,
	["duel.closeResult"] = closeResult,
	["duel.state"] = duelState,
} :: { [string]: Gateway.Handler }

-- Call before PlayerData.start.
function Duels.start()
	-- Runs before the final save and must not wait. Nothing is written to the one who leaves (BR4.2).
	PlayerData.onLeaving(function(player)
		local invite = inviteOf[player]
		if invite then
			closeInvite(invite, "left")
		end
		local match = matchOf[player]
		if match and Battle.leave(match.duel, if match.players[1] == player then 1 else 2) then
			finish(match)
		end
		matchOf[player] = nil
		lastDuel[player] = nil
	end)
	game:BindToClose(function()
		isClosing = true
		for _, match in table.clone(matches) do
			Battle.cancel(match.duel, "serverError")
			finish(match)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			for _, match in table.clone(matches) do
				advance(match)
			end
		end
	end)
end

return Duels
