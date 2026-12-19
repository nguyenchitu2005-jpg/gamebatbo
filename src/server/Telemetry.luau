--!strict
-- The server's error log: what went wrong, where, and the message, never who (BR5.1). And the first
-- steps of a player, sent to Roblox analytics.

local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")

local LogText = require("./LogText")

local Telemetry = {}

-- Never throws: a failing log must not break the game.
function Telemetry.report(kind: string, place: string, detail: string)
	local ok = pcall(function()
		local names: { string } = {}
		local ids: { [string]: boolean } = {}
		for _, player in Players:GetPlayers() do
			table.insert(names, player.Name)
			table.insert(names, player.DisplayName)
			ids[tostring(player.UserId)] = true
		end
		warn(`[{kind}] {place}: {LogText.scrub(detail, names, ids)}`)
	end)
	if not ok then
		warn(`[{kind}] {place}: the message could not be cleaned, so it was left out`)
	end
end

-- One custom event per step, as a funnel would count the earlier steps as done (FR11.1). Not retried.
function Telemetry.step(player: Player, step: string)
	local ok, message = pcall(function()
		AnalyticsService:LogCustomEvent(player, `step_{step}`)
	end)
	if not ok then
		Telemetry.report("analyticsFailed", "Telemetry.step", tostring(message))
	end
end

return Telemetry
