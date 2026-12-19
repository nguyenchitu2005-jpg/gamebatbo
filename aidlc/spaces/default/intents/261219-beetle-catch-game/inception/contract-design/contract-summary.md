# Contract Summary

Quy ước giữa 6 phần việc, theo `unit-of-work.md`, `unit-of-work-dependency.md`, `components.md` và `requirements.md`. Mọi phần nằm trong một game Roblox, nên quy ước là kiểu dữ liệu Luau, danh sách yêu cầu giữa hai phía, và tên vật thể trong file bản đồ.

Game không mở giao diện nào cho hệ thống bên ngoài. Bên ngoài duy nhất là dịch vụ của Roblox mà game gọi tới (C9).

## Contracts

| # | Provider Unit | Consumer | Mechanism | Owner |
|---|---|---|---|---|
| C1 | U1 | U2, U3, U4, U5, U6 | Dữ liệu dùng chung: hồ sơ người chơi | U1 |
| C2 | U1 | U2, U3, U4, U5, U6 | Gọi hàm trên server: PlayerData | U1 |
| C3 | U1 | U2, U3, U4, U5, U6 | Yêu cầu và thông báo giữa hai phía | U1 giữ khung; mỗi phần giữ các dòng của mình |
| C4 | U2 | U3, U4, U5, U6 | Dữ liệu chỉ đọc: BeetleData | U2 |
| C5 | U2 | U5 | Hàm thuần: Spawn | U2 |
| C6 | U3 | U4, U5 | Hàm thuần: Progression | U3 |
| C7 | U1, U2 | U3, U4, U5, U6 | Hàm giao diện: Interface, Strings | U1 |
| C8 | U1 | U2, U3, U6 | Tên vật thể trong `gamebatbo.rbxl` | U1 |
| C9 | Bên ngoài: Roblox | U1, U5, U6 | Dịch vụ lưu, thanh toán, chính sách, thống kê | Phần gọi tới |

## Quy ước chung cho mọi hàm

Hàm có thể bị từ chối thì trả về `Result`, không báo lỗi bằng cách làm hỏng chương trình. Mã lý do cũng là đuôi của khoá chữ để hiện cho người chơi.

```lua
export type Reason =
	"notReady" | "badRequest" | "tooFast" | "notFound" | "notOwner" | "busy"
	| "bagFull" | "shelfTaken" | "noSuchShelf" | "notEnoughCoins" | "alreadyOwned" | "maxLevel"
	| "tooFar" | "expired" | "left" | "declined" | "notEnoughStamina" | "alreadyLocked"
	| "restricted" | "purchasePending" | "purchaseCancelled" | "paymentFailed" | "saveFailed"
	| "duelCancelled" | "serverError"

export type Result<T> = { ok: true, value: T } | { ok: false, reason: Reason }
```

Trong luật thuần, thời gian được truyền vào. Có hai loại giờ, không dùng lẫn:

- **Giờ tuyệt đối:** số giây từ ngày 1/1/1970 theo giờ UTC. Dùng cho mọi mốc lưu trong hồ sơ (`grantedAt`, `rewardedAt`), để so được giữa các server.
- **Giờ đồng bộ của Roblox:** hai phía cùng đọc được. Dùng cho mọi mốc trong yêu cầu và thông báo ở C3 (`startedAt`, `endsAt`, `expiresAt`).

## C1: Hồ sơ người chơi

```lua
export type Beetle = {
	speciesId: string,
	level: number,
	xp: number, -- kinh nghiệm tính từ đầu cấp hiện tại
	shelf: number?, -- số kệ; nil là đang ở trong túi
}

export type ReceiptRecord = { purchaseId: string, productKey: string, grantedAt: number }
export type RewardedDuel = { duelId: string, opponentUserId: number, rewardedAt: number }

export type Profile = {
	schemaVersion: number,
	coins: number,
	coinRemainder: number, -- phần lẻ của xu từ kệ, từ 0 tới dưới 1
	beetles: { [string]: Beetle }, -- khoá là beetleId
	nextBeetleNumber: number,
	ownedRackets: { [string]: boolean },
	activeRacket: string,
	ownedCosmetics: { [string]: boolean },
	activeRacketSkin: string?,
	decorSlots: { [string]: string }, -- khoá là số chỗ viết dạng chữ, "1" tới "8"
	ownedPasses: { [string]: boolean },
	luckSecondsLeft: number,
	receipts: { ReceiptRecord }, -- tối đa 100, cũ nhất đứng trước
	rewardedDuels: { RewardedDuel }, -- chỉ trong 60 phút gần nhất
	seenHints: { [string]: boolean },
	funnelSteps: { [string]: boolean },
}

-- Bản gửi cho máy người chơi: mọi trường của Profile, trừ receipts, rewardedDuels và funnelSteps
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
}
```

`ProfileRules.toClient(profile)` là nơi duy nhất tạo ra `ClientProfile`.

**Luôn đúng:**
- `coins` là số nguyên không âm.
- Không có hai con bọ cùng số kệ. Số kệ từ 1 tới 6, hoặc tới 12 khi có vé thêm chỗ.
- Số bọ có `shelf` là nil không vượt 30, hoặc 80 khi có vé.
- `beetleId` là chữ, tạo từ `nextBeetleNumber`, không bao giờ dùng lại.
- Danh sách thưa theo số (chỗ đặt đồ) dùng khoá chữ, vì nơi lưu có thể làm hỏng bảng có khoá số bị hổng.
- `userId` là khoá của hồ sơ ở nơi lưu, không ghi lại bên trong.

**Phần nào được dùng trường nào lần đầu:** U1 tạo đủ mọi trường ngay từ đầu với giá trị mặc định. Phần sau không phải nâng phiên bản chỉ để có trường của mình.

**Đổi về sau:** chỉ thêm trường. Gặp `schemaVersion` lớn hơn thì vẫn mở, không hạ số, không xoá trường lạ.

## C2: PlayerData và ProfileRules

```lua
-- PlayerData (src/server), U1
isReady: (player: Player) -> boolean
read: (player: Player) -> Profile? -- bản sao đã khoá; sửa vào đó sẽ báo lỗi ngay
update: <T>(player: Player, change: (profile: Profile) -> Result<T>) -> Result<T>
updateAndSave: <T>(player: Player, change: (profile: Profile) -> Result<T>) -> Result<T>
onReady: (callback: (player: Player) -> ()) -> ()
onLeaving: (callback: (player: Player) -> ()) -> () -- chạy xong trước khi hồ sơ được lưu lần cuối

-- PlayerData, U3 thêm
export type Activity = {
	state: "picking" | "inDuel" | "viewingResult",
	duelId: string,
	beetleId: string?, -- nil cho tới khi chọn xong
	since: number,
}
startDuel: (playerA: Player, playerB: Player, duelId: string) -> Result<nil> -- cả hai sang "picking", hoặc không ai
lockBeetle: (player: Player, duelId: string, beetleId: string) -> Result<nil> -- khoá ngay khi chọn
beginFight: (player: Player, duelId: string) -> ()
showResult: (player: Player, duelId: string) -> () -- nhả bọ ngay, tự xoá trạng thái sau 30 giây
clearActivity: (player: Player, duelId: string) -> () -- duelId khác thì bỏ qua
activityOf: (player: Player) -> Activity?
onChanged: (callback: (player: Player) -> ()) -> () -- sau mỗi lần gửi hồ sơ, tối đa 2 lần mỗi giây, luôn với hồ sơ mới nhất; được chờ
```

- Có `Activity` ở bất kỳ trạng thái nào thì người đó đang bận: không nhận lời mời (AC4.1.4) và không mở được thanh toán (AC5.1.4). `startDuel` trả về `busy` nếu một trong hai đang có trạng thái, và khi đó không đổi gì của ai. Ngoại lệ: người đang xem kết quả vẫn nhận được lời mời đấu lại từ đối thủ vừa đấu.
- `change` phải gọi đúng một hàm của ProfileRules và không chờ đợi gì bên trong. Hàm đó được sửa nhiều trường, nhưng phải kiểm tra hết rồi mới sửa. Bộ kiểm thử có một bài chung: mọi lần bị từ chối thì hồ sơ giống hệt trước đó.
- Hồ sơ chưa mở thì trả về `notReady`.
- `updateAndSave` chờ tới khi lưu xong. Không lưu được trong 30 giây thì trả về `saveFailed`; thay đổi vẫn còn trong hồ sơ đang mở và được lưu ở lần sau. Người gọi phải chịu được việc gọi lại cùng một thay đổi.

Các hàm của ProfileRules, hàm nào cũng nhận hồ sơ trước tiên:

| Hàm | Phần | Từ chối khi |
|---|---|---|
| `newProfile()`, `upgrade(raw)`, `toClient()` | U1 | Không từ chối |
| `addCoins(amount)`, `spendCoins(amount)` | U1 | `badRequest` (không phải số nguyên dương), `notEnoughCoins` |
| `addBeetle(speciesId)` trả về `beetleId` | U2 | `notFound` (loài không có), `bagFull` |
| `placeBeetle(beetleId, shelf)` | U3 | `notFound`, `noSuchShelf`, `busy` |
| `storeBeetle(beetleId)` | U3 | `notFound`, `bagFull`, `busy` |
| `feed(beetleId, foodId)` | U3 | `notFound`, `notEnoughCoins`, `maxLevel`, `busy` |
| `release(beetleId)` trả về số xu | U3 | `notFound`, `shelfTaken` (đang trên kệ), `busy` |
| `buyRacket(racketId)`, `buyCosmetic(cosmeticId)` | U3 | `notFound`, `alreadyOwned`, `notEnoughCoins` |
| `useRacket(racketId)`, `useSkin(cosmeticId?)` | U3 | `notOwner` |
| `placeDecor(slot, cosmeticId)`, `clearDecor(slot)` | U3 | `notOwner`, `badRequest` |
| `ownsCosmetic(cosmeticId)` trả về có hay không | U3 | Không từ chối |
| `earnShelfCoins(seconds)` | U3 | Không từ chối |
| `applyDuelReward(duelReward)` | U4 | `notFound` |
| `useLuck(seconds)` | U5 | Không từ chối |
| `applyReceipt(record, grant)` trả về đã cộng hay chưa | U5 | Không từ chối; hoá đơn đã có thì trả về `false` và không cộng |
| `grantPass(productKey)` | U5 | Không từ chối; gọi lại không đổi gì |
| `markHint(key)`, `markStep(key)` | U6 | Không từ chối |

```lua
-- U4. Cộng xu, cộng kinh nghiệm và ghi trận trong một lần
export type DuelRewardInput = {
	duelId: string, opponentUserId: number, beetleId: string,
	coins: number, xp: number, now: number,
}
applyDuelReward: (profile: Profile, input: DuelRewardInput)
	-> Result<{ coins: number, xp: number, level: number, leveledUp: boolean }>

-- U5
export type Grant = { kind: "luck", seconds: number }
```

- `applyDuelReward` gặp `duelId` đã có thì trả về số 0 và không cộng thêm. Mỗi lần gọi đều dọn trận cũ hơn 60 phút.
- Trận còn lượt thưởng thì được ghi ở hồ sơ mỗi người nhận thưởng. Trận đã hết lượt thưởng thì không gọi hàm này.
- Người thoát giữa trận không bị ghi gì: trận được ghi ở hồ sơ người ở lại, đủ để chặn cả cặp (BR5.3 của U4).
- `ownsCosmetic` là chỗ duy nhất trả lời "đã có món này chưa": có trong `ownedCosmetics` (mua bằng xu), hoặc `productKey` của món có trong `ownedPasses` (vé Robux). `useSkin` và `placeDecor` dùng hàm này.

`placeBeetle` lên kệ đã có bọ thì hai con đổi chỗ; con ở kệ đích đang bị khoá thì cũng trả về `busy`. Các hàm có `busy` nhận thêm mã con bọ đang bị khoá từ PlayerData.

## C3: Yêu cầu và thông báo giữa hai phía

Máy người chơi gửi yêu cầu và nhận `Result`. Người gửi do Roblox cho biết, không bao giờ có trong nội dung. Nội dung sai kiểu thì `badRequest`; quá mức thì `tooFast`.

| Yêu cầu | Nội dung | Giá trị trả về | Mức tối đa mỗi giây | Phần |
|---|---|---|---|---|
| `profile.get` | không có | `ClientProfile` | 2 | U1 |
| `profile.retry` | không có | không có; `busy` nếu không ở trạng thái tải lỗi | 1 | U1 |
| `test.add` | không có | Số xu mới, sau khi cộng bằng `addCoins` | 5 | U1; U2 gỡ |
| `catch.swing` | `wildId` | `{ hit: boolean, beetleId: string? }` | 5 | U2 |
| `home.goTo` | không có | không có; từ chối bằng `busy`, `notFound` (chưa có nhà), `notReady` (không có nhân vật) | 1 | U3 |
| `shelf.place` | `beetleId`, `shelf` | không có | 5 | U3 |
| `shelf.store` | `beetleId` | không có | 5 | U3 |
| `beetle.feed` | `beetleId`, `foodId` | `{ level: number }` | 5 | U3 |
| `beetle.release` | `beetleId` | `{ coins: number }` | 5 | U3 |
| `coins.buy` | `kind` là `"racket"` hoặc `"cosmetic"`, `itemId` | không có | 5 | U3 |
| `racket.use`, `skin.use` | `itemId` (với `skin.use` có thể trống) | không có | 5 | U3 |
| `decor.place`, `decor.clear` | `slot`, `cosmeticId` (chỉ khi đặt) | không có | 5 | U3 |
| `duel.players` | không có | Danh sách `{ userId, busy, rewardsLeft }` | 1 | U4 |
| `duel.invite` | `toUserId` | `{ inviteId, expiresAt }` | 1 | U4 |
| `duel.cancel` | `inviteId` | không có | 2 | U4 |
| `duel.answer` | `inviteId`, `accept` | không có | 2 | U4 |
| `duel.pick` | `duelId`, `beetleId` | không có | 2 | U4 |
| `duel.move` | `duelId`, `turn`, `move` | không có | 5 | U4 |
| `duel.leave`, `duel.closeResult` | `duelId` | không có | 2 | U4 |
| `duel.state` | không có | `DuelView?`, trống nếu không trong trận | 1 | U4 |
| `shop.status` | không có | `{ luckAllowed: boolean, pending: { string } }` | 1 | U5 |
| `shop.buy` | `productKey` | không có; hộp của Roblox hiện ra | 1 | U5 |
| `hint.seen` | `hintKey` | không có | 5 | U6 |

`duel.move` mang số lượt để chiêu tới trễ không bị tính cho lượt sau. `move` là `"ram"`, `"grab"`, `"guard"` hoặc `"toss"`.

```lua
-- U4
export type Move = "ram" | "grab" | "guard" | "toss"
export type Fighter = {
	userId: number, speciesId: string, level: number, -- cấp sau khi đưa về bằng nhau
	health: number, maxHealth: number, stamina: number,
}
export type DuelView = {
	duelId: string, phase: "picking" | "fighting" | "ended",
	turn: number, endsAt: number,
	you: Fighter?, opponent: Fighter?, -- trống khi đang chọn bọ
	youLocked: Move?, opponentLocked: boolean,
}
export type TurnSide = { move: Move, timedOut: boolean, damageTaken: number, healthLeft: number }
export type TurnResult = { duelId: string, turn: number, you: TurnSide, opponent: TurnSide }
export type DuelEnd = {
	duelId: string,
	outcome: "win" | "lose" | "draw" | "cancelled",
	cause: "knockout" | "turnLimit" | "youLeft" | "opponentLeft" | "pickTimeout" | "serverError",
	coins: number, xp: number, newLevel: number?, -- chỉ có khi vừa lên cấp
	rewardsLeft: number,
}
```

`cancelled` không có thưởng, không ghi trận và không ai thua. Progression chỉ tính thưởng cho ba kết quả còn lại.

| Thông báo từ server | Nội dung | Gửi cho | Phần |
|---|---|---|---|
| `profile.changed` | `ClientProfile`; tối đa 2 lần mỗi giây, luôn gửi bản cuối | Chủ hồ sơ | U1 |
| `profile.failed` | không có | Người đó | U1 |
| `wild.added` | `wildId`, `speciesId`, `position` | Chủ của bọ | U2 |
| `wild.alert` | `wildId`, `level` từ 0 tới 1; tối đa 10 lần mỗi giây, mất một lần không sao | Chủ của bọ | U2 |
| `wild.bar` | `wildId`, `startedAt` (trống khi thanh dừng) | Chủ của bọ | U2 |
| `wild.removed` | `wildId`, `cause` là `caught`, `fast`, `near`, `misses` hoặc `timeout` | Chủ của bọ | U2 |
| `home.assigned` | `homeNumber` | Chủ nhà | U3 |
| `duel.invited` | `inviteId`, `fromUserId`, `expiresAt`, `rewardsLeft` | Người được mời | U4 |
| `duel.inviteClosed` | `inviteId`, `reason` | Cả hai | U4 |
| `duel.picking` | `duelId`, `opponentUserId`, `endsAt`, `opponentPicked` | Từng người | U4 |
| `duel.turn` | `DuelView` | Từng người | U4 |
| `duel.opponentLocked` | `duelId`, `turn` | Đối thủ | U4 |
| `duel.turnResult` | `TurnResult` | Từng người | U4 |
| `duel.ended` | `DuelEnd` | Từng người | U4 |
| `shop.result` | `productKey`, `granted` hoặc `reason` | Người mua | U5 |

**Thứ tự:** trả lời của yêu cầu và thông báo có thể tới không theo thứ tự gửi. Máy người chơi không được dựa vào thứ tự:
- Số liệu luôn lấy từ `profile.changed` mới nhất.
- Bọ hoang chỉ biến mất khi có `wild.removed`; trả lời của `catch.swing` chỉ dùng để hiện trúng hay trượt.
- Trong trận, thông báo có `turn` nhỏ hơn lượt đang hiện thì bỏ qua. Không thấy gì sau 5 giây kể từ `endsAt` thì hỏi `duel.state`.

**Vung trúng khi túi vừa đầy:** server kiểm tra chỗ trống trước khi chấm. Túi đầy thì trả về `bagFull`, không tính là trượt, và bọ ở nguyên chỗ.

Bọ trên kệ và đồ trang trí do server dựng trong thế giới game, nên Roblox tự gửi cho mọi người và không cần thông báo riêng.

## C4: BeetleData

```lua
export type Tier = {
	id: string, nameKey: string, stars: number,
	baseWeight: number, luckMultiplier: number, hitZoneWidth: number,
}
export type Species = {
	id: string, nameKey: string, tierId: string, modelName: string,
	stats: { health: number, attack: number }, -- U2 đặt một mức tạm chung, U4 thay bằng giá trị thật
}
export type Racket = { id: string, nameKey: string, coinPrice: number?, hitZoneBonus: number }
export type Food = { id: string, nameKey: string, coinPrice: number, xp: number }
export type Cosmetic = {
	id: string, nameKey: string, kind: "decor" | "racketSkin",
	coinPrice: number?, productKey: string?, -- có đúng một trong hai; productKey trỏ tới một vé ở C9
}
```

U1 tạo file này với các con số mà hồ sơ cần (sức chứa, vợt gỗ ban đầu). U2 là chủ từ đó trở đi và thêm danh mục.

- `BeetleData.tiers`, `species`, `rackets`, `foods`, `cosmetics` là bảng có khoá là mã. Kèm `tierOrder` để hiện theo thứ tự.
- Mã đã phát hành thì không đổi và không xoá. Món ngừng bán thì đánh dấu, hồ sơ cũ vẫn đọc được.
- Dữ liệu bị khoá sau khi nạp; không phần nào sửa lúc đang chạy.

## C5: Spawn

```lua
weights: (hasLuck: boolean) -> { [string]: number } -- trọng số theo tierId, dùng chung cho hai hàm dưới
oddsTable: (hasLuck: boolean) -> { { tierId: string, percent: number } } -- theo tierOrder, tổng là 100
rollSpecies: (hasLuck: boolean, random: () -> number) -> string -- random trả về từ 0 tới dưới 1
nextAlert: (level: number, speed: number, distance: number, seconds: number) -> number
barPosition: (startedAt: number, at: number) -> number -- từ 0 tới 1
hitZone: (tierId: string, racketId: string) -> (number, number) -- vùng được vẽ
isHit: (startedAt: number, receivedAt: number, ping: number, tierId: string, racketId: string) -> boolean -- server chấm, đã bù trễ
```

`rollSpecies` và `oddsTable` phải tính từ cùng một hàm trọng số. Kiểm thử đổi dữ liệu rồi so hai bên (AC5.3.6).

## C6: Progression

```lua
addXp: (level: number, xp: number, gained: number) -> (number, number) -- cấp mới, kinh nghiệm còn lại
xpToNext: (level: number) -> number? -- nil ở cấp tối đa
shelfCoins: (shelved: { Beetle }, seconds: number, remainder: number) -> (number, number)
duelReward: (outcome: "win" | "lose" | "draw") -> { coins: number, xp: number } -- U4 thêm
rewardsLeft: (records: { RewardedDuel }, opponentUserId: number, now: number) -> number -- U4 thêm
gainedXp: (baseXp: number, hasDoubleXp: boolean) -> number -- U3 viết, đã tính sẵn hệ số x2
coinsPerMinute: (beetle: Beetle) -> number -- U3; xu một con trên kệ sinh ra mỗi phút
releaseCoins: (beetle: Beetle) -> number -- U3; xu nhận khi thả
sizeOf: (level: number) -> number -- U3; cỡ khi dựng bọ, 1 ở cấp 1
addLuck: (secondsLeft: number, seconds: number) -> number -- U5 thêm
```

- Số lượt thưởng của một cặp là số nhỏ hơn giữa hai hồ sơ (FR7.2).
- Mọi nơi cộng kinh nghiệm và mọi chỗ xem trước đều đi qua `gainedXp`, với `hasDoubleXp` đọc từ `ownedPasses`. Nhờ vậy U5 chỉ cần bán vé, không phải sửa phần cho ăn và phần đấu.

## C7: Interface và Strings

```lua
-- Strings (src/shared), U1
text: (key: string, values: { [string]: string | number }?) -> string

-- Interface (src/client), U1
openPanel: (name: string, build: (body: Frame) -> (), returnTo: string?) -> ()
closePanel: () -> ()
confirm: (options: { titleKey: string, bodyKey: string, safeKey: string, dangerKey: string,
	values: { [string]: string | number }? }) -> boolean -- chờ người chơi; đóng khung là false
notify: (key: string, values: { [string]: string | number }?) -> ()
setHudVisible: (visible: boolean) -> ()
addHudItem: (name: string, order: number, build: (slot: Frame) -> ()) -> ()
addMenuItem: (name: string, order: number, build: (slot: Frame) -> ()) -> () -- bảng nhỏ [=]
profile: () -> ClientProfile?
onProfile: (callback: (profile: ClientProfile) -> ()) -> ()
button: (options: { textKey: string, style: "primary" | "normal" | "danger", onPress: () -> () }) -> TextButton
bar: (options: { colorName: string, textFor: (value: number, max: number) -> string }) -> Frame

-- Interface, U2 thêm
rarityTag: (tierId: string) -> Frame
beetleCard: (beetleId: string, beetle: Beetle, onPress: (() -> ())?) -> Frame
```

- Phần sau thêm màn hình và mục HUD qua các hàm này, không sửa file của phần trước.
- Chữ chưa có khoá thì hiện tên khoá, và kiểm thử báo hỏng.
- `Reason` đổi ra chữ bằng khoá `reason.<mã>`; U1 viết đủ mọi mã ở hai ngôn ngữ.

## C8: Tên trong file bản đồ

Code tìm vật thể theo đường dẫn. Thiếu một mục thì server báo lỗi rõ tên mục đó lúc khởi động, không chạy tiếp trong im lặng.

```yaml
Workspace:
  Forest:                  # U2
    Spots: các Part, mỗi Part là một chỗ bọ có thể xuất hiện
    Entrance: Part không chắn đường, ở cửa rừng; mũi tên chỉ tới đây
  Homes:                   # U3
    Home01 tới Home12:
      Spawn: Part, nơi người chơi đứng khi về nhà
      Shelves: Part tên "1" tới "12"; kệ 7 tới 12 bị ẩn khi chưa có vé
      Decor: Part tên "1" tới "8"
      Base: Part nền, để biết ai đang đứng trong nhà
      Sign: Part, bảng ghi tên chủ
  SpawnLocation:           # U1, chỗ đứng khi nhà chưa được cấp
ReplicatedStorage:
  BeetleModels:            # U2 đặt hình tạm, U6 thay bằng mô hình thật
    tên trùng với modelName trong BeetleData
  DecorModels:             # U3 đặt hình tạm, U6 thay
    tên trùng với mã món trang trí
```

Script trong file `.rbxl` do Rojo tạo ra; không sửa bằng tay.

## C9: Dịch vụ Roblox

| Dịch vụ | Dùng để | Khi hỏng | Phần |
|---|---|---|---|
| DataStoreService, qua ProfileStore | Lưu và khoá hồ sơ | Hiện M16, không cho chơi; không ghi đè | U1 |
| MarketplaceService, giá | Hiện giá trên M14, M15, M17 | Nút tắt, ghi "Đang tải giá", thử lại sau | U5 |
| MarketplaceService, hộp thanh toán | Mở mua | Huỷ hoặc lỗi thì gửi `shop.result` kèm lý do, không cộng gì | U5 |
| MarketplaceService, hoá đơn | Cộng Mật may mắn | Chưa lưu xong thì trả lời "chưa xử lý" để Roblox gửi lại | U5 |
| MarketplaceService, vé vĩnh viễn | Thêm chỗ, x2, đồ đẹp | Hỏi lỗi thì dùng `ownedPasses` trong hồ sơ, không xoá vé đã có | U5 |
| PolicyService | Được bán mật hay không | Lỗi hoặc không rõ thì coi như không được bán | U5 |
| AnalyticsService | Các bước đầu | Bỏ qua lỗi, không ảnh hưởng người chơi | U6 |

Có hai đường cấp hàng, không dùng lẫn:

| Món | Loại trên Roblox | Đường cấp | Ghi vào |
|---|---|---|---|
| Mật may mắn | Món mua nhiều lần | Hoá đơn | `luckSecondsLeft`, `receipts` |
| Thêm chỗ, x2 kinh nghiệm, từng món đồ đẹp | Vé vĩnh viễn | Hỏi Roblox "đã có vé chưa" | `ownedPasses` |

`productKey` là tên chung cho cả hai loại, ví dụ `luck30`, `extraSpace`, `doubleXp`.

Thứ tự của một vé vĩnh viễn:

```text
Lúc vào game:
1. Hồ sơ mở xong -> hỏi Roblox từng vé
2. Đã có -> grantPass(productKey). Hỏi lỗi hoặc trả lời chưa có -> giữ nguyên ownedPasses

Lúc mua:
1. shop.buy -> kiểm tra: không bận, chưa có vé, không có giao dịch chờ của cùng món -> mở hộp của Roblox
2. Hộp đóng, không mua -> shop.result với purchaseCancelled
3. Hộp đóng, đã mua -> grantPass(productKey) -> profile.changed (thấy ngay 12 kệ) -> shop.result
```

Vé đã ghi thì không bao giờ bị gỡ, để người chơi không rơi vào cảnh có 92 con bọ mà chỉ còn 36 chỗ.

Thứ tự bắt buộc của một hoá đơn:

```text
1. Roblox gửi hoá đơn (purchaseId, người mua, món)
2. Người mua không ở server này -> trả lời "chưa xử lý". Hồ sơ chưa mở -> chờ tới khi mở xong; người mua rời -> "chưa xử lý"
3. updateAndSave(applyReceipt)
4. saveFailed -> trả lời "chưa xử lý"
5. Lưu xong, kể cả khi hoá đơn đã có từ trước -> trả lời "đã cấp", gửi shop.result
```

## Contract ownership rules

- Phần tạo ra quy ước là chủ của nó. Phần sau chỉ được thêm vào những chỗ ghi "thêm" ở trên.
- Đổi nghĩa hoặc xoá một trường, hàm hay yêu cầu đã duyệt là thay đổi lớn: phải nêu ở cổng duyệt của phần đang làm và sửa mọi nơi dùng trong cùng commit.
- Thêm trường thì an toàn: nơi đọc bỏ qua trường lạ.
- Kiểu dữ liệu chung nằm trong `src/shared`, chỉ khai báo một lần; không phần nào chép lại.
- Máy người chơi và server luôn cùng một phiên bản vì đăng cùng lúc, nên C3 không cần số phiên bản. Riêng hồ sơ (C1) sống qua nhiều bản, nên có `schemaVersion`.

## Open questions

| Contract | Question | Blocks |
|---|---|---|
| C2 | ProfileStore có báo được lúc lưu xong để `updateAndSave` chờ không. **Dự phòng nếu không:** trả lời "chưa xử lý" cho tới khi hoá đơn có trong bản đã lưu ở lần lưu định kỳ kế tiếp; mật vẫn dùng được ngay, chỉ việc xác nhận với Roblox bị chậm vài phút | U5; trả lời ở U1 |
| C3 | Đã chốt ở U2: bù nửa độ trễ đi về, tối đa 0,2 giây, cộng 0,05 giây ở mỗi mép vùng | Không |
| C4 | Các con số cân bằng | U2, U3, U4; mỗi phần chốt phần của mình |
| C7 | Kiểu chữ nào đủ dấu tiếng Việt | U1 |
| C9 | Tín hiệu "đã mua vé" mà server nhận có đáng tin không, hay phải hỏi lại Roblox trước khi cấp; và câu trả lời đó có bị trễ không | U5; thử trong game thử nghiệm |

## Khác với thiết kế thành phần

Quy ước này làm rõ hoặc đổi các điểm sau; `components.md` đã sửa theo:

- Bỏ `shelves` trong PlayerProfile và `location` trong Beetle, thay bằng một trường `shelf` ở từng con bọ, để cùng một thông tin không ghi ở hai nơi.
- Thêm `coinRemainder`. `userId` là khoá ở nơi lưu, không ghi bên trong hồ sơ.
- PlayerActivity có thêm trạng thái chọn bọ; `lockedBeetleId` đổi tên thành `beetleId`.
- Vé đã ghi thì không gỡ, kể cả khi Roblox trả lời chưa có.
- `Species.stats` có từ U2 nhưng U4 mới điền giá trị thật.
