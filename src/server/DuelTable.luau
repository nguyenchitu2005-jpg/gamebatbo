--!strict
-- Shows the two beetles of one duel on the table by the gate, facing each other. Only for looks.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)

local SIZE = 0.8
local LUNGE = 0.9 -- studs towards the other one on every turn

local shown: { models: { Model }, duelId: string }? = nil

local DuelTable = {}

local function tween(model: Model, goal: CFrame, seconds: number)
	local value = Instance.new("CFrameValue")
	value.Value = model:GetPivot()
	value.Changed:Connect(function(at)
		model:PivotTo(at)
	end)
	local moving = TweenService:Create(value, TweenInfo.new(seconds), { Value = goal })
	moving.Completed:Connect(function()
		value:Destroy()
	end)
	moving:Play()
end

-- One duel at a time has the table; the others are only on their players' screens.
function DuelTable.show(duelId: string, speciesIds: { string })
	local tableModel = workspace:FindFirstChild("DuelTable")
	local a = if tableModel then tableModel:FindFirstChild("SpotA") :: BasePart? else nil
	local b = if tableModel then tableModel:FindFirstChild("SpotB") :: BasePart? else nil
	if shown or not a or not b then
		return
	end
	local models = {}
	for index, from in { a, b } do
		local to = if index == 1 then b else a
		local species = BeetleData.species[speciesIds[index]]
		local model = (ReplicatedStorage.BeetleModels :: any)[species.modelName]:Clone() :: Model
		model:ScaleTo(SIZE)
		-- The head of a beetle model is along its up axis: tipped forward, it looks where this looks.
		model:PivotTo(CFrame.lookAt(from.Position, to.Position) * CFrame.Angles(-math.pi / 2, 0, 0))
		model.Parent = tableModel
		table.insert(models, model)
	end
	shown = { models = models, duelId = duelId }
end

-- Both charge and fall back.
function DuelTable.strike(duelId: string)
	local current = shown
	if not current or current.duelId ~= duelId then
		return
	end
	for index, model in current.models do
		local home = model:GetPivot()
		local way = (current.models[3 - index]:GetPivot().Position - home.Position).Unit
		tween(model, home + way * LUNGE, 0.2)
		task.delay(0.25, tween, model, home, 0.3)
	end
end

function DuelTable.clear(duelId: string)
	local current = shown
	if current and current.duelId == duelId then
		shown = nil
		for _, model in current.models do
			model:Destroy()
		end
	end
end

return DuelTable
