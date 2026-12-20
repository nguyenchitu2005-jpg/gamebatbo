--!strict
-- The homes in the world as this player sees them: which one is theirs, which one they stand in, and the
-- prompt at each door. Where the player stands only chooses what the screens show; the server decides.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Hints = require("./Hints")
local Interface = require("./Interface")
local Network = require("./Network")
local Screen = require("./Screen")
local Strings = require(game:GetService("ReplicatedStorage").Shared.Strings)
local Theme = require("./Theme")

local CHECK_SECONDS = 0.5
local HOME_COUNT = 12
local BEETLE_TAG = "ShelfBeetle" -- set by the server on every beetle on a shelf
local NAME_DISTANCE = 45 -- studs; farther away the name tags would pile up

local myNumber: number? = nil
local standingIn: Model? = nil
local openHome: ((home: Model) -> ())? = nil -- M7, set by ShelfUI

local HomeWorld = {}

local function homesFolder(): Instance?
	return workspace:FindFirstChild("Homes")
end

-- The home model with this number, or nil before the map has arrived.
function HomeWorld.home(number: number): Model?
	local folder = homesFolder()
	local home = if folder then folder:FindFirstChild(string.format("Home%02d", number)) else nil
	return if home and home:IsA("Model") then home else nil
end

-- This player's home, or nil while they have none.
function HomeWorld.mine(): Model?
	return if myNumber then HomeWorld.home(myNumber) else nil
end

-- True when the player stands inside the footprint of their own home.
function HomeWorld.isAtMine(): boolean
	return standingIn ~= nil and standingIn == HomeWorld.mine()
end

-- The folder of shelf parts of the own home.
function HomeWorld.myShelves(): Instance?
	local home = HomeWorld.mine()
	return if home then home:FindFirstChild("Shelves") else nil
end

-- The beetles on a home's shelves, as the server built them, by shelf number.
function HomeWorld.shelvesOf(home: Model): { [number]: { speciesId: string, level: number } }
	local shown = {}
	local shelves = home:FindFirstChild("Shelves")
	for _, shelf in if shelves then shelves:GetChildren() else {} do
		local beetle = shelf:FindFirstChild("Beetle")
		local number = tonumber(shelf.Name)
		if beetle and number then
			local speciesId, level = beetle:GetAttribute("SpeciesId"), beetle:GetAttribute("Level")
			if type(speciesId) == "string" and type(level) == "number" then
				shown[number] = { speciesId = speciesId, level = level }
			end
		end
	end
	return shown
end

-- The decor place of this number in the player's home, to light it up while choosing.
function HomeWorld.decorPlace(slot: number): BasePart?
	local home = HomeWorld.mine()
	local places = if home then home:FindFirstChild("Decor") else nil
	local place = if places then places:FindFirstChild(tostring(slot)) else nil
	return if place and place:IsA("BasePart") then place else nil
end

function HomeWorld.goHome()
	Screen.closeAll()
	Screen.send("home.goTo", nil)
end

function HomeWorld.setOpener(open: (home: Model) -> ())
	openHome = open
end

local function footprintHas(base: BasePart, position: Vector3): boolean
	local localPosition = base.CFrame:PointToObjectSpace(position)
	return math.abs(localPosition.X) <= base.Size.X / 2 and math.abs(localPosition.Z) <= base.Size.Z / 2
end

local function findStandingIn(): Model?
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		return nil
	end
	for number = 1, HOME_COUNT do
		local home = HomeWorld.home(number)
		local base = if home then home:FindFirstChild("Base") else nil
		if home and base and base:IsA("BasePart") and footprintHas(base, root.Position) then
			return home
		end
	end
	return nil
end

-- The server's prompt text is English; this player sees their own language.
local function watchPrompt(prompt: Instance, home: Model)
	if not prompt:IsA("ProximityPrompt") then
		return
	end
	prompt.ActionText = Strings.text("home.view")
	prompt.ObjectText = ""
	prompt.Triggered:Connect(function()
		if openHome then
			openHome(home)
		end
	end)
end

-- Species, tier, stars and level above a shelf beetle (BR2.6), in this player's language.
local function nameBeetle(model: Instance)
	-- The tag can arrive before the parts of the model do.
	local part = model:WaitForChild("Body", 10)
	local speciesId, level = model:GetAttribute("SpeciesId"), model:GetAttribute("Level")
	if not part or type(speciesId) ~= "string" or type(level) ~= "number" then
		return
	end
	local tag = Instance.new("BillboardGui")
	tag.Name = "NameTag"
	tag.Size = UDim2.fromOffset(170, 76)
	tag.StudsOffsetWorldSpace = Vector3.new(0, 2.5, 0)
	tag.MaxDistance = NAME_DISTANCE
	local lines = { Screen.describe({ speciesId = speciesId, level = level, xp = 0 }) }
	local weight, rate = model:GetAttribute("Weight"), model:GetAttribute("CoinsPerSecond")
	if type(weight) == "number" then
		table.insert(lines, Strings.text("beetle.weight", { kg = string.format("%.2f", weight) }))
	end
	if type(rate) == "number" then
		table.insert(lines, Strings.text("shelf.rate", { coins = string.format("%.2f", rate) }))
	end
	local label = Interface.label(table.concat(lines, "\n"))
	label.Size = UDim2.fromScale(1, 1)
	label.AutomaticSize = Enum.AutomaticSize.None
	label.TextScaled = true
	label.BackgroundTransparency = 0.2
	label.BackgroundColor3 = Theme.colors.paper
	label.Parent = tag
	tag.Parent = part
end

function HomeWorld.start()
	CollectionService:GetInstanceAddedSignal(BEETLE_TAG):Connect(nameBeetle)
	for _, model in CollectionService:GetTagged(BEETLE_TAG) do
		task.spawn(nameBeetle, model)
	end
	Network.on("home.assigned", function(payload: { homeNumber: number })
		myNumber = payload.homeNumber
		Screen.redraw()
	end)
	task.spawn(function()
		local folder = workspace:WaitForChild("Homes")
		for number = 1, HOME_COUNT do
			local home = folder:WaitForChild(string.format("Home%02d", number)) :: Model
			local sign = home:WaitForChild("Sign")
			watchPrompt(sign:WaitForChild("HomePrompt"), home)
		end
	end)
	task.spawn(function()
		while true do
			local now = findStandingIn()
			if now ~= standingIn then
				standingIn = now
				Screen.redraw() -- buttons that need the player at home change
			end
			if HomeWorld.isAtMine() then
				Hints.show("home")
			end
			task.wait(CHECK_SECONDS)
		end
	end)
end

-- For screens that show who owns a home.
function HomeWorld.ownerName(home: Model): string?
	local name = home:GetAttribute("OwnerName")
	return if type(name) == "string" then name else nil
end

return HomeWorld
