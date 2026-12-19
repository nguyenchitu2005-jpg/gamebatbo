--!strict
-- Starts the client. Screens register what they listen to first, then notices are let in.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Interface = require("./Interface")
local LoadScreen = require("./LoadScreen")
local Network = require("./Network")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")

-- Before any screen is built, as texts are read while building.
Strings.setLanguage(Strings.languageOf(Players.LocalPlayer.LocaleId))

LoadScreen.start()

Interface.addHudItem("coins", 1, function(slot)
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
		label.Text = Strings.text("hud.coins", { coins = profile.coins })
	end)
end)

-- Temporary: the test button. U2 removes this block.
Interface.addHudItem("testAdd", 100, function(slot)
	local button = Interface.button({
		textKey = "test.add",
		style = "primary",
		onPress = function()
			local before = Interface.profile()
			local result = Network.request("test.add")
			local after = Interface.profile()
			if result and not result.ok then
				Interface.notify(`reason.{result.reason}`)
			elseif not result and before and after and before.coins == after.coins then
				Interface.notify("request.noReply")
			end
		end,
	})
	button.Parent = slot
end)

-- Temporary, Studio only: press P for a sample panel, bar and question. U2 removes this block.
if RunService:IsStudio() then
	UserInputService.InputBegan:Connect(function(input, isHandled)
		if isHandled or input.KeyCode ~= Enum.KeyCode.P then
			return
		end
		Interface.openPanel("sample", function(body)
			local bar = Interface.bar({
				colorName = "xp",
				textFor = function(value, max)
					return `{value}/{max}`
				end,
			})
			bar.Position = UDim2.fromOffset(0, Theme.mainButtonHeight)
			bar:SetAttribute("Value", 45)
			bar.Parent = body
			local button = Interface.button({
				textKey = "data.retry",
				style = "danger",
				onPress = function()
					local answer = Interface.confirm({
						titleKey = "data.failed",
						bodyKey = "data.failedBody",
						safeKey = "button.close",
						dangerKey = "data.retry",
					})
					bar:SetAttribute("Value", if answer then 100 else 0)
				end,
			})
			button.Position = UDim2.fromOffset(0, 2 * Theme.mainButtonHeight)
			button.Parent = body
		end)
	end)
end

Network.start()
-- The server's first notice may have been sent before this script ran.
Network.refreshProfile()
