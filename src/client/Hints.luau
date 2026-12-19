--!strict
-- The hints for a new player, each shown once per account (BR1.1). Screens call `show` whenever the
-- moment of a hint happens, as often as they like.

local Interface = require("./Interface")
local Network = require("./Network")

local shown: { [string]: boolean } = {} -- in this visit, as the server's note arrives a moment later

local Hints = {}

-- `hintKey` is one of BeetleData.hintKeys. Without a profile this waits for the next call.
function Hints.show(hintKey: string)
	local profile = Interface.profile()
	if shown[hintKey] or not profile then
		return
	end
	shown[hintKey] = true
	if not profile.seenHints[hintKey] then
		Interface.notify(`hint.{hintKey}`)
		task.spawn(Network.request, "hint.seen", { hintKey = hintKey })
	end
end

return Hints
