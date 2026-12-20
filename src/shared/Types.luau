--!strict
-- Types shared by the server, the client and the tests. Declared once, here.

export type Reason =
	"notFinished"
	| "notAllowed"
	| "favorite"
	| "notReady"
	| "badRequest"
	| "tooFast"
	| "notFound"
	| "notOwner"
	| "busy"
	| "bagFull"
	| "shelfTaken"
	| "noSuchShelf"
	| "notEnoughCoins"
	| "alreadyOwned"
	| "maxLevel"
	| "tooFar"
	| "expired"
	| "left"
	| "declined"
	| "notEnoughStamina"
	| "alreadyLocked"
	| "restricted"
	| "purchasePending"
	| "purchaseCancelled"
	| "paymentFailed"
	| "saveFailed"
	| "duelCancelled"
	| "serverError"

export type Result<T> = { ok: true, value: T } | { ok: false, reason: Reason }

export type Beetle = {
	speciesId: string,
	level: number,
	xp: number, -- counted from the start of the current level
	shelf: number?, -- nil while the beetle is in the bag
	weight: number?, -- kilograms; a beetle from before weights has none
	favorite: boolean?, -- cannot be let go or traded
}

export type QuestProgress = { index: number, progress: number }
export type ReceiptRecord = { purchaseId: string, productKey: string, grantedAt: number }
export type RewardedDuel = { duelId: string, opponentUserId: number, rewardedAt: number }

-- The saved profile. Later versions only add fields.
export type Profile = {
	schemaVersion: number,
	coins: number,
	coinRemainder: number, -- fraction of a coin earned from shelves, 0 up to 1
	beetles: { [string]: Beetle }, -- by beetleId
	nextBeetleNumber: number,
	ownedRackets: { [string]: boolean },
	activeRacket: string,
	ownedCosmetics: { [string]: boolean },
	activeRacketSkin: string?,
	decorSlots: { [string]: string }, -- by slot number written as text, "1" to "8"
	ownedPasses: { [string]: boolean },
	luckSecondsLeft: number,
	receipts: { ReceiptRecord }, -- at most 100, oldest first
	rewardedDuels: { RewardedDuel }, -- the last 60 minutes only
	seenHints: { [string]: boolean },
	funnelSteps: { [string]: boolean },
	quest: QuestProgress,
	hotbar: { string }, -- what stands in each slot: a racket id, a beetle id or ""
	journal: { [string]: number }, -- by species: 0 once seen, else how many were caught
}

-- The part of the profile the client needs. Only ProfileRules.toClient creates it.
export type ClientProfile = {
	coins: number,
	beetles: { [string]: Beetle },
	ownedRackets: { [string]: boolean },
	activeRacket: string,
	ownedCosmetics: { [string]: boolean },
	activeRacketSkin: string?,
	decorSlots: { [string]: string },
	ownedPasses: { [string]: boolean },
	luckSecondsLeft: number,
	seenHints: { [string]: boolean },
	quest: QuestProgress,
	hotbar: { string }, -- what stands in each slot: a racket id, a beetle id or ""
	journal: { [string]: number },
}

local Types = {}

-- Every Reason again, as data, so the tests can check that each one has text.
Types.REASONS = {
	"notFinished",
	"notAllowed",
	"favorite",
	"notReady",
	"badRequest",
	"tooFast",
	"notFound",
	"notOwner",
	"busy",
	"bagFull",
	"shelfTaken",
	"noSuchShelf",
	"notEnoughCoins",
	"alreadyOwned",
	"maxLevel",
	"tooFar",
	"expired",
	"left",
	"declined",
	"notEnoughStamina",
	"alreadyLocked",
	"restricted",
	"purchasePending",
	"purchaseCancelled",
	"paymentFailed",
	"saveFailed",
	"duelCancelled",
	"serverError",
} :: { Reason }

return Types
