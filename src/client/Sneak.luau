--!strict
-- Switches between walking and sneaking: the HUD button, Left Ctrl, or L3 on a gamepad.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Interface = require("./Interface")
local Strings = require(ReplicatedStorage.Shared.Strings)

local HUD_ORDER = 101

local Sneak = {}

function Sneak.start()
	local player = Players.LocalPlayer
	local isSneaking = false
	local button: TextButton

	local function applySpeed(character: Model)
		local humanoid = character:WaitForChild("Humanoid") :: Humanoid
		humanoid.WalkSpeed = if isSneaking then BeetleData.walking.sneakSpeed else BeetleData.walking.normalSpeed
	end

	local function toggle()
		isSneaking = not isSneaking
		button.Text = Strings.text(if isSneaking then "sneak.on" else "sneak.off")
		button.Interactable = true -- Interface leaves this to us once the text has changed
		if player.Character then
			task.spawn(applySpeed, player.Character)
		end
	end

	Interface.addHudItem("sneak", HUD_ORDER, function(slot)
		button = Interface.button({ textKey = "sneak.off", style = "normal", onPress = toggle })
		button.Parent = slot
	end)
	UserInputService.InputBegan:Connect(function(input, isHandled)
		if not isHandled and (input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.ButtonL3) then
			toggle()
		end
	end)
	-- A new character starts at the normal speed.
	player.CharacterAdded:Connect(applySpeed)
	if player.Character then
		task.spawn(applySpeed, player.Character)
	end
end

return Sneak
