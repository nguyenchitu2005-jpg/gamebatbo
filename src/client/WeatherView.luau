--!strict
-- Draws the weather the server names: the light, the air, falling rain and a small label at the top.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Interface = require("./Interface")
local Screen = require("./Screen")
local Strings = require(ReplicatedStorage.Shared.Strings)

local CHANGE_SECONDS = 6
local RAIN_HEIGHT = 22
local HUD_ORDER = 30

type Look = { clock: number, brightness: number, density: number, air: Color3, ambient: Color3 }

local LOOKS: { [string]: Look } = {
	sunny = {
		clock = 14,
		brightness = 2.5,
		density = 0.26,
		air = Color3.fromRGB(199, 220, 235),
		ambient = Color3.fromRGB(128, 128, 128),
	},
	rain = {
		clock = 13,
		brightness = 1.2,
		density = 0.4,
		air = Color3.fromRGB(130, 145, 165),
		ambient = Color3.fromRGB(105, 115, 130),
	},
	fog = {
		clock = 9,
		brightness = 1.6,
		density = 0.55,
		air = Color3.fromRGB(225, 228, 228),
		ambient = Color3.fromRGB(150, 150, 150),
	},
	night = {
		clock = 20.5,
		brightness = 1.5,
		density = 0.3,
		air = Color3.fromRGB(70, 85, 130),
		ambient = Color3.fromRGB(110, 120, 170),
	},
}

local WeatherView = {}

local function newRain(): (Part, ParticleEmitter)
	local cloud = Instance.new("Part")
	cloud.Name = "RainCloud"
	cloud.Anchored = true
	cloud.CanCollide = false
	cloud.CanQuery = false
	cloud.CanTouch = false
	cloud.Transparency = 1
	cloud.Size = Vector3.new(60, 1, 60)
	local drops = Instance.new("ParticleEmitter")
	drops.Texture = "rbxasset://textures/particles/smoke_main.dds"
	drops.EmissionDirection = Enum.NormalId.Bottom
	drops.Rate = 500
	drops.Lifetime = NumberRange.new(0.8)
	drops.Speed = NumberRange.new(55)
	drops.Size = NumberSequence.new(0.8)
	drops.Squash = NumberSequence.new(3) -- long thin streaks
	drops.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
	drops.Color = ColorSequence.new(Color3.fromRGB(190, 210, 255))
	drops.Transparency = NumberSequence.new(0.25)
	drops.LightInfluence = 0
	drops.Enabled = false
	drops.Parent = cloud
	cloud.Parent = workspace
	return cloud, drops
end

function WeatherView.start()
	local cloud, drops = newRain()
	local label: TextButton? = nil
	Interface.addHudItem("weather", HUD_ORDER, function(slot)
		label = Screen.button(slot, 0, "weather.sunny", function() end)
	end, "bottomRight")

	local function apply()
		local name = workspace:GetAttribute("Weather") :: string? or "sunny"
		local look = LOOKS[name] or LOOKS.sunny
		local info = TweenInfo.new(CHANGE_SECONDS)
		TweenService:Create(Lighting, info, {
			ClockTime = look.clock,
			Brightness = look.brightness,
			OutdoorAmbient = look.ambient,
		}):Play()
		local air = Lighting:FindFirstChildOfClass("Atmosphere")
		if air then
			TweenService:Create(air, info, { Density = look.density, Color = look.air }):Play()
		end
		drops.Enabled = name == "rain"
		if label then
			label.Text = Strings.text(`weather.{name}`)
		end
		Screen.redraw() -- the odds on an open panel follow the weather
	end
	workspace:GetAttributeChangedSignal("Weather"):Connect(apply)
	apply()

	RunService.PreRender:Connect(function()
		local camera = workspace.CurrentCamera
		if drops.Enabled and camera then
			cloud.Position = camera.CFrame.Position + Vector3.new(0, RAIN_HEIGHT, 0)
		end
	end)
end

return WeatherView
