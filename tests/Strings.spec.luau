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

	["every tier, species and racket has its name from the design"] = function()
		local names: { [string]: { vi: string, en: string } } = {
			common = { vi = "Thường", en = "Common" },
			uncommon = { vi = "Khá", en = "Uncommon" },
			rare = { vi = "Hiếm", en = "Rare" },
			epic = { vi = "Cực hiếm", en = "Epic" },
			legendary = { vi = "Huyền thoại", en = "Legendary" },
			ladybird = { vi = "Bọ rùa", en = "Ladybird" },
			dung = { vi = "Bọ hung", en = "Dung Beetle" },
			click = { vi = "Bổ củi", en = "Click Beetle" },
			chafer = { vi = "Cánh cam", en = "Green Chafer" },
			longhorn = { vi = "Xén tóc", en = "Longhorn Beetle" },
			weevil = { vi = "Vòi voi", en = "Weevil" },
			tiger = { vi = "Bọ hổ", en = "Tiger Beetle" },
			stag = { vi = "Kẹp kìm", en = "Stag Beetle" },
			jewel = { vi = "Bọ ngọc", en = "Jewel Beetle" },
			rhino = { vi = "Kiến vương", en = "Rhinoceros Beetle" },
			atlas = { vi = "Bọ Atlas", en = "Atlas Beetle" },
			hercules = { vi = "Bọ Hercules", en = "Hercules Beetle" },
			wood = { vi = "Vợt gỗ", en = "Wooden Net" },
			bamboo = { vi = "Vợt tre", en = "Bamboo Net" },
			iron = { vi = "Vợt sắt", en = "Iron Net" },
			silver = { vi = "Vợt bạc", en = "Silver Net" },
		}
		for _, catalogue in { BeetleData.tiers, BeetleData.species, BeetleData.rackets } :: { any } do
			for id, entry in catalogue do
				assert(names[id], `{id} is not in the design`)
				Check.equal(Strings.entries[entry.nameKey], names[id], id)
			end
		end
	end,

	["BR2.4 every way to lose a beetle has its own sentence"] = function()
		local expected = {
			["catch.success"] = { vi = "Bắt được rồi!", en = "Got it!" },
			["catch.miss"] = { vi = "Trượt rồi!", en = "Missed!" },
			["catch.fledFast"] = {
				vi = "Bọ bay mất vì bạn đi quá nhanh",
				en = "It flew away. You moved too fast",
			},
			["catch.fledNear"] = {
				vi = "Bọ bay mất vì bạn lại quá gần",
				en = "It flew away. You got too close",
			},
			["catch.fledMiss"] = {
				vi = "Bọ bay mất vì bạn trượt nhiều lần",
				en = "It flew away after too many misses",
			},
			["bag.full"] = { vi = "Túi đầy. Về nhà để có chỗ", en = "Bag full. Make room at home" },
		}
		for key, entry in expected do
			Check.equal(Strings.entries[key], entry, key)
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
