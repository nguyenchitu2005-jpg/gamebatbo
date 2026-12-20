--!strict
-- The arms: the right one swings the net, the left one holds a beetle out. Drawn on each client from
-- the character's attributes, so everyone sees everyone.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local SWING_SECONDS = 0.5
local RAISE_SHARE = 0.4 -- of the swing, spent lifting the net
local RAISED = math.rad(165)
local STRUCK = math.rad(35)
local HOLD_OUT = math.rad(75)

local swingStarted: { [Player]: number } = {}

local SwingAnimation = {}

SwingAnimation.HIT_SECONDS = SWING_SECONDS * 0.75 -- when the net reaches the beetle

-- A Motor6D or an AnimationConstraint; both take a Transform after the animations have run.
local function shoulder(character: Model, side: "Right" | "Left"): any
	local upper = character:FindFirstChild(`{side}UpperArm`)
	return if upper then upper:FindFirstChild(`{side}Shoulder`) else nil
end

local function angleAt(passed: number): number
	local share = passed / SWING_SECONDS
	if share < RAISE_SHARE then
		return RAISED * (share / RAISE_SHARE)
	end
	return RAISED + (STRUCK - RAISED) * math.min((share - RAISE_SHARE) / (1 - RAISE_SHARE) * 1.5, 1)
end

local function pose()
	local now = os.clock()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if not character then
			continue
		end
		local startedAt = swingStarted[player]
		local right = if startedAt then shoulder(character, "Right") else nil
		if startedAt and now - startedAt >= SWING_SECONDS then
			swingStarted[player] = nil
		elseif startedAt and right then
			right.Transform = CFrame.Angles(angleAt(now - startedAt), 0, 0)
		end
		if character:GetAttribute("HeldBeetle") then
			local left = shoulder(character, "Left")
			if left then
				left.Transform = CFrame.Angles(HOLD_OUT, 0, 0)
			end
		end
	end
end

-- The own swing starts at once, turned towards the beetle.
function SwingAnimation.swing(target: Vector3)
	local player = Players.LocalPlayer
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if root then
		local flat = Vector3.new(target.X, root.Position.Y, target.Z)
		if (flat - root.Position).Magnitude > 0.1 then
			root.CFrame = CFrame.lookAt(root.Position, flat)
		end
	end
	swingStarted[player] = os.clock()
end

local function watch(player: Player)
	if player == Players.LocalPlayer then
		return
	end
	local function onCharacter(character: Model)
		character:GetAttributeChangedSignal("SwingAt"):Connect(function()
			swingStarted[player] = os.clock()
		end)
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		onCharacter(player.Character)
	end
end

function SwingAnimation.start()
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		swingStarted[player] = nil
	end)
	RunService.PreSimulation:Connect(pose)
end

return SwingAnimation
