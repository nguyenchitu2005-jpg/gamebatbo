--!strict
-- Sends requests to the server and hands its notices to whoever listens.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)

local REPLY_TIMEOUT_SECONDS = 5

local requestRemote: RemoteFunction = ReplicatedStorage.Remotes.Request
local notifyRemote: RemoteEvent = ReplicatedStorage.Remotes.Notify

local listeners: { [string]: { (payload: any) -> () } } = {}
local profileNotices = 0

local Network = {}

-- Returns nil when no answer came within 5 seconds. A later answer is dropped.
local function send(name: string, payload: any): Types.Result<any>?
	local thread = coroutine.running()
	local isSettled = false

	local function settle(result: Types.Result<any>?)
		if not isSettled then
			isSettled = true
			task.spawn(thread, result)
		end
	end

	task.delay(REPLY_TIMEOUT_SECONDS, settle, nil)
	task.defer(function()
		local ok, result = pcall(requestRemote.InvokeServer, requestRemote, name, payload)
		if not ok then
			warn(`[requestFailed] {name}: {tostring(result)}`)
		end
		settle(if ok then result else nil)
	end)
	return coroutine.yield()
end

local function dispatch(name: string, payload: any)
	if name == "profile.changed" then
		profileNotices += 1
	end
	for _, listener in listeners[name] or {} do
		task.spawn(listener, payload)
	end
end

-- Asks for the profile and passes it on as a `profile.changed` notice. Does nothing while the
-- server is still loading it, or when a newer notice came first.
function Network.refreshProfile()
	local noticesBefore = profileNotices
	local result = send("profile.get", nil)
	if result and result.ok and profileNotices == noticesBefore then
		dispatch("profile.changed", result.value)
	end
end

-- Sends a request and waits for the answer. Nil means no answer in time; the profile was then
-- asked for again, so the screen shows what the server really did (BR8.2).
function Network.request(name: string, payload: any): Types.Result<any>?
	local result = send(name, payload)
	if not result then
		Network.refreshProfile()
	end
	return result
end

-- Calls `listener` for each notice of that name. Register before `start`.
function Network.on(name: string, listener: (payload: any) -> ())
	local registered = listeners[name] or {}
	listeners[name] = registered
	table.insert(registered, listener)
end

-- Starts receiving. Notices sent earlier were queued by Roblox and arrive now.
function Network.start()
	notifyRemote.OnClientEvent:Connect(dispatch)
end

return Network
