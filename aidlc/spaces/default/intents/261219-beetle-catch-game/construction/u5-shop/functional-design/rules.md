# Rules: u5-shop

Luật của phần việc U5, theo `requirements.md`, `stories.md`, `components.md`, `contract-summary.md` và `unit-of-work.md`.

```yaml
rules:
  - id: BR1.1
    statement: Đang trong trận hoặc đang xem kết quả thì không mở được thanh toán
    category: constraint
    applies_to: shop.buy
    trigger: Nhận shop.buy
    logic: NẾU có Activity THÌ busy; giao dịch đã mở trước đó vẫn được xử lý theo BR2 và BR3
    violation: busy, hộp thanh toán không hiện
    source: FR8.10
  - id: BR1.2
    statement: Chỉ mở bán món có mã hàng cho game đang chạy, chưa có và không đang chờ
    category: validation
    applies_to: shop.buy
    trigger: Nhận shop.buy
    logic: "Kiểm tra theo thứ tự: hồ sơ sẵn sàng, món có thật và có mã cho game.GameId này, vé thì chưa có, món đó không có giao dịch đang chờ"
    violation: notReady, notFound (chưa mở bán), alreadyOwned, busy
    source: FR8.1, FR8.2, FR8.3
  - id: BR1.3
    statement: Huỷ hoặc lỗi thanh toán thì không cộng gì và có thông báo
    category: policy
    applies_to: Giao dịch
    trigger: Hộp thanh toán đóng mà không mua, hoặc mở hộp bị lỗi
    logic: Bỏ trạng thái chờ, gửi shop.result với purchaseCancelled; chờ quá 120 giây thì tự bỏ trạng thái chờ
    violation: Không có
    source: FR8.9
  - id: BR2.1
    statement: Chỉ xác nhận hoá đơn với Roblox sau khi đã lưu
    category: constraint
    applies_to: ProcessReceipt
    trigger: Roblox gửi hoá đơn
    logic: "Hồ sơ chưa mở mà người mua còn trong server thì chờ tới khi mở xong (kể cả sau khi tải lỗi rồi bấm thử lại), vì Roblox không tự gửi lại theo giờ; chỉ trả lời NotProcessedYet khi người mua không ở server, rời đi trong lúc chờ, món lạ hoặc lưu không xong; lưu xong thì PurchaseGranted. Mỗi lần trả NotProcessedYet vì lỗi đều được ghi bằng Telemetry, không kèm thông tin cá nhân"
    violation: Roblox gửi lại khi người đó vào lại hoặc mua tiếp
    source: FR8.7, NFR6
  - id: BR2.2
    statement: Một hoá đơn chỉ cộng một lần
    category: constraint
    applies_to: PlayerProfile.receipts
    trigger: applyReceipt
    logic: purchaseId đã có thì không cộng, vẫn chờ lưu rồi trả PurchaseGranted; giữ tối đa 100 hoá đơn, bỏ cái cũ nhất
    violation: Không có
    source: FR8.7
  - id: BR3.1
    statement: Vào game thì hỏi Roblox từng vé và ghi vé đã có
    category: policy
    applies_to: PlayerProfile.ownedPasses
    trigger: Hồ sơ sẵn sàng
    logic: Hỏi lỗi thì thử lại 3 lần cách nhau 5 giây; vẫn lỗi hoặc trả lời chưa có thì giữ nguyên hồ sơ
    violation: Không có
    source: FR8.2, FR8.3, FR8.8
  - id: BR3.2
    statement: Sau khi mua vé chỉ cấp khi Roblox xác nhận người đó có vé
    category: authorization
    applies_to: PlayerProfile.ownedPasses
    trigger: Hộp mua vé đóng và báo đã mua
    logic: "Tín hiệu đóng hộp có thể bị giả từ máy người chơi nên không tự cấp gì: báo đã mua một vé chưa có (kể cả khi không còn giao dịch chờ) thì chỉ mở một lượt hỏi cho món đó; mở cửa hàng cũng hỏi lại các vé còn thiếu, tối đa 30 giây một lần. Lượt hỏi gọi GetPassOwnershipAsync (không tính bản dùng thử miễn phí) ngay và sau 3, 6, 12, 20 giây vì câu trả lời cũ có thể còn được nhớ khoảng 10 giây; trạng thái chờ bỏ khi có câu trả lời có hoặc hết các lần hỏi; chưa xác nhận được thì không cấp, lần vào sau BR3.1 sẽ cấp; tín hiệu lặp lại khi đang hỏi không mở thêm lượt hỏi"
    violation: Không cấp; báo người chơi vào lại game
    source: NFR3, AC7.1.2
  - id: BR3.3
    statement: Vé đã ghi thì không bao giờ bị gỡ
    category: constraint
    applies_to: PlayerProfile.ownedPasses
    trigger: Mọi lúc
    logic: Chỉ có grantPass, không có hàm gỡ
    violation: Không có
    source: FR8.2
  - id: BR4.1
    statement: Mỗi Mật may mắn thêm 30 phút, cộng dồn
    category: calculation
    applies_to: PlayerProfile.luckSecondsLeft
    trigger: applyReceipt của luck30
    logic: Progression.addLuck cộng 1800 giây vào số còn lại; cộng xong hoá đơn thì bỏ trạng thái chờ của luck30 để mua tiếp được
    violation: Không có
    source: FR8.4
  - id: BR4.2
    statement: Mật chỉ trừ thời gian khi ở trong game
    category: calculation
    applies_to: PlayerProfile.luckSecondsLeft
    trigger: Mỗi 10 giây khi hồ sơ đang mở
    logic: Trừ số giây giữa hai nhịp của lần chơi này, tối đa 30, không xuống dưới 0; khi còn mật thì mỗi nhịp gửi hồ sơ mới cho máy người chơi để đồng hồ chạy đúng
    violation: Không có
    source: FR8.4
  - id: BR4.3
    statement: Bị hạn chế vật phẩm ngẫu nhiên hoặc không kiểm tra được thì không bán mật
    category: authorization
    applies_to: shop.buy, M14
    trigger: shop.status, shop.buy
    logic: PolicyService lỗi hoặc ArePaidRandomItemsRestricted là true thì ẩn dòng mật và từ chối; hoá đơn đã trả tiền vẫn được cộng
    violation: notAllowed
    source: FR8.6
  - id: BR4.4
    statement: Bảng tỉ lệ của cả 12 loài hiện trước khi mua và trong lúc đang dùng, số lấy từ cùng dữ liệu với lúc quay
    category: policy
    applies_to: M15
    trigger: Xem tỉ lệ, bấm đồng hồ mật
    logic: "Chỉ M15 có nút mua mật; mỗi loài một dòng, gom theo bậc, hai cột gốc và khi dùng mật. Tỉ lệ loài là tỉ lệ bậc chia đều cho số loài trong bậc, tính từ cùng hàm trọng số với rollSpecies; hiện 4 chữ số thập phân theo chính sách của Roblox, làm tròn theo phần dư lớn nhất để mỗi cột cộng đúng 100%, kèm câu giải thích tác dụng của mật và câu ghi chú đã làm tròn"
    violation: Không có
    source: FR8.5
  - id: BR5.1
    statement: Vé thêm chỗ và x2 có tác dụng ngay khi được cấp
    category: policy
    applies_to: PlayerProfile.ownedPasses
    trigger: grantPass
    logic: extraSpace cho 12 kệ và 80 chỗ túi; doubleXp đi qua gainedXp; M5 ghi nhãn x2
    violation: Không có
    source: FR8.2, FR8.3
  - id: BR5.2
    statement: Đồ đẹp chỉ đổi hình
    category: constraint
    applies_to: Cosmetic
    trigger: Dùng vợt đẹp, đặt đồ trang trí
    logic: Hình vợt đẹp chỉ đổi màu cây vợt cầm tay; không đổi vùng trúng, cảnh giác hay tỉ lệ
    violation: Không có
    source: FR8.8
  - id: BR6.1
    statement: Giá hiển thị lấy từ Roblox
    category: policy
    applies_to: M14, M15, M17
    trigger: Mở màn hình
    logic: GetProductInfo; chưa có giá thì nút tắt ghi "Đang tải giá"; món chưa có mã cho game này ghi "Chưa mở bán"
    violation: Không có
    source: FR8.1
  - id: BR6.2
    statement: Trong trận và ở màn hình kết quả không có nút cửa hàng
    category: policy
    applies_to: M1
    trigger: Vào trận, đóng kết quả
    logic: Dùng việc ẩn HUD và khoá bảng của U4
    violation: Không có
    source: FR8.10
```

| Nhóm | Nội dung |
|---|---|
| BR1 | Mở thanh toán |
| BR2 | Hoá đơn |
| BR3 | Vé vĩnh viễn |
| BR4 | Mật may mắn |
| BR5 | Tác dụng của món |
| BR6 | Màn hình |
