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
			common = { vi = "Common", en = "Common" },
			uncommon = { vi = "Uncommon", en = "Uncommon" },
			rare = { vi = "Rare", en = "Rare" },
			epic = { vi = "Epic", en = "Epic" },
			legendary = { vi = "Legendary", en = "Legendary" },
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
			firefly = { vi = "Đom đóm", en = "Firefly" },
			ground = { vi = "Bọ chân chạy", en = "Ground Beetle" },
			leaf = { vi = "Bọ lá", en = "Leaf Beetle" },
			blister = { vi = "Ban miêu", en = "Blister Beetle" },
			goliath = { vi = "Bọ Goliath", en = "Goliath Beetle" },
			violin = { vi = "Bọ vĩ cầm", en = "Violin Beetle" },
			giraffe = { vi = "Bọ hươu cao cổ", en = "Giraffe Weevil" },
			scarab = { vi = "Bọ hung vàng", en = "Golden Scarab" },
			gold = { vi = "Vợt hoàng kim", en = "Golden Master Net" },
			diamond = { vi = "Vợt kim cương", en = "Diamond Net" },
			bonsai = { vi = "Cây bonsai", en = "Bonsai" },
			torii = { vi = "Cổng torii nhỏ", en = "Little Torii" },
			wood = { vi = "Vợt gỗ", en = "Wooden Net" },
			bamboo = { vi = "Vợt tre", en = "Bamboo Net" },
			iron = { vi = "Vợt sắt", en = "Iron Net" },
			silver = { vi = "Vợt bạc", en = "Silver Net" },
			small = { vi = "Nhỏ", en = "Small" },
			medium = { vi = "Vừa", en = "Medium" },
			large = { vi = "Lớn", en = "Large" },
			lantern = { vi = "Đèn lồng", en = "Lantern" },
			bench = { vi = "Ghế gỗ", en = "Wooden Bench" },
			plant = { vi = "Chậu cây", en = "Potted Plant" },
			rug = { vi = "Thảm lá", en = "Leaf Rug" },
			well = { vi = "Giếng đá", en = "Stone Well" },
			goldTree = { vi = "Cây vàng", en = "Golden Tree" },
			fountain = { vi = "Đài phun nước", en = "Fountain" },
			goldNet = { vi = "Vợt vàng", en = "Golden Net" },
			starNet = { vi = "Vợt sao", en = "Star Net" },
		}
		local catalogues: { any } =
			{ BeetleData.tiers, BeetleData.species, BeetleData.rackets, BeetleData.foods, BeetleData.cosmetics }
		for _, catalogue in catalogues do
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

	["BR5.2 BR7.1 the texts of M5, M6 and the home screens from the design"] = function()
		local expected = {
			["level.up"] = { vi = "Lên cấp {level}!", en = "Level {level}!" },
			["release.body"] = {
				vi = "Bạn nhận {coins} xu. Không lấy lại được.",
				en = "You get {coins} coins. This can't be undone.",
			},
			["feed.maxLevel"] = { vi = "Cấp tối đa", en = "Max level" },
			["coins.short"] = { vi = "Thiếu {coins} xu", en = "{coins} coins short" },
			["home.goHomeToShelve"] = { vi = "Về nhà để đặt lên kệ", en = "Go home to put it on a shelf" },
			["home.releaseHint"] = {
				vi = "Cất vào túi trước nếu muốn thả",
				en = "Put it in your bag first to let it go",
			},
			["beetle.inDuel"] = { vi = "Đang đấu", en = "In a duel" },
			["shop.rarityNote"] = {
				vi = "Vợt không đổi tỉ lệ gặp bọ hiếm",
				en = "Nets don't change the odds of rare beetles",
			},
			["placing.none"] = { vi = "Chưa có đồ trang trí", en = "No decorations yet" },
		}
		for key, entry in expected do
			Check.equal(Strings.entries[key], entry, key)
		end
	end,

	["BR1.5 BR3.3 the texts of M9 to M13 from the design"] = function()
		local expected = {
			["duel.menu"] = { vi = "Mời đấu", en = "Invite to duel" },
			["duel.alone"] = { vi = "Chưa có ai khác trong server này", en = "Nobody else is in this server" },
			["duel.waiting"] = { vi = "Đang chờ đối thủ", en = "Waiting for opponent" },
			["duel.noReward"] = {
				vi = "Trận này không có thưởng (đã đủ 3 trận trong giờ)",
				en = "No rewards for this duel (3 per hour reached)",
			},
			["duel.equalLevel"] = {
				vi = "Hai bọ sẽ đấu ở cùng cấp, theo con thấp hơn",
				en = "Both beetles fight at the lower level",
			},
			["duel.pickTimeout"] = {
				vi = "Huỷ trận vì có người chưa chọn bọ. Không ai thua.",
				en = "Duel cancelled because a beetle wasn't picked. Nobody loses.",
			},
			["duel.leaveBody"] = {
				vi = "Bạn sẽ thua, không nhận thưởng, và trận này vẫn tính vào 3 trận mỗi giờ.",
				en = "You will lose, get no rewards, and this duel still counts toward the 3 per hour.",
			},
			["duel.leaveStay"] = { vi = "Đấu tiếp", en = "Keep fighting" },
			["duel.leaveGo"] = { vi = "Thoát trận", en = "Leave duel" },
			["invite.expired"] = { vi = "{name} không trả lời", en = "{name} didn't answer" },
			["invite.declined"] = { vi = "{name} đã từ chối", en = "{name} declined" },
			["invite.left"] = { vi = "{name} đã rời server", en = "{name} left the server" },
			["invite.busy"] = { vi = "{name} đang bận", en = "{name} is busy" },
			["move.ram"] = { vi = "Húc", en = "Ram" },
			["move.grab"] = { vi = "Kẹp", en = "Grab" },
			["move.guard"] = { vi = "Thủ", en = "Guard" },
			["move.toss"] = { vi = "Hất", en = "Toss" },
			["hint.duel"] = {
				vi = "Húc thắng Kẹp, Kẹp thắng Thủ, Thủ thắng Húc",
				en = "Ram beats Grab, Grab beats Guard, Guard beats Ram",
			},
		}
		for key, entry in expected do
			Check.equal(Strings.entries[key], entry, key)
		end
	end,

	["BR1.3 BR6.1 the texts of M14, M15 and M17 from the design"] = function()
		local expected = {
			["shop.robux"] = { vi = "Cửa hàng Robux", en = "Robux shop" },
			["shop.notYet"] = { vi = "Chưa mở bán", en = "Not on sale yet" },
			["shop.loadingPrice"] = { vi = "Đang tải giá", en = "Loading price" },
			["shop.buyRobux"] = { vi = "Mua R$ {price}", en = "Buy R$ {price}" },
			["shop.odds"] = { vi = "Xem tỉ lệ", en = "See the odds" },
			["shop.skinNote"] = {
				vi = "Vợt đẹp không làm vùng trúng rộng hơn",
				en = "Net skins don't make the hit zone wider",
			},
			["cosmetics.plainSkin"] = { vi = "Hình gốc", en = "Original look" },
			["luck.title"] = { vi = "Mật may mắn, 30 phút", en = "Lucky honey, 30 minutes" },
			["luck.base"] = { vi = "Tỉ lệ gốc", en = "Normal odds" },
			["luck.boosted"] = { vi = "Khi dùng mật", en = "With honey" },
			["luck.timeLeft"] = { vi = "còn {time}", en = "{time} left" },
			["reason.purchaseCancelled"] = { vi = "Chưa mua gì", en = "Nothing was purchased" },
		}
		for key, entry in expected do
			Check.equal(Strings.entries[key], entry, key)
		end
	end,

	["US6.1 US6.4 the six hints and the sound button from the design"] = function()
		local expected: { [string]: { vi: string, en: string } } = {
			forest = { vi = "Đi theo mũi tên vào rừng", en = "Follow the arrow into the forest" },
			beetle = {
				vi = "Đi chậm lại để bọ không cảnh giác",
				en = "Slow down so the beetle stays calm",
			},
			home = { vi = "Đặt bọ lên kệ để nhận xu", en = "Put a beetle on a shelf to earn coins" },
			feed = { vi = "Cho ăn để bọ lên cấp và to ra", en = "Feed your beetle to level it up" },
			duel = {
				vi = "Húc thắng Kẹp, Kẹp thắng Thủ, Thủ thắng Húc",
				en = "Ram beats Grab, Grab beats Guard, Guard beats Ram",
			},
			shop = { vi = "Món ở đây không giúp thắng trận", en = "Nothing here helps you win duels" },
		}
		for _, key in BeetleData.hintKeys do
			Check.equal(Strings.entries[`hint.{key}`], expected[key], key)
		end
		Check.equal(Strings.entries["sound.on"], { vi = "Tiếng: bật", en = "Sound: on" })
		Check.equal(Strings.entries["sound.off"], { vi = "Tiếng: tắt", en = "Sound: off" })
	end,

	["BR5.2 the question before letting go names the beetle and the coins"] = function()
		local beetle = Strings.textIn("vi", "beetle.describe", { name = "Vòi voi", tier = "Khá ★★", level = 3 })
		Check.equal(beetle, "Vòi voi, Khá ★★, Cấp 3")
		Check.equal(
			Strings.textIn("vi", "release.title", { beetle = beetle }),
			"Thả bọ này?\nVòi voi, Khá ★★, Cấp 3"
		)
		Check.equal(
			Strings.textIn("vi", "release.body", { coins = 15 }),
			"Bạn nhận 15 xu. Không lấy lại được."
		)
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
