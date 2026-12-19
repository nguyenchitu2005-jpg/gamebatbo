--!strict
-- Removes what could identify a player from a log line. No Roblox calls, so Lune tests it.

local MIN_ID_DIGITS = 5

local LogText = {}

-- `names` are the names of the players here. `ids` are their user ids as text, for the few that are
-- too short to be recognised by length.
function LogText.scrub(text: string, names: { string }, ids: { [string]: boolean }): string
	local longestFirst = table.clone(names)
	table.sort(longestFirst, function(a: string, b: string)
		return #a > #b
	end)
	for _, name in longestFirst do
		if name ~= "" then
			local pattern = string.gsub(name, "%p", "%%%0")
			text = string.gsub(text, pattern, "<player>")
		end
	end
	local scrubbed = string.gsub(text, "%d+", function(digits: string): string
		return if #digits >= MIN_ID_DIGITS or ids[digits] then "<id>" else digits
	end)
	return scrubbed
end

return LogText
