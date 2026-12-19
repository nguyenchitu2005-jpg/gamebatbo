--!strict
-- Starts the server. Handlers and callbacks are registered first, then players are let in.

local Duels = require("./Duels")
local Forest = require("./Forest")
local Gateway = require("./Gateway")
local Homes = require("./Homes")
local PlayerData = require("./PlayerData")
local Shop = require("./Shop")

assert(workspace:FindFirstChild("SpawnLocation"), "The place file has no Workspace.SpawnLocation")

Gateway.handle("profile.get", PlayerData.clientProfile)
Gateway.handle("profile.retry", PlayerData.retryLoad)
Gateway.handle("catch.swing", Forest.swing)
Gateway.handle("hint.seen", PlayerData.hintSeen)
PlayerData.onReady(PlayerData.recordReachedSteps)
PlayerData.onChanged(PlayerData.recordReachedSteps)
for name, handler in Homes.handlers do
	Gateway.handle(name, handler)
end
for name, handler in Duels.handlers do
	Gateway.handle(name, handler)
end
for name, handler in Shop.handlers do
	Gateway.handle(name, handler)
end

Forest.start()
Homes.start()
Duels.start()
Shop.start()
PlayerData.start()
Gateway.start()
