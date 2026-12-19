--!strict
-- The rules of one duel: picking, the turns and how it ends. No chance and no clock of its own: the
-- server passes the time in, so the same beetles and moves always give the same result (BR3.6).

local BeetleData = require("./BeetleData")
local Types = require("./Types")

export type Move = "ram" | "grab" | "guard" | "toss"
export type Outcome = "win" | "lose" | "draw" | "cancelled"
export type Cause = "knockout" | "turnLimit" | "youLeft" | "opponentLeft" | "pickTimeout" | "serverError"

-- The messages of C3.
export type Fighter = {
	userId: number,
	speciesId: string,
	level: number, -- after both were brought to the same one
	health: number,
	maxHealth: number,
	stamina: number,
}
export type DuelView = {
	duelId: string,
	phase: "picking" | "fighting" | "ended",
	turn: number,
	endsAt: number,
	you: Fighter?, -- both nil while picking
	opponent: Fighter?,
	youLocked: Move?,
	opponentLocked: boolean,
}
export type TurnSide = { move: Move, timedOut: boolean, damageTaken: number, healthLeft: number }
export type TurnResult = { duelId: string, turn: number, you: TurnSide, opponent: TurnSide }
export type DuelEnd = {
	duelId: string,
	outcome: Outcome,
	cause: Cause,
	coins: number,
	xp: number,
	newLevel: number?, -- only when the beetle just levelled up
	rewardsLeft: number,
}

export type Side = {
	userId: number,
	speciesId: string?, -- nil until picked
	level: number,
	health: number,
	maxHealth: number,
	attack: number,
	stamina: number,
	move: Move?,
}

export type Duel = {
	duelId: string,
	phase: "picking" | "fighting" | "showingTurn" | "ended",
	turn: number,
	endsAt: number,
	sides: { Side },
	-- Set when it ends.
	cause: ("knockout" | "turnLimit" | "left" | "pickTimeout" | "serverError")?,
	isCancelled: boolean, -- nobody wins, loses or is paid
	winner: number?, -- index of a side; nil is a draw
	leaver: number?,
}

local rules = BeetleData.duel
local BEATS: { [string]: string } = { ram = "grab", grab = "guard", guard = "ram" }

local Battle = {}

-- Health and attack at a level. The total is rounded once and health is what attack leaves of it, so
-- rounding twice cannot widen the 10% between species (BR2.3).
function Battle.statsAt(speciesId: string, level: number): (number, number)
	local stats = BeetleData.species[speciesId].stats
	local factor = 1 + rules.levelStep * (level - 1)
	local attack = math.round(stats.attack * factor)
	return math.round((stats.health + stats.attack) * factor) - attack, attack
end

-- What `mine` does to the other side, `damage` being that of the side that plays it (BR3.5).
local function dealt(mine: Move, theirs: Move, damage: number): number
	if mine == "toss" then
		return if theirs == "guard" then math.ceil(damage / 2) else damage * 2
	elseif theirs == "toss" then
		return if mine == "guard" then 0 else damage
	elseif BEATS[mine] == theirs then
		return damage
	end
	return if mine == theirs and mine ~= "guard" then math.ceil(damage / 2) else 0
end

-- What side A and side B lose when they play these moves with these attacks.
function Battle.damageTaken(moveA: Move, moveB: Move, attackA: number, attackB: number): (number, number)
	local damageA = math.round(attackA / rules.damageDivisor)
	local damageB = math.round(attackB / rules.damageDivisor)
	return dealt(moveB, moveA, damageB), dealt(moveA, moveB, damageA)
end

local function newSide(userId: number): Side
	return { userId = userId, level = 1, health = 0, maxHealth = 0, attack = 0, stamina = 0 }
end

function Battle.new(duelId: string, userA: number, userB: number, now: number): Duel
	return {
		duelId = duelId,
		phase = "picking",
		turn = 0,
		endsAt = now + rules.pickSeconds,
		sides = { newSide(userA), newSide(userB) },
		isCancelled = false,
	}
end

local function startTurn(duel: Duel, now: number)
	duel.phase = "fighting"
	duel.turn += 1
	duel.endsAt = now + rules.turnSeconds
	for _, side in duel.sides do
		side.stamina = math.min(side.stamina + 1, rules.maxStamina)
		side.move = nil
	end
end

-- One side's beetle. The second pick brings both to the lower level and starts turn 1. The caller has
-- checked that the beetle is the player's own (BR2.1). Returns why not.
function Battle.pick(duel: Duel, index: number, speciesId: string, level: number, now: number): Types.Reason?
	local side = duel.sides[index]
	if duel.phase ~= "picking" or now > duel.endsAt then
		return "expired"
	end
	if side.speciesId then
		return "alreadyLocked"
	end
	if not BeetleData.species[speciesId] then
		return "notFound"
	end
	side.speciesId = speciesId
	side.level = level
	local a, b = duel.sides[1], duel.sides[2]
	if a.speciesId and b.speciesId then
		local shared = math.min(a.level, b.level)
		for _, each in duel.sides do
			each.level = shared
			each.health, each.attack = Battle.statsAt(each.speciesId :: string, shared)
			each.maxHealth = each.health
		end
		startTurn(duel, now)
	end
	return nil
end

-- Locks one side's move of the current turn. The checks come in the order of BR3.3.
function Battle.move(duel: Duel, index: number, turn: number, move: Move, now: number): Types.Reason?
	local side = duel.sides[index]
	if duel.phase ~= "fighting" or turn ~= duel.turn or now > duel.endsAt + rules.lateSeconds then
		return "expired"
	end
	if move ~= "toss" and not BEATS[move] then
		return "badRequest"
	end
	if side.move then
		return "alreadyLocked"
	end
	if move == "toss" and side.stamina < rules.tossCost then
		return "notEnoughStamina"
	end
	side.move = move
	return nil
end

local function finish(duel: Duel, winner: number?)
	duel.phase = "ended"
	duel.winner = winner
end

local function resolveTurn(duel: Duel, now: number): { TurnSide }
	local a, b = duel.sides[1], duel.sides[2]
	local moveA: Move, moveB: Move = a.move or "guard", b.move or "guard"
	local takenA, takenB = Battle.damageTaken(moveA, moveB, a.attack, b.attack)
	local results = {}
	for index, side in duel.sides do
		local move = if index == 1 then moveA else moveB
		local taken = if index == 1 then takenA else takenB
		if side.move == "toss" then
			side.stamina -= rules.tossCost
		end
		side.health = math.max(side.health - taken, 0)
		results[index] = { move = move, timedOut = side.move == nil, damageTaken = taken, healthLeft = side.health }
	end

	duel.phase = "showingTurn"
	duel.endsAt = now + rules.revealSeconds
	if a.health == 0 or b.health == 0 then
		duel.cause = "knockout"
		finish(duel, if a.health > 0 then 1 elseif b.health > 0 then 2 else nil)
	elseif duel.turn >= rules.turnLimit then
		-- The larger share of health, compared without dividing (BR4.1).
		local shareA, shareB = a.health * b.maxHealth, b.health * a.maxHealth
		duel.cause = "turnLimit"
		finish(duel, if shareA > shareB then 1 elseif shareB > shareA then 2 else nil)
	end
	return results
end

-- Ends a running duel with nobody winning (BR2.2, BR4.3).
function Battle.cancel(duel: Duel, cause: "pickTimeout" | "serverError")
	if duel.phase ~= "ended" then
		duel.cause = cause
		duel.isCancelled = true
		finish(duel, nil)
	end
end

-- Leaving a fight loses it; leaving while picking cancels. False when it is over already.
function Battle.leave(duel: Duel, index: number): boolean
	if duel.phase == "ended" then
		return false
	end
	duel.cause = "left"
	duel.leaver = index
	duel.isCancelled = duel.phase == "picking"
	finish(duel, if duel.isCancelled then nil else 3 - index)
	return true
end

-- What the time, or both moves being in, makes happen now. "result" comes with both sides' turn, and the
-- duel may have ended with it.
function Battle.advance(duel: Duel, now: number): (("turn" | "result" | "cancelled")?, { TurnSide }?)
	if duel.phase == "picking" then
		if now >= duel.endsAt then
			Battle.cancel(duel, "pickTimeout")
			return "cancelled", nil
		end
	elseif duel.phase == "fighting" then
		local a, b = duel.sides[1], duel.sides[2]
		if (a.move and b.move) or now >= duel.endsAt + rules.lateSeconds then
			return "result", resolveTurn(duel, now)
		end
	elseif duel.phase == "showingTurn" and now >= duel.endsAt then
		startTurn(duel, now)
		return "turn", nil
	end
	return nil, nil
end

-- How the duel ended for one side.
function Battle.endFor(duel: Duel, index: number): (Outcome, Cause)
	local cause: Cause = if duel.cause == "left"
		then (if duel.leaver == index then "youLeft" else "opponentLeft")
		else duel.cause :: any
	if duel.isCancelled then
		return "cancelled", cause
	end
	return if not duel.winner then "draw" elseif duel.winner == index then "win" else "lose", cause
end

local function fighterOf(side: Side): Fighter?
	-- Health and level mean nothing before both picked, and the other must not learn the species (AC4.2.2).
	if side.maxHealth == 0 then
		return nil
	end
	return {
		userId = side.userId,
		speciesId = side.speciesId :: string,
		level = side.level,
		health = side.health,
		maxHealth = side.maxHealth,
		stamina = side.stamina,
	}
end

-- What one side may see: never the other's move of the running turn (BR3.2).
function Battle.view(duel: Duel, index: number): DuelView
	local you, opponent = duel.sides[index], duel.sides[3 - index]
	return {
		duelId = duel.duelId,
		phase = if duel.phase == "showingTurn" then "fighting" else duel.phase :: any,
		turn = duel.turn,
		endsAt = duel.endsAt,
		you = fighterOf(you),
		opponent = fighterOf(opponent),
		youLocked = you.move,
		opponentLocked = duel.phase == "fighting" and opponent.move ~= nil,
	}
end

return Battle
