--!strict
-- Makes the legs and antennae of nearby beetles move. A model is animated when it has the tag, which the
-- templates in BeetleModels carry and every clone keeps. Its pivot has the head to +Y and the back to +Z.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local TAG = "AnimatedBeetle"
local MAX_DISTANCE = 90 -- from the camera; further away the legs cannot be seen
local STEP_SPEED = 9
local LEG_SWING = math.rad(9)
local ANTENNA_SWING = math.rad(6)
local HORN_NOD = math.rad(7)
local REST_ENERGY = 0.35 -- the legs never stop altogether, on a shelf or in the hand

-- Which way each moving piece turns, about the beetle's own up axis.
local PIECES: { [string]: { speed: number, swing: number } } = {
	LegsA = { speed = STEP_SPEED, swing = LEG_SWING },
	LegsB = { speed = STEP_SPEED, swing = -LEG_SWING },
	Antennae = { speed = 2.3, swing = ANTENNA_SWING },
	Horn = { speed = 1.7, swing = HORN_NOD },
}

type Piece = { part: BasePart, rest: CFrame, weld: Weld? }

-- The pose of every piece relative to the body, read once, while it still is at rest.
local rigs: { [Model]: { pieces: { Piece }, phase: number } } = setmetatable({}, { __mode = "k" }) :: any
local random = Random.new()

local BeetleAnimator = {}

local function rigOf(model: Model): { pieces: { Piece }, phase: number }?
	local rig = rigs[model]
	if rig then
		return rig
	end
	local body = model.PrimaryPart
	if not body then
		return nil -- still arriving
	end
	local pieces = {}
	for name in PIECES do
		local part = model:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			local weld = part:FindFirstChildOfClass("Weld")
			local rest = if weld then weld.C0 else body.CFrame:ToObjectSpace(part.CFrame)
			table.insert(pieces, { part = part, rest = rest, weld = weld })
		end
	end
	if #pieces == 0 then
		return nil
	end
	rig = { pieces = pieces, phase = random:NextNumber(0, 100) }
	rigs[model] = rig
	return rig
end

local function animate()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local from = camera.CFrame.Position
	local now = os.clock()
	for _, instance in CollectionService:GetTagged(TAG) do
		local model = instance :: Model
		local body = model.PrimaryPart
		if not body or not model:IsDescendantOf(workspace) or (body.Position - from).Magnitude > MAX_DISTANCE then
			continue
		end
		local rig = rigOf(model)
		if not rig then
			continue
		end
		local t = now + rig.phase
		local energy = math.clamp(math.sin(t * 0.7) * 2, REST_ENERGY, 1) -- walks in bursts and slows between
		local center = body.PivotOffset -- the middle of the beetle, as the body sees it
		for _, piece in rig.pieces do
			local move = PIECES[piece.part.Name]
			local name = piece.part.Name
			local angle = math.sin(t * move.speed) * move.swing
			local hinge, turn = center, CFrame.Angles(0, 0, angle)
			if name == "Horn" then
				-- A nod up and down, about the root of the horn.
				local at = center:Inverse() * piece.rest
				hinge, turn =
					center * CFrame.new(0, at.Position.Y * 0.6, at.Position.Z * 0.6), CFrame.Angles(angle, 0, 0)
			elseif name ~= "Antennae" then
				turn = CFrame.Angles(0, 0, angle * energy)
			end
			local offset = hinge * turn * hinge:Inverse() * piece.rest
			if piece.weld then
				piece.weld.C0 = offset
			else
				piece.part.CFrame = body.CFrame * offset
			end
		end
	end
end

function BeetleAnimator.start()
	RunService.PreRender:Connect(animate)
end

return BeetleAnimator
