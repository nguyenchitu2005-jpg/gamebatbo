--!strict
-- The bar at the bottom: the bag, then four slots for the nets and beetles the player wants at hand.
-- A press holds that beetle or takes that net. Under it a click on an own glass case puts the held
-- beetle in.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local HomeUI = require("./HomeUI")
local HomeWorld = require("./HomeWorld")
local Interface = require("./Interface")
local Screen = require("./Screen")
local Strings = require(ReplicatedStorage.Shared.Strings)
local Theme = require("./Theme")
local Types = require(ReplicatedStorage.Shared.Types)

local SLOT = 72

local localPlayer = Players.LocalPlayer

local Hotbar = {}

local function held(): string?
	local character = localPlayer.Character
	return if character then character:GetAttribute("HeldBeetle") :: string? else nil
end

local function newSlot(parent: Instance, order: number, isChosen: boolean, onPress: () -> ()): TextButton
	local button = Instance.new("TextButton")
	button.Name = `Slot{order}`
	button.LayoutOrder = order
	button.Size = UDim2.fromOffset(SLOT, SLOT)
	button.BackgroundColor3 = if isChosen then Theme.colors.highlight else Theme.colors.paper
	button.Text = ""
	button.AutoButtonColor = true
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Theme.corner)
	corner.Parent = button
	local edge = Instance.new("UIStroke")
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Color = Theme.wood
	edge.Thickness = if isChosen then 4 else 2
	edge.Parent = button
	button.Activated:Connect(onPress)
	button.Parent = parent
	return button
end

local function caption(parent: Instance, text: string, atTop: boolean?): TextLabel
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0, if atTop then 0 else 1)
	label.Position = UDim2.fromScale(0, if atTop then 0 else 1)
	label.Size = UDim2.new(1, 0, 0, 18)
	label.BackgroundTransparency = 1
	label.Font = Theme.boldFont
	label.TextSize = 13
	label.TextColor3 = Theme.colors.ink
	label.Text = text
	label.ZIndex = 3
	label.Parent = parent
	return label
end

local function picture(parent: Instance, emoji: string)
	local label = Instance.new("TextLabel")
	label.Position = UDim2.fromOffset(8, 4)
	label.Size = UDim2.new(1, -16, 1, -22)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Text = emoji
	label.Parent = parent
end

local function press(item: string, beetle: Types.Beetle?)
	if Screen.isDuelling() then
		return
	end
	if beetle then
		-- A second press puts it away.
		Screen.send("beetle.hold", if held() == item then {} else { beetleId = item })
	elseif BeetleData.rackets[item] then
		Screen.send("beetle.hold", {})
		Screen.send("racket.use", { itemId = item })
	end
end

local function draw(row: Frame)
	local profile = Interface.profile()
	for _, child in row:GetChildren() do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	local bag = newSlot(row, 0, false, function()
		if not Screen.isDuelling() then
			HomeUI.openBag()
		end
	end)
	picture(bag, "🎒")
	caption(bag, Strings.text("bag.open"))
	if not profile then
		return
	end
	for slot = 1, BeetleData.hotbarSlots do
		local item = profile.hotbar[slot]
		local beetle = profile.beetles[item]
		if beetle and beetle.shelf ~= nil then
			beetle = nil -- it stands in a case now
		end
		local racket = BeetleData.rackets[item]
		local isChosen = (beetle ~= nil and held() == item)
			or (racket ~= nil and held() == nil and profile.activeRacket == item)
		local button = newSlot(row, slot, isChosen, function()
			press(item, beetle)
		end)
		if beetle then
			local species = BeetleData.species[beetle.speciesId]
			if species then
				local view = Interface.beetlePicture(species.modelName)
				view.Size = UDim2.new(1, 0, 1, -14)
				view.Parent = button
			end
			if beetle.weight then
				caption(button, Strings.text("beetle.weight", { kg = string.format("%.2f", beetle.weight) }))
			end
			if beetle.favorite then
				caption(button, "♥", true).TextColor3 = Color3.fromRGB(214, 40, 60)
			end
		elseif racket then
			picture(button, "🥅")
			caption(button, Strings.text(racket.nameKey))
		end
	end
end

-- The shelf of the own home under this screen point, if any.
local function caseAt(position: Vector2): number?
	local camera = workspace.CurrentCamera
	local shelves = HomeWorld.myShelves()
	if not camera or not shelves then
		return nil
	end
	local ray = camera:ScreenPointToRay(position.X, position.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { shelves }
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 200, params)
	local part: Instance? = if hit then hit.Instance else nil
	while part and part.Parent ~= shelves do
		part = part.Parent
	end
	return if part then tonumber(part.Name) else nil
end

local function onClick(position: Vector2)
	local beetleId = held()
	if not beetleId or Screen.isDuelling() or Interface.isPanelOpen() then
		return
	end
	local shelf = caseAt(position)
	if shelf then
		Screen.send("shelf.place", { beetleId = beetleId, shelf = shelf })
	end
end

function Hotbar.start()
	local screen = Instance.new("ScreenGui")
	screen.Name = "Hotbar"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 2
	local row = Instance.new("Frame")
	row.AnchorPoint = Vector2.new(0.5, 1)
	row.Position = UDim2.new(0.5, 0, 1, -8)
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.BackgroundTransparency = 1
	row.Parent = screen
	local list = Screen.list(row, Enum.FillDirection.Horizontal, 8)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	screen.Parent = localPlayer:WaitForChild("PlayerGui")

	local function redraw()
		draw(row)
	end
	redraw()
	Interface.onProfile(redraw)
	local function watch(character: Model)
		character:GetAttributeChangedSignal("HeldBeetle"):Connect(redraw)
		redraw()
	end
	localPlayer.CharacterAdded:Connect(watch)
	if localPlayer.Character then
		watch(localPlayer.Character)
	end
	UserInputService.InputBegan:Connect(function(input, isHandled)
		local kind = input.UserInputType
		if not isHandled and (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch) then
			onClick(Vector2.new(input.Position.X, input.Position.Y))
		end
	end)
	-- The HUD hides during a duel, and so does this.
	CollectionService:GetInstanceAddedSignal("ShelfBeetle"):Connect(redraw)
end

return Hotbar
