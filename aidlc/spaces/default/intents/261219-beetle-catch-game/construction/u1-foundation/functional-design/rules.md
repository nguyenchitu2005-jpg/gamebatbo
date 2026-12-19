# Rules: u1-foundation

Luật của phần việc U1, theo `requirements.md`, `stories.md`, `components.md`, `contract-summary.md` và `unit-of-work.md`.

```yaml
rules:
  - id: BR1.1
    statement: Mỗi hồ sơ chỉ mở ở một server tại một thời điểm
    category: constraint
    applies_to: PlayerProfile
    trigger: Người chơi vào server
    logic: NẾU hồ sơ đang mở ở server khác THÌ chờ server đó nhả rồi mới mở
    violation: Không mở; chờ tối đa 30 giây rồi báo lỗi tải
    source: FR1.3
  - id: BR1.2
    statement: Chưa mở được hồ sơ thì không làm được gì và không ghi gì
    category: constraint
    applies_to: PlayerProfile
    trigger: Mọi thao tác cần hồ sơ
    logic: NẾU hồ sơ chưa mở THÌ từ chối với notReady; KHÔNG tạo hồ sơ trống thay thế
    violation: Trả về notReady, hiện màn hình M16
    source: FR1.2
  - id: BR1.3
    statement: Hồ sơ cũ được nâng lên bằng cách thêm trường còn thiếu
    category: policy
    applies_to: PlayerProfile
    trigger: Mở hồ sơ
    logic: NẾU thiếu trường THÌ thêm giá trị mặc định; GIỮ mọi giá trị đã có và mọi trường lạ; NẾU schemaVersion nhỏ hơn bản đang chạy THÌ nâng lên, lớn hơn thì giữ nguyên
    violation: Không có
    source: NFR7
  - id: BR1.4
    statement: Hồ sơ được lưu khi rời game và định kỳ
    category: policy
    applies_to: PlayerProfile
    trigger: Rời game, server đóng, hoặc tối đa mỗi 5 phút
    logic: Chạy hết các việc đã đăng ký cho lúc rời, các việc này vẫn sửa được hồ sơ; rồi khoá mọi đường sửa, lưu và nhả khoá
    violation: Lưu lỗi thì thử lại với khoảng chờ tăng dần tới khi được hoặc server hết thời gian đóng; ghi nhật ký
    source: FR1.1, NFR6
  - id: BR1.7
    statement: Mỗi người chơi chỉ có một lần tải còn hiệu lực
    category: constraint
    applies_to: PlayerProfile
    trigger: Tải quá 30 giây, bấm Thử lại, hoặc rời game khi đang tải
    logic: Huỷ lần tải cũ trước khi bắt đầu lần mới; NẾU kết quả của lần đã huỷ tới muộn THÌ nhả khoá ngay và bỏ kết quả
    violation: Không có
    source: FR1.2, FR1.3
  - id: BR1.5
    statement: Mất khoá hồ sơ giữa chừng thì phải rời game
    category: constraint
    applies_to: PlayerProfile
    trigger: Server khác giành được khoá
    logic: NẾU phiên kết thúc mà người chơi còn ở lại THÌ đưa họ ra khỏi server
    violation: Lời báo khi bị đưa ra nói rõ lý do và mời vào lại
    source: FR1.3
  - id: BR1.6
    statement: Thao tác chờ lưu chỉ thành công khi thay đổi đã nằm trong bản đã lưu
    category: constraint
    applies_to: PlayerProfile
    trigger: Gọi updateAndSave
    logic: Đổi, yêu cầu lưu ngay, chờ báo lưu xong; NẾU quá 30 giây hoặc hồ sơ đóng THÌ saveFailed
    violation: Trả về saveFailed; thay đổi vẫn ở hồ sơ đang mở
    source: FR8.7
  - id: BR2.1
    statement: Xu luôn là số nguyên không âm
    category: constraint
    applies_to: PlayerProfile.coins
    trigger: Cộng hoặc trừ xu
    logic: NẾU lượng không phải số nguyên dương hữu hạn THÌ badRequest; NẾU trừ nhiều hơn số đang có THÌ notEnoughCoins; NẾU cộng làm vượt 1.000.000.000 THÌ dừng ở đúng mức đó
    violation: Từ chối, không đổi gì
    source: FR4.5
  - id: BR2.2
    statement: Thao tác bị từ chối thì hồ sơ giống hệt trước đó
    category: constraint
    applies_to: PlayerProfile
    trigger: Mọi hàm sửa hồ sơ
    logic: Kiểm tra hết rồi mới sửa
    violation: Là lỗi lập trình; kiểm thử chung phải bắt được
    source: FR4.5, NFR3
  - id: BR2.3
    statement: Máy người chơi chỉ nhận phần hồ sơ cần để hiện
    category: policy
    applies_to: ClientProfile
    trigger: Gửi hồ sơ
    logic: Tạo bản sao chỉ gồm các trường của ClientProfile; gửi tối đa 2 lần mỗi giây và luôn gửi bản cuối
    violation: Không có
    source: NFR3
  - id: BR3.1
    statement: Chỉ nhận loại yêu cầu đã đăng ký và đúng kiểu
    category: validation
    applies_to: RequestRule
    trigger: Nhận yêu cầu
    logic: NẾU tên lạ, thiếu trường, sai kiểu, thừa trường, chữ dài quá 100 ký tự, hoặc số không hữu hạn THÌ badRequest
    violation: Từ chối trước khi tới phần xử lý, ghi nhật ký
    source: NFR3
  - id: BR3.2
    statement: Mỗi người chỉ gửi được một số lượng yêu cầu nhất định mỗi giây
    category: constraint
    applies_to: RequestRule
    trigger: Nhận yêu cầu
    logic: Kiểm tra mức chung 30 yêu cầu mỗi giây cho mỗi người TRƯỚC khi xem tên yêu cầu; rồi mới tới mức riêng từng loại; đếm trong cửa sổ 1 giây
    violation: Trả lời tooFast và không xử lý; nhật ký gộp tối đa một dòng mỗi phút cho mỗi người; người khác không bị ảnh hưởng
    source: NFR4
  - id: BR3.3
    statement: Người gửi do Roblox xác định
    category: authorization
    applies_to: RequestRule
    trigger: Nhận yêu cầu
    logic: Không bao giờ đọc mã người gửi từ nội dung
    violation: Trường thừa làm yêu cầu bị từ chối theo BR3.1
    source: NFR3
  - id: BR3.4
    statement: Lỗi trong một phần xử lý không làm hỏng server
    category: policy
    applies_to: RequestRule
    trigger: Phần xử lý gặp lỗi
    logic: Bắt lỗi, ghi nhật ký, trả về serverError
    violation: Không có
    source: NFR8
  - id: BR4.1
    statement: Ngôn ngữ chọn theo tài khoản
    category: policy
    applies_to: TextEntry
    trigger: Hiện chữ
    logic: NẾU mã ngôn ngữ bắt đầu bằng "vi" THÌ tiếng Việt, còn lại tiếng Anh
    violation: Không có
    source: FR9.2
  - id: BR4.2
    statement: Mọi câu có đủ hai bản với cùng chỗ trống
    category: validation
    applies_to: TextEntry
    trigger: Chạy kiểm thử
    logic: NẾU thiếu bản, bản rỗng, hoặc khác tập chỗ trống THÌ kiểm thử hỏng và nêu khoá
    violation: Kiểm thử hỏng; lúc chạy thì hiện tên khoá
    source: FR9.2
  - id: BR5.1
    statement: Nhật ký không có thông tin cá nhân và không làm hỏng game
    category: policy
    applies_to: Telemetry
    trigger: Ghi lỗi
    logic: Chỉ ghi loại lỗi, nơi xảy ra và nội dung lỗi; bỏ mã và tên người chơi; ghi thất bại thì bỏ qua
    violation: Không có
    source: NFR8
  - id: BR6.1
    statement: Nút thử cộng đúng 1 xu, do server quyết định
    category: calculation
    applies_to: PlayerProfile.coins
    trigger: Yêu cầu test.add
    logic: Server cộng 1 bằng cùng hàm cộng xu; nội dung yêu cầu phải trống
    violation: Từ chối theo BR3.1
    source: FR1.1
  - id: BR7.1
    statement: Một lệnh chạy mọi kiểm thử luật và báo hỏng rõ ràng
    category: policy
    applies_to: Bộ kiểm thử
    trigger: Chạy kiểm thử
    logic: Có bài hỏng THÌ lệnh kết thúc với mã lỗi và in tên bài
    violation: Không có
    source: NFR9
  - id: BR7.2
    statement: Ít nhất 80% số dòng của src/shared được kiểm thử chạy qua
    category: constraint
    applies_to: Bộ kiểm thử
    trigger: Đo độ phủ
    logic: Tính trên mọi file của src/shared, kể cả file không bài nào dùng
    violation: Lệnh đo kết thúc với mã lỗi
    source: NFR9
  - id: BR8.1
    statement: Màn hình chỉ đổi số liệu theo hồ sơ server gửi
    category: policy
    applies_to: Interface
    trigger: Nhận profile.changed
    logic: Không tự cộng trước khi có trả lời
    violation: Không có
    source: NFR3
  - id: BR8.2
    statement: Nút đang chờ thì không bấm lại được
    category: constraint
    applies_to: Interface
    trigger: Bấm nút gửi yêu cầu
    logic: Tắt nút tới khi có trả lời; quá 5 giây thì lấy lại hồ sơ rồi bật nút
    violation: Không có
    source: FR4.5
```

| Nhóm | Nội dung |
|---|---|
| BR1 | Mở, nâng cấp, lưu và khoá hồ sơ |
| BR2 | Xu và cách sửa hồ sơ |
| BR3 | Cổng nhận yêu cầu |
| BR4 | Chữ hai ngôn ngữ |
| BR5 | Nhật ký lỗi |
| BR6 | Nút thử |
| BR7 | Kiểm thử và độ phủ |
| BR8 | Giao diện chung |
