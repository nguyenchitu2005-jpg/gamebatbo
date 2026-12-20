--!strict
-- The wild beetles of each player: where they appear, how alert they get, and who catches them.
-- Everything is measured here. The client only says which beetle it swings at.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Gateway = require("./Gateway")
local Hands = require("./Hands")
local PlayerData = require("./PlayerData")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Spawn = require(ReplicatedStorage.Shared.Spawn)
local Telemetry = require("./Telemetry")
local Types = require(ReplicatedStorage.Shared.Types)

type Cause = "caught" | "fast" | "near" | "misses" | "timeout"

type WildBeetle = {
	wildId: string,
	speciesId: string,
	weight: number,
	spot: BasePart,
	alertLevel: number,
	isReady: boolean, -- the owner is close enough to swing
	missCount: number,
	spawnedAt: number,
}

-- Only the player it is kept under can see, reach or catch a beetle (BR1.3).
type Owner = {
	player: Player,
	beetles: { [string]: WildBeetle },
	spawnsDueAt: { number },
	track: { { at: number, position: Vector3 } }, -- the last moments of the walk, oldest first
	speed: number,
}

export type SwingResult = { hit: boolean, beetleId: string? }

local TICK_SECONDS = 0.1
local SPEED_WINDOW_SECONDS = 0.5

local alert = BeetleData.alert
local spawning = BeetleData.spawning
local swinging = BeetleData.swinging

local random = Random.new()
local spots: { BasePart } = {}
local owners: { [Player]: Owner } = {}
local lastWildNumber = 0

local Forest = {}

-- Nil while there is no living character, which counts as out of every range.
local function positionOf(player: Player): Vector3?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not humanoid or humanoid.Health <= 0 or not root then
		return nil
	end
	return (root :: BasePart).Position
end

-- A straight line in space, for every range (BR2.5).
local function distanceTo(position: Vector3?, spot: BasePart): number
	return if position then (position - spot.Position).Magnitude else math.huge
end

-- Horizontal distance walked in the last half second, divided by that time (BR2.5).
local function measureSpeed(owner: Owner, position: Vector3?, now: number)
	local track = owner.track
	if not position then
		table.clear(track)
		owner.speed = 0
		return
	end
	table.insert(track, { at = now, position = position })
	while #track > 2 and now - track[2].at >= SPEED_WINDOW_SECONDS do
		table.remove(track, 1)
	end
	local walked = 0
	for index = 2, #track do
		local step = track[index].position - track[index - 1].position
		walked += Vector3.new(step.X, 0, step.Z).Magnitude
	end
	local seconds = now - track[1].at
	owner.speed = if seconds > 0 then walked / seconds else 0
end

local function pickSpot(owner: Owner, position: Vector3, habitat: string): BasePart?
	local taken: { [BasePart]: boolean } = {}
	for _, wild in owner.beetles do
		taken[wild.spot] = true
	end
	local free, anywhere = {}, {}
	for _, spot in spots do
		if not taken[spot] and distanceTo(position, spot) >= spawning.minDistance then
			table.insert(anywhere, spot)
			if spot:GetAttribute("Habitat") == habitat then
				table.insert(free, spot)
			end
		end
	end
	if #free == 0 then
		free = anywhere -- every spot of its habitat is taken or too close
	end
	return if #free > 0 then free[random:NextInteger(1, #free)] else nil
end

local function spawnBeetle(owner: Owner, position: Vector3?, now: number)
	local profile = PlayerData.read(owner.player)
	local function roll(): number
		return random:NextNumber()
	end
	local speciesId = if profile
		then Spawn.rollSpecies(profile.luckSecondsLeft > 0, roll, workspace:GetAttribute("Weather") :: string?)
		else nil
	-- Without a character there is no distance to keep (BR1.4), so it waits for one.
	local spot = if position and speciesId then pickSpot(owner, position, BeetleData.habitats[speciesId]) else nil
	if not speciesId or not spot then
		table.insert(owner.spawnsDueAt, now + spawning.respawnSeconds)
		return
	end
	lastWildNumber += 1
	local wild: WildBeetle = {
		wildId = `w{lastWildNumber}`,
		speciesId = speciesId,
		weight = Spawn.rollWeight(BeetleData.species[speciesId].tierId, roll),
		spot = spot,
		alertLevel = 0,
		isReady = false,
		missCount = 0,
		spawnedAt = now,
	}
	owner.beetles[wild.wildId] = wild
	Gateway.notify(owner.player, "wild.added", {
		wildId = wild.wildId,
		speciesId = wild.speciesId,
		position = spot.Position,
	})
end

local function removeBeetle(owner: Owner, wild: WildBeetle, cause: Cause, now: number)
	owner.beetles[wild.wildId] = nil
	table.insert(owner.spawnsDueAt, now + spawning.respawnSeconds)
	Gateway.notify(owner.player, "wild.removed", { wildId = wild.wildId, cause = cause })
end

local function setAlert(owner: Owner, wild: WildBeetle, level: number)
	if level ~= wild.alertLevel then
		wild.alertLevel = level
		Gateway.notify(owner.player, "wild.alert", { wildId = wild.wildId, level = level })
	end
end

local function stepBeetle(owner: Owner, wild: WildBeetle, distance: number, now: number, elapsed: number)
	setAlert(owner, wild, Spawn.nextAlert(wild.alertLevel, owner.speed, distance, elapsed))
	if wild.alertLevel >= 1 then
		-- Too fast comes first, as slowing down is the first thing to learn (BR2.4).
		removeBeetle(owner, wild, if owner.speed > alert.calmSpeed then "fast" else "near", now)
	elseif distance > alert.noticeDistance and now - wild.spawnedAt >= spawning.lifetimeSeconds then
		removeBeetle(owner, wild, "timeout", now)
	elseif distance > swinging.stopDistance then
		if wild.isReady then
			wild.isReady = false
			Gateway.notify(owner.player, "wild.ready", { wildId = wild.wildId, ready = false })
		end
	elseif distance <= swinging.startDistance and not wild.isReady then
		wild.isReady = true
		PlayerData.update(owner.player, function(profile)
			return ProfileRules.sawSpecies(profile, wild.speciesId)
		end)
		Gateway.notify(owner.player, "wild.ready", { wildId = wild.wildId, ready = true })
	end
end

local function step(owner: Owner, now: number, elapsed: number)
	local position = positionOf(owner.player)
	measureSpeed(owner, position, now)
	for _, wild in table.clone(owner.beetles) do
		stepBeetle(owner, wild, distanceTo(position, wild.spot), now, elapsed)
	end

	local dueAt = owner.spawnsDueAt
	owner.spawnsDueAt = {}
	for _, at in dueAt do
		if at <= now then
			spawnBeetle(owner, position, now)
		else
			table.insert(owner.spawnsDueAt, at)
		end
	end
end

local function addOwner(player: Player)
	local now = workspace:GetServerTimeNow()
	owners[player] = {
		player = player,
		beetles = {},
		spawnsDueAt = table.create(spawning.beetlesPerPlayer, now),
		track = {},
		speed = 0,
	}
end

-- Handles `catch.swing`. The order of the checks is BR3.5; none of the refusals counts as a miss.
function Forest.swing(player: Player, payload: { wildId: string }): Types.Result<SwingResult>
	local owner = owners[player]
	local profile = PlayerData.read(player)
	if not owner or not profile then
		return { ok = false, reason = "notReady" }
	end
	local wild = owner.beetles[payload.wildId]
	if not wild then
		return { ok = false, reason = "notFound" } -- the same answer for another player's beetle (BR1.3)
	end
	if not wild.isReady or distanceTo(positionOf(player), wild.spot) > swinging.stopDistance then
		return { ok = false, reason = "tooFar" }
	end
	local used, capacity = ProfileRules.bagUsage(profile)
	if used >= capacity then
		return { ok = false, reason = "bagFull" }
	end

	local now = workspace:GetServerTimeNow()
	local tierId = BeetleData.species[wild.speciesId].tierId
	-- The other players see the net swing from this. In reach, so there is a character.
	local character = player.Character :: Model
	character:SetAttribute("SwingAt", now)
	if random:NextNumber() < Spawn.catchChance(tierId, profile.activeRacket, wild.alertLevel) then
		-- Nothing from here to the removal may wait, or the same beetle could be caught twice (BR4.3).
		local added = PlayerData.update(player, function(open)
			local result = ProfileRules.addBeetle(open, wild.speciesId, wild.weight)
			if result.ok then
				ProfileRules.autoSlot(open, result.value :: string)
			end
			return result
		end)
		if not added.ok then
			return added
		end
		removeBeetle(owner, wild, "caught", now)
		Hands.hold(player, added.value)
		return { ok = true, value = { hit = true, beetleId = added.value } }
	end

	wild.missCount += 1
	setAlert(owner, wild, math.min(wild.alertLevel + swinging.alertPerMiss, 1))
	if wild.missCount >= swinging.maxMisses or wild.alertLevel >= 1 then
		removeBeetle(owner, wild, "misses", now)
	end
	return { ok = true, value = { hit = false } }
end

-- Finds everything in the place file that catching needs, and names what is missing (C8).
local function readMap()
	local forest = workspace:FindFirstChild("Forest")
	assert(forest, "The place file has no Workspace.Forest")
	assert(forest:FindFirstChild("Entrance"), "The place file has no Workspace.Forest.Entrance")
	local folder = forest:FindFirstChild("Spots")
	assert(folder, "The place file has no Workspace.Forest.Spots")
	for _, spot in folder:GetChildren() do
		if spot:IsA("BasePart") then
			table.insert(spots, spot)
		end
	end
	assert(
		#spots >= spawning.beetlesPerPlayer,
		`Workspace.Forest.Spots has {#spots} parts, at least {spawning.beetlesPerPlayer} are needed`
	)

	local models = ReplicatedStorage:FindFirstChild("BeetleModels")
	assert(models, "The place file has no ReplicatedStorage.BeetleModels")
	local missing = {}
	for _, species in BeetleData.species do
		if not models:FindFirstChild(species.modelName) then
			table.insert(missing, species.modelName)
		end
	end
	assert(#missing == 0, `ReplicatedStorage.BeetleModels has no {table.concat(missing, ", ")}`)
end

-- Call before PlayerData.start, so no ready player is missed.
function Forest.start()
	readMap()
	PlayerData.onReady(addOwner)
	-- Beetles and the spawns still due go together, so nothing appears for a player who left.
	PlayerData.onLeaving(function(player)
		owners[player] = nil
	end)
	task.spawn(function()
		while true do
			local elapsed = task.wait(TICK_SECONDS)
			local now = workspace:GetServerTimeNow()
			for _, owner in table.clone(owners) do
				local ok, message = pcall(step, owner, now, elapsed)
				if not ok then
					Telemetry.report("callbackFailed", "Forest.step", tostring(message))
				end
			end
		end
	end)
end

return Forest
