--!strict
-- Every balance number of the game. Read-only at run time. Ids that shipped never change.

local frozenCopy = require("./FrozenCopy")

export type Tier = {
	id: string,
	nameKey: string,
	stars: number,
	baseWeight: number,
	luckMultiplier: number,
	hitZoneWidth: number, -- share of the timing bar
}
export type Species = {
	id: string,
	nameKey: string,
	tierId: string,
	modelName: string, -- in ReplicatedStorage.BeetleModels
	stats: { health: number, attack: number },
}
export type Racket = { id: string, nameKey: string, coinPrice: number?, hitZoneBonus: number }
export type Food = { id: string, nameKey: string, coinPrice: number, xp: number }
export type Cosmetic = {
	id: string,
	nameKey: string,
	kind: "decor" | "racketSkin",
	coinPrice: number?, -- exactly one of the two
	productKey: string?, -- a Robux pass
}

-- Provisional and the same for all. U4 balances each species.
local STATS = { health = 100, attack = 20 }

local function species(id: string, tierId: string): Species
	return { id = id, nameKey = `species.{id}`, tierId = tierId, modelName = id, stats = STATS }
end

return frozenCopy({
	maxCoins = 1_000_000_000,
	bagCapacity = { base = 30, withPass = 80 },
	shelfCount = { base = 6, withPass = 12 },

	tierOrder = { "common", "uncommon", "rare", "epic", "legendary" },
	tiers = {
		common = {
			id = "common",
			nameKey = "tier.common",
			stars = 1,
			baseWeight = 60,
			luckMultiplier = 1,
			hitZoneWidth = 0.3,
		},
		uncommon = {
			id = "uncommon",
			nameKey = "tier.uncommon",
			stars = 2,
			baseWeight = 25,
			luckMultiplier = 1,
			hitZoneWidth = 0.24,
		},
		rare = {
			id = "rare",
			nameKey = "tier.rare",
			stars = 3,
			baseWeight = 10,
			luckMultiplier = 2,
			hitZoneWidth = 0.18,
		},
		epic = {
			id = "epic",
			nameKey = "tier.epic",
			stars = 4,
			baseWeight = 4,
			luckMultiplier = 2,
			hitZoneWidth = 0.13,
		},
		legendary = {
			id = "legendary",
			nameKey = "tier.legendary",
			stars = 5,
			baseWeight = 1,
			luckMultiplier = 2,
			hitZoneWidth = 0.09,
		},
	} :: { [string]: Tier },

	species = {
		ladybird = species("ladybird", "common"),
		dung = species("dung", "common"),
		click = species("click", "common"),
		chafer = species("chafer", "common"),
		longhorn = species("longhorn", "uncommon"),
		weevil = species("weevil", "uncommon"),
		tiger = species("tiger", "uncommon"),
		stag = species("stag", "rare"),
		jewel = species("jewel", "rare"),
		rhino = species("rhino", "epic"),
		atlas = species("atlas", "epic"),
		hercules = species("hercules", "legendary"),
	} :: { [string]: Species },

	startingRacketId = "wood",
	rackets = {
		wood = { id = "wood", nameKey = "racket.wood", hitZoneBonus = 0 },
		bamboo = { id = "bamboo", nameKey = "racket.bamboo", coinPrice = 300, hitZoneBonus = 0.05 },
		iron = { id = "iron", nameKey = "racket.iron", coinPrice = 2000, hitZoneBonus = 0.1 },
		silver = { id = "silver", nameKey = "racket.silver", coinPrice = 8000, hitZoneBonus = 0.15 },
	} :: { [string]: Racket },

	-- Going from level n to n + 1 takes xpPerLevel * (n + 1). Size is 1 at level 1.
	growth = { maxLevel = 20, xpPerLevel = 25, sizePerLevel = 0.03 },
	foods = {
		small = { id = "small", nameKey = "food.small", coinPrice = 20, xp = 10 },
		medium = { id = "medium", nameKey = "food.medium", coinPrice = 90, xp = 50 },
		large = { id = "large", nameKey = "food.large", coinPrice = 320, xp = 200 },
	} :: { [string]: Food },

	-- By tier, at level 1. Each level above 1 adds `perLevel` of that.
	shelfIncome = {
		coinsPerMinute = { common = 2, uncommon = 3, rare = 4, epic = 6, legendary = 10 },
		perLevel = 0.1,
		tickSeconds = 10,
		maxTickSeconds = 30, -- a longer gap between two ticks is not paid in full
	},
	releaseIncome = {
		coins = { common = 5, uncommon = 10, rare = 20, epic = 40, legendary = 100 },
		perLevel = 0.25,
	},

	decorSlotCount = 8,
	cosmetics = {
		lantern = { id = "lantern", nameKey = "decor.lantern", kind = "decor", coinPrice = 300 },
		bench = { id = "bench", nameKey = "decor.bench", kind = "decor", coinPrice = 500 },
		plant = { id = "plant", nameKey = "decor.plant", kind = "decor", coinPrice = 800 },
		rug = { id = "rug", nameKey = "decor.rug", kind = "decor", coinPrice = 1200 },
		well = { id = "well", nameKey = "decor.well", kind = "decor", coinPrice = 2500 },
	} :: { [string]: Cosmetic },

	-- Distances in studs, speeds in studs per second, alert from 0 to 1.
	spawning = {
		beetlesPerPlayer = 4,
		minDistance = 35, -- from the player to a new beetle
		respawnSeconds = 4,
		lifetimeSeconds = 90,
	},
	walking = { normalSpeed = 16, sneakSpeed = 7 },
	alert = {
		noticeDistance = 30,
		calmSpeed = 9, -- up to this speed a beetle does not mind
		speedForFullRate = 7, -- this much above calmSpeed fills the bar at the full rate
		maxSpeedRate = 1, -- per second
		nearDistance = 4,
		nearRate = 0.5, -- per second
		calmingRate = 0.15, -- per second
	},
	swinging = {
		startDistance = 10, -- the timing bar starts
		stopDistance = 12, -- and stops
		sweepSeconds = 1.5, -- from one end of the bar to the other
		hitZoneCenter = 0.65,
		maxLagSeconds = 0.2,
		edgeSeconds = 0.05, -- accepted before and after the drawn hit zone
		alertPerMiss = 0.25,
		maxMisses = 3,
	},
})
