--!strict
-- What each player is busy with in a duel, and which beetle that locks (C2). No Roblox calls, so Lune
-- tests it. PlayerData keeps the one board and passes the time in.

export type State = "picking" | "inDuel" | "viewingResult"

export type Activity = {
	state: State,
	duelId: string,
	beetleId: string?, -- nil until picked, and again once the result shows
	since: number,
}

export type Board = { [any]: Activity } -- by player

local Activity = {}

-- How long the result keeps a player busy when nobody clears it sooner.
Activity.RESULT_SECONDS = 30

-- Both players go to "picking", or neither does when one of them is busy already.
function Activity.start(board: Board, playerA: any, playerB: any, duelId: string, now: number): boolean
	if board[playerA] or board[playerB] then
		return false
	end
	board[playerA] = { state = "picking", duelId = duelId, since = now }
	board[playerB] = { state = "picking", duelId = duelId, since = now }
	return true
end

-- Locks the picked beetle at once. Returns why not, or nil when it is locked.
function Activity.lock(board: Board, player: any, duelId: string, beetleId: string): ("notFound" | "alreadyLocked")?
	local activity = board[player]
	if not activity or activity.duelId ~= duelId then
		return "notFound"
	end
	if activity.state ~= "picking" or activity.beetleId then
		return "alreadyLocked"
	end
	activity.beetleId = beetleId
	return nil
end

-- Only a player who picked a beetle starts fighting.
function Activity.beginFight(board: Board, player: any, duelId: string, now: number)
	local activity = board[player]
	if activity and activity.duelId == duelId and activity.state == "picking" and activity.beetleId then
		activity.state = "inDuel"
		activity.since = now
	end
end

-- Frees the beetle at once; the player stays busy until the result is cleared.
function Activity.showResult(board: Board, player: any, duelId: string, now: number)
	local activity = board[player]
	if activity and activity.duelId == duelId then
		activity.state = "viewingResult"
		activity.beetleId = nil
		activity.since = now
	end
end

-- A clear for another duel is ignored, so a late timer cannot end the next duel.
function Activity.clear(board: Board, player: any, duelId: string)
	local activity = board[player]
	if activity and activity.duelId == duelId then
		board[player] = nil
	end
end

function Activity.lockedBeetle(board: Board, player: any): string?
	local activity = board[player]
	return if activity then activity.beetleId else nil
end

return Activity
