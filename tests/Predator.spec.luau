local Check = require("./Check")
local Predator = require("../src/shared/Predator")

local kind = {
	model = "tiger",
	count = 1,
	wanderSpeed = 4,
	chaseSpeed = 15,
	noticeDistance = 30,
	biteDistance = 5,
	damage = 35,
}

return {
	["an animal chases only a player it notices"] = function()
		Check.equal(Predator.nextMode("wander", kind, nil, 0, 70), "wander")
		Check.equal(Predator.nextMode("wander", kind, 31, 0, 70), "wander")
		Check.equal(Predator.nextMode("wander", kind, 30, 0, 70), "chase")
		Check.equal(Predator.nextMode("chase", kind, 31, 10, 70), "wander")
	end,

	["an animal led too far goes home before it chases again"] = function()
		Check.equal(Predator.nextMode("chase", kind, 1, 71, 70), "return")
		Check.equal(Predator.nextMode("return", kind, 1, 40, 70), "return")
		Check.equal(Predator.nextMode("return", kind, 1, 35, 70), "chase")
	end,
}
