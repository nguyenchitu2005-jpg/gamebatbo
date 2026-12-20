--!strict

local Battle = require("../src/shared/Battle")
local BeetleData = require("../src/shared/BeetleData")
local Check = require("./Check")

local MOVES: { Battle.Move } = { "ram", "grab", "guard", "toss" }

-- A fight that started at time 0, between two chafers of level 1 (health 100, attack 100, D = 20).
local function fight(speciesA: string?, levelA: number?, speciesB: string?, levelB: number?): Battle.Duel
	local duel = Battle.new("d", 1, 2, 0)
	Check.equal(Battle.pick(duel, 1, speciesA or "chafer", levelA or 1, 0), nil)
	Check.equal(Battle.pick(duel, 2, speciesB or "chafer", levelB or 1, 0), nil)
	return duel
end

-- Both lock in at the start of the turn, it resolves, and the next one starts unless the duel is over.
local function play(duel: Battle.Duel, moveA: Battle.Move, moveB: Battle.Move): { Battle.TurnSide }
	local now = duel.endsAt - BeetleData.duel.turnSeconds
	Check.equal(Battle.move(duel, 1, duel.turn, moveA, now), nil, "move of side 1")
	Check.equal(Battle.move(duel, 2, duel.turn, moveB, now), nil, "move of side 2")
	local event, results = Battle.advance(duel, now)
	Check.equal(event, "result")
	if duel.phase ~= "ended" then
		Check.equal(Battle.advance(duel, duel.endsAt), "turn")
	end
	return results :: { Battle.TurnSide }
end

return {
	["AC4.2.2 BR2.3 both fight at the lower level"] = function()
		local duel = fight("hercules", 20, "ladybird", 5)
		local hercules, ladybird = duel.sides[1], duel.sides[2]
		Check.equal({ hercules.level, ladybird.level }, { 5, 5 })
		Check.equal({ hercules.maxHealth, ladybird.maxHealth }, { 132, 132 })
		Check.equal({ hercules.attack, ladybird.attack }, { 132, 108 })
		Check.equal({ hercules.health, ladybird.health }, { 132, 132 })

		local level1 = fight("dung", 1, "click", 1)
		Check.equal({ level1.sides[1].maxHealth, level1.sides[2].maxHealth }, { 120, 90 })
		Check.equal({ Battle.damageTaken("grab", "guard", level1.sides[1].attack, level1.sides[2].attack) }, { 0, 16 })
		Check.equal({ Battle.damageTaken("guard", "grab", level1.sides[1].attack, level1.sides[2].attack) }, { 22, 0 })
	end,

	["AC4.2.3 BR2.4 after rounding no species is more than 10% ahead at any level"] = function()
		for level = 1, BeetleData.growth.maxLevel do
			local lowest, highest = math.huge, 0
			for speciesId in BeetleData.species do
				local health, attack = Battle.statsAt(speciesId, level)
				lowest = math.min(lowest, health + attack)
				highest = math.max(highest, health + attack)
			end
			assert(highest * 10 <= lowest * 11, `level {level}: {highest} against {lowest}`)
		end
	end,

	["AC4.3.3 BR3.5 all 16 pairs of moves, from both sides"] = function()
		-- Side A attacks with 100 (D 20), side B with 75 (D 15, half of it rounded up is 8).
		local expected: { [string]: { number } } = {
			["ram ram"] = { 8, 10 },
			["ram grab"] = { 0, 20 },
			["ram guard"] = { 15, 0 },
			["ram toss"] = { 30, 20 },
			["grab ram"] = { 15, 0 },
			["grab grab"] = { 8, 10 },
			["grab guard"] = { 0, 20 },
			["grab toss"] = { 30, 20 },
			["guard ram"] = { 0, 20 },
			["guard grab"] = { 15, 0 },
			["guard guard"] = { 0, 0 },
			["guard toss"] = { 8, 0 },
			["toss ram"] = { 15, 40 },
			["toss grab"] = { 15, 40 },
			["toss guard"] = { 0, 10 },
			["toss toss"] = { 30, 40 },
		}
		for _, a in MOVES do
			for _, b in MOVES do
				local key = `{a} {b}`
				Check.equal({ Battle.damageTaken(a, b, 100, 75) }, expected[key], key)
				local mirroredA, mirroredB = Battle.damageTaken(b, a, 75, 100)
				Check.equal({ mirroredB, mirroredA }, expected[key], `{key} mirrored`)
			end
		end
	end,

	["AC4.3.4 BR3.4 stamina grows by 1 a turn up to 5 and a toss costs 3"] = function()
		local duel = fight()
		Check.equal(duel.sides[1].stamina, 1)
		Check.equal(Battle.move(duel, 1, 1, "toss", 0), "notEnoughStamina")
		play(duel, "guard", "guard")
		play(duel, "guard", "guard")
		Check.equal(duel.sides[1].stamina, 3)
		play(duel, "toss", "guard")
		Check.equal({ duel.sides[1].stamina, duel.sides[2].stamina }, { 1, 4 })
		for _ = 1, 4 do
			play(duel, "guard", "guard")
		end
		Check.equal({ duel.sides[1].stamina, duel.sides[2].stamina }, { 5, 5 })
	end,

	["BR3.3 a move counts only for the current turn of a running fight"] = function()
		local picking = Battle.new("d", 1, 2, 0)
		Check.equal(Battle.move(picking, 1, 0, "ram", 0), "expired")

		local duel = fight()
		Check.equal(Battle.move(duel, 1, 2, "ram", 0), "expired", "a later turn")
		Check.equal(Battle.move(duel, 1, 0, "ram", 0), "expired", "an earlier turn")
		Check.equal(Battle.move(duel, 1, 1, "kick" :: any, 0), "badRequest")
		Check.equal(Battle.move(duel, 1, 1, "ram", 8.26), "expired", "past the grace")
		Check.equal(Battle.move(duel, 1, 1, "ram", 8.25), nil, "within the grace")
		Check.equal(Battle.move(duel, 1, 1, "grab", 8.25), "alreadyLocked")
	end,

	["BR3.2 a move during the reveal is refused"] = function()
		local duel = fight()
		Battle.move(duel, 1, 1, "ram", 0)
		Battle.move(duel, 2, 1, "ram", 0)
		Check.equal(Battle.advance(duel, 0), "result")
		Check.equal(duel.phase, "showingTurn")
		Check.equal(Battle.move(duel, 1, 1, "ram", 1), "expired")
		Check.equal(Battle.advance(duel, 1.9), nil)
		Check.equal(Battle.advance(duel, 2), "turn")
		Check.equal({ duel.turn, duel.endsAt }, { 2, 10 })
	end,

	["AC4.3.1 BR3.1 who does not choose in time guards"] = function()
		local duel = fight()
		Battle.move(duel, 1, 1, "grab", 0)
		Check.equal(Battle.advance(duel, 8.2), nil, "still within the grace")
		local event, results = Battle.advance(duel, 8.25)
		Check.equal(event, "result")
		Check.equal(results, {
			{ move = "grab", timedOut = false, damageTaken = 0, healthLeft = 100 },
			{ move = "guard", timedOut = true, damageTaken = 20, healthLeft = 80 },
		})
		Check.equal(Battle.advance(duel, 8.25), nil, "a turn is counted once")
	end,

	["AC4.3.2 BR3.2 a view never holds the other side's move of the running turn"] = function()
		local duel = fight("stag", 3, "rhino", 3)
		Battle.move(duel, 2, 1, "ram", 0)
		local view = Battle.view(duel, 1)
		Check.equal(view.youLocked, nil)
		Check.equal(view.opponentLocked, true)
		Check.equal({ (view.opponent :: any).speciesId, (view.opponent :: any).userId }, { "rhino", 2 })
		Check.equal((view.opponent :: any).move, nil)
		Check.equal((view.opponent :: any).attack, nil)
		local own = Battle.view(duel, 2)
		Check.equal({ own.youLocked, own.opponentLocked }, { "ram", false })
		Check.equal({ view.phase, view.turn, view.endsAt }, { "fighting", 1, 8 })
	end,

	["AC4.2.1 BR2.1 each side picks once, in time, a known species"] = function()
		local duel = Battle.new("d", 1, 2, 0)
		Check.equal(Battle.view(duel, 1).you, nil)
		Check.equal(Battle.pick(duel, 1, "dragon", 1, 0), "notFound")
		Check.equal(Battle.pick(duel, 1, "stag", 1, 0), nil)
		Check.equal(Battle.pick(duel, 1, "rhino", 1, 0), "alreadyLocked")
		Check.equal(Battle.pick(duel, 2, "stag", 1, 20.1), "expired")
		Check.equal(Battle.view(duel, 2).opponent, nil, "no beetle shows before both picked")
		Check.equal(duel.phase, "picking")
		Check.equal(Battle.pick(duel, 2, "stag", 1, 20), nil)
		Check.equal(Battle.pick(duel, 2, "stag", 1, 20), "expired")
	end,

	["AC4.2.5 BR2.2 no pick within 20 seconds cancels, and nobody loses"] = function()
		local duel = Battle.new("d", 1, 2, 0)
		Battle.pick(duel, 1, "stag", 1, 0)
		Check.equal(Battle.advance(duel, 19.9), nil)
		Check.equal(Battle.advance(duel, 20), "cancelled")
		for index = 1, 2 do
			Check.equal({ Battle.endFor(duel, index) }, { "cancelled", "pickTimeout" })
		end
		Check.equal(Battle.advance(duel, 30), nil)
	end,

	["BR2.2 leaving while picking cancels the duel"] = function()
		local duel = Battle.new("d", 1, 2, 0)
		Check.equal(Battle.leave(duel, 1), true)
		Check.equal({ Battle.endFor(duel, 1) }, { "cancelled", "youLeft" })
		Check.equal({ Battle.endFor(duel, 2) }, { "cancelled", "opponentLeft" })
	end,

	["AC4.4.3 BR4.2 leaving a fight loses it"] = function()
		local duel = fight()
		Check.equal(Battle.leave(duel, 2), true)
		Check.equal({ Battle.endFor(duel, 1) }, { "win", "opponentLeft" })
		Check.equal({ Battle.endFor(duel, 2) }, { "lose", "youLeft" })
		Check.equal(Battle.leave(duel, 1), false, "it is over already")
		Check.equal({ Battle.endFor(duel, 1) }, { "win", "opponentLeft" })
		Check.equal(Battle.advance(duel, 100), nil)
	end,

	["BR4.3 a cancelled duel has no winner"] = function()
		local duel = fight()
		Battle.cancel(duel, "serverError")
		for index = 1, 2 do
			Check.equal({ Battle.endFor(duel, index) }, { "cancelled", "serverError" })
		end
	end,

	["AC4.4.1 BR4.1 out of health loses, both at once is a draw"] = function()
		local duel = fight()
		-- Side 1 wins every turn for 20.
		for _ = 1, 4 do
			play(duel, "grab", "guard")
		end
		Check.equal(duel.phase, "fighting")
		play(duel, "guard", "ram")
		Check.equal({ duel.turn, duel.sides[1].health, duel.sides[2].health }, { 5, 100, 0 })
		Check.equal({ Battle.endFor(duel, 1) }, { "win", "knockout" })
		Check.equal({ Battle.endFor(duel, 2) }, { "lose", "knockout" })

		local draw = fight()
		while draw.phase ~= "ended" do
			play(draw, "ram", "ram")
		end
		Check.equal({ draw.sides[1].health, draw.sides[2].health, draw.turn }, { 0, 0, 10 })
		Check.equal({ Battle.endFor(draw, 1) }, { "draw", "knockout" })
		Check.equal({ Battle.endFor(draw, 2) }, { "draw", "knockout" })
	end,

	["AC4.4.2 BR4.1 after turn 15 the larger share of health wins"] = function()
		-- One ram of 16 against dung (120 health) takes less than one of 22 against click (90 health).
		local duel = fight("dung", 1, "click", 1)
		play(duel, "ram", "guard")
		play(duel, "guard", "ram")
		while duel.phase ~= "ended" do
			play(duel, "guard", "guard")
		end
		Check.equal(duel.turn, 15)
		Check.equal({ duel.sides[1].health, duel.sides[2].health }, { 98, 74 })
		-- 98/120 is under 74/90, though 98 is more than 74.
		Check.equal({ Battle.endFor(duel, 2) }, { "win", "turnLimit" })

		local even = fight()
		while even.phase ~= "ended" do
			play(even, "guard", "guard")
		end
		Check.equal({ Battle.endFor(even, 1) }, { "draw", "turnLimit" })
	end,

	["AC4.3.5 BR3.6 BR4.1 seeded duels end within 15 turns and replay the same"] = function()
		local species = {}
		for speciesId in BeetleData.species do
			table.insert(species, speciesId)
		end
		table.sort(species)
		local seen: { [string]: boolean } = {}

		-- A small generator of its own, so the moves are the same in Lune and in the Luau CLI.
		local function run(seed: number): (string, Battle.Duel)
			local state = seed
			local function pickFrom<T>(list: { T }): T
				state = (state * 48271) % 2147483647
				return list[state % #list + 1]
			end
			local duel = fight(pickFrom(species), pickFrom({ 1, 7, 20 }), pickFrom(species), pickFrom({ 1, 7, 20 }))
			local log = {}
			while duel.phase ~= "ended" do
				local moves: { Battle.Move } = {}
				for index = 1, 2 do
					local move = pickFrom(MOVES)
					if move == "toss" and duel.sides[index].stamina < 3 then
						move = "guard"
					end
					moves[index] = move
				end
				local results = play(duel, moves[1], moves[2])
				table.insert(log, `{results[1].healthLeft}/{results[2].healthLeft}`)
				assert(duel.turn <= 15, `seed {seed} went past turn 15`)
			end
			return table.concat(log, " "), duel
		end

		for seed = 1, 5000 do
			local log, duel = run(seed)
			local outcome, cause = Battle.endFor(duel, 1)
			seen[outcome] = true
			seen[cause] = true
			Check.equal((run(seed)), log, `seed {seed}`)
		end
		for _, wanted in { "win", "lose", "draw", "knockout", "turnLimit" } do
			assert(seen[wanted], `no seeded duel gave {wanted}`)
		end
	end,
}
