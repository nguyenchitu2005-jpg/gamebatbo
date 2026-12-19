--!strict

local BeetleData = require("../src/shared/BeetleData")
local Check = require("./Check")
local Strings = require("../src/shared/Strings")
local Types = require("../src/shared/Types")

-- "Level {level} of {max}" gives { level = true, max = true }.
local function placeholders(text: string): { [string]: boolean }
	local found = {}
	for name in string.gmatch(text, "{(%w+)}") do
		found[name] = true
	end
	return found
end

-- The problems of a text table, one line per key. Kept apart so it can be tested on bad tables.
local function problems(entries: { [string]: any }): { string }
	local found = {}
	for key, entry in entries do
		if type(entry.vi) ~= "string" or entry.vi == "" then
			table.insert(found, `{key}: vi is missing`)
		elseif type(entry.en) ~= "string" or entry.en == "" then
			table.insert(found, `{key}: en is missing`)
		elseif not pcall(Check.equal, placeholders(entry.vi), placeholders(entry.en)) then
			table.insert(found, `{key}: vi and en have different placeholders`)
		end
	end
	table.sort(found)
	return found
end

return {
	["BR4.2 every text has both languages with the same placeholders"] = function()
		Check.equal(problems(Strings.entries), {})
	end,

	["BR4.2 the check names each broken text"] = function()
		Check.equal(
			problems({
				good = { vi = "Xu {coins}", en = "Coins {coins}" },
				noVi = { en = "Hello" },
				emptyEn = { vi = "Chào", en = "" },
				mixed = { vi = "Cấp {level}", en = "Level {lvl}" },
			}),
			{ "emptyEn: en is missing", "mixed: vi and en have different placeholders", "noVi: vi is missing" }
		)
	end,

	["every reason has text in both languages"] = function()
		assert(#Types.REASONS > 0, "the reason list is empty")
		for _, reason in Types.REASONS do
			local key = `reason.{reason}`
			assert(Strings.entries[key], `{key} has no text`)
			for _, language in { "vi", "en" } :: { Strings.Language } do
				assert(Strings.textIn(language, key) ~= key, `{key} has no {language} text`)
			end
		end
	end,

	["every racket name has text"] = function()
		for id, racket in BeetleData.rackets do
			assert(Strings.entries[racket.nameKey], `{id} has no name text`)
		end
	end,

	["BR4.1 only locales starting with vi get Vietnamese"] = function()
		local expectations: { [string]: string } = {
			["vi"] = "vi",
			["vi-vn"] = "vi",
			["VI-VN"] = "vi",
			["en-us"] = "en",
			["fr-fr"] = "en",
			["pt-vi"] = "en",
			[""] = "en",
		}
		for localeId, expected in expectations do
			Check.equal(Strings.languageOf(localeId), expected, localeId)
		end
	end,

	["text follows the chosen language"] = function()
		Strings.setLanguage("vi")
		Check.equal(Strings.text("data.retry"), "Thử lại")
		Strings.setLanguage("en")
		Check.equal(Strings.text("data.retry"), "Try again")
	end,

	["values fill the placeholders, special characters included"] = function()
		Check.equal(Strings.textIn("vi", "hud.coins", { coins = 1250 }), "Xu 1250")
		Check.equal(Strings.textIn("en", "hud.coins", { coins = "100%1" }), "Coins 100%1")
	end,

	["a missing value stays visible and a missing key shows its name"] = function()
		Check.equal(Strings.textIn("en", "hud.coins"), "Coins {coins}")
		Check.equal(Strings.textIn("en", "hud.coins", { other = 1 }), "Coins {coins}")
		Check.equal(Strings.textIn("vi", "no.such.key"), "no.such.key")
	end,
}
