--!strict
-- An arrow on the ground in front of the player that points to the forest until they get there.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Theme = require("./Theme")

local ARRIVE_DISTANCE = 15
local AHEAD = 5 -- studs in front of the player
local BELOW = 2.7 -- from the middle of the body to just above the ground

local ForestArrow = {}

local function newPart(size: Vector3, cframe: CFrame, parent: Instance): Part
	local part = Instance.new("Part")
	part.Size = size
	part.CFrame = cframe
	part.Color = Theme.colors.highlight
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Parent = parent
	return part
end

-- Points along -Z, as CFrame.lookAt does.
local function newArrow(): Model
	local arrow = Instance.new("Model")
	arrow.Name = "ForestArrow"
	arrow.PrimaryPart = newPart(Vector3.new(0.6, 0.2, 3), CFrame.new(), arrow)
	for _, side in { -1, 1 } do
		newPart(
			Vector3.new(0.6, 0.2, 1.8),
			CFrame.new(side * 0.5, 0, -1.2) * CFrame.Angles(0, side * math.rad(45), 0),
			arrow
		)
	end
	return arrow
end

local arrow: Model? = nil

-- Shows the arrow. Does nothing while it is already showing.
function ForestArrow.show()
	if arrow then
		return
	end
	local entrance = workspace:WaitForChild("Forest"):WaitForChild("Entrance") :: BasePart
	if arrow then
		return -- shown by another press while this one waited
	end
	local shown = newArrow()
	arrow = shown

	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function()
		local character = Players.LocalPlayer.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		if not root then
			shown.Parent = nil -- comes back with the next character
			return
		end
		local offset = entrance.Position - root.Position
		if offset.Magnitude < ARRIVE_DISTANCE then
			connection:Disconnect()
			shown:Destroy()
			arrow = nil
			return
		end
		local direction = Vector3.new(offset.X, 0, offset.Z).Unit
		local position = root.Position + direction * AHEAD - Vector3.new(0, BELOW, 0)
		shown:PivotTo(CFrame.lookAt(position, position + direction))
		shown.Parent = workspace
	end)
end

return ForestArrow
