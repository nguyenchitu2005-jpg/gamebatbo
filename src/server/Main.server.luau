--!strict
-- Starts the server. Handlers and callbacks are registered first, then players are let in.

local Forest = require("./Forest")
local Gateway = require("./Gateway")
local PlayerData = require("./PlayerData")

assert(workspace:FindFirstChild("SpawnLocation"), "The place file has no Workspace.SpawnLocation")

Gateway.handle("profile.get", PlayerData.clientProfile)
Gateway.handle("profile.retry", PlayerData.retryLoad)
Gateway.handle("catch.swing", Forest.swing)

Forest.start()
PlayerData.start()
Gateway.start()
