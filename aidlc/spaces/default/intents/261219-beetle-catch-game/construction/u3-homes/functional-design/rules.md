# Rules: u3-homes

Luật của phần việc U3, theo `requirements.md`, `stories.md`, `components.md`, `contract-summary.md` và `unit-of-work.md`. Mọi con số nằm trong BeetleData và chỉnh được sau khi chơi thử.

```yaml
rules:
  - id: BR1.1
    statement: Mỗi người có tối đa một nhà, mỗi nhà có tối đa một chủ
    category: constraint
    applies_to: HomeSlot
    trigger: Hồ sơ sẵn sàng
    logic: Trong cùng một nhịp, không chờ đợi ở giữa, kiểm tra hồ sơ của người đó còn mở rồi ghi chủ cho nhà trống có số nhỏ nhất; sau đó mới dựng nhà và gửi home.assigned
    violation: Không còn nhà là lỗi cài đặt, vì game giới hạn 12 người; phòng hờ thì ghi lỗi, người đó vẫn chơi được, bọ trên kệ vẫn sinh xu nhưng không được dựng, và được cấp nhà khi có nhà trống
    source: FR3.1
  - id: BR1.2
    statement: Rời game thì nhà được dọn rồi mới trả lại
    category: policy
    applies_to: HomeSlot
    trigger: Người chơi rời game
    logic: Gỡ bọ và đồ trang trí rồi bỏ chủ, trong cùng một nhịp và không chờ đợi gì
    violation: Không có
    source: FR3.1
  - id: BR1.3
    statement: Chỉ về được nhà của chính mình
    category: authorization
    applies_to: HomeSlot
    trigger: Nhận home.goTo
    logic: NẾU đang có Activity ở bất kỳ trạng thái nào THÌ busy; NẾU chưa có nhà THÌ notFound; không thì đưa nhân vật tới Spawn của nhà mình
    violation: Từ chối, nhân vật ở nguyên chỗ
    source: FR3.1
  - id: BR2.1
    statement: Mỗi con bọ ở đúng một nơi
    category: constraint
    applies_to: Beetle.shelf
    trigger: Đặt, đổi, cất bọ
    logic: Vị trí chỉ là trường shelf của chính con bọ, nên không thể ghi hai nơi
    violation: Không có
    source: FR3.2
  - id: BR2.2
    statement: Đặt lên kệ đã có bọ thì hai con đổi chỗ
    category: policy
    applies_to: Beetle.shelf
    trigger: Nhận shelf.place
    logic: Con đang ở kệ đích nhận chỗ cũ của con được đặt, kể cả khi chỗ cũ là túi và túi đang đầy; đặt lên đúng kệ đang đứng thì không đổi gì và vẫn thành công
    violation: Không có
    source: FR3.2, AC3.2.4
  - id: BR2.3
    statement: Có 6 kệ, hoặc 12 khi có vé thêm chỗ
    category: constraint
    applies_to: Beetle.shelf
    trigger: Nhận shelf.place
    logic: NẾU số kệ không phải số nguyên từ 1 tới mức tối đa THÌ noSuchShelf
    violation: Từ chối, không đổi gì
    source: FR3.2
  - id: BR2.4
    statement: Túi đầy thì không cất bọ từ kệ vào túi được
    category: constraint
    applies_to: Beetle.shelf
    trigger: Nhận shelf.store
    logic: Đếm bọ có shelf trống bằng ProfileRules.bagUsage; bọ đã ở trong túi thì không đổi gì và vẫn thành công
    violation: bagFull
    source: FR3.2, AC3.2.3
  - id: BR2.5
    statement: Mọi thao tác chỉ tác động lên hồ sơ của người gửi
    category: authorization
    applies_to: PlayerProfile
    trigger: Mọi yêu cầu của U3
    logic: Yêu cầu không có trường nào chỉ tới người khác; mã bọ không có trong hồ sơ người gửi thì notFound
    violation: notFound, kệ của người khác không đổi
    source: FR3.3, NFR3
  - id: BR2.6
    statement: Ai cũng thấy đúng loài, bậc và cấp của bọ trên kệ
    category: policy
    applies_to: Nhà
    trigger: Hồ sơ của chủ nhà đổi
    logic: Server so kệ và đồ trang trí với những gì đang dựng, chỉ dựng lại chỗ khác; mỗi con có bảng tên ghi loài, bậc, số sao, cấp
    violation: Không có
    source: FR3.3
  - id: BR3.1
    statement: Bọ trên kệ sinh xu theo bậc và cấp
    category: calculation
    applies_to: PlayerProfile.coins
    trigger: Mỗi 10 giây khi hồ sơ đang mở
    logic: "Mỗi phút mỗi con được 2, 3, 4, 6, 10 xu theo bậc, nhân (1 + 0,1 x (cấp - 1)); cộng phần lẻ cũ ở coinRemainder, lấy phần nguyên, giữ lại phần lẻ mới; coi phần lẻ cách số nguyên dưới một phần triệu là tròn; màn hình hiện số xu mỗi phút làm tròn tới số nguyên gần nhất"
    violation: Không có
    source: FR3.4
  - id: BR3.2
    statement: Chỉ tính thời gian thật sự ở trong game
    category: constraint
    applies_to: PlayerProfile.coins
    trigger: Mỗi 10 giây
    logic: Số giây là khoảng giữa hai nhịp của lần chơi này, tối đa 30; nhịp đầu tính từ lúc hồ sơ sẵn sàng; không đọc giờ của lần chơi trước
    violation: Không có
    source: FR3.4, AC3.4.2
  - id: BR4.1
    statement: Lên cấp theo mốc tăng dần, tối đa cấp 20
    category: calculation
    applies_to: Beetle.level
    trigger: Nhận kinh nghiệm
    logic: "Từ cấp n lên n + 1 cần 25 x (n + 1); trừ mốc rồi xét tiếp cho tới khi không đủ hoặc tới cấp 20; ở cấp 20 kinh nghiệm là 0"
    violation: Không có
    source: FR4.3
  - id: BR4.2
    statement: Cho ăn trừ xu và cộng kinh nghiệm trong cùng một lần
    category: policy
    applies_to: Beetle
    trigger: Nhận beetle.feed
    logic: "Kiểm tra theo thứ tự: bọ và thức ăn có thật, bọ không bị khoá, chưa tới cấp 20, đủ xu. Loại nhỏ +10 giá 20, vừa +50 giá 90, lớn +200 giá 320"
    violation: notFound, busy, maxLevel, notEnoughCoins; không đổi gì
    source: FR4.2
  - id: BR4.3
    statement: Vé x2 nhân đôi mọi kinh nghiệm
    category: calculation
    applies_to: Beetle.xp
    trigger: Cho ăn; xem trước
    logic: Đi qua gainedXp với ownedPasses.doubleXp; xem trước và kết quả thật dùng chung hàm
    violation: Không có
    source: FR8.3, A6
  - id: BR4.4
    statement: Bọ càng cao cấp càng to
    category: calculation
    applies_to: Beetle.level
    trigger: Dựng bọ
    logic: "Cỡ là 1 + 0,03 x (cấp - 1), tối đa 1,57"
    violation: Không có
    source: FR4.3
  - id: BR5.1
    statement: Chỉ thả được bọ trong túi, và nhận ít xu
    category: validation
    applies_to: Beetle
    trigger: Nhận beetle.release
    logic: "Trong túi và không bị khoá thì xoá bọ và cộng 5, 10, 20, 40, 100 xu theo bậc, nhân (1 + 0,25 x (cấp - 1)), làm tròn xuống"
    violation: notFound, busy, shelfTaken; không đổi gì
    source: FR4.4
  - id: BR5.2
    statement: Hỏi lại trước khi thả, số xu trong hộp hỏi là số nhận được
    category: policy
    applies_to: M6
    trigger: Bấm Thả bọ
    logic: Hộp hỏi nêu tên, bậc, cấp và số xu tính bằng cùng một hàm với server; đóng hộp là không thả
    violation: Không có
    source: FR4.4
  - id: BR5.3
    statement: Bọ đang đấu bị khoá
    category: constraint
    applies_to: Beetle
    trigger: Đặt, cất, cho ăn, thả
    logic: Con bị khoá là beetleId trong Activity của người đó; NẾU đang thao tác lên chính con đó, hoặc kệ đích đang giữ con bị khoá, THÌ busy
    violation: busy, không đổi gì
    source: FR4.2, FR4.4
  - id: BR6.1
    statement: Món mua một lần chỉ trừ xu một lần
    category: constraint
    applies_to: PlayerProfile
    trigger: Nhận coins.buy
    logic: "Món có giá xu thì kiểm tra theo thứ tự: có thật, chưa có, đủ xu; rồi trừ xu và ghi đã có trong cùng một lần"
    violation: notFound (kể cả món chỉ bán Robux), alreadyOwned, notEnoughCoins
    source: FR4.5, FR4.6
  - id: BR6.2
    statement: Mỗi lúc dùng một vợt, phải là vợt đã có
    category: validation
    applies_to: PlayerProfile.activeRacket
    trigger: Nhận racket.use
    logic: Vợt không có trong ownedRackets thì từ chối; mua vợt không tự đổi vợt đang dùng; skin.use theo cùng cách với món có kind là racketSkin, để trống itemId là quay về hình gốc; mã đồ trang trí cũng bị từ chối
    violation: notOwner
    source: FR4.6
  - id: BR6.5
    statement: Vợt chỉ làm vùng trúng rộng hơn, không đổi tỉ lệ bậc
    category: constraint
    applies_to: PlayerProfile.activeRacket
    trigger: Quay bọ mới, chấm cú vung
    logic: "Dùng hitZone của U2: rộng thêm 0, 5, 10, 15%, bậc hiếm hơn vẫn hẹp hơn với mọi vợt; hàm quay bọ không nhận vợt"
    violation: Không có
    source: FR4.6
  - id: BR6.3
    statement: Một món trang trí chỉ ở một chỗ
    category: constraint
    applies_to: PlayerProfile.decorSlots
    trigger: Nhận decor.place
    logic: Chỗ là số nguyên từ 1 tới 8; món đang ở chỗ khác thì dời sang; món cũ ở chỗ đích thành chưa đặt
    violation: badRequest (chỗ sai), notOwner (chưa có món, hoặc món không phải đồ trang trí)
    source: FR3.5
  - id: BR6.4
    statement: Cất đồ trang trí không làm mất món
    category: policy
    applies_to: PlayerProfile.decorSlots
    trigger: Nhận decor.clear
    logic: Chỉ bỏ chỗ đặt; chỗ đang trống thì không đổi gì và vẫn thành công
    violation: badRequest (chỗ sai)
    source: FR3.5
  - id: BR7.1
    statement: Nút nào không dùng được thì tắt và ghi lý do
    category: policy
    applies_to: M4, M5, M7, M8, M17, M18
    trigger: Hồ sơ đổi, chọn món khác
    logic: Thiếu xu ghi số còn thiếu; túi đầy, cấp tối đa ghi đúng câu ở mockups.md; mục vợt luôn hiện đủ vợt gỗ và 3 vợt giá xu, đã mua thì ghi Đã mua, đang dùng thì ghi Đang dùng; bọ đang đấu thì ở U3 chỉ biết sau khi server trả về busy, U4 tắt nút trước bằng DuelView
    violation: Không có
    source: FR4.2, AC3.5.4
  - id: BR7.2
    statement: Ở nhà người khác chỉ xem
    category: policy
    applies_to: M7
    trigger: Mở bảng nhà khi đang đứng ở nhà người khác
    logic: Đọc loài và cấp từ bọ đang dựng trong nhà đó; không có nút nào để sửa
    violation: Không có
    source: FR3.3
```

| Nhóm | Nội dung |
|---|---|
| BR1 | Cấp, trả và về nhà |
| BR2 | Kệ |
| BR3 | Xu từ kệ |
| BR4 | Cho ăn và lên cấp |
| BR5 | Thả bọ và khoá bọ |
| BR6 | Mua bằng xu, vợt, đồ trang trí |
| BR7 | Màn hình |
