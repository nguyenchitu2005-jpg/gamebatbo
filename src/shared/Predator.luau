--!strict
-- What a dangerous animal does next. Distances are flat, in studs, so every result can be tested.

export type Kind = {
	model: string,
	count: number,
	nearZ: number?, -- the band of the forest this one lives in
	farZ: number?,
	wanderSpeed: number,
	chaseSpeed: number,
	noticeDistance: number,
	biteDistance: number,
	damage: number,
}

export type Mode = "wander" | "chase" | "return"

local Predator = {}

-- `toPrey` is the distance to the nearest player in the jungle, or nil when there is none. An animal
-- that has been led further than `leash` from home gives up, and ignores players until it is half way back.
function Predator.nextMode(mode: Mode, kind: Kind, toPrey: number?, fromHome: number, leash: number): Mode
	if fromHome > leash or (mode == "return" and fromHome > leash / 2) then
		return "return"
	end
	return if toPrey and toPrey <= kind.noticeDistance then "chase" else "wander"
end

return Predator
