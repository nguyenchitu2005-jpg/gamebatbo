--!strict
-- The forest keeper by the gate: talking to them shows the quest and takes its reward.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interface = require("./Interface")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Screen = require("./Screen")
local Strings = require(ReplicatedStorage.Shared.Strings)

local TALK_DISTANCE = 12

local QuestUI = {}

local function open()
	Interface.openPanel("quest", function(body)
		Screen.title(body).Text = Strings.text("quest.title")
		local area = Screen.scroll(body, nil)
		Screen.list(area, Enum.FillDirection.Vertical, 16)
		Screen.keepDrawn(body, function()
			local profile = Interface.profile()
			if not profile then
				return
			end
			local quest = ProfileRules.currentQuest(profile)
			local progress = profile.quest.progress
			Screen.clear(area)
			Screen.text(area, 1, Strings.text(`quest.{quest.event}`, { target = quest.target }))
			Screen.text(area, 2, Strings.text("quest.progress", { progress = progress, target = quest.target }))
			Screen.text(area, 3, Strings.text("quest.reward", { coins = quest.coins }))
			local claim = Screen.button(area, 4, "quest.claim", function()
				local ok, coins = Screen.send("quest.claim", {})
				if ok then
					Interface.notify("quest.claimed", { coins = coins })
				end
			end)
			Screen.setButton(claim, Strings.text("quest.claim"), progress >= quest.target)
		end)
	end)
end

-- The keeper is part of the place file; a place without one simply has no quests to take.
function QuestUI.start()
	local keeper = workspace:WaitForChild("QuestGiver", 15)
	local body = if keeper then keeper:WaitForChild("Body", 15) else nil
	if not body then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = Strings.text("quest.keeper")
	prompt.ActionText = Strings.text("quest.talk")
	prompt.MaxActivationDistance = TALK_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(open)
	prompt.Parent = body
end

return QuestUI
