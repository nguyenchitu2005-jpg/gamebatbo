--!strict
-- The only way in from a client. Every request passes the checks in Requests before its handler runs.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Requests = require(ReplicatedStorage.Shared.Requests)
local Telemetry = require("./Telemetry")
local Types = require(ReplicatedStorage.Shared.Types)

export type Handler = (player: Player, payload: any) -> Types.Result<any>

local REJECTION_LOG_SECONDS = 60

local requestRemote: RemoteFunction = ReplicatedStorage.Remotes.Request
local notifyRemote: RemoteEvent = ReplicatedStorage.Remotes.Notify

local handlers: { [string]: Handler } = {}
local limiters: { [Player]: Requests.Limiter } = {}
local rejections: { [Player]: { [string]: number } } = {}

local Gateway = {}

-- One line per player per minute, with how many requests were refused and why (BR3.2).
local function countRejection(player: Player, reason: Types.Reason)
	local existing = rejections[player]
	if existing then
		existing[reason] = (existing[reason] or 0) + 1
		return
	end
	local counts: { [string]: number } = { [reason] = 1 }
	rejections[player] = counts
	task.delay(REJECTION_LOG_SECONDS, function()
		rejections[player] = nil
		local parts = {}
		for countedReason, count in counts do
			-- Capped, as Telemetry hides longer numbers in case they are user ids.
			table.insert(parts, `{countedReason} x{math.min(count, 9999)}`)
		end
		Telemetry.report("requestRejected", "Gateway", table.concat(parts, ", "))
	end)
end

local function receive(player: Player, name: unknown, payload: unknown): Types.Result<any>
	local limiter = limiters[player]
	if not limiter then
		if not player.Parent then
			return { ok = false, reason = "notReady" } -- already gone; a new limiter would never be freed
		end
		limiter = Requests.newLimiter()
		limiters[player] = limiter
	end

	local reason = Requests.reject(limiter, name, payload, os.clock())
	if reason then
		countRejection(player, reason)
		return { ok = false, reason = reason }
	end

	local ok, result = pcall(handlers[name :: string], player, payload)
	if not ok then
		Telemetry.report("requestFailed", name :: string, tostring(result))
		return { ok = false, reason = "serverError" }
	end
	return result
end

-- Registers what a request does. Its row in Requests.rules must exist. Call before `start`.
function Gateway.handle(name: string, handler: Handler)
	assert(Requests.rules[name], `{name} is not in Requests.rules`)
	assert(not handlers[name], `{name} already has a handler`)
	handlers[name] = handler
end

function Gateway.notify(player: Player, name: string, payload: any)
	notifyRemote:FireClient(player, name, payload)
end

-- Opens the gate, once every request has its handler.
function Gateway.start()
	for name in Requests.rules do
		assert(handlers[name], `{name} has no handler`)
	end
	Players.PlayerRemoving:Connect(function(player)
		limiters[player] = nil
	end)
	requestRemote.OnServerInvoke = receive
end

return Gateway
