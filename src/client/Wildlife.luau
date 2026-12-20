--!strict
-- The small life of the forest, drawn only here, and the moving wings and legs of every animal.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local TAG = "Animal" -- carried by the templates in AnimalModels, and so by every clone
local MOVE_DISTANCE = 150 -- animals further from the camera stay still
local HALF_WIDTH = 320

-- Each kind lives all over its own stretch of the map, between nearZ and farZ.
type Way = {
	model: string,
	count: number,
	radius: number,
	height: number,
	speed: number,
	flies: boolean,
	nearZ: number,
	farZ: number,
}

local SMALL: { Way } = {
	{ model = "butterfly", count = 45, radius = 7, height = 4, speed = 0.7, flies = true, nearZ = 250, farZ = -250 },
	{ model = "dragonfly", count = 24, radius = 10, height = 5, speed = 1.2, flies = true, nearZ = -70, farZ = -480 },
	{ model = "bird", count = 30, radius = 22, height = 22, speed = 0.5, flies = true, nearZ = 250, farZ = -480 },
	{
		model = "caterpillar",
		count = 36,
		radius = 4,
		height = 0.4,
		speed = 0.12,
		flies = false,
		nearZ = -70,
		farZ = -250,
	},
	{ model = "spider", count = 26, radius = 6, height = 0.7, speed = 0.25, flies = false, nearZ = -220, farZ = -480 },
}

type Critter = { way: Way, model: Model, home: Vector3, phase: number }

local random = Random.new()
local critters: { Critter } = {}
local rests: { [BasePart]: CFrame } = setmetatable({}, { __mode = "k" }) :: any

local Wildlife = {}

local function roam(now: number, seen: Vector3)
	for _, critter in critters do
		if (critter.home - seen).Magnitude > MOVE_DISTANCE then
			continue
		end
		local way = critter.way
		local t = now * way.speed + critter.phase
		local at = critter.home
			+ Vector3.new(
				math.cos(t) * way.radius,
				way.height + (if way.flies then math.sin(t * 3.1) * way.height * 0.25 else 0),
				math.sin(t * 1.3) * way.radius
			)
		local ahead = Vector3.new(-math.sin(t), 0, math.cos(t * 1.3) * 1.3)
		critter.model:PivotTo(CFrame.lookAt(at, at + ahead))
	end
end

-- The turn of one piece about its hinge, both in the space of the model's pivot (forward is -Z).
local function turnOf(part: BasePart, at: Vector3, now: number): (Vector3?, CFrame?)
	local name = part.Name
	if name == "WingL" or name == "WingR" then
		local flap = math.sin(now * (if part.Size.X > 1.5 then 11 else 22)) * 0.7
		return Vector3.zero, CFrame.Angles(0, 0, flap * math.sign(at.X))
	elseif name == "LegsA" or name == "LegsB" then
		return Vector3.zero, CFrame.Angles(0, math.sin(now * 6) * 0.14 * (if name == "LegsA" then 1 else -1), 0)
	elseif string.match(name, "^Leg%d") then
		-- Opposite corners step together, hinged at the top of the leg.
		local step = math.sin(now * 8) * 0.35 * math.sign(at.X * at.Z)
		return at + Vector3.new(0, part.Size.Y / 2, 0), CFrame.Angles(step, 0, 0)
	end
	return nil, nil
end

local function move(model: Model, now: number)
	local body = model.PrimaryPart
	if not body then
		return
	end
	local center = body.PivotOffset
	for _, part in model:GetChildren() do
		if part == body or not part:IsA("BasePart") then
			continue
		end
		local rest = rests[part]
		if not rest then
			rest = body.CFrame:ToObjectSpace(part.CFrame)
			rests[part] = rest
		end
		local hinge, turn = turnOf(part, (center:Inverse() * rest).Position, now)
		if hinge and turn then
			local about = center * CFrame.new(hinge)
			part.CFrame = body.CFrame * about * turn * about:Inverse() * rest
		end
	end
end

local function draw()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local now = os.clock()
	roam(now, camera.CFrame.Position)
	for _, instance in CollectionService:GetTagged(TAG) do
		local model = instance :: Model
		if
			model:IsDescendantOf(workspace)
			and (model:GetPivot().Position - camera.CFrame.Position).Magnitude < MOVE_DISTANCE
		then
			move(model, now)
		end
	end
end

function Wildlife.start()
	local models = ReplicatedStorage:WaitForChild("AnimalModels", 10)
	if not models then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "SmallAnimals"
	folder.Parent = workspace
	for _, way in SMALL do
		local template = models:FindFirstChild(way.model)
		if template and template:IsA("Model") then
			for index = 1, way.count do
				local model = template:Clone()
				local home = Vector3.new(
					-HALF_WIDTH + (index - 1 + random:NextNumber()) * 2 * HALF_WIDTH / way.count,
					0,
					random:NextNumber(way.farZ, way.nearZ)
				)
				model:PivotTo(CFrame.new(home + Vector3.new(0, way.height, 0)))
				model.Parent = folder
				table.insert(critters, { way = way, model = model, home = home, phase = random:NextNumber(0, 100) })
			end
		end
	end
	RunService.PreRender:Connect(draw)
end

return Wildlife
