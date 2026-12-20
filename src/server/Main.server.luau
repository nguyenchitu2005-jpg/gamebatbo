--!strict
-- Starts the server. Handlers and callbacks are registered first, then players are let in.

local Duels = require("./Duels")
local Forest = require("./Forest")
local Gateway = require("./Gateway")
local Hands = require("./Hands")
local Homes = require("./Homes")
local PlayerData = require("./PlayerData")
local ProfileRules = require(game:GetService("ReplicatedStorage").Shared.ProfileRules)
local Predators = require("./Predators")
local Shop = require("./Shop")
local Trades = require("./Trades")
local Weather = require("./Weather")

assert(workspace:FindFirstChild("SpawnLocation"), "The place file has no Workspace.SpawnLocation")

Gateway.handle("profile.get", PlayerData.clientProfile)
Gateway.handle("profile.retry", PlayerData.retryLoad)
Gateway.handle("catch.swing", Forest.swing)
Gateway.handle("beetle.hold", Hands.request)
Gateway.handle("beetle.favorite", function(player, payload)
	return PlayerData.update(player, function(profile)
		return ProfileRules.setFavorite(profile, payload.beetleId, payload.on)
	end)
end)
Gateway.handle("hotbar.set", function(player, payload)
	return PlayerData.update(player, function(profile)
		return ProfileRules.setSlot(profile, payload.slot, payload.item)
	end)
end)
Gateway.handle("quest.claim", function(player)
	return PlayerData.update(player, ProfileRules.claimQuest)
end)
Gateway.handle("hint.seen", PlayerData.hintSeen)
PlayerData.onReady(PlayerData.recordReachedSteps)
PlayerData.onChanged(PlayerData.recordReachedSteps)
for name, handler in Homes.handlers do
	Gateway.handle(name, handler)
end
for name, handler in Trades.handlers do
	Gateway.handle(name, handler)
end
for name, handler in Duels.handlers do
	Gateway.handle(name, handler)
end
for name, handler in Shop.handlers do
	Gateway.handle(name, handler)
end

Forest.start()
Hands.start()
Predators.start()
Weather.start()
Homes.start()
Duels.start()
Trades.start()
Shop.start()
PlayerData.start()
Gateway.start()
