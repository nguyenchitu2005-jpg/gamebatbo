--!strict
-- The bookkeeping of one player's visit: loading, saving, leaving. No Roblox calls, so Lune tests it.

export type State = "loading" | "failed" | "ready" | "leaving" | "closed"

export type Session = {
	state: State,
	attempt: number, -- number of the current load
	isLoadRunning: boolean, -- ProfileStore is still busy with a load, even a cancelled one
	savesStarted: number,
	savesSucceeded: number, -- ended, and surely wrote our data
	savesFailed: number, -- ended any other way
	isSendQueued: boolean,
	lastSentAt: number,
}

local SEND_GAP_SECONDS = 0.5 -- at most 2 profile updates per second

local Session = {}

-- A new session is already on its first load.
function Session.new(): Session
	return {
		state = "loading",
		attempt = 1,
		isLoadRunning = true,
		savesStarted = 0,
		savesSucceeded = 0,
		savesFailed = 0,
		isSendQueued = false,
		lastSentAt = -math.huge,
	}
end

-- False means that load was cancelled: it timed out, was replaced, or the player left.
function Session.isCurrentLoad(session: Session, attempt: number): boolean
	return session.state == "loading" and session.attempt == attempt
end

-- Gives up on a load. Returns false when there was nothing left to give up on.
function Session.failLoad(session: Session, attempt: number): boolean
	if not Session.isCurrentLoad(session, attempt) then
		return false
	end
	session.state = "failed"
	return true
end

-- Starts the next load. Refused until the last one failed and ProfileStore is done with it.
function Session.retry(session: Session): boolean
	if session.state ~= "failed" or session.isLoadRunning then
		return false
	end
	session.state = "loading"
	session.attempt += 1
	session.isLoadRunning = true
	return true
end

-- Says what to do with what ProfileStore returned. "ignore" is the late result of a cancelled load.
function Session.loadReturned(session: Session, attempt: number, hasProfile: boolean): "use" | "failed" | "ignore"
	session.isLoadRunning = false
	if not Session.isCurrentLoad(session, attempt) then
		return "ignore"
	end
	session.state = if hasProfile then "ready" else "failed"
	return if hasProfile then "use" else "failed"
end

function Session.canEdit(session: Session): boolean
	return session.state == "ready" or session.state == "leaving"
end

-- Ends the session. Returns true when the leaving callbacks must run now; they may still edit the
-- profile if a last save follows. `finishLeaving` then shuts every way to edit it.
function Session.startLeaving(session: Session, hasLastSave: boolean): boolean
	if session.state == "leaving" then
		return false
	end
	local wasReady = session.state == "ready"
	session.state = if wasReady and hasLastSave then "leaving" else "closed"
	return wasReady
end

function Session.finishLeaving(session: Session)
	session.state = "closed"
end

function Session.savesInFlight(session: Session): number
	return session.savesStarted - session.savesSucceeded - session.savesFailed
end

-- Counts a save that ended without surely writing our data. The library reports errors per profile key,
-- so one may belong to a load or to an earlier visit; with no save in flight it is not ours.
function Session.saveFailed(session: Session)
	if Session.savesInFlight(session) > 0 then
		session.savesFailed += 1
	end
end

-- How many successful saves there must have been before a change made right now is surely saved.
-- A save already in flight may have copied the profile before the change, so each of those may
-- succeed once without it. One more success must then belong to a save started after the change.
function Session.successesNeeded(session: Session): number
	return session.savesSucceeded + Session.savesInFlight(session) + 1
end

-- Returns the delay before the next profile update is sent, or nil when one is already queued:
-- that one will carry the latest profile.
function Session.queueSend(session: Session, now: number): number?
	if session.isSendQueued then
		return nil
	end
	session.isSendQueued = true
	return math.max(0, session.lastSentAt + SEND_GAP_SECONDS - now)
end

function Session.sent(session: Session, now: number)
	session.isSendQueued = false
	session.lastSentAt = now
end

return Session
