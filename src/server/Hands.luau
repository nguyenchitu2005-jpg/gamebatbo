--!strict
-- The beetle in a player's left hand. It is only shown, never saved: a new session starts empty-handed.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local PlayerData = require("./PlayerData")
local Progression = require(ReplicatedStorage.Shared.Progression)
local Types = require(ReplicatedStorage.Shared.Types)

local MODEL_NAME = "HandBeetle"
local ATTRIBUTE = "HeldBeetle" -- the client raises the arm and offers [Put away] while it is set
local SIZE_IN_HAND = 0.45 -- of the size on a shelf
-- Flat on the palm: the head forward and the back up.
local ON_PALM = CFrame.new(0, -0.2, -0.5) * CFrame.Angles(-math.pi / 2, 0, 0)

local held: { [Player]: string } = {}

local Hands = {}

local function show(player: Player)
	local character = player.Character
	if not character then
		return
	end
	local old = character:FindFirstChild(MODEL_NAME)
	if old then
		old:Destroy()
	end
	local profile = PlayerData.read(player)
	local beetleId = held[player]
	local beetle = if profile and beetleId then profile.beetles[beetleId] else nil
	local hand = character:FindFirstChild("LeftHand") or character:FindFirstChild("Left Arm")
	local species = if beetle then BeetleData.species[beetle.speciesId] else nil
	-- Gone from the bag, or now on a shelf: the hand is empty again.
	if not beetle or beetle.shelf ~= nil or not species or not hand or not hand:IsA("BasePart") then
		if beetle == nil or beetle.shelf ~= nil then
			held[player] = nil
		end
		character:SetAttribute(ATTRIBUTE, nil)
		return
	end
	local models = ReplicatedStorage:FindFirstChild("BeetleModels")
	local template = if models then models:FindFirstChild(species.modelName) else nil
	if not template or not template:IsA("Model") then
		return
	end
	local model = template:Clone()
	model.Name = MODEL_NAME
	model:ScaleTo(Progression.sizeOf(beetle.level) * SIZE_IN_HAND)
	model:PivotTo(CFrame.new(hand.CFrame:PointToWorldSpace(ON_PALM.Position)) * hand.CFrame.Rotation * ON_PALM.Rotation)
	-- The legs hang on the body with a Weld, which the client turns to move them; the body is in the hand.
	local body = model.PrimaryPart
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = true
			if body and part ~= body then
				local joint = Instance.new("Weld")
				joint.Part0 = body
				joint.Part1 = part
				joint.C0 = body.CFrame:ToObjectSpace(part.CFrame)
				joint.Parent = part
			else
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = hand
				weld.Part1 = part
				weld.Parent = part
			end
		end
	end
	model.Parent = character
	character:SetAttribute(ATTRIBUTE, beetleId)
end

-- Nil puts the beetle away.
function Hands.hold(player: Player, beetleId: string?)
	held[player] = beetleId
	show(player)
end

-- Handles `beetle.hold`. Only an own beetle that is not on a shelf can be held.
function Hands.request(player: Player, payload: { beetleId: string? }): Types.Result<nil>
	local profile = PlayerData.read(player)
	if not profile then
		return { ok = false, reason = "notReady" }
	end
	local beetleId = payload.beetleId
	if beetleId then
		local beetle = profile.beetles[beetleId]
		if not beetle or beetle.shelf ~= nil then
			return { ok = false, reason = "notFound" }
		end
	end
	Hands.hold(player, beetleId)
	return { ok = true }
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(function(character)
		if character:WaitForChild("LeftHand", 10) or character:FindFirstChild("Left Arm") then
			task.wait() -- the character is placed a frame after this event
			show(player)
		end
	end)
end

function Hands.start()
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	-- Level, shelf and release all change the profile.
	PlayerData.onChanged(function(player)
		if held[player] then
			show(player)
		end
	end)
	PlayerData.onLeaving(function(player)
		held[player] = nil
	end)
end

return Hands
