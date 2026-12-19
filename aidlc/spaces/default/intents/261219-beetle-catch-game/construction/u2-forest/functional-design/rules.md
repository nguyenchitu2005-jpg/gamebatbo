# Rules: u2-forest

Luật của phần việc U2, theo `requirements.md`, `stories.md`, `components.md`, `contract-summary.md` và `unit-of-work.md`. Mọi con số nằm trong BeetleData và chỉnh được sau khi chơi thử.

```yaml
rules:
  - id: BR1.1
    statement: Có đúng 12 loài, chia 4, 3, 2, 2, 1 theo bậc
    category: constraint
    applies_to: Species
    trigger: Chạy kiểm thử
    logic: Đếm loài theo bậc
    violation: Kiểm thử hỏng
    source: FR2.1
  - id: BR1.2
    statement: Bậc được quay theo trọng số 60, 25, 10, 4, 1; khi có mật thì nhân đôi trọng số từ Hiếm trở lên
    category: calculation
    applies_to: WildBeetle.speciesId
    trigger: Một con bọ mới xuất hiện
    logic: Quay bậc theo trọng số, rồi quay đều trong các loài của bậc đó; bảng tỉ lệ và lượt quay dùng chung một hàm trọng số
    violation: Không có
    source: FR2.3
  - id: BR1.3
    statement: Bọ hoang là của riêng một người
    category: authorization
    applies_to: WildBeetle
    trigger: Gửi thông báo, nhận yêu cầu vung vợt
    logic: Chỉ gửi bọ cho chủ của nó; NẾU wildId không có trong danh sách của người gửi THÌ notFound
    violation: Từ chối; trả lời giống hệt trường hợp bọ không tồn tại
    source: FR2.2, NFR3
  - id: BR1.4
    statement: Mỗi người có tối đa 4 con bọ hoang, mỗi con ở một chỗ khác nhau
    category: constraint
    applies_to: WildBeetle
    trigger: Hồ sơ sẵn sàng, hoặc 4 giây sau khi một con biến mất
    logic: Chọn ngẫu nhiên một chỗ chưa có bọ của người đó và cách họ ít nhất 35 đơn vị; không có chỗ nào thì thử lại sau 4 giây
    violation: Không có
    source: FR2.2
  - id: BR1.5
    statement: Bọ không ai tới gần trong 90 giây thì đổi con khác
    category: policy
    applies_to: WildBeetle
    trigger: Nhịp kiểm tra
    logic: NẾU đã 90 giây VÀ chủ đang ở ngoài tầm nhận biết THÌ bỏ con đó với lý do timeout
    violation: Không có
    source: FR2.2
  - id: BR2.1
    statement: Đi nhanh trong tầm nhận biết làm bọ cảnh giác
    category: calculation
    applies_to: WildBeetle.alertLevel
    trigger: 10 lần mỗi giây
    logic: "NẾU cách không quá 30 đơn vị VÀ tốc độ trên 9 THÌ tăng mỗi giây (tốc độ - 9) / 7, tối đa 1 mỗi giây cho riêng phần này"
    violation: Không có
    source: FR2.4
  - id: BR2.2
    statement: Lại quá gần làm bọ cảnh giác, kể cả khi đi chậm
    category: calculation
    applies_to: WildBeetle.alertLevel
    trigger: 10 lần mỗi giây
    logic: NẾU cách dưới 4 đơn vị THÌ tăng 0,5 mỗi giây; cộng vào phần của BR2.1, nên tổng tối đa là 1,5 mỗi giây
    violation: Không có
    source: FR2.4
  - id: BR2.3
    statement: Không bị làm phiền thì bọ bình tĩnh lại
    category: calculation
    applies_to: WildBeetle.alertLevel
    trigger: 10 lần mỗi giây
    logic: NẾU cả BR2.1 và BR2.2 đều không xảy ra THÌ giảm 0,15 mỗi giây, không dưới 0
    violation: Không có
    source: FR2.4
  - id: BR2.4
    statement: Cảnh giác đầy thì bọ bay mất kèm đúng một lý do
    category: policy
    applies_to: WildBeetle
    trigger: alertLevel đạt 1
    logic: Đầy do trượt thì misses; còn lại NẾU lúc đó tốc độ trên 9 THÌ fast, kể cả khi cũng đang quá gần, vì đi chậm lại là việc cần học trước; không thì near
    violation: Không có
    source: FR2.4
  - id: BR2.5
    statement: Vị trí và tốc độ do server đo
    category: constraint
    applies_to: WildBeetle.alertLevel
    trigger: Nhịp kiểm tra
    logic: Tốc độ là quãng đường đi ngang trong 0,5 giây gần nhất chia cho thời gian đó; khoảng cách là đường thẳng trong không gian từ HumanoidRootPart tới chỗ của bọ, dùng cho mọi mức 30, 12, 10 và 4; không nhận số nào từ máy người chơi
    violation: Không có
    source: NFR3
  - id: BR2.6
    statement: Người chơi luôn có cách đi chậm
    category: policy
    applies_to: Di chuyển
    trigger: Bấm nút Rón rén, phím Ctrl trái, hoặc nút L3 của tay cầm
    logic: Đổi qua lại giữa tốc độ thường 16 và rón rén 7; đẩy nhẹ cần trên điện thoại cũng đi chậm
    violation: Không có
    source: FR2.4, AC2.2.2
  - id: BR3.1
    statement: Trong tầm 10 đơn vị thì thanh canh giờ chạy
    category: policy
    applies_to: WildBeetle.barStartedAt
    trigger: Nhịp kiểm tra
    logic: Vào tầm thì ghi giờ bắt đầu và gửi đi; ra quá 12 đơn vị thì xoá
    violation: Không có
    source: FR2.5
  - id: BR3.2
    statement: Vị trí vạch chỉ phụ thuộc vào giờ bắt đầu
    category: calculation
    applies_to: WildBeetle.barStartedAt
    trigger: Vẽ vạch, chấm kết quả
    logic: Vạch chạy qua lại đều, mỗi chiều 1,5 giây, bắt đầu từ đầu trái
    violation: Không có
    source: FR2.5, NFR3
  - id: BR3.3
    statement: Bậc càng hiếm vùng trúng càng hẹp; vợt làm rộng thêm tối đa 15%
    category: calculation
    applies_to: RarityTier.hitZoneWidth
    trigger: Vẽ vùng trúng, chấm kết quả
    logic: "Độ rộng 30, 24, 18, 13, 9% chiều dài thanh, nhân (1 + phần thêm của vợt); tâm vùng ở 65% thanh; vợt gỗ 0, vợt tre 5, vợt sắt 10, vợt bạc 15%"
    violation: Không có
    source: FR2.5, FR4.6
  - id: BR3.4
    statement: Server tự chấm, có bù độ trễ trong giới hạn
    category: validation
    applies_to: WildBeetle
    trigger: Nhận catch.swing
    logic: "Giờ chấm = giờ server trừ nửa độ trễ đi về do server đo, bù tối đa 0,2 giây, không sớm hơn giờ bắt đầu; độ trễ đọc từ Player:GetNetworkPing; trúng khi vạch nằm trong vùng đã nới thêm 0,05 giây đường chạy ở mỗi mép"
    violation: Không có
    source: FR2.5, NFR3, ADR-005
  - id: BR3.5
    statement: Thứ tự kiểm tra một lần vung vợt
    category: validation
    applies_to: WildBeetle
    trigger: Nhận catch.swing
    logic: hồ sơ sẵn sàng, rồi bọ là của người gửi, rồi trong tầm 12 đơn vị và thanh đang chạy, rồi túi còn chỗ, rồi mới chấm
    violation: notReady, notFound, tooFar, bagFull; không lần nào trong số này tính là trượt
    source: NFR3, FR2.7
  - id: BR3.6
    statement: Trượt làm bọ cảnh giác thêm; trượt lần thứ ba thì bọ bay
    category: policy
    applies_to: WildBeetle.missCount
    trigger: Vung trượt
    logic: missCount tăng 1, alertLevel tăng 0,25; NẾU missCount là 3 hoặc alertLevel đạt 1 THÌ bọ bay với lý do misses
    violation: Không có
    source: FR2.5
  - id: BR4.1
    statement: Túi chứa tối đa 30 con, hoặc 80 khi có vé thêm chỗ; bọ trên kệ không tính
    category: constraint
    applies_to: Beetle
    trigger: Thêm bọ
    logic: NẾU số bọ có shelf trống đã bằng sức chứa THÌ bagFull
    violation: Từ chối, không đổi gì; bọ hoang ở nguyên chỗ
    source: FR2.7
  - id: BR4.2
    statement: Bọ bắt được có mã riêng không bao giờ dùng lại
    category: constraint
    applies_to: Beetle
    trigger: Thêm bọ
    logic: "Mã là chữ b cộng nextBeetleNumber, rồi tăng số đó thêm 1; con mới ở cấp 1, kinh nghiệm 0, trong túi"
    violation: Loài không có trong danh mục thì notFound
    source: FR4.1
  - id: BR4.3
    statement: Một con bọ hoang chỉ bắt được một lần
    category: constraint
    applies_to: WildBeetle
    trigger: Vung trúng
    logic: Thêm bọ vào hồ sơ và xoá bọ hoang trong cùng một nhịp, không chờ đợi ở giữa; CHỈ xoá khi thêm bọ thành công, không thành công thì bọ hoang ở nguyên và không tính trượt
    violation: Yêu cầu thứ hai nhận notFound
    source: FR2.7, NFR3
  - id: BR5.1
    statement: Màn hình bắt bọ nói rõ bậc, mức cảnh giác và kết quả bằng chữ
    category: policy
    applies_to: M2, M3
    trigger: Tới gần bọ, có kết quả
    logic: Hiện tên bậc và số sao khi vào tầm nhận biết; lý do bay hiện 2 giây
    violation: Không có
    source: FR2.6, AC2.2.3, AC2.3.1
  - id: BR5.2
    statement: Túi đầy được báo trước khi vung vợt
    category: policy
    applies_to: M1, M2
    trigger: Túi đầy
    logic: Ô túi đổi thành "Đầy 30/30"; nút Vung vợt tắt và ghi lý do
    violation: Không có
    source: FR2.7
  - id: BR5.3
    statement: Túi xem được và sắp được theo bậc hoặc cấp
    category: policy
    applies_to: M4
    trigger: Mở túi
    logic: Mỗi ô có tên, bậc, sao, cấp; túi trống thì hiện nút Chỉ đường vào rừng
    violation: Không có
    source: FR2.7, AC2.4.4, AC2.4.5
```

| Nhóm | Nội dung |
|---|---|
| BR1 | Loài, tỉ lệ, bọ riêng từng người |
| BR2 | Cảnh giác và đi chậm |
| BR3 | Thanh canh giờ và chấm kết quả |
| BR4 | Túi và bọ bắt được |
| BR5 | Màn hình |
