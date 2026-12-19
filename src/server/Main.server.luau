--!strict
-- Starts the server. Handlers and callbacks are registered first, then players are let in.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gateway = require("./Gateway")
local PlayerData = require("./PlayerData")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)

assert(workspace:FindFirstChild("SpawnLocation"), "The place file has no Workspace.SpawnLocation")

Gateway.handle("profile.get", PlayerData.clientProfile)
Gateway.handle("profile.retry", PlayerData.retryLoad)

-- Temporary: proves that client, server, rules and saving work together. U2 removes it.
Gateway.handle("test.add", function(player)
	return PlayerData.update(player, function(profile)
		return ProfileRules.addCoins(profile, 1)
	end)
end)

PlayerData.start()
Gateway.start()
