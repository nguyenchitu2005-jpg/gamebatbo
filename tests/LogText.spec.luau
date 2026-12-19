--!strict

local Check = require("./Check")
local LogText = require("../src/server/LogText")

return {
	["BR5.1 names and user ids are removed, the rest stays"] = function()
		Check.equal(
			LogText.scrub("502: API error for Bob_99, key 123456789, retry 3", { "Bob_99" }, {}),
			"502: API error for <player>, key <id>, retry 3"
		)
	end,

	["BR5.1 a short user id is removed only as a whole number"] = function()
		Check.equal(LogText.scrub("key 156, code 1567", {}, { ["156"] = true }), "key <id>, code 1567")
	end,

	["BR5.1 a name inside a longer name leaves nothing behind"] = function()
		Check.equal(LogText.scrub("Anna and Annabelle", { "Anna", "Annabelle" }, {}), "<player> and <player>")
	end,

	["special characters and empty names do not break the log"] = function()
		Check.equal(LogText.scrub("hi (%a+) Đạt", { "(%a+)", "", "Đạt" }, {}), "hi <player> <player>")
	end,

	["text without personal data is unchanged"] = function()
		Check.equal(LogText.scrub("no profile after 30 seconds", { "Bob" }, {}), "no profile after 30 seconds")
	end,
}
