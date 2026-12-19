--!strict
-- Feeding, screen M5. Every number shown is worked out with the same Progression functions as the
-- server; the server still decides (BR4.2).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Hints = require("./Hints")
local Interface = require("./Interface")
local Progression = require(ReplicatedStorage.Shared.Progression)
local Screen = require("./Screen")
local Sounds = require("./Sounds")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")

local FOOD_ORDER = { "small", "medium", "large" }
local LEVEL_UP_SECONDS = 2

local FeedUI = {}

-- Opens M5 for one beetle. Closing it shows `returnTo` again.
function FeedUI.open(beetleId: string, returnTo: string)
	local foodId = "medium"
	Hints.show("feed")
	Interface.openPanel("feed", function(body)
		local title = Screen.title(body)
		local footer = Screen.footer(body)
		local area = Screen.scroll(body, footer)
		Screen.list(area, Enum.FillDirection.Vertical, Theme.gapSmall)

		local bar = Interface.bar({
			colorName = "xp",
			textFor = function(value, max)
				return if max <= 0
					then Strings.text("feed.maxLevel")
					else Strings.text("feed.xpBar", { xp = value, max = max })
			end,
		})
		bar.LayoutOrder = 1
		bar.Parent = area
		local options = Screen.column(area, 2)
		local after = Screen.text(area, 3, "")
		local coinsLeft = Screen.text(area, 4, "")

		local feedButton: TextButton
		feedButton = Screen.button(footer, 1, "bag.feed", function()
			local profile = Interface.profile()
			local before = if profile and profile.beetles[beetleId] then profile.beetles[beetleId].level else 0
			local ok, value = Screen.send("beetle.feed", { beetleId = beetleId, foodId = foodId })
			if ok and value.level > before then
				Sounds.play("levelUp")
				-- The bigger beetle on the shelf is the server's part (BR4.4).
				local notice = Interface.label(`⬆ {Strings.text("level.up", { level = value.level })}`, true)
				notice.LayoutOrder = 0
				notice.Parent = area
				task.delay(LEVEL_UP_SECONDS, notice.Destroy, notice)
			end
		end)

		Screen.keepDrawn(body, function()
			local profile = Interface.profile()
			local beetle = if profile then profile.beetles[beetleId] else nil
			if not profile or not beetle then
				return -- let go or gone meanwhile; the panel stays until closed
			end
			title.Text = Strings.text("feed.title", { beetle = Screen.describe(beetle) })
			local toNext = Progression.xpToNext(beetle.level)
			bar:SetAttribute("Max", toNext or 0)
			bar:SetAttribute("Value", if toNext then beetle.xp else 0)

			local hasDouble = profile.ownedPasses.doubleXp == true
			Screen.clear(options)
			for index, id in FOOD_ORDER do
				local food = BeetleData.foods[id]
				local text = Strings.text(if hasDouble then "feed.optionDouble" else "feed.option", {
					food = Strings.text(food.nameKey),
					xp = Progression.gainedXp(food.xp, hasDouble),
					price = food.coinPrice,
				})
				local option = Screen.button(options, index, food.nameKey, function()
					foodId = id
					Screen.redraw()
				end)
				option.Text = `{if id == foodId then "(•)" else "( )"} {text}`
			end

			local food = BeetleData.foods[foodId]
			if not toNext then
				after.Text = Strings.text("feed.afterMax")
				coinsLeft.Text = ""
				Screen.setButton(feedButton, Strings.text("feed.maxLevel"), false)
				return
			end
			local level = Progression.addXp(beetle.level, beetle.xp, Progression.gainedXp(food.xp, hasDouble))
			after.Text = if level >= BeetleData.growth.maxLevel
				then Strings.text("feed.afterMax")
				else Strings.text("feed.afterLevel", { level = level })
			coinsLeft.Text = Strings.text("feed.coinsLeft", { coins = math.max(profile.coins - food.coinPrice, 0) })
			if profile.coins < food.coinPrice then
				Screen.setButton(
					feedButton,
					Strings.text("coins.short", { coins = food.coinPrice - profile.coins }),
					false
				)
			else
				Screen.setButton(feedButton, Strings.text("feed.button", { price = food.coinPrice }), true)
			end
		end)
	end, returnTo)
end

return FeedUI
