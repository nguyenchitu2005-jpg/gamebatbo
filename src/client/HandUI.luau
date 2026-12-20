--!strict
-- [Put away] in the HUD while a beetle is in the hand.

local Players = game:GetService("Players")

local Interface = require("./Interface")
local Screen = require("./Screen")

local HUD_ORDER = 102

local HandUI = {}

function HandUI.start()
	local player = Players.LocalPlayer
	local button: TextButton
	local function refresh()
		local character = player.Character
		button.Visible = character ~= nil and character:GetAttribute("HeldBeetle") ~= nil
	end
	local function watch(character: Model)
		character:GetAttributeChangedSignal("HeldBeetle"):Connect(refresh)
		refresh()
	end
	Interface.addHudItem("handButton", HUD_ORDER, function(slot)
		button = Screen.button(slot, 0, "hand.putAway", function()
			Screen.send("beetle.hold", {})
		end)
		refresh()
		player.CharacterAdded:Connect(watch)
		if player.Character then
			watch(player.Character)
		end
	end)
end

return HandUI
