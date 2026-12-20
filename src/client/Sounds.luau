--!strict
-- The ten sounds, made from files that come with Roblox, the music and weather loops, and their switch. Only on this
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

-- Loops from Roblox's free audio library: music all the time, and the noise of the weather.
local MUSIC = { asset = "rbxassetid://130393141173748", volume = 0.35 } -- "Cedar Forest No Wind"
local AMBIENCE: { [string]: { asset: string, volume: number } } = {
	sunny = { asset = "rbxassetid://9112807051", volume = 0.35 }, -- birds at dawn
	fog = { asset = "rbxassetid://9112807051", volume = 0.2 },
	rain = { asset = "rbxassetid://9112853286", volume = 0.6 },
	night = { asset = "rbxassetid://9112764573", volume = 0.45 }, -- crickets
}

local players: { [string]: AudioPlayer } = {}
local loops: { AudioPlayer } = {}
local isOn = true

local Sounds = {}

function Sounds.play(name: string)
	local player = players[name]
	if isOn and player then
		player.TimePosition = 0
		player:Play()
	end
end

local function newPlayer(name: string, asset: string, output: AudioDeviceOutput): AudioPlayer
	local player = Instance.new("AudioPlayer")
	player.Name = name
	player.Asset = asset
	player.Parent = output
	local wire = Instance.new("Wire")
	wire.SourceInstance = player
	wire.TargetInstance = output
	wire.Parent = player
	return player
end

-- Starts or stops the loops with the switch.
local function playLoops()
	for _, loop in loops do
		if isOn then
			loop:Play()
		else
			loop:Stop()
		end
	end
end

local function startLoops(output: AudioDeviceOutput)
	local music = newPlayer("Music", MUSIC.asset, output)
	music.Volume = MUSIC.volume
	music.Looping = true
	local ambience = newPlayer("Ambience", AMBIENCE.sunny.asset, output)
	ambience.Looping = true
	loops = { music, ambience }
	local function follow()
		local look = AMBIENCE[workspace:GetAttribute("Weather") :: string? or "sunny"] or AMBIENCE.sunny
		ambience.Volume = look.volume
		if ambience.Asset ~= look.asset then
			ambience.Asset = look.asset
			if isOn then
				ambience:Play()
			end
		end
	end
	workspace:GetAttributeChangedSignal("Weather"):Connect(follow)
	follow()
	playLoops()
end

function Sounds.start()
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = SoundService
	for name, sound in SOUNDS do
		local player = newPlayer(name, `rbxasset://sounds/{sound.file}`, output)
		player.PlaybackSpeed = sound.speed
		players[name] = player
	end

	startLoops(output)

	Interface.addMenuItem("sound", MENU_ORDER, function(slot)
		local button: TextButton
		button = Screen.button(slot, 0, "sound.on", function()
			isOn = not isOn
			Screen.setButton(button, Strings.text(if isOn then "sound.on" else "sound.off"), true)
			playLoops()
		end)
	end)
end

return Sounds
