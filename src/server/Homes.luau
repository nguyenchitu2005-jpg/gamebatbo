--!strict
-- The 12 homes: who owns which, what stands on the shelves and decor places, and the requests of U3.
-- What is built here replicates to every player, so a visitor sees it without being sent a profile.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Gateway = require("./Gateway")
local PlayerData = require("./PlayerData")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Progression = require(ReplicatedStorage.Shared.Progression)
local Telemetry = require("./Telemetry")
local Types = require(ReplicatedStorage.Shared.Types)

-- What stands on one shelf or decor place, and the key it was built from.
type Shown = { key: string, model: Model }

type Home = {
	number: number,
	model: Instance, -- Workspace.Homes.HomeNN
	spawn: BasePart,
	shelves: { BasePart }, -- by shelf number
	decorPlaces: { BasePart }, -- by decor place number
	signLabel: TextLabel,
	prompt: ProximityPrompt,
	owner: Player?,
	shown: { [BasePart]: Shown },
}

type Change = (profile: Types.Profile, payload: any, lockedBeetleId: string?) -> Types.Result<any>

local HOME_COUNT = 12
local CHARACTER_LIFT = 3 -- from the floor to the middle of a character
local ROOT_WAIT_SECONDS = 10
local SHELF_SIZE = 0.75 -- of the full size, so that the largest beetle stays inside its glass case
local LYING = CFrame.Angles(-math.pi / 2, 0, 0) -- on its legs, the head towards the visitor

-- HomeWorld on the client reads these names.
local BEETLE_TAG = "ShelfBeetle"
local PROMPT_NAME = "HomePrompt"

local homes: { Home } = {}
local shelfTransparency: { [BasePart]: number } = {} -- as in the place file, to show a hidden shelf again

local Homes = {}

local function homeOf(player: Player): Home?
	for _, home in homes do
		if home.owner == player then
			return home
		end
	end
	return nil
end

-- Building

-- The shelf itself and the glass case the place file may put in it, under "Case".
local function shelfParts(shelf: BasePart): { BasePart }
	local parts = { shelf }
	local case = shelf:FindFirstChild("Case")
	for _, child in if case then case:GetChildren() else {} do
		if child:IsA("BasePart") then
			table.insert(parts, child)
		end
	end
	return parts
end

local function setShelfShown(shelf: BasePart, isShown: boolean)
	for _, part in shelfParts(shelf) do
		part.Transparency = if isShown then shelfTransparency[part] else 1
		part.CanQuery = isShown -- a hidden case must not stop a click on the one behind it
	end
	shelf.CanCollide = isShown
end

-- Puts `model` on top of `part`, facing the same way, and keeps it from getting in anyone's way.
local function standOn(model: Model, part: BasePart, pose: CFrame?)
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
		end
	end
	local facing = if pose then part.CFrame * pose else part.CFrame
	model:PivotTo(facing)
	local box, size = model:GetBoundingBox()
	local top = part.Position.Y + part.Size.Y / 2
	-- The box is turned with the model, so its height is measured along the world's up.
	local up = box:VectorToObjectSpace(Vector3.yAxis):Abs()
	model:PivotTo(facing + Vector3.new(0, top - (box.Position.Y - size:Dot(up) / 2), 0))
end

-- Nil for a species this version does not know. Visitors read species and level from the attributes.
local function buildBeetle(beetle: Types.Beetle): Model?
	local species = BeetleData.species[beetle.speciesId]
	if not species then
		return nil
	end
	local model = (ReplicatedStorage.BeetleModels :: any)[species.modelName]:Clone() :: Model
	model.Name = "Beetle"
	model:ScaleTo(Progression.sizeOf(beetle.level) * SHELF_SIZE)
	model:SetAttribute("SpeciesId", beetle.speciesId)
	model:SetAttribute("Level", beetle.level)
	model:SetAttribute("Weight", beetle.weight)
	model:SetAttribute("CoinsPerSecond", Progression.coinsPerMinute(beetle) / 60)
	model:AddTag(BEETLE_TAG)
	return model
end

local function buildDecor(cosmeticId: string): Model?
	local template = ReplicatedStorage.DecorModels:FindFirstChild(cosmeticId)
	if not template then
		return nil -- a decoration of a newer version
	end
	local model = template:Clone() :: Model
	model.Name = "Decor"
	return model
end

-- Builds what `key` stands for on `part`, unless that is there already (BR2.6).
local function show(home: Home, part: BasePart, key: string?, build: () -> Model?)
	local shown = home.shown[part]
	if (if shown then shown.key else nil) == key then
		return
	end
	if shown then
		shown.model:Destroy()
		home.shown[part] = nil
	end
	local model = if key then build() else nil
	if key and model then
		standOn(model, part, if model:HasTag(BEETLE_TAG) then LYING else nil)
		model.Parent = part
		home.shown[part] = { key = key, model = model }
	end
end

-- Makes the home match its owner's profile. Touches only what differs, so it is cheap when nothing does.
local function refresh(home: Home)
	local owner = home.owner
	local profile = if owner then PlayerData.read(owner) else nil
	if not profile then
		return -- the owner is leaving, and that cleans up
	end
	local onShelf: { [number]: Types.Beetle } = {}
	for _, beetle in profile.beetles do
		if beetle.shelf then
			onShelf[beetle.shelf] = beetle
		end
	end
	local _, shelfCount = ProfileRules.shelfUsage(profile)
	for number, shelf in home.shelves do
		setShelfShown(shelf, number <= shelfCount)
		local beetle = onShelf[number]
		show(home, shelf, if beetle then `{beetle.speciesId}:{beetle.level}` else nil, function()
			return buildBeetle(beetle :: Types.Beetle) -- only called with a key, so with a beetle
		end)
	end
	for number, place in home.decorPlaces do
		local cosmeticId = profile.decorSlots[tostring(number)]
		show(home, place, cosmeticId, function()
			return buildDecor(cosmeticId)
		end)
	end
end

-- Takes everything down and frees the home, without waiting for anything (BR1.2).
local function clear(home: Home)
	for _, shown in home.shown do
		shown.model:Destroy()
	end
	table.clear(home.shown)
	for number, shelf in home.shelves do
		setShelfShown(shelf, number <= BeetleData.shelfCount.base)
	end
	home.signLabel.Text = ""
	home.prompt.Enabled = false
	home.model:SetAttribute("OwnerName", nil)
	home.owner = nil
end

-- Owners

local function livingCharacter(player: Player): Model?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not humanoid or humanoid.Health <= 0 or not (character :: Model):FindFirstChild("HumanoidRootPart") then
		return nil
	end
	return character
end

local function moveHome(player: Player, home: Home)
	local character = livingCharacter(player)
	if character then
		character:PivotTo(home.spawn.CFrame + Vector3.new(0, CHARACTER_LIFT, 0))
	end
end

-- Roblox puts a new character on the SpawnLocation around this event, so it is moved a frame later.
local function onCharacterAdded(player: Player, character: Model)
	character:WaitForChild("HumanoidRootPart", ROOT_WAIT_SECONDS)
	task.wait()
	local home = homeOf(player) -- again: the player may have left or lost the home meanwhile
	if home and player.Character == character then
		moveHome(player, home)
	end
end

-- Gives a ready player the free home with the lowest number. Returns false only when none is free.
local function assign(player: Player): boolean
	-- Nothing may wait from this check to the new owner, or a player who left could keep a home (BR1.1).
	if not PlayerData.isReady(player) or homeOf(player) then
		return true
	end
	local home: Home? = nil
	for _, candidate in homes do
		if not candidate.owner then
			home = candidate
			break
		end
	end
	if not home then
		return false
	end
	home.owner = player
	home.signLabel.Text = player.DisplayName
	home.prompt.Enabled = true
	home.model:SetAttribute("OwnerName", player.DisplayName)

	refresh(home)
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		task.spawn(onCharacterAdded, player, player.Character)
	end
	Gateway.notify(player, "home.assigned", { homeNumber = home.number })
	return true
end

-- A home just became free: the first player still without one gets it.
local function assignWaiting()
	for _, player in Players:GetPlayers() do
		assign(player)
	end
end

-- Requests

-- Handles `home.goTo` (BR1.3).
local function goHome(player: Player, _payload: nil): Types.Result<nil>
	if PlayerData.activityOf(player) then
		return { ok = false, reason = "busy" }
	end
	local home = homeOf(player)
	if not home then
		return { ok = false, reason = "notFound" }
	end
	if not livingCharacter(player) then
		return { ok = false, reason = "notReady" }
	end
	moveHome(player, home)
	return { ok = true }
end

-- Every other U3 request: one ProfileRules function on the sender's own profile (BR2.5). Prices,
-- amounts and levels come from BeetleData, never from the client.
local CHANGES: { [string]: Change } = {
	["shelf.place"] = function(profile, payload, locked)
		return ProfileRules.placeBeetle(profile, payload.beetleId, payload.shelf, locked)
	end,
	["shelf.store"] = function(profile, payload, locked)
		return ProfileRules.storeBeetle(profile, payload.beetleId, locked)
	end,
	["beetle.feed"] = function(profile, payload, locked)
		local result = ProfileRules.feed(profile, payload.beetleId, payload.foodId, locked)
		return if result.ok then { ok = true, value = { level = result.value } } else result
	end,
	["beetle.release"] = function(profile, payload, locked)
		local result = ProfileRules.release(profile, payload.beetleId, locked)
		return if result.ok then { ok = true, value = { coins = result.value } } else result
	end,
	["coins.buy"] = function(profile, payload)
		if payload.kind == "racket" then
			return ProfileRules.buyRacket(profile, payload.itemId)
		elseif payload.kind == "cosmetic" then
			return ProfileRules.buyCosmetic(profile, payload.itemId)
		end
		return { ok = false, reason = "badRequest" }
	end,
	["racket.use"] = function(profile, payload)
		return ProfileRules.useRacket(profile, payload.itemId)
	end,
	["skin.use"] = function(profile, payload)
		return ProfileRules.useSkin(profile, payload.itemId)
	end,
	["decor.place"] = function(profile, payload)
		return ProfileRules.placeDecor(profile, payload.slot, payload.cosmeticId)
	end,
	["decor.clear"] = function(profile, payload)
		return ProfileRules.clearDecor(profile, payload.slot)
	end,
}

-- Every U3 request by name, for Main to register.
Homes.handlers = { ["home.goTo"] = goHome } :: { [string]: Gateway.Handler }
for name, change in CHANGES do
	Homes.handlers[name] = function(player, payload)
		-- Read right before the change, with no wait in between, so a beetle locked now is locked there.
		local activity = PlayerData.activityOf(player)
		local locked = if activity then activity.beetleId else nil
		return PlayerData.update(player, function(profile)
			return change(profile, payload, locked)
		end)
	end
end

-- The place file

local function need(parent: Instance, name: string, missing: { string }): Instance?
	local child = parent:FindFirstChild(name)
	if not child then
		table.insert(missing, `{parent:GetFullName()}.{name}`)
	end
	return child
end

local function needParts(parent: Instance?, count: number, missing: { string }): { BasePart }
	local parts = {}
	for number = 1, count do
		local part = if parent then need(parent, tostring(number), missing) else nil
		if part and part:IsA("BasePart") then
			parts[number] = part
		elseif part then
			table.insert(missing, `{part:GetFullName()} as a Part`)
		end
	end
	return parts
end

local function newSignLabel(sign: BasePart): TextLabel
	local surface = Instance.new("SurfaceGui")
	surface.Name = "OwnerSign"
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 40
	surface.Parent = sign
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.BuilderSansBold
	label.TextScaled = true
	label.Text = "" -- the owner's name only, so it reads the same in every language
	label.Parent = surface
	return label
end

local function newPrompt(sign: BasePart): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	prompt.ActionText = "View home" -- each client shows its own language
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Parent = sign
	return prompt
end

-- Finds everything homes need in the place file and names what is missing (C8).
local function readMap()
	local missing: { string } = {}
	local folder = need(workspace, "Homes", missing)
	local decorModels = need(ReplicatedStorage, "DecorModels", missing)
	if decorModels then
		for id, cosmetic in BeetleData.cosmetics do
			if cosmetic.kind == "decor" then
				need(decorModels, id, missing)
			end
		end
	end
	for number = 1, HOME_COUNT do
		local model = if folder then need(folder, string.format("Home%02d", number), missing) else nil
		local parts: { [string]: BasePart } = {}
		for _, name in { "Spawn", "Base", "Sign" } do
			local part = if model then need(model, name, missing) else nil
			if part and part:IsA("BasePart") then
				parts[name] = part
			end
		end
		local shelves =
			needParts(if model then need(model, "Shelves", missing) else nil, BeetleData.shelfCount.withPass, missing)
		local decorPlaces =
			needParts(if model then need(model, "Decor", missing) else nil, BeetleData.decorSlotCount, missing)
		if model and parts.Spawn and parts.Base and parts.Sign then
			homes[number] = {
				number = number,
				model = model,
				spawn = parts.Spawn,
				shelves = shelves,
				decorPlaces = decorPlaces,
				signLabel = newSignLabel(parts.Sign),
				prompt = newPrompt(parts.Sign),
				owner = nil,
				shown = {},
			}
		end
	end
	assert(#missing == 0, `The place file has no {table.concat(missing, ", ")}`)
	for _, home in homes do
		for number, shelf in home.shelves do
			for _, part in shelfParts(shelf) do
				shelfTransparency[part] = part.Transparency
			end
			setShelfShown(shelf, number <= BeetleData.shelfCount.base)
		end
	end
end

-- Call before PlayerData.start, so no ready player is missed.
function Homes.start()
	readMap()
	-- The player limit is a setting of the game on Roblox, not in this code.
	if Players.MaxPlayers > HOME_COUNT then
		Telemetry.report("setupWrong", "Homes", `the server takes {Players.MaxPlayers} players for 12 homes`)
	end
	PlayerData.onReady(function(player)
		if not assign(player) then
			-- Shelves still earn; the home comes when one is free.
			Telemetry.report("noFreeHome", "Homes", "a player joined while all homes were taken")
		end
	end)
	PlayerData.onChanged(function(player)
		local home = homeOf(player)
		if home then
			refresh(home)
		end
	end)
	PlayerData.onLeaving(function(player)
		local home = homeOf(player)
		if home then
			clear(home)
			task.defer(assignWaiting)
		end
	end)
end

return Homes
