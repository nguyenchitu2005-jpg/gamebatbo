--!strict
-- Every text a player sees, in Vietnamese and English. `{name}` is a placeholder.

export type Language = "vi" | "en"
export type Values = { [string]: string | number }

local Strings = {}

Strings.entries = {
	["button.close"] = { vi = "X", en = "X" },
	["button.loading"] = { vi = "Đang xử lý", en = "Working on it" },
	["hud.coins"] = { vi = "Xu {coins}", en = "Coins {coins}" },
	["hud.menu"] = { vi = "Mở thêm", en = "More" },
	["racket.wood"] = { vi = "Vợt gỗ", en = "Wooden racket" },
	["request.noReply"] = { vi = "Chưa được, hãy thử lại", en = "That didn't work. Please try again" },

	["data.loading"] = { vi = "Đang tải bộ sưu tập", en = "Loading your collection" },
	["data.failed"] = { vi = "Chưa tải được dữ liệu của bạn", en = "We couldn't load your data" },
	["data.failedBody"] = {
		vi = "Dữ liệu cũ không bị thay đổi. Hãy thử lại.",
		en = "Your saved data has not changed. Please try again.",
	},
	["data.rejoin"] = {
		vi = "Vẫn chưa tải được. Dữ liệu cũ không bị thay đổi. Hãy thoát game rồi vào lại.",
		en = "Still not loading. Your saved data has not changed. Please leave the game and join again.",
	},
	["data.retry"] = { vi = "Thử lại", en = "Try again" },
	["data.sessionLost"] = {
		vi = "Bộ sưu tập của bạn vừa được mở ở một server khác, nên bạn phải rời server này. Hãy vào lại.",
		en = "Your collection was just opened on another server, so you had to leave this one. Please join again.",
	},

	-- Temporary, removed by U2 together with the test button.
	["test.add"] = { vi = "Thử: +1 xu", en = "Test: +1 coin" },

	["reason.notReady"] = { vi = "Bộ sưu tập chưa tải xong", en = "Your collection is still loading" },
	["reason.badRequest"] = { vi = "Không làm được việc này", en = "That can't be done" },
	["reason.tooFast"] = { vi = "Bạn bấm nhanh quá. Chờ một chút", en = "Too fast. Wait a moment" },
	["reason.notFound"] = { vi = "Không tìm thấy", en = "Not found" },
	["reason.notOwner"] = { vi = "Bạn chưa có món này", en = "You don't own this" },
	["reason.busy"] = { vi = "Đang bận. Hãy thử lại sau", en = "Busy right now. Try again later" },
	["reason.bagFull"] = { vi = "Túi đầy. Về nhà để có chỗ", en = "Bag full. Make room at home" },
	["reason.shelfTaken"] = {
		vi = "Bọ đang ở trên kệ. Cất vào túi trước",
		en = "This beetle is on a shelf. Put it in your bag first",
	},
	["reason.noSuchShelf"] = { vi = "Bạn chưa có kệ này", en = "You don't have this shelf" },
	["reason.notEnoughCoins"] = { vi = "Bạn chưa đủ xu", en = "You don't have enough coins" },
	["reason.alreadyOwned"] = { vi = "Bạn đã có món này", en = "You already own this" },
	["reason.maxLevel"] = { vi = "Bọ đã ở cấp tối đa", en = "This beetle is at the maximum level" },
	["reason.tooFar"] = { vi = "Bạn đứng xa quá", en = "You are too far away" },
	["reason.expired"] = { vi = "Đã hết thời gian", en = "Time ran out" },
	["reason.left"] = { vi = "Người kia đã rời server", en = "The other player left the server" },
	["reason.declined"] = { vi = "Người kia đã từ chối", en = "The other player declined" },
	["reason.notEnoughStamina"] = { vi = "Chưa đủ sức", en = "Not enough stamina" },
	["reason.alreadyLocked"] = { vi = "Đã chốt, không đổi được", en = "Already locked in" },
	["reason.restricted"] = {
		vi = "Món này không mua được ở nơi của bạn",
		en = "This isn't available where you are",
	},
	["reason.purchasePending"] = { vi = "Đang chờ thanh toán trước", en = "Waiting for your last purchase" },
	["reason.purchaseCancelled"] = { vi = "Chưa mua gì", en = "Nothing was purchased" },
	["reason.paymentFailed"] = {
		vi = "Thanh toán chưa xong. Chưa cộng gì.",
		en = "Payment didn't go through. Nothing was added.",
	},
	["reason.saveFailed"] = { vi = "Chưa lưu được. Hãy thử lại", en = "Couldn't save. Please try again" },
	["reason.duelCancelled"] = { vi = "Trận đã bị huỷ. Không ai thua.", en = "Duel cancelled. Nobody loses." },
	["reason.serverError"] = {
		vi = "Có lỗi xảy ra. Hãy thử lại",
		en = "Something went wrong. Please try again",
	},
} :: { [string]: { vi: string, en: string } }

local currentLanguage: Language = "en"

function Strings.languageOf(localeId: string): Language
	return if string.sub(string.lower(localeId), 1, 2) == "vi" then "vi" else "en"
end

-- The client calls this once at startup. The server uses `textIn`, as its players differ.
function Strings.setLanguage(language: Language)
	currentLanguage = language
end

-- A missing key shows its own name, and a missing value leaves its placeholder visible.
function Strings.textIn(language: Language, key: string, values: Values?): string
	local entry = Strings.entries[key]
	if not entry then
		return key
	end
	local template = if language == "vi" then entry.vi else entry.en
	local text = string.gsub(template, "{(%w+)}", function(name: string): string
		local value = if values then values[name] else nil
		return if value == nil then `\{{name}\}` else tostring(value)
	end)
	return text
end

function Strings.text(key: string, values: Values?): string
	return Strings.textIn(currentLanguage, key, values)
end

return Strings
