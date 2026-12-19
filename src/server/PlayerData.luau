--!strict
-- The only door to a player's saved profile: loading, changing, saving and closing it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Activity = require("./Activity")
local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Gateway = require("./Gateway")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local ProfileStore = require("./vendor/ProfileStore")
local Session = require("./Session")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Telemetry = require("./Telemetry")
local Types = require(ReplicatedStorage.Shared.Types)
local frozenCopy = require(ReplicatedStorage.Shared.FrozenCopy)

type Entry = {
	player: Player,
	session: Session.Session,
	profile: any, -- ProfileStore's profile object, nil until loaded
	hasLeft: boolean,
}

export type Activity = Activity.Activity

local LOAD_TIMEOUT_SECONDS = 30
local RELEASE_WAIT_SECONDS = 10
local SAVE_TIMEOUT_SECONDS = 30
local SAVE_RETRY_SECONDS = 2
local POLL_SECONDS = 0.1

-- The library saves each profile about once per period, but a round gets longer when players leave
-- during it. Half of the allowed 5 minutes keeps every gap within it (BR1.4).
ProfileStore.SetConstant("AUTO_SAVE_PERIOD", 150)

-- Without API access (an unpublished place in Studio) the library keeps profiles in memory only.
local store = ProfileStore.New("PlayerProfiles", ProfileRules.newProfile() :: any)

local entries: { [Player]: Entry } = {}
local openSessions: { [string]: Session.Session } = {} -- by profile key, until the last save is done
local runningLoads: { [string]: Session.Session } = {} -- by profile key, cancelled loads included
local readyCallbacks: { (player: Player) -> () } = {}
local leavingCallbacks: { (player: Player) -> () } = {}
local changedCallbacks: { (player: Player) -> () } = {}
local activities: Activity.Board = {} -- by Player, only while the profile is open

local PlayerData = {}

local function profileKey(player: Player): string
	return tostring(player.UserId)
end

local function runCallbacks(callbacks: { (player: Player) -> () }, player: Player, place: string)
	for _, callback in callbacks do
		task.spawn(function()
			local ok, message = pcall(callback, player)
			if not ok then
				Telemetry.report("callbackFailed", place, tostring(message))
			end
		end)
	end
end

local function runReadyCallbacks(player: Player)
	runCallbacks(readyCallbacks, player, "PlayerData.onReady")
end

local function runLeavingCallbacks(player: Player)
	for _, callback in leavingCallbacks do
		local thread = task.spawn(function()
			local ok, message = pcall(callback, player)
			if not ok then
				Telemetry.report("callbackFailed", "PlayerData.onLeaving", tostring(message))
			end
		end)
		if coroutine.status(thread) ~= "dead" then
			Telemetry.report("callbackWaited", "PlayerData.onLeaving", "a callback waited; its later changes are lost")
		end
	end
end

local function queueSend(entry: Entry)
	local session = entry.session
	local delay = Session.queueSend(session, os.clock())
	if not delay then
		return
	end
	task.delay(delay, function()
		Session.sent(session, os.clock())
		if session.state == "ready" then
			Gateway.notify(entry.player, "profile.changed", ProfileRules.toClient(entry.profile.Data))
			-- Here, so the callbacks hear of every change at most twice a second, the last one always.
			runCallbacks(changedCallbacks, entry.player, "PlayerData.onChanged")
		end
	end)
end

local function closeSession(entry: Entry, hasLastSave: boolean)
	if Session.startLeaving(entry.session, hasLastSave) then
		runLeavingCallbacks(entry.player)
		Session.finishLeaving(entry.session)
		activities[entry.player] = nil -- after the callbacks, which may still need it
	end
end

-- The one tick of an open profile. It pays only for time in this visit, from the moment the profile
-- was ready (BR3.2).
local function runTicks(entry: Entry)
	local session = entry.session
	local lastAt = os.clock()
	while session.state == "ready" do
		task.wait(BeetleData.shelfIncome.tickSeconds)
		if session.state ~= "ready" then
			return -- it closed while this waited
		end
		local now = os.clock()
		local hadLuck = entry.profile.Data.luckSecondsLeft > 0
		local ok, result = pcall(function()
			ProfileRules.useLuck(entry.profile.Data, now - lastAt)
			return ProfileRules.earnShelfCoins(entry.profile.Data, now - lastAt)
		end)
		lastAt = now
		if not ok then
			Telemetry.report("callbackFailed", "PlayerData.tick", tostring(result))
		elseif result > 0 or hadLuck then
			queueSend(entry) -- for a whole coin, or so the honey clock stays right
		end
	end
end

-- Follows the library's signals for a profile this server just took. All of them fire synchronously.
local function watchProfile(entry: Entry, key: string)
	local session, profile = entry.session, entry.profile
	openSessions[key] = session

	local function forget()
		if openSessions[key] == session then
			openSessions[key] = nil
		end
	end

	profile.OnSave:Connect(function()
		session.savesStarted += 1
	end)
	profile.OnAfterSave:Connect(function()
		-- The library fires this too when another server holds the lock and nothing was written, but
		-- only after making the profile inactive.
		if profile:IsActive() then
			session.savesSucceeded += 1
		else
			Session.saveFailed(session)
		end
		if session.state == "closed" and Session.savesInFlight(session) <= 0 then
			forget()
		end
	end)
	-- Fires before the final save copies the profile, whatever ends the session: the player left, the
	-- server is closing, or another server asked for the profile.
	profile.OnLastSave:Connect(function(reason: string)
		closeSession(entry, true)
		if reason == "External" then
			forget()
		end
	end)
	profile.OnSessionEnd:Connect(function()
		if session.state ~= "closed" then
			-- Another server took the lock without asking, so there is no last save.
			closeSession(entry, false)
			forget()
		end
		if not entry.hasLeft and not ProfileStore.IsClosing then
			Telemetry.report("sessionLost", "PlayerData", "another server opened the profile")
			entry.player:Kick(Strings.textIn(Strings.languageOf(entry.player.LocaleId), "data.sessionLost"))
		end
	end)
end

-- In Studio, set the attribute SimulateLoadFailure on Workspace (server side) to see screen M16.
local function isLoadFailureSimulated(): boolean
	return RunService:IsStudio() and workspace:GetAttribute("SimulateLoadFailure") == true
end

local function load(entry: Entry)
	local player, session = entry.player, entry.session
	local attempt = session.attempt
	local key = profileKey(player)

	local function isCancelled(): boolean
		return not Session.isCurrentLoad(session, attempt)
	end
	local function reportFailure(detail: string)
		Telemetry.report("loadFailed", "PlayerData", detail)
		Gateway.notify(player, "profile.failed")
	end

	task.delay(LOAD_TIMEOUT_SECONDS, function()
		if Session.failLoad(session, attempt) then
			reportFailure(`no profile after {LOAD_TIMEOUT_SECONDS} seconds`)
		end
	end)

	-- After a quick rejoin the last visit may still be saving or loading here. Loading now could read old
	-- data, or be refused by the library, which allows one load per key.
	local releaseDeadline = os.clock() + RELEASE_WAIT_SECONDS
	while (openSessions[key] or runningLoads[key]) and os.clock() < releaseDeadline and not isCancelled() do
		task.wait(POLL_SECONDS)
	end

	runningLoads[key] = session
	local ok, result = pcall(function(): any
		if isLoadFailureSimulated() then
			error("simulated load failure")
		end
		return (store :: any):StartSessionAsync(key, { Cancel = isCancelled })
	end)
	if runningLoads[key] == session then
		runningLoads[key] = nil
	end
	local profile = if ok then result else nil
	local outcome = Session.loadReturned(session, attempt, profile ~= nil)

	if outcome == "failed" then
		reportFailure(if ok then "ProfileStore returned no profile" else tostring(result))
	elseif outcome == "ignore" then
		if not ok then
			Telemetry.report("loadFailed", "PlayerData", tostring(result))
		elseif profile then
			profile:EndSession()
		end
	else
		entry.profile = profile
		profile:AddUserId(player.UserId) -- lets Roblox match the data to a player's deletion request
		ProfileRules.upgrade(profile.Data)
		watchProfile(entry, key)
		runReadyCallbacks(player)
		queueSend(entry)
		task.spawn(runTicks, entry)
	end
end

local function onPlayerAdded(player: Player)
	if entries[player] then
		return
	end
	local entry: Entry = { player = player, session = Session.new(), profile = nil, hasLeft = false }
	entries[player] = entry
	load(entry)
end

local function onPlayerRemoving(player: Player)
	local entry = entries[player]
	if not entry then
		return
	end
	entry.hasLeft = true
	if entry.profile then
		entry.profile:EndSession() -- OnLastSave above runs the leaving callbacks before this returns
	end
	closeSession(entry, false) -- cancels a load that is still running
	entries[player] = nil
end

function PlayerData.isReady(player: Player): boolean
	local entry = entries[player]
	return entry ~= nil and entry.session.state == "ready"
end

-- A frozen copy of the profile, or nil when it is not loaded.
function PlayerData.read(player: Player): Types.Profile?
	local entry = entries[player]
	if not entry or not Session.canEdit(entry.session) then
		return nil
	end
	return frozenCopy(entry.profile.Data)
end

-- Runs `change`, which must call one ProfileRules function and must not wait.
function PlayerData.update<T>(player: Player, change: (profile: Types.Profile) -> Types.Result<T>): Types.Result<T>
	local entry = entries[player]
	if not entry or not Session.canEdit(entry.session) then
		return { ok = false, reason = "notReady" }
	end
	local result = change(entry.profile.Data)
	if result.ok then
		queueSend(entry)
	end
	return result
end

-- Like `update`, then waits until the change is in the saved copy. On `saveFailed` the change stays in
-- the open profile and a later save may still store it, so callers must cope with repeating it.
function PlayerData.updateAndSave<T>(player: Player, change: (profile: Types.Profile) -> Types.Result<T>): Types.Result<T>
	local result = PlayerData.update(player, change)
	if not result.ok then
		return result
	end

	local entry = entries[player]
	local session = entry.session
	local needed = Session.successesNeeded(session)
	local deadline = os.clock() + SAVE_TIMEOUT_SECONDS
	local nextSaveAt = os.clock()
	local hasRequestedSave = false
	while session.savesSucceeded < needed do
		local now = os.clock()
		if session.state ~= "ready" or now >= deadline then
			Telemetry.report("saveFailed", "PlayerData.updateAndSave", "the change was not confirmed as saved")
			return { ok = false, reason = "saveFailed" }
		end
		-- Save again only after the last one is over: it failed, or it may have missed the change.
		if not hasRequestedSave or (now >= nextSaveAt and Session.savesInFlight(session) <= 0) then
			hasRequestedSave = true
			nextSaveAt = now + SAVE_RETRY_SECONDS
			entry.profile:Save()
		end
		task.wait(POLL_SECONDS)
	end
	return result
end

-- Runs when a profile becomes ready. May wait. Register before `start`.
function PlayerData.onReady(callback: (player: Player) -> ())
	table.insert(readyCallbacks, callback)
end

-- Runs when a player with a ready profile leaves, before the final save. Can still use `read` and
-- `update`, but must not wait. Register before `start`.
function PlayerData.onLeaving(callback: (player: Player) -> ())
	table.insert(leavingCallbacks, callback)
end

-- Runs after a change reached the client, at most twice a second per player and always for the last
-- change. May wait. Register before `start`.
function PlayerData.onChanged(callback: (player: Player) -> ())
	table.insert(changedCallbacks, callback)
end

-- Duels (C2). U3 only reads `activityOf`; U4 calls the rest.

-- Both players go to "picking", or neither does.
function PlayerData.startDuel(playerA: Player, playerB: Player, duelId: string): Types.Result<nil>
	if not PlayerData.isReady(playerA) or not PlayerData.isReady(playerB) then
		return { ok = false, reason = "notReady" }
	end
	if not Activity.start(activities, playerA, playerB, duelId, workspace:GetServerTimeNow()) then
		return { ok = false, reason = "busy" }
	end
	return { ok = true }
end

-- Locks the picked beetle at once, so it cannot be moved, fed or let go during the duel (BR5.3).
function PlayerData.lockBeetle(player: Player, duelId: string, beetleId: string): Types.Result<nil>
	local entry = entries[player]
	if not entry or not PlayerData.isReady(player) or not entry.profile.Data.beetles[beetleId] then
		return { ok = false, reason = "notFound" }
	end
	local refusal = Activity.lock(activities, player, duelId, beetleId)
	if refusal then
		return { ok = false, reason = refusal }
	end
	return { ok = true }
end

function PlayerData.beginFight(player: Player, duelId: string)
	Activity.beginFight(activities, player, duelId, workspace:GetServerTimeNow())
end

-- Frees the beetle now; the player stays busy until the result is closed, at most 30 seconds.
function PlayerData.showResult(player: Player, duelId: string)
	Activity.showResult(activities, player, duelId, workspace:GetServerTimeNow())
	task.delay(Activity.RESULT_SECONDS, Activity.clear, activities, player, duelId)
end

-- A different duelId is ignored.
function PlayerData.clearActivity(player: Player, duelId: string)
	Activity.clear(activities, player, duelId)
end

-- A frozen copy, or nil when the player is not busy with a duel.
function PlayerData.activityOf(player: Player): Activity?
	local activity = activities[player]
	return if activity then table.freeze(table.clone(activity)) else nil
end

-- Sends a first step to analytics, once per account. The profile is read first, so the change this
-- makes does not set the recording off again (BR2.1 of U6).
function PlayerData.recordStep(player: Player, step: string)
	local profile = PlayerData.read(player)
	if not profile or profile.funnelSteps[step] then
		return
	end
	local result = PlayerData.update(player, function(data)
		return ProfileRules.markStep(data, step)
	end)
	if result.ok and result.value then
		Telemetry.step(player, step)
	end
end

-- Records every first step the profile shows as taken. For `onReady` and `onChanged`.
function PlayerData.recordReachedSteps(player: Player)
	local profile = PlayerData.read(player)
	if not profile then
		return
	end
	for _, step in ProfileRules.reachedSteps(profile) do
		PlayerData.recordStep(player, step)
	end
end

-- Handles `hint.seen`.
function PlayerData.hintSeen(player: Player, payload: { hintKey: string }): Types.Result<boolean>
	return PlayerData.update(player, function(data)
		return ProfileRules.markHint(data, payload.hintKey)
	end)
end

-- Handles `profile.get`.
function PlayerData.clientProfile(player: Player): Types.Result<Types.ClientProfile>
	if not PlayerData.isReady(player) then
		return { ok = false, reason = "notReady" }
	end
	return { ok = true, value = ProfileRules.toClient(entries[player].profile.Data) }
end

-- Handles `profile.retry`.
function PlayerData.retryLoad(player: Player): Types.Result<nil>
	local entry = entries[player]
	if not entry or not Session.retry(entry.session) then
		return { ok = false, reason = "busy" }
	end
	task.spawn(load, entry)
	return { ok = true, value = nil }
end

function PlayerData.start()
	ProfileStore.OnError:Connect(function(message, _, key)
		local session = openSessions[key]
		if session then
			Session.saveFailed(session)
		end
		Telemetry.report("dataStoreError", "ProfileStore", message)
	end)
	ProfileStore.OnOverwrite:Connect(function()
		Telemetry.report("dataStoreError", "ProfileStore", "a stored value was not a profile and was replaced")
	end)

	-- No BindToClose here: the library's own one ends every session and waits for the saves.
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return PlayerData
