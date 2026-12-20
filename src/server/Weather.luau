--!strict
-- The weather of the server: a new one, never the same twice running, after every while. It is told to
-- everyone as an attribute of Workspace; the client draws it and the odds follow it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)

local Weather = {}

function Weather.start()
	local random = Random.new()
	local order = BeetleData.weatherOrder
	local current = 1
	workspace:SetAttribute("Weather", order[current])
	task.spawn(function()
		while true do
			task.wait(BeetleData.weatherSeconds)
			current = (current - 1 + random:NextInteger(1, #order - 1)) % #order + 1
			workspace:SetAttribute("Weather", order[current])
		end
	end)
end

return Weather
