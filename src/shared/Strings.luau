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
	["hud.bag"] = { vi = "Túi {used}/{capacity}", en = "Bag {used}/{capacity}" },
	["hud.bagFull"] = { vi = "⚠ Đầy {used}/{capacity}", en = "⚠ Full {used}/{capacity}" },
	["request.noReply"] = { vi = "Chưa được, hãy thử lại", en = "That didn't work. Please try again" },

	["sneak.off"] = { vi = "Rón rén", en = "Sneak" },
	["sneak.on"] = { vi = "Đang rón rén", en = "Sneaking" },

	["catch.alert"] = { vi = "Cảnh giác {percent}%", en = "Alert {percent}%" },
	["catch.alertHigh"] = { vi = "! Cảnh giác {percent}%", en = "! Alert {percent}%" },
	["catch.leave"] = { vi = "Rời đi", en = "Leave" },
	["catch.timing"] = { vi = "Canh giờ", en = "Timing" },
	["catch.swing"] = { vi = "Vung vợt", en = "Swing" },
	["catch.success"] = { vi = "Bắt được rồi!", en = "Got it!" },
	["catch.miss"] = { vi = "Trượt rồi!", en = "Missed!" },
	["catch.fledFast"] = { vi = "Bọ bay mất vì bạn đi quá nhanh", en = "It flew away. You moved too fast" },
	["catch.fledNear"] = { vi = "Bọ bay mất vì bạn lại quá gần", en = "It flew away. You got too close" },
	["catch.fledMiss"] = {
		vi = "Bọ bay mất vì bạn trượt nhiều lần",
		en = "It flew away after too many misses",
	},
	["catch.next"] = { vi = "Bắt tiếp", en = "Keep catching" },
	["catch.bag"] = { vi = "Túi: {used}/{capacity}", en = "Bag: {used}/{capacity}" },
	["catch.bagNowFull"] = { vi = "Túi: {used}/{capacity}, đã đầy", en = "Bag: {used}/{capacity}, now full" },

	["bag.open"] = { vi = "Túi", en = "Bag" },
	["bag.title"] = { vi = "Túi bọ  {used}/{capacity}", en = "Beetle bag  {used}/{capacity}" },
	["bag.full"] = { vi = "Túi đầy. Về nhà để có chỗ", en = "Bag full. Make room at home" },
	["bag.sortTier"] = { vi = "Sắp xếp: Bậc", en = "Sort: Rarity" },
	["bag.sortLevel"] = { vi = "Sắp xếp: Cấp", en = "Sort: Level" },
	["bag.empty"] = { vi = "Chưa có bọ nào", en = "No beetles yet" },
	["bag.showForest"] = { vi = "Chỉ đường vào rừng", en = "Show the way to the forest" },
	["beetle.level"] = { vi = "Cấp {level}", en = "Level {level}" },

	["tier.common"] = { vi = "Thường", en = "Common" },
	["tier.uncommon"] = { vi = "Khá", en = "Uncommon" },
	["tier.rare"] = { vi = "Hiếm", en = "Rare" },
	["tier.epic"] = { vi = "Cực hiếm", en = "Epic" },
	["tier.legendary"] = { vi = "Huyền thoại", en = "Legendary" },

	["species.ladybird"] = { vi = "Bọ rùa", en = "Ladybird" },
	["species.dung"] = { vi = "Bọ hung", en = "Dung Beetle" },
	["species.click"] = { vi = "Bổ củi", en = "Click Beetle" },
	["species.chafer"] = { vi = "Cánh cam", en = "Green Chafer" },
	["species.longhorn"] = { vi = "Xén tóc", en = "Longhorn Beetle" },
	["species.weevil"] = { vi = "Vòi voi", en = "Weevil" },
	["species.tiger"] = { vi = "Bọ hổ", en = "Tiger Beetle" },
	["species.stag"] = { vi = "Kẹp kìm", en = "Stag Beetle" },
	["species.jewel"] = { vi = "Bọ ngọc", en = "Jewel Beetle" },
	["species.rhino"] = { vi = "Kiến vương", en = "Rhinoceros Beetle" },
	["species.atlas"] = { vi = "Bọ Atlas", en = "Atlas Beetle" },
	["species.hercules"] = { vi = "Bọ Hercules", en = "Hercules Beetle" },

	["racket.wood"] = { vi = "Vợt gỗ", en = "Wooden Net" },
	["racket.bamboo"] = { vi = "Vợt tre", en = "Bamboo Net" },
	["racket.iron"] = { vi = "Vợt sắt", en = "Iron Net" },
	["racket.silver"] = { vi = "Vợt bạc", en = "Silver Net" },

	["food.small"] = { vi = "Nhỏ", en = "Small" },
	["food.medium"] = { vi = "Vừa", en = "Medium" },
	["food.large"] = { vi = "Lớn", en = "Large" },

	["decor.lantern"] = { vi = "Đèn lồng", en = "Lantern" },
	["decor.bench"] = { vi = "Ghế gỗ", en = "Wooden Bench" },
	["decor.plant"] = { vi = "Chậu cây", en = "Potted Plant" },
	["decor.rug"] = { vi = "Thảm lá", en = "Leaf Rug" },
	["decor.well"] = { vi = "Giếng đá", en = "Stone Well" },

	-- `beetle` below is always the text of beetle.describe.
	["beetle.describe"] = { vi = "{name}, {tier}, Cấp {level}", en = "{name}, {tier}, Level {level}" },
	["beetle.inDuel"] = { vi = "Đang đấu", en = "In a duel" },
	["coins.short"] = { vi = "Thiếu {coins} xu", en = "{coins} coins short" },
	["slot.empty"] = { vi = "(trống)", en = "(empty)" },

	["bag.selected"] = { vi = "Đã chọn: {beetle}", en = "Selected: {beetle}" },
	["bag.chooseOne"] = { vi = "Chọn một con bọ", en = "Pick a beetle" },
	["bag.pickTitle"] = { vi = "Chọn bọ cho kệ {shelf}", en = "Pick a beetle for shelf {shelf}" },
	["bag.toShelf"] = { vi = "Lên kệ", en = "Put on shelf" },
	["bag.feed"] = { vi = "Cho ăn", en = "Feed" },
	["bag.release"] = { vi = "Thả bọ", en = "Let go" },

	["feed.title"] = { vi = "Cho ăn: {beetle}", en = "Feed: {beetle}" },
	["feed.xpBar"] = { vi = "{xp}/{max} kinh nghiệm", en = "{xp}/{max} XP" },
	["feed.maxLevel"] = { vi = "Cấp tối đa", en = "Max level" },
	["feed.option"] = { vi = "{food}   +{xp} kinh nghiệm   {price} xu", en = "{food}   +{xp} XP   {price} coins" },
	["feed.optionDouble"] = {
		vi = "{food}   +{xp} kinh nghiệm x2   {price} xu",
		en = "{food}   +{xp} XP x2   {price} coins",
	},
	["feed.afterLevel"] = { vi = "Sau khi ăn: Cấp {level}", en = "After eating: Level {level}" },
	["feed.afterMax"] = { vi = "Sau khi ăn: Cấp tối đa", en = "After eating: Max level" },
	["feed.coinsLeft"] = { vi = "Xu còn: {coins}", en = "Coins left: {coins}" },
	["feed.button"] = { vi = "Cho ăn - {price} xu", en = "Feed - {price} coins" },
	["level.up"] = { vi = "Lên cấp {level}!", en = "Level {level}!" },

	["release.title"] = { vi = "Thả bọ này?\n{beetle}", en = "Let this beetle go?\n{beetle}" },
	["release.body"] = {
		vi = "Bạn nhận {coins} xu. Không lấy lại được.",
		en = "You get {coins} coins. This can't be undone.",
	},
	["release.keep"] = { vi = "Giữ lại", en = "Keep it" },
	["release.done"] = { vi = "Đã thả bọ, +{coins} xu", en = "Let go, +{coins} coins" },

	["home.open"] = { vi = "Nhà", en = "Home" },
	["home.goTo"] = { vi = "Về nhà", en = "Go home" },
	["home.view"] = { vi = "Xem nhà", en = "View home" },
	["home.none"] = { vi = "Bạn chưa có nhà", en = "You don't have a home yet" },
	["home.mine"] = { vi = "Nhà của bạn", en = "Your home" },
	["home.of"] = { vi = "Nhà của {name}", en = "{name}'s home" },
	["home.empty"] = { vi = "Nhà trống", en = "Empty home" },
	["home.shelves"] = { vi = "Kệ {used}/{capacity}", en = "Shelves {used}/{capacity}" },
	["home.shelf"] = { vi = "Kệ {shelf}", en = "Shelf {shelf}" },
	["home.income"] = {
		vi = "Xu từ kệ: +{coins} mỗi phút khi bạn ở trong game",
		en = "Shelf coins: +{coins} a minute while you play",
	},
	["home.noBeetles"] = { vi = "Chưa có bọ nào trên kệ", en = "No beetles on the shelves yet" },
	["home.pickShelf"] = { vi = "Chọn một kệ", en = "Pick a shelf" },
	["home.pickTarget"] = { vi = "Bấm kệ muốn dời tới", en = "Press the shelf to move to" },
	["home.placeBeetle"] = { vi = "Đặt bọ", en = "Place" },
	["home.moveHere"] = { vi = "Dời tới đây", en = "Move here" },
	["home.change"] = { vi = "Đổi bọ", en = "Change" },
	["home.move"] = { vi = "Đổi chỗ", en = "Move" },
	["home.cancelMove"] = { vi = "Huỷ đổi chỗ", en = "Cancel move" },
	["home.store"] = { vi = "Cất vào túi", en = "To bag" },
	["home.bagFull"] = { vi = "Túi đầy", en = "Bag full" },
	["home.decorate"] = { vi = "Trang trí", en = "Decorate" },
	["home.goHomeToShelve"] = { vi = "Về nhà để đặt lên kệ", en = "Go home to put it on a shelf" },
	["home.goHomeToDecorate"] = { vi = "Về nhà để trang trí", en = "Go home to decorate" },
	["home.releaseHint"] = {
		vi = "Cất vào túi trước nếu muốn thả",
		en = "Put it in your bag first to let it go",
	},
	["home.coinShop"] = { vi = "Cửa hàng xu", en = "Coin shop" },

	["shop.tabRackets"] = { vi = "Vợt", en = "Nets" },
	["shop.tabDecor"] = { vi = "Trang trí", en = "Decorations" },
	["shop.zoneBase"] = { vi = "vùng trúng gốc", en = "normal hit zone" },
	["shop.zoneBonus"] = { vi = "vùng trúng +{percent}%", en = "hit zone +{percent}%" },
	["shop.free"] = { vi = "Có sẵn", en = "Free" },
	["shop.owned"] = { vi = "Đã mua", en = "Owned" },
	["shop.inUse"] = { vi = "Đang dùng", en = "In use" },
	["shop.use"] = { vi = "Dùng", en = "Use" },
	["shop.buy"] = { vi = "Mua {price} xu", en = "Buy {price} coins" },
	["shop.priceShort"] = { vi = "{price} xu, thiếu {short}", en = "{price} coins, {short} short" },
	["shop.rarityNote"] = {
		vi = "Vợt không đổi tỉ lệ gặp bọ hiếm",
		en = "Nets don't change the odds of rare beetles",
	},

	["cosmetics.title"] = { vi = "Đồ trang trí và vợt đẹp", en = "Decorations and net skins" },
	["cosmetics.tabSkins"] = { vi = "Vợt đẹp", en = "Net skins" },
	["cosmetics.price"] = { vi = "{price} xu", en = "{price} coins" },
	["cosmetics.buy"] = { vi = "Mua", en = "Buy" },
	["cosmetics.placed"] = { vi = "Đã mua, đang đặt", en = "Owned, placed" },
	["cosmetics.place"] = { vi = "Đặt", en = "Place" },
	["cosmetics.noSkins"] = { vi = "Chưa có món nào", en = "Nothing here yet" },

	["placing.title"] = { vi = "Đặt đồ trang trí", en = "Place decorations" },
	["placing.count"] = { vi = "Đã đặt {placed}/{total}", en = "Placed {placed}/{total}" },
	["placing.slot"] = { vi = "Chỗ {slot}: {item}", en = "Spot {slot}: {item}" },
	["placing.change"] = { vi = "Đổi", en = "Change" },
	["placing.clear"] = { vi = "Cất", en = "Put away" },
	["placing.none"] = { vi = "Chưa có đồ trang trí", en = "No decorations yet" },
	["placing.openShop"] = { vi = "Mua đồ trang trí", en = "Buy decorations" },
	["placing.pickTitle"] = { vi = "Chọn món cho chỗ {slot}", en = "Pick an item for spot {slot}" },
	["placing.placedAt"] = { vi = "{item} (đang ở chỗ {slot})", en = "{item} (in spot {slot})" },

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
