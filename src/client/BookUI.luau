--!strict
-- The beetle book: every species, what is known of it, and how many the player has found and caught.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Interface = require("./Interface")
local Progression = require(ReplicatedStorage.Shared.Progression)
local Screen = require("./Screen")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")
local Types = require(ReplicatedStorage.Shared.Types)

local HUD_ORDER = 103

local BookUI = {}

-- Rarest last, and by name id within a tier.
local function speciesInOrder(): { string }
	local ids = {}
	for id in BeetleData.species do
		table.insert(ids, id)
	end
	table.sort(ids, function(a, b)
		local first = table.find(BeetleData.tierOrder, BeetleData.species[a].tierId) :: number
		local second = table.find(BeetleData.tierOrder, BeetleData.species[b].tierId) :: number
		if first ~= second then
			return first < second
		end
		return a < b
	end)
	return ids
end

-- What the journal holds, with the beetles owned from before there was a journal.
local function known(profile: Types.ClientProfile): { [string]: number }
	local journal = table.clone(profile.journal)
	for _, beetle in profile.beetles do
		journal[beetle.speciesId] = math.max(journal[beetle.speciesId] or 0, 1)
	end
	return journal
end

local function details(speciesId: string, caught: number): string
	local species = BeetleData.species[speciesId]
	local weight = BeetleData.weights[species.tierId]
	local weathers = {}
	for _, name in BeetleData.weatherOrder do
		if table.find(BeetleData.weathers[name], speciesId) then
			table.insert(weathers, Strings.text(`weather.{name}`))
		end
	end
	local perMinute = Progression.coinsPerMinute({ speciesId = speciesId, level = 1, xp = 0 })
	return table.concat({
		`{Strings.text(species.nameKey)}  ({Strings.text(BeetleData.tiers[species.tierId].nameKey)})`,
		Strings.text("book.habitat", { place = Strings.text(`habitat.{BeetleData.habitats[speciesId]}`) }),
		Strings.text("book.weather", { weather = table.concat(weathers, ", ") }),
		Strings.text("book.weight", { low = weight[1], high = weight[2] }),
		Strings.text("book.stats", { health = species.stats.health, attack = species.stats.attack }),
		Strings.text("shelf.rate", { coins = string.format("%.2f", perMinute / 60) }),
		Strings.text("book.caught", { count = caught }),
	}, "\n")
end

local function open()
	local chosen: string? = nil
	Interface.openPanel("book", function(body)
		local title = Screen.title(body)
		local footer = Screen.footer(body)
		local info = Screen.text(footer, 1, Strings.text("book.pick"))
		local area = Screen.scroll(body, footer)
		Screen.grid(area, 5, 118)
		Screen.keepDrawn(body, function()
			local profile = Interface.profile()
			if not profile then
				return
			end
			local journal = known(profile)
			Screen.clear(area)
			local found, caught, total = 0, 0, 0
			for order, speciesId in speciesInOrder() do
				local species = BeetleData.species[speciesId]
				local count = journal[speciesId]
				total += 1
				found += if count then 1 else 0
				caught += if count and count > 0 then 1 else 0
				local cell = Instance.new("TextButton")
				cell.Name = speciesId
				cell.LayoutOrder = order
				cell.Text = ""
				cell.BackgroundColor3 = if count then Theme.colors.white else Theme.colors.track
				local corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(0, Theme.corner)
				corner.Parent = cell
				local edge = Instance.new("UIStroke")
				edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				edge.Color = Theme.tierColors[species.tierId].background
				edge.Thickness = if chosen == speciesId then 5 else 3
				edge.Parent = cell
				local view = Interface.beetlePicture(species.modelName)
				view.Size = UDim2.new(1, 0, 1, -22)
				-- Not found yet: only its shape.
				if not count then
					view.ImageColor3 = Color3.new(0, 0, 0)
					view.ImageTransparency = 0.35
				end
				view.Parent = cell
				local name = Interface.label(if count then Strings.text(species.nameKey) else "???")
				name.AnchorPoint = Vector2.new(0, 1)
				name.Position = UDim2.fromScale(0, 1)
				name.TextSize = 14
				name.TextTruncate = Enum.TextTruncate.AtEnd
				name.Parent = cell
				cell.Activated:Connect(function()
					chosen = speciesId
					Screen.redraw()
				end)
				cell.Parent = area
			end
			title.Text = Strings.text("book.title", { found = found, caught = caught, total = total })
			if chosen then
				local count = journal[chosen]
				info.Text = if count then details(chosen, count) else Strings.text("book.unknown")
			end
		end)
	end)
end

function BookUI.start()
	Interface.addHudItem("bookButton", HUD_ORDER, function(slot)
		Screen.button(slot, 0, "book.open", open)
	end)
end

return BookUI
