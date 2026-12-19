--!strict
-- The server's error log: what went wrong, where, and the message, never who (BR5.1).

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

return Telemetry
