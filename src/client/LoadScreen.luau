--!strict
-- Covers everything until the profile is here: "Loading", or screen M16 when loading failed.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interface = require("./Interface")
local Network = require("./Network")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")

local RETRIES_BEFORE_REJOIN = 3
local DISPLAY_ORDER = 40

local LoadScreen = {}

function LoadScreen.start()
	local screen = Instance.new("ScreenGui")
	screen.Name = "LoadScreen"
	screen.DisplayOrder = DISPLAY_ORDER
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.None

	local cover = Instance.new("Frame")
	cover.Name = "Cover"
	cover.Size = UDim2.fromScale(1, 1)
	cover.BackgroundColor3 = Theme.colors.paper
	cover.BorderSizePixel = 0
	cover.Active = true -- nothing underneath can be pressed
	cover.Parent = screen

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.AnchorPoint = Vector2.new(0.5, 0.5)
	content.Position = UDim2.fromScale(0.5, 0.5)
	content.Size = UDim2.fromScale(0.8, 0)
	content.AutomaticSize = Enum.AutomaticSize.Y
	content.BackgroundTransparency = 1
	content.Parent = cover
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, Theme.gap)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Parent = content

	local title = Interface.label("", true)
	title.LayoutOrder = 1
	title.Parent = content
	local body = Interface.label("")
	body.LayoutOrder = 2
	body.Parent = content

	local retries = 0
	local retryButton: TextButton

	local function showLoading()
		title.Text = Strings.text("data.loading")
		body.Visible = false
		retryButton.Visible = false
	end

	local function showFailed()
		if Interface.profile() then
			return -- the profile came after all, for example while a reply was lost
		end
		title.Text = Strings.text("data.failed")
		body.Text = Strings.text(if retries >= RETRIES_BEFORE_REJOIN then "data.rejoin" else "data.failedBody")
		body.Visible = true
		retryButton.Visible = true
	end

	retryButton = Interface.button({
		textKey = "data.retry",
		style = "primary",
		onPress = function()
			retries += 1
			showLoading()
			local result = Network.request("profile.retry")
			if not result or not result.ok then
				retries -= 1 -- this one was never started
				showFailed()
				Interface.notify(if result then `reason.{result.reason}` else "request.noReply")
			end
		end,
	})
	retryButton.LayoutOrder = 3
	retryButton.Parent = content

	showLoading()
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	Network.on("profile.failed", showFailed)
	Interface.onProfile(function()
		screen.Enabled = false
	end)
end

return LoadScreen
