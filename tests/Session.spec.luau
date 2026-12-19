--!strict

local Check = require("./Check")
local Session = require("../src/server/Session")

local function readySession(): Session.Session
	local session = Session.new()
	Session.loadReturned(session, 1, true)
	return session
end

return {
	["a load that returns a profile makes the session ready"] = function()
		local session = Session.new()
		assert(not Session.canEdit(session), "no edits while loading")
		Check.equal(Session.loadReturned(session, 1, true), "use")
		Check.equal(session.state, "ready")
		assert(Session.canEdit(session), "edits once ready")
	end,

	["BR1.2 a load without a profile fails and allows no edits"] = function()
		local session = Session.new()
		Check.equal(Session.loadReturned(session, 1, false), "failed")
		Check.equal(session.state, "failed")
		assert(not Session.canEdit(session), "no edits after a failed load")
	end,

	["BR1.7 a load that timed out is cancelled and its late result ignored"] = function()
		local session = Session.new()
		assert(Session.failLoad(session, 1), "the timeout must count")
		assert(not Session.isCurrentLoad(session, 1), "the load must be cancelled")
		Check.equal(Session.loadReturned(session, 1, true), "ignore")
		Check.equal(session.state, "failed")
	end,

	["BR1.7 retry waits for the old load to end and gets a new number"] = function()
		local session = Session.new()
		assert(not Session.retry(session), "no retry while loading")
		Session.failLoad(session, 1)
		assert(not Session.retry(session), "no retry while the cancelled load still runs")
		Session.loadReturned(session, 1, false)
		assert(Session.retry(session), "retry once it ended")
		assert(not Session.retry(session), "no second retry at the same time")
		assert(not Session.failLoad(session, 1), "the old timeout must not stop the new load")
		Check.equal(Session.loadReturned(session, session.attempt, true), "use")
		assert(not Session.retry(session), "no retry once ready")
	end,

	["BR1.7 leaving while loading cancels the load and runs no callbacks"] = function()
		local session = Session.new()
		assert(not Session.startLeaving(session, false), "nothing to run")
		assert(not Session.isCurrentLoad(session, 1), "the load must be cancelled")
		Check.equal(Session.loadReturned(session, 1, true), "ignore")
		Check.equal(session.state, "closed")
	end,

	["BR1.4 leaving callbacks run once and may edit only until they are done"] = function()
		local session = readySession()
		assert(Session.startLeaving(session, true), "callbacks must run")
		assert(Session.canEdit(session), "callbacks may edit")
		assert(not Session.startLeaving(session, true), "callbacks must not run twice")
		Session.finishLeaving(session)
		assert(not Session.canEdit(session), "no edits after the callbacks")
		assert(not Session.startLeaving(session, true), "callbacks must not run again")
	end,

	["BR1.5 a lost lock runs the callbacks without letting them edit"] = function()
		local session = readySession()
		assert(Session.startLeaving(session, false), "callbacks must run")
		assert(not Session.canEdit(session), "there is no last save to hold an edit")
	end,

	["BR1.6 a save already in flight does not confirm a change"] = function()
		local session = readySession()
		Check.equal(Session.successesNeeded(session), 1, "nothing in flight")
		session.savesStarted = 1
		local needed = Session.successesNeeded(session)
		session.savesStarted += 1 -- the save requested for the change
		session.savesSucceeded += 1 -- the old one ends
		assert(session.savesSucceeded < needed, "the old save must not count")
		session.savesSucceeded += 1
		assert(session.savesSucceeded >= needed, "the new save must count")
	end,

	["BR1.6 a save that failed earlier is not waited for"] = function()
		local session = readySession()
		session.savesStarted = 3
		session.savesSucceeded = 2
		session.savesFailed = 1
		Check.equal(Session.successesNeeded(session), 3)
	end,

	["BR1.6 an error outside a save of this session is not counted as one"] = function()
		local session = readySession()
		Session.saveFailed(session)
		Check.equal(Session.savesInFlight(session), 0)
		Check.equal(Session.successesNeeded(session), 1)
		session.savesStarted += 1
		Session.saveFailed(session)
		Session.saveFailed(session) -- the last save reports an error for each try
		Check.equal(Session.savesInFlight(session), 0)
	end,

	-- Plays 2000 random histories of queued saves that succeed or fail in order, as the library runs them.
	["BR1.6 a confirmed change is always in a saved copy"] = function()
		math.randomseed(20261219)
		local confirmed = 0
		for _ = 1, 2000 do
			local session = readySession()
			local queue: { boolean } = {} -- true when the save started after the change
			local isChangeSaved = false
			local needed = math.huge
			local changeAt = math.random(1, 12)
			for step = 1, 24 do
				if step == changeAt then
					needed = Session.successesNeeded(session)
				end
				if math.random() < 0.5 then
					session.savesStarted += 1
					table.insert(queue, step >= changeAt)
				elseif #queue > 0 then
					local startedAfter = table.remove(queue, 1) :: boolean
					if math.random() < 0.3 then
						session.savesFailed += 1
					else
						session.savesSucceeded += 1
						isChangeSaved = isChangeSaved or startedAfter
					end
				end
				if session.savesSucceeded >= needed then
					confirmed += 1
					assert(isChangeSaved, "confirmed without being saved")
					break
				end
			end
		end
		assert(confirmed > 500, "the test must reach enough confirmations to mean something")
	end,

	["BR2.3 profile updates go out at most twice a second and the last one always goes"] = function()
		local session = readySession()
		local sentAt = {}
		local dueAt: number? = nil
		for tick = 0, 400 do -- a change every 1/128 second, which has no rounding, for 3 seconds
			local now = tick / 128
			if dueAt and now >= dueAt then
				Session.sent(session, now)
				table.insert(sentAt, now)
				dueAt = nil
			end
			local delay = Session.queueSend(session, now)
			if delay then
				dueAt = now + delay
			end
		end
		assert(dueAt, "the last change must still be queued")
		assert(#sentAt >= 5, "updates must keep flowing")
		for index = 3, #sentAt do
			assert(sentAt[index] - sentAt[index - 2] >= 1, "more than 2 updates within a second")
		end
	end,
}
