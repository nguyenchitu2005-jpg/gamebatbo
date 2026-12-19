--!strict
-- The ten sounds, made from files that come with Roblox, and the switch in the menu. Only on this
-- player's device, and the switch lasts for this visit. Every sound has its words on screen as well.

local SoundService = game:GetService("SoundService")

local Interface = require("./Interface")
local Screen = require("./Screen")
local Strings = require(game:GetService("ReplicatedStorage").Shared.Strings)

local MENU_ORDER = 3

-- A file in rbxasset://sounds and its playback speed. The four moves use their own names.
local SOUNDS: { [string]: { file: string, speed: number } } = {
	caught = { file = "volume_slider.ogg", speed = 1 },
	miss = { file = "action_jump_land.mp3", speed = 0.7 },
	fled = { file = "action_falling.ogg", speed = 1.6 },
	levelUp = { file = "volume_slider.ogg", speed = 1.5 },
	win = { file = "action_get_up.mp3", speed = 1.4 },
	lose = { file = "oof.ogg", speed = 0.8 },
	ram = { file = "impact_explosion_03.mp3", speed = 1.8 },
	grab = { file = "action_jump.mp3", speed = 1.4 },
	guard = { file = "action_footsteps_plastic.mp3", speed = 0.8 },
	toss = { file = "impact_water.mp3", speed = 1.3 },
}

local players: { [string]: AudioPlayer } = {}
local isOn = true

local Sounds = {}

function Sounds.play(name: string)
	local player = players[name]
	if isOn and player then
		player.TimePosition = 0
		player:Play()
	end
end

function Sounds.start()
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = SoundService
	for name, sound in SOUNDS do
		local player = Instance.new("AudioPlayer")
		player.Name = name
		player.Asset = `rbxasset://sounds/{sound.file}`
		player.PlaybackSpeed = sound.speed
		player.Parent = output
		local wire = Instance.new("Wire")
		wire.SourceInstance = player
		wire.TargetInstance = output
		wire.Parent = player
		players[name] = player
	end

	Interface.addMenuItem("sound", MENU_ORDER, function(slot)
		local button: TextButton
		button = Screen.button(slot, 0, "sound.on", function()
			isOn = not isOn
			Screen.setButton(button, Strings.text(if isOn then "sound.on" else "sound.off"), true)
		end)
	end)
end

return Sounds
