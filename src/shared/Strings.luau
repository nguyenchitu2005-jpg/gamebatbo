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
	["catch.chance"] = { vi = "Vung vợt · {percent}%", en = "Swing · {percent}%" },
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

	["tier.common"] = { vi = "Common", en = "Common" },
	["tier.uncommon"] = { vi = "Uncommon", en = "Uncommon" },
	["tier.rare"] = { vi = "Rare", en = "Rare" },
	["tier.epic"] = { vi = "Epic", en = "Epic" },
	["tier.legendary"] = { vi = "Legendary", en = "Legendary" },

	["species.ladybird"] = { vi = "Bọ rùa", en = "Ladybird" },
	["species.firefly"] = { vi = "Đom đóm", en = "Firefly" },
	["species.ground"] = { vi = "Bọ chân chạy", en = "Ground Beetle" },
	["species.leaf"] = { vi = "Bọ lá", en = "Leaf Beetle" },
	["species.blister"] = { vi = "Ban miêu", en = "Blister Beetle" },
	["species.goliath"] = { vi = "Bọ Goliath", en = "Goliath Beetle" },
	["species.violin"] = { vi = "Bọ vĩ cầm", en = "Violin Beetle" },
	["species.giraffe"] = { vi = "Bọ hươu cao cổ", en = "Giraffe Weevil" },
	["species.scarab"] = { vi = "Bọ hung vàng", en = "Golden Scarab" },
	["reason.notFinished"] = { vi = "Nhiệm vụ chưa xong", en = "The quest is not finished yet" },
	["reason.notAllowed"] = {
		vi = "Tài khoản này chưa được trao đổi vật phẩm",
		en = "This account cannot trade items",
	},
	["trade.prompt"] = { vi = "Tặng / Đổi bọ", en = "Gift / Trade" },
	["trade.sent"] = { vi = "Đã gửi lời mời", en = "Invite sent" },
	["trade.invitedTitle"] = { vi = "Lời mời trao đổi", en = "Trade invite" },
	["trade.invitedBody"] = {
		vi = "{name} muốn tặng hoặc đổi bọ với bạn",
		en = "{name} wants to gift or trade beetles",
	},
	["trade.yes"] = { vi = "Đồng ý", en = "Accept" },
	["trade.no"] = { vi = "Từ chối", en = "Decline" },
	["trade.title"] = { vi = "Trao đổi với {name}", en = "Trading with {name}" },
	["trade.youGive"] = { vi = "Bạn đưa (bấm để lấy lại)", en = "You give (tap to take back)" },
	["trade.youGet"] = { vi = "Bạn nhận", en = "You get" },
	["trade.yourBag"] = {
		vi = "Túi của bạn (bấm để đưa, tối đa 4)",
		en = "Your bag (tap to offer, at most 4)",
	},
	["trade.nothing"] = { vi = "Chưa có gì", en = "Nothing yet" },
	["trade.confirm"] = { vi = "Đồng ý đổi", en = "Confirm" },
	["trade.cancel"] = { vi = "Huỷ", en = "Cancel" },
	["trade.hint"] = { vi = "Chỉ đưa mà không nhận là tặng", en = "Giving without getting is a gift" },
	["trade.waiting"] = { vi = "Đang chờ bên kia đồng ý", en = "Waiting for the other side" },
	["trade.theyReady"] = { vi = "Bên kia đã đồng ý, chờ bạn", en = "They confirmed, your turn" },
	["trade.done"] = { vi = "Trao đổi xong", en = "Trade done" },
	["trade.expired"] = { vi = "Lời mời đã hết hạn", en = "The invite expired" },
	["trade.declined"] = { vi = "Lời mời bị từ chối", en = "The invite was declined" },
	["trade.cancelled"] = { vi = "Đã huỷ trao đổi", en = "Trade cancelled" },
	["racket.gold"] = { vi = "Vợt hoàng kim", en = "Golden Master Net" },
	["racket.diamond"] = { vi = "Vợt kim cương", en = "Diamond Net" },
	["decor.bonsai"] = { vi = "Cây bonsai", en = "Bonsai" },
	["decor.torii"] = { vi = "Cổng torii nhỏ", en = "Little Torii" },
	["reason.favorite"] = {
		vi = "Bọ này đang được đánh dấu tim",
		en = "This beetle is marked as a favourite",
	},
	["weather.sunny"] = { vi = "☀️ Nắng", en = "☀️ Sunny" },
	["weather.rain"] = { vi = "🌧️ Mưa", en = "🌧️ Rain" },
	["weather.fog"] = { vi = "🌫️ Sương mù", en = "🌫️ Fog" },
	["weather.night"] = { vi = "🌙 Đêm", en = "🌙 Night" },
	["bag.favorite"] = { vi = "♥ Tim", en = "♥ Favourite" },
	["bag.unfavorite"] = { vi = "Bỏ tim", en = "Unfavourite" },
	["bag.slot"] = { vi = "Gắn ô", en = "To a slot" },
	["bag.unslot"] = { vi = "Gỡ khỏi ô", en = "Take off the bar" },
	["bag.tools"] = { vi = "Dụng cụ", en = "Tools" },
	["bag.slotsFull"] = { vi = "Thanh đã đầy, gỡ bớt một món", en = "The bar is full, take one off first" },
	["tools.title"] = { vi = "Dụng cụ trong túi", en = "Tools in your bag" },
	["tools.use"] = { vi = "Dùng", en = "Use" },
	["beetle.weight"] = { vi = "{kg} kg", en = "{kg} kg" },
	["shelf.rate"] = { vi = "+{coins} xu/giây", en = "+{coins} coins/s" },
	["shop.tabRobux"] = { vi = "Robux", en = "Robux" },
	["book.open"] = { vi = "Sách", en = "Book" },
	["book.title"] = {
		vi = "Sách bọ: khám phá {found}/{total}, đã bắt {caught}/{total}",
		en = "Beetle book: found {found}/{total}, caught {caught}/{total}",
	},
	["book.pick"] = { vi = "Bấm một loài để xem", en = "Press a species to read about it" },
	["book.unknown"] = { vi = "Chưa khám phá. Hãy tìm trong rừng.", en = "Not found yet. Look in the forest." },
	["book.habitat"] = { vi = "Nơi sống: {place}", en = "Lives in: {place}" },
	["book.weather"] = { vi = "Hay gặp khi trời: {weather}", en = "Comes more often: {weather}" },
	["book.weight"] = { vi = "Cân nặng: {low} đến {high} kg", en = "Weight: {low} to {high} kg" },
	["book.stats"] = { vi = "Máu {health}, sức công {attack}", en = "Health {health}, attack {attack}" },
	["book.caught"] = { vi = "Đã bắt: {count} con", en = "Caught: {count}" },
	["habitat.meadow"] = { vi = "Đồng hoa gần cổng", en = "Flower meadow by the gate" },
	["habitat.grove"] = { vi = "Rừng già", en = "Old grove" },
	["habitat.jungle"] = { vi = "Rừng rậm sâu", en = "Deep jungle" },
	["quest.talk"] = { vi = "Nói chuyện", en = "Talk" },
	["quest.keeper"] = { vi = "Ông giữ rừng", en = "Forest Keeper" },
	["quest.title"] = { vi = "Nhiệm vụ", en = "Quest" },
	["quest.catch"] = { vi = "Bắt {target} con bọ", en = "Catch {target} beetles" },
	["quest.catchRare"] = {
		vi = "Bắt {target} con bọ từ bậc Rare trở lên",
		en = "Catch {target} beetle of Rare or better",
	},
	["quest.feed"] = { vi = "Cho bọ ăn {target} lần", en = "Feed beetles {target} times" },
	["quest.duelWin"] = { vi = "Thắng {target} trận đấu bọ", en = "Win {target} beetle duel" },
	["quest.progress"] = { vi = "Đã làm: {progress}/{target}", en = "Done: {progress}/{target}" },
	["quest.reward"] = { vi = "Thưởng: {coins} xu", en = "Reward: {coins} coins" },
	["quest.claim"] = { vi = "Nhận thưởng", en = "Claim reward" },
	["quest.claimed"] = { vi = "Nhận được {coins} xu", en = "You got {coins} coins" },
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
	["decor.goldTree"] = { vi = "Cây vàng", en = "Golden Tree" },
	["decor.fountain"] = { vi = "Đài phun nước", en = "Fountain" },
	["skin.goldNet"] = { vi = "Vợt vàng", en = "Golden Net" },
	["skin.starNet"] = { vi = "Vợt sao", en = "Star Net" },
	["product.extraSpace"] = { vi = "Thêm chỗ", en = "More space" },
	["product.doubleXp"] = { vi = "x2 kinh nghiệm", en = "Double XP" },
	["product.luck30"] = { vi = "Mật may mắn", en = "Lucky honey" },

	-- `beetle` below is always the text of beetle.describe.
	["beetle.describe"] = { vi = "{name}, {tier}, Cấp {level}", en = "{name}, {tier}, Level {level}" },
	["beetle.inDuel"] = { vi = "Đang đấu", en = "In a duel" },
	["coins.short"] = { vi = "Thiếu {coins} xu", en = "{coins} coins short" },
	["slot.empty"] = { vi = "(trống)", en = "(empty)" },

	["bag.selected"] = { vi = "Đã chọn: {beetle}", en = "Selected: {beetle}" },
	["bag.chooseOne"] = { vi = "Chọn một con bọ", en = "Pick a beetle" },
	["bag.pickTitle"] = { vi = "Chọn bọ cho kệ {shelf}", en = "Pick a beetle for shelf {shelf}" },
	["bag.hold"] = { vi = "Cầm tay", en = "Hold" },
	["hand.putAway"] = { vi = "Cất bọ", en = "Put away" },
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
	["shop.zoneBase"] = { vi = "tỉ lệ bắt gốc", en = "normal catch chance" },
	["shop.zoneBonus"] = { vi = "tỉ lệ bắt +{percent}%", en = "catch chance +{percent}%" },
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
	["cosmetics.robuxPrice"] = { vi = "R$ {price}", en = "R$ {price}" },
	["cosmetics.plainSkin"] = { vi = "Hình gốc", en = "Original look" },

	-- M14, M15 and the Robux items of M17
	["shop.robux"] = { vi = "Cửa hàng Robux", en = "Robux shop" },
	["shop.hud"] = { vi = "Cửa hàng", en = "Shop" },
	["shop.cosmeticsRow"] = { vi = "Đồ đẹp", en = "Looks" },
	["shop.cosmeticsInfo"] = { vi = "vợt và đồ trang trí", en = "net skins and decorations" },
	["shop.cosmeticsOpen"] = { vi = "Xem {count} món", en = "See {count} items" },
	["shop.extraSpaceInfo"] = { vi = "+6 kệ, +50 chỗ túi", en = "+6 shelves, +50 bag space" },
	["shop.doubleXpInfo"] = { vi = "mọi nguồn kinh nghiệm", en = "from every source" },
	["shop.luckInfo"] = { vi = "30 phút", en = "30 minutes" },
	["shop.notYet"] = { vi = "Chưa mở bán", en = "Not on sale yet" },
	["shop.loadingPrice"] = { vi = "Đang tải giá", en = "Loading price" },
	["shop.buyRobux"] = { vi = "Mua R$ {price}", en = "Buy R$ {price}" },
	["shop.odds"] = { vi = "Xem tỉ lệ", en = "See the odds" },
	["shop.granted"] = { vi = "Đã nhận: {item}", en = "You got: {item}" },
	["shop.unconfirmed"] = {
		vi = "Chưa xác nhận được việc mua. Nếu đã trả tiền, hãy thoát rồi vào lại game",
		en = "The purchase isn't confirmed yet. If you paid, please leave and join again",
	},
	["shop.skinNote"] = {
		vi = "Vợt đẹp không làm vùng trúng rộng hơn",
		en = "Net skins don't make the hit zone wider",
	},
	["luck.title"] = { vi = "Mật may mắn, 30 phút", en = "Lucky honey, 30 minutes" },
	["luck.hud"] = { vi = "Mật {time}", en = "Honey {time}" },
	["luck.timeLeft"] = { vi = "còn {time}", en = "{time} left" },
	["luck.base"] = { vi = "Tỉ lệ gốc", en = "Normal odds" },
	["luck.boosted"] = { vi = "Khi dùng mật", en = "With honey" },
	["luck.species"] = { vi = "Loài", en = "Species" },
	["luck.explain"] = {
		vi = "Khi dùng mật, mỗi con bọ mới xuất hiện có khả năng là bọ Hiếm, Cực hiếm hoặc Huyền thoại theo trọng số gấp đôi",
		en = "With honey, Rare, Epic and Legendary beetles get double weight each time a new beetle appears",
	},
	["luck.stacks"] = {
		vi = "Cộng dồn thời gian, chỉ trừ khi bạn ở trong game",
		en = "Time adds up and only runs while you play",
	},
	["luck.rounded"] = {
		vi = "Tỉ lệ đã làm tròn; tổng các tỉ lệ hiện ra có thể không đúng bằng 100%",
		en = "Probabilities are rounded; total of displayed individual probabilities may not equal 100%.",
	},
	["luck.cancel"] = { vi = "Huỷ", en = "Cancel" },

	["placing.title"] = { vi = "Đặt đồ trang trí", en = "Place decorations" },
	["placing.count"] = { vi = "Đã đặt {placed}/{total}", en = "Placed {placed}/{total}" },
	["placing.slot"] = { vi = "Chỗ {slot}: {item}", en = "Spot {slot}: {item}" },
	["placing.change"] = { vi = "Đổi", en = "Change" },
	["placing.clear"] = { vi = "Cất", en = "Put away" },
	["placing.none"] = { vi = "Chưa có đồ trang trí", en = "No decorations yet" },
	["placing.openShop"] = { vi = "Mua đồ trang trí", en = "Buy decorations" },
	["placing.pickTitle"] = { vi = "Chọn món cho chỗ {slot}", en = "Pick an item for spot {slot}" },
	["placing.placedAt"] = { vi = "{item} (đang ở chỗ {slot})", en = "{item} (in spot {slot})" },

	-- M9 and M10
	["duel.menu"] = { vi = "Mời đấu", en = "Invite to duel" },
	["duel.invite"] = { vi = "Mời", en = "Invite" },
	["duel.cancelInvite"] = { vi = "Huỷ mời", en = "Cancel invite" },
	["duel.alone"] = { vi = "Chưa có ai khác trong server này", en = "Nobody else is in this server" },
	["duel.noRewardTag"] = { vi = "hết lượt thưởng", en = "no rewards left" },
	["duel.busyTag"] = { vi = "đang bận", en = "busy" },
	["duel.waitingAnswer"] = {
		vi = "Đang chờ {name} trả lời... {seconds} giây",
		en = "Waiting for {name}... {seconds}s",
	},
	["duel.invited"] = { vi = "{name} mời bạn đấu bọ", en = "{name} challenges you to a beetle duel" },
	["duel.secondsLeft"] = { vi = "Còn {seconds} giây", en = "{seconds}s left" },
	["duel.noReward"] = {
		vi = "Trận này không có thưởng (đã đủ 3 trận trong giờ)",
		en = "No rewards for this duel (3 per hour reached)",
	},
	["duel.accept"] = { vi = "Nhận", en = "Accept" },
	["duel.decline"] = { vi = "Từ chối", en = "Decline" },
	["duel.noBeetles"] = { vi = "Vào rừng bắt con đầu tiên", en = "Catch your first beetle in the forest" },
	["invite.expired"] = { vi = "{name} không trả lời", en = "{name} didn't answer" },
	["invite.declined"] = { vi = "{name} đã từ chối", en = "{name} declined" },
	["invite.left"] = { vi = "{name} đã rời server", en = "{name} left the server" },
	["invite.busy"] = { vi = "{name} đang bận", en = "{name} is busy" },
	["invite.cancelled"] = { vi = "{name} đã huỷ lời mời", en = "{name} cancelled the invite" },

	-- M11
	["duel.pickTitle"] = { vi = "Chọn bọ để đấu", en = "Pick your fighter" },
	["duel.inBag"] = { vi = "trong túi", en = "in the bag" },
	["duel.onShelf"] = { vi = "trên kệ", en = "on a shelf" },
	["duel.equalLevel"] = {
		vi = "Hai bọ sẽ đấu ở cùng cấp, theo con thấp hơn",
		en = "Both beetles fight at the lower level",
	},
	["duel.opponentPicked"] = { vi = "Đối thủ: đã chọn", en = "Opponent: ready" },
	["duel.opponentPicking"] = { vi = "Đối thủ: đang chọn", en = "Opponent: choosing" },
	["duel.fight"] = { vi = "Vào đấu", en = "Fight" },

	-- Hints for a new player (U6) and the sound switch in the menu
	["hint.forest"] = { vi = "Đi theo mũi tên vào rừng", en = "Follow the arrow into the forest" },
	["hint.beetle"] = {
		vi = "Đi chậm lại để bọ không cảnh giác",
		en = "Slow down so the beetle stays calm",
	},
	["hint.home"] = { vi = "Đặt bọ lên kệ để nhận xu", en = "Put a beetle on a shelf to earn coins" },
	["hint.feed"] = { vi = "Cho ăn để bọ lên cấp và to ra", en = "Feed your beetle to level it up" },
	["hint.duel"] = {
		vi = "Húc thắng Kẹp, Kẹp thắng Thủ, Thủ thắng Húc",
		en = "Ram beats Grab, Grab beats Guard, Guard beats Ram",
	},
	["hint.shop"] = { vi = "Món ở đây không giúp thắng trận", en = "Nothing here helps you win duels" },
	["sound.on"] = { vi = "Tiếng: bật", en = "Sound: on" },
	["sound.off"] = { vi = "Tiếng: tắt", en = "Sound: off" },

	-- M12
	["duel.turn"] = { vi = "Lượt {turn}/{total}", en = "Turn {turn}/{total}" },
	["duel.clock"] = { vi = "THỜI GIAN {seconds}", en = "TIME {seconds}" },
	["duel.quit"] = { vi = "Thoát", en = "Quit" },
	["duel.you"] = { vi = "BẠN: {name}", en = "YOU: {name}" },
	["duel.opponent"] = { vi = "ĐỐI THỦ: {name}", en = "OPPONENT: {name}" },
	["duel.health"] = { vi = "Máu {percent}%", en = "Health {percent}%" },
	["duel.stamina"] = { vi = "Sức {value}/{max}", en = "Stamina {value}/{max}" },
	["duel.lastTurn"] = {
		vi = "Lượt {turn}: bạn {yours} (-{yourDamage}), đối thủ {theirs} (-{theirDamage})",
		en = "Turn {turn}: you {yours} (-{yourDamage}), opponent {theirs} (-{theirDamage})",
	},
	["duel.waiting"] = { vi = "Đang chờ đối thủ", en = "Waiting for opponent" },
	["duel.opponentLocked"] = { vi = "Đối thủ đã chốt", en = "Opponent is locked in" },
	["duel.timedOut"] = { vi = "Hết giờ: Thủ", en = "Time's up: Guard" },
	["duel.needStamina"] = { vi = "Cần 3 sức", en = "Needs 3 stamina" },
	["duel.tossCost"] = { vi = "tốn 3 sức", en = "costs 3 stamina" },
	["move.ram"] = { vi = "Húc", en = "Ram" },
	["move.grab"] = { vi = "Kẹp", en = "Grab" },
	["move.guard"] = { vi = "Thủ", en = "Guard" },
	["move.toss"] = { vi = "Hất", en = "Toss" },
	["moveInfo.ram"] = { vi = "Húc: thắng Kẹp, thua Thủ", en = "Ram: beats Grab, loses to Guard" },
	["moveInfo.grab"] = { vi = "Kẹp: thắng Thủ, thua Húc", en = "Grab: beats Guard, loses to Ram" },
	["moveInfo.guard"] = { vi = "Thủ: thắng Húc, thua Kẹp", en = "Guard: beats Ram, loses to Grab" },
	["moveInfo.toss"] = {
		vi = "Hất: đánh đau gấp đôi Húc và Kẹp, yếu khi gặp Thủ",
		en = "Toss: hits Ram and Grab twice as hard, weak against Guard",
	},
	["duel.leaveTitle"] = { vi = "Thoát trận?", en = "Leave the duel?" },
	["duel.leaveBody"] = {
		vi = "Bạn sẽ thua, không nhận thưởng, và trận này vẫn tính vào 3 trận mỗi giờ.",
		en = "You will lose, get no rewards, and this duel still counts toward the 3 per hour.",
	},
	["duel.leaveStay"] = { vi = "Đấu tiếp", en = "Keep fighting" },
	["duel.leaveGo"] = { vi = "Thoát trận", en = "Leave duel" },

	-- M13
	["duel.win"] = { vi = "BẠN THẮNG!", en = "YOU WIN!" },
	["duel.lose"] = { vi = "Bạn thua", en = "You lose" },
	["duel.draw"] = { vi = "Hoà", en = "Draw" },
	["duel.cancelled"] = { vi = "Trận đã bị huỷ. Không ai thua.", en = "Duel cancelled. Nobody loses." },
	["duel.pickTimeout"] = {
		vi = "Huỷ trận vì có người chưa chọn bọ. Không ai thua.",
		en = "Duel cancelled because a beetle wasn't picked. Nobody loses.",
	},
	["duel.youLeft"] = { vi = "Bạn đã rời trận", en = "You left the duel" },
	["duel.opponentLeft"] = { vi = "Đối thủ đã rời trận", en = "Your opponent left the duel" },
	["duel.healthLeft"] = { vi = "Máu còn lại: {yours}% và {theirs}%", en = "Health left: {yours}% and {theirs}%" },
	["duel.reward"] = { vi = "+{coins} xu     +{xp} kinh nghiệm", en = "+{coins} coins     +{xp} XP" },
	["duel.rewardDouble"] = { vi = "+{coins} xu     +{xp} kinh nghiệm x2", en = "+{coins} coins     +{xp} XP x2" },
	["duel.levelUp"] = { vi = "⬆ {name} lên cấp {level}!", en = "⬆ {name} reached level {level}!" },
	["duel.rewardCount"] = {
		vi = "Đã có thưởng với người này: {used}/{total} trận trong giờ",
		en = "Rewarded duels with this player: {used}/{total} this hour",
	},
	["duel.again"] = { vi = "Đấu lại", en = "Duel again" },
	["duel.done"] = { vi = "Đóng", en = "Close" },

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
