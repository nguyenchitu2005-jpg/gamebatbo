--!strict
-- Every balance number of the game. Read-only at run time. Ids that shipped never change.

local frozenCopy = require("./FrozenCopy")

export type Racket = { id: string, nameKey: string, coinPrice: number?, hitZoneBonus: number }

return frozenCopy({
	maxCoins = 1_000_000_000,
	bagCapacity = { base = 30, withPass = 80 },
	shelfCount = { base = 6, withPass = 12 },
	startingRacketId = "wood",
	rackets = {
		wood = { id = "wood", nameKey = "racket.wood", hitZoneBonus = 0 },
	} :: { [string]: Racket },
})
