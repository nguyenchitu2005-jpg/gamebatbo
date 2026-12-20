--!strict
-- Every balance number of the game. Read-only at run time. Ids that shipped never change.

local frozenCopy = require("./FrozenCopy")

export type Tier = {
	id: string,
	nameKey: string,
	stars: number,
	baseWeight: number,
	luckMultiplier: number,
	catchChance: number, -- of one swing at a calm beetle with the plain net
}
export type Species = {
	id: string,
	nameKey: string,
	tierId: string,
	modelName: string, -- in ReplicatedStorage.BeetleModels
	stats: { health: number, attack: number },
}
export type Racket = { id: string, nameKey: string, coinPrice: number?, catchBonus: number }
export type Food = { id: string, nameKey: string, coinPrice: number, xp: number }
export type Cosmetic = {
	id: string,
	nameKey: string,
	kind: "decor" | "racketSkin",
	coinPrice: number?, -- exactly one of the two
	productKey: string?, -- a Robux pass
}
export type Quest = { event: string, target: number, coins: number }
export type Product = {
	key: string,
	nameKey: string,
	kind: "luck" | "pass",
	seconds: number?, -- of lucky honey, for kind "luck" only
}

-- Health plus attack is 200, 205, 210, 215, 220 by tier, so the best is at most 10% ahead (BR2.4).
local function species(id: string, tierId: string, health: number, attack: number): Species
	local stats = { health = health, attack = attack }
	return { id = id, nameKey = `species.{id}`, tierId = tierId, modelName = id, stats = stats }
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
			baseWeight = 70,
			luckMultiplier = 1,
			catchChance = 0.85,
		},
		uncommon = {
			id = "uncommon",
			nameKey = "tier.uncommon",
			stars = 2,
			baseWeight = 20,
			luckMultiplier = 1,
			catchChance = 0.7,
		},
		rare = {
			id = "rare",
			nameKey = "tier.rare",
			stars = 3,
			baseWeight = 7,
			luckMultiplier = 2,
			catchChance = 0.55,
		},
		epic = {
			id = "epic",
			nameKey = "tier.epic",
			stars = 4,
			baseWeight = 2.5,
			luckMultiplier = 2,
			catchChance = 0.4,
		},
		legendary = {
			id = "legendary",
			nameKey = "tier.legendary",
			stars = 5,
			baseWeight = 0.5,
			luckMultiplier = 2,
			catchChance = 0.25,
		},
	} :: { [string]: Tier },

	species = {
		ladybird = species("ladybird", "common", 110, 90),
		dung = species("dung", "common", 120, 80),
		click = species("click", "common", 90, 110),
		chafer = species("chafer", "common", 100, 100),
		longhorn = species("longhorn", "uncommon", 95, 110),
		weevil = species("weevil", "uncommon", 115, 90),
		tiger = species("tiger", "uncommon", 90, 115),
		stag = species("stag", "rare", 100, 110),
		jewel = species("jewel", "rare", 110, 100),
		rhino = species("rhino", "epic", 110, 105),
		atlas = species("atlas", "epic", 105, 110),
		hercules = species("hercules", "legendary", 110, 110),
		firefly = species("firefly", "common", 95, 105),
		ground = species("ground", "common", 105, 95),
		leaf = species("leaf", "uncommon", 105, 100),
		blister = species("blister", "uncommon", 100, 105),
		goliath = species("goliath", "rare", 120, 90),
		violin = species("violin", "rare", 95, 115),
		giraffe = species("giraffe", "epic", 100, 115),
		scarab = species("scarab", "legendary", 115, 105),
	} :: { [string]: Species },

	-- Times in seconds.
	duel = {
		inviteSeconds = 15,
		reinviteSeconds = 15, -- before the same player may ask the same one again
		pickSeconds = 20,
		turnSeconds = 8,
		lateSeconds = 0.25, -- a move is still taken this long after the turn ends
		revealSeconds = 2,
		turnLimit = 15,
		levelStep = 0.05, -- of the base stats, per level above 1
		damageDivisor = 5, -- damage is attack divided by this
		maxStamina = 5,
		tossCost = 3,
		rewards = {
			win = { coins = 80, xp = 60 },
			draw = { coins = 50, xp = 40 },
			lose = { coins = 30, xp = 25 },
		},
		rewardedDuels = 3, -- per pair of players within the window
		rewardWindowSeconds = 3600,
		leaveRewardSeconds = 2, -- the one who stayed is paid this much later (BR4.3)
	},

	startingRacketId = "wood",
	rackets = {
		wood = { id = "wood", nameKey = "racket.wood", catchBonus = 0 },
		bamboo = { id = "bamboo", nameKey = "racket.bamboo", coinPrice = 300, catchBonus = 0.05 },
		iron = { id = "iron", nameKey = "racket.iron", coinPrice = 2000, catchBonus = 0.1 },
		silver = { id = "silver", nameKey = "racket.silver", coinPrice = 8000, catchBonus = 0.15 },
		gold = { id = "gold", nameKey = "racket.gold", coinPrice = 20000, catchBonus = 0.2 },
		diamond = { id = "diamond", nameKey = "racket.diamond", coinPrice = 50000, catchBonus = 0.25 },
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
		bonsai = { id = "bonsai", nameKey = "decor.bonsai", kind = "decor", coinPrice = 1800 },
		torii = { id = "torii", nameKey = "decor.torii", kind = "decor", coinPrice = 4000 },
		goldTree = { id = "goldTree", nameKey = "decor.goldTree", kind = "decor", productKey = "goldTree" },
		fountain = { id = "fountain", nameKey = "decor.fountain", kind = "decor", productKey = "fountain" },
		goldNet = { id = "goldNet", nameKey = "skin.goldNet", kind = "racketSkin", productKey = "goldNet" },
		starNet = { id = "starNet", nameKey = "skin.starNet", kind = "racketSkin", productKey = "starNet" },
	} :: { [string]: Cosmetic },

	-- What is sold for Robux. Prices are set on Roblox only and read from there.
	productOrder = { "extraSpace", "doubleXp", "luck30", "goldTree", "fountain", "goldNet", "starNet" },
	products = {
		extraSpace = { key = "extraSpace", nameKey = "product.extraSpace", kind = "pass" },
		doubleXp = { key = "doubleXp", nameKey = "product.doubleXp", kind = "pass" },
		luck30 = { key = "luck30", nameKey = "product.luck30", kind = "luck", seconds = 1800 },
		goldTree = { key = "goldTree", nameKey = "decor.goldTree", kind = "pass" },
		fountain = { key = "fountain", nameKey = "decor.fountain", kind = "pass" },
		goldNet = { key = "goldNet", nameKey = "skin.goldNet", kind = "pass" },
		starNet = { key = "starNet", nameKey = "skin.starNet", kind = "pass" },
	} :: { [string]: Product },

	-- The pass or developer product id of each product, by game.GameId, as the test game and the public game
	-- have their own. An id that is missing means "not for sale yet". Example:
	-- [1234567890] = { extraSpace = 111, luck30 = 222 },
	storeIds = {} :: { [number]: { [string]: number } },

	maxReceipts = 100, -- kept in a profile, so a receipt sent twice is paid once

	-- The hints for a new player. Each is shown once per account.
	hintKeys = { "forest", "beetle", "home", "feed", "duel", "shop" },

	-- Distances in studs, speeds in studs per second, alert from 0 to 1.
	spawning = {
		beetlesPerPlayer = 4,
		minDistance = 35, -- from the player to a new beetle
		respawnSeconds = 4,
		lifetimeSeconds = 90,
	},
	-- Where each species lives: the flower meadow by the gate, the old grove behind it, or the deep forest.
	habitats = {
		ladybird = "meadow",
		chafer = "meadow",
		leaf = "meadow",
		blister = "meadow",
		firefly = "meadow",
		dung = "grove",
		click = "grove",
		longhorn = "grove",
		weevil = "grove",
		ground = "grove",
		stag = "grove",
		rhino = "grove",
		violin = "grove",
		giraffe = "grove",
		tiger = "jungle",
		jewel = "jungle",
		atlas = "jungle",
		hercules = "jungle",
		goliath = "jungle",
		scarab = "jungle",
	} :: { [string]: string },

	-- The weather changes on its own. Its favourites come `weatherBoost` times as often as the other
	-- species of their own tier; the odds of the tiers never change.
	weatherSeconds = 240,
	weatherBoost = 3,
	weatherOrder = { "sunny", "rain", "fog", "night" },
	weathers = {
		sunny = { "ladybird", "leaf", "jewel", "scarab", "tiger" },
		rain = { "dung", "click", "weevil", "violin", "goliath" },
		fog = { "longhorn", "ground", "stag", "atlas", "giraffe" },
		night = { "firefly", "rhino", "hercules", "chafer", "blister" },
	} :: { [string]: { string } },

	-- The weight of a wild beetle in kilograms, anywhere between the two.
	weights = {
		common = { 0.1, 0.6 },
		uncommon = { 0.2, 1 },
		rare = { 0.5, 1.8 },
		epic = { 1, 3 },
		legendary = { 1.5, 4 },
	} :: { [string]: { number } },

	hotbarSlots = 4, -- beside the bag

	-- The quests of the keeper by the gate, given one at a time and round again after the last.
	quests = {
		{ event = "catch", target = 3, coins = 100 },
		{ event = "feed", target = 3, coins = 150 },
		{ event = "catch", target = 8, coins = 300 },
		{ event = "duelWin", target = 1, coins = 250 },
		{ event = "catchRare", target = 1, coins = 500 },
		{ event = "catch", target = 15, coins = 600 },
	},
	walking = { normalSpeed = 16, sneakSpeed = 7 },
	-- The old forest beyond edgeZ, where animals bite. Walking (16) outruns all of them, sneaking none.
	jungle = {
		edgeZ = -250,
		farZ = -470,
		halfWidth = 320,
		leash = 70, -- an animal gives up this far from its home
		biteSeconds = 2,
		-- each band lives between nearZ and farZ: one in front, many at the back
		predators = {
			{
				model = "snake",
				count = 1,
				nearZ = -250,
				farZ = -320,
				wanderSpeed = 2,
				chaseSpeed = 9,
				noticeDistance = 14,
				biteDistance = 5,
				damage = 20,
			},
			{
				model = "boar",
				count = 1,
				nearZ = -320,
				farZ = -390,
				wanderSpeed = 4,
				chaseSpeed = 13,
				noticeDistance = 25,
				biteDistance = 5,
				damage = 25,
			},
			{
				model = "snake",
				count = 2,
				nearZ = -320,
				farZ = -390,
				wanderSpeed = 2,
				chaseSpeed = 9,
				noticeDistance = 14,
				biteDistance = 5,
				damage = 20,
			},
			{
				model = "tiger",
				count = 3,
				nearZ = -390,
				farZ = -470,
				wanderSpeed = 4,
				chaseSpeed = 14,
				noticeDistance = 32,
				biteDistance = 6,
				damage = 35,
			},
			{
				model = "boar",
				count = 3,
				nearZ = -390,
				farZ = -470,
				wanderSpeed = 4,
				chaseSpeed = 13,
				noticeDistance = 25,
				biteDistance = 5,
				damage = 25,
			},
			{
				model = "snake",
				count = 3,
				nearZ = -390,
				farZ = -470,
				wanderSpeed = 2,
				chaseSpeed = 9,
				noticeDistance = 14,
				biteDistance = 5,
				damage = 20,
			},
		},
	},
	alert = {
		noticeDistance = 30,
		calmSpeed = 9, -- up to this speed a beetle does not mind
		speedForFullRate = 7, -- this much above calmSpeed fills the bar at the full rate
		maxSpeedRate = 1, -- per second
		nearDistance = 5,
		nearRate = 10, -- per second: coming this close sends it off at once
		calmingRate = 0.15, -- per second
	},
	swinging = {
		startDistance = 10, -- the net can be swung
		stopDistance = 12, -- and no longer
		alertPenalty = 0.6, -- share of the chance a fully alert beetle takes away
		maxChance = 0.95,
		alertPerMiss = 0.25,
		maxMisses = 1, -- one miss and it flies off
	},
})
