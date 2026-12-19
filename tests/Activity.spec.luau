--!strict

local Activity = require("../src/server/Activity")
local Check = require("./Check")

-- Players are any key; plain text is enough here.
local function picking(): Activity.Board
	local board: Activity.Board = {}
	assert(Activity.start(board, "ana", "ben", "d1", 100), "both are free")
	return board
end

return {
	["a duel puts both players in picking, with nothing locked yet"] = function()
		local board = picking()
		Check.equal(board, {
			ana = { state = "picking", duelId = "d1", since = 100 },
			ben = { state = "picking", duelId = "d1", since = 100 },
		})
		Check.equal(Activity.lockedBeetle(board, "ana"), nil)
	end,

	["a duel with a busy player changes nobody"] = function()
		local board = picking()
		local before = Check.copy(board)
		Check.equal(Activity.start(board, "cam", "ben", "d2", 200), false)
		Check.equal(Activity.start(board, "ana", "cam", "d2", 200), false)
		Check.equal(board, before)
	end,

	["BR5.3 the beetle is locked as soon as it is picked, and only once"] = function()
		local board = picking()
		Check.equal(Activity.lock(board, "ana", "d1", "b7"), nil)
		Check.equal(Activity.lockedBeetle(board, "ana"), "b7")
		Check.equal(Activity.lock(board, "ana", "d1", "b8"), "alreadyLocked")
		Check.equal(Activity.lockedBeetle(board, "ana"), "b7")
		Check.equal(Activity.lockedBeetle(board, "ben"), nil)
	end,

	["locking needs the player's own running duel"] = function()
		local board = picking()
		Check.equal(Activity.lock(board, "ana", "d9", "b7"), "notFound")
		Check.equal(Activity.lock(board, "cam", "d1", "b7"), "notFound")
		Check.equal(Activity.lockedBeetle(board, "ana"), nil)
	end,

	["BR5.3 the fight keeps the beetle locked; the result frees it"] = function()
		local board = picking()
		Activity.lock(board, "ana", "d1", "b7")
		Activity.beginFight(board, "ana", "d1", 110)
		Check.equal(board.ana, { state = "inDuel", duelId = "d1", beetleId = "b7", since = 110 })
		Check.equal(Activity.lockedBeetle(board, "ana"), "b7")
		Check.equal(Activity.lock(board, "ana", "d1", "b8"), "alreadyLocked")
		Activity.showResult(board, "ana", "d1", 120)
		Check.equal(board.ana, { state = "viewingResult", duelId = "d1", since = 120 })
		Check.equal(Activity.lockedBeetle(board, "ana"), nil)
	end,

	["a fight does not start before a beetle is picked, nor for another duel"] = function()
		local board = picking()
		Activity.beginFight(board, "ana", "d1", 110)
		Check.equal(board.ana.state, "picking")
		Activity.lock(board, "ana", "d1", "b7")
		Activity.beginFight(board, "ana", "d9", 110)
		Check.equal(board.ana.state, "picking")
	end,

	["BR1.3 every state counts as busy, until it is cleared"] = function()
		local board = picking()
		Activity.lock(board, "ana", "d1", "b7")
		Activity.beginFight(board, "ana", "d1", 110)
		Activity.showResult(board, "ana", "d1", 120)
		for _, player in { "ana", "ben" } do
			assert(board[player] ~= nil, `{player} must still be busy`)
		end
		Check.equal(Activity.start(board, "ana", "cam", "d2", 130), false)
	end,

	["clearing ignores another duel and frees the player of this one"] = function()
		local board = picking()
		Activity.clear(board, "ana", "d9")
		Check.equal(board.ana.duelId, "d1")
		Activity.clear(board, "ana", "d1")
		Check.equal(board.ana, nil)
		Check.equal(board.ben.state, "picking")
		assert(Activity.start(board, "ana", "cam", "d2", 130), "ana is free again")
	end,

	["nothing happens to a player without a duel"] = function()
		local board: Activity.Board = {}
		Activity.beginFight(board, "ana", "d1", 1)
		Activity.showResult(board, "ana", "d1", 1)
		Activity.clear(board, "ana", "d1")
		Check.equal(board, {})
	end,
}
