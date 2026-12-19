--!strict
-- Starts the client. Screens register what they listen to first, then notices are let in.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CatchUI = require("./CatchUI")
local DuelUI = require("./DuelUI")
local HomeUI = require("./HomeUI")
local HomeWorld = require("./HomeWorld")
local Interface = require("./Interface")
local LoadScreen = require("./LoadScreen")
local Network = require("./Network")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local ShelfUI = require("./ShelfUI")
local ShopUI = require("./ShopUI")
local Sneak = require("./Sneak")
local Sounds = require("./Sounds")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")
local Types = require(ReplicatedStorage.Shared.Types)

-- Before any screen is built, as texts are read while building.
Strings.setLanguage(Strings.languageOf(Players.LocalPlayer.LocaleId))

LoadScreen.start()

-- A number in the top row that follows the profile.
local function addHudLabel(name: string, order: number, textOf: (profile: Types.ClientProfile) -> string)
	Interface.addHudItem(name, order, function(slot)
		local label = Interface.label("")
		label.AutomaticSize = Enum.AutomaticSize.XY
		label.Size = UDim2.fromOffset(0, 0)
		label.TextWrapped = false
		label.BackgroundTransparency = 0
		label.BackgroundColor3 = Theme.colors.paper
		label.Parent = slot
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, Theme.gapSmall)
		padding.PaddingRight = UDim.new(0, Theme.gapSmall)
		padding.PaddingTop = UDim.new(0, Theme.gapSmall)
		padding.PaddingBottom = UDim.new(0, Theme.gapSmall)
		padding.Parent = label
		Interface.onProfile(function(profile)
			label.Text = textOf(profile)
		end)
	end)
end

addHudLabel("coins", 1, function(profile)
	return Strings.text("hud.coins", { coins = profile.coins })
end)
addHudLabel("bag", 2, function(profile)
	local used, capacity = ProfileRules.bagUsage(profile)
	return Strings.text(if used >= capacity then "hud.bagFull" else "hud.bag", { used = used, capacity = capacity })
end)

CatchUI.start()
HomeUI.start()
ShelfUI.start()
ShopUI.start()
HomeWorld.start()
DuelUI.start()
Sounds.start()
Sneak.start()

Network.start()
-- The server's first notice may have been sent before this script ran.
Network.refreshProfile()
