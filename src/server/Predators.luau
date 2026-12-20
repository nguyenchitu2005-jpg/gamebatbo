--!strict
-- The dangerous animals of the old forest. They only hunt inside it, and a bite costs health, never
-- beetles or coins: someone who is knocked out starts again at home.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Predator = require(ReplicatedStorage.Shared.Predator)

local jungle = BeetleData.jungle
local CLIMBED_HEIGHT = 9 -- higher than this up a tree, nothing can reach

type Animal = {
	kind: Predator.Kind,
	model: Model,
	home: Vector3,
	height: number, -- of the pivot above the ground
	mode: Predator.Mode,
	goal: Vector3,
	nextBite: number,
}

local random = Random.new()
local animals: { Animal } = {}

local Predators = {}

local function flat(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

local function somewhereNear(home: Vector3): Vector3
	return home + Vector3.new(random:NextNumber(-20, 20), 0, random:NextNumber(-20, 20))
end

-- The nearest living player inside the old forest.
local function nearestPrey(from: Vector3): (Humanoid?, Vector3, number?)
	local found, foundAt, best = nil :: Humanoid?, Vector3.zero, nil :: number?
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		if
			humanoid
			and humanoid.Health > 0
			and root
			and root.Position.Z < jungle.edgeZ
			and root.Position.Y < CLIMBED_HEIGHT
		then
			local distance = flat(root.Position - from).Magnitude
			if not best or distance < best then
				found, foundAt, best = humanoid, root.Position, distance
			end
		end
	end
	return found, foundAt, best
end

local function step(animal: Animal, elapsed: number, now: number)
	local kind = animal.kind
	local position = flat(animal.model:GetPivot().Position)
	local prey, preyAt, toPrey = nearestPrey(position)
	animal.mode = Predator.nextMode(animal.mode, kind, toPrey, (position - animal.home).Magnitude, jungle.leash)
	local goal = animal.goal
	local speed = kind.wanderSpeed
	if animal.mode == "chase" then
		goal, speed = flat(preyAt), kind.chaseSpeed
		if prey and toPrey and toPrey <= kind.biteDistance then
			speed = 0
			if now >= animal.nextBite then
				animal.nextBite = now + jungle.biteSeconds
				prey:TakeDamage(kind.damage) -- a new character's force field takes none
			end
		end
	elseif animal.mode == "return" then
		goal, speed = animal.home, kind.chaseSpeed
	elseif (goal - position).Magnitude < 2 then
		animal.goal = somewhereNear(animal.home)
		goal = animal.goal
	end
	local way = goal - position
	if way.Magnitude < 0.1 then
		return
	end
	local moved = position + way.Unit * math.min(speed * elapsed, way.Magnitude)
	local at = moved + Vector3.new(0, animal.height, 0)
	animal.model:PivotTo(CFrame.lookAt(at, at + way.Unit))
end

function Predators.start()
	local models = ReplicatedStorage:FindFirstChild("AnimalModels")
	if not models then
		return -- a place without the old forest
	end
	local folder = Instance.new("Folder")
	folder.Name = "Animals"
	folder.Parent = workspace
	for _, kind in jungle.predators do
		local template = models:FindFirstChild(kind.model)
		if not template or not template:IsA("Model") then
			continue
		end
		for index = 1, kind.count do
			local home = Vector3.new(
				-jungle.halfWidth + (index - 1 + random:NextNumber()) * 2 * jungle.halfWidth / kind.count, -- one to each stretch
				0,
				random:NextNumber(kind.farZ or jungle.farZ, (kind.nearZ or jungle.edgeZ) - 20)
			)
			local model = template:Clone()
			local box, size = model:GetBoundingBox()
			local height = model:GetPivot().Position.Y - (box.Position.Y - size.Y / 2)
			model:PivotTo(CFrame.new(home + Vector3.new(0, height, 0)))
			model.Parent = folder
			table.insert(animals, {
				kind = kind,
				model = model,
				home = home,
				height = height,
				mode = "wander" :: Predator.Mode,
				goal = somewhereNear(home),
				nextBite = 0,
			})
		end
	end
	RunService.Heartbeat:Connect(function(elapsed)
		local now = os.clock()
		for _, animal in animals do
			step(animal, elapsed, now)
		end
	end)
end

return Predators
