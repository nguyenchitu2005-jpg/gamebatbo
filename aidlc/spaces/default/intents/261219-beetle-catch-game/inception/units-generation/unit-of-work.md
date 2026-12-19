# Unit of Work

Sáu phần việc của bản đầu, theo `components.md`, `decisions.md`, `requirements.md`, `stories.md`, `mockups.md` và `interaction-spec.md`. Chúng trùng với 6 phần trong `docs/y-tuong-game.md`, nên mỗi phần được duyệt là một commit.

| Unit ID | Directory | Tên | Kind | Độ lớn | Cách đưa lên |
|---|---|---|---|---|---|
| U1 | u1-foundation | Khung dự án và lưu dữ liệu | service | L | Nhúng trong cùng một game |
| U2 | u2-forest | Rừng và bắt bọ | service | L | Nhúng trong cùng một game |
| U3 | u3-homes | Nhà, trưng bày và nuôi | service | XL | Nhúng trong cùng một game |
| U4 | u4-duels | Đấu bọ | service | L | Nhúng trong cùng một game |
| U5 | u5-shop | Cửa hàng Robux | service | M | Nhúng trong cùng một game |
| U6 | u6-polish | Hoàn thiện | ui | L | Nhúng trong cùng một game |

Cả sáu phần nằm trong một game Roblox và đăng cùng lúc. "Service" ở đây là một lát chạy được của game, gồm luật, server và màn hình; không phần nào chạy tách riêng.

## U1: u1-foundation

**Mục đích:** chứng minh mọi mảnh ghép nối được với nhau, từ máy người chơi tới nơi lưu dữ liệu.

**Làm ra:**
- Khung dự án: `default.project.json`, thư mục `src/`, `tests/`, `place/gamebatbo.rbxl`, StyLua và selene ghim trong `rokit.toml`, quy tắc LF và `binary` trong `.gitattributes`.
- Network, Gateway, PlayerData, Telemetry (phần ghi lỗi), Strings.
- ProfileRules bản đầu: hồ sơ mặc định, nâng cấp hồ sơ cũ, giữ trường lạ, cộng trừ xu.
- BeetleData bản đầu: chỉ các con số mà hồ sơ cần.
- Interface bản đầu: khung HUD (M1) với khung bảng nhỏ `[=]`, bảng nổi, nút, khung hỏi lại, thanh, và màn hình không tải được dữ liệu (M16).
- Một nút thử: máy người chơi gửi ý định, server gọi luật trong `src/shared`, cộng một giá trị và lưu lại. U2 gỡ nút này; đây là ngoại lệ có chủ ý của quy tắc giữ nguyên phần đã duyệt. Nút này cộng thẳng vào xu, nên không để lại trường thừa nào trong hồ sơ.
- ProfileStore chép vào `src/server/vendor/`.

**Phải trả lời được trước khi xin duyệt:**
- Công cụ đo độ phủ của Luau có dùng được không.
- ProfileStore có lưu ngay và báo lúc lưu xong không, kể cả khi người chơi rời server.
- Kiểu chữ định dùng có đủ dấu tiếng Việt không.

**Cần chủ dự án:** tạo game thử nghiệm riêng tư và bật quyền API cho Studio; tự thử thoát ra, vào lại.

**Ngoài phạm vi:** bọ, rừng, nhà.

## U2: u2-forest

**Mục đích:** bắt được bọ bằng hình tạm, và biết trò bắt bọ có vui không.

**Làm ra:**
- BeetleData đủ 12 loài, 5 bậc, vợt và con số bắt bọ.
- Spawn, Forest, CatchUI.
- ProfileRules thêm: nhận bọ, sức chứa túi.
- Khu rừng trong file bản đồ, bọ bằng hình tạm.
- Màn hình M2, M3 và ô túi trên M1. Nút [Về nhà] ở M1 và M3 bị ẩn cho tới khi U3 xong.
- HomeUI bản đầu, chỉ có phần xem túi của M4. Phần này chưa dùng Progression.
- Mũi tên chỉ đường vào rừng, và nút [Chỉ đường vào rừng] khi túi trống.
- Gỡ nút thử của U1.
- Thành phần giao diện: ô bọ, nhãn bậc, thanh cảnh giác, thanh canh giờ.

**Chốt trước khi viết kiểm thử:** tốc độ và khoảng cách làm bọ cảnh giác, độ rộng vùng trúng, giới hạn bù độ trễ mạng (ADR-005).

**Cần chủ dự án:** chơi thử và ghi nhận "đạt" thì phần này mới đóng.

## U3: u3-homes

**Mục đích:** người khác thấy được bộ sưu tập của bạn, và xu có chỗ để kiếm và tiêu.

**Làm ra:**
- Progression, Homes, phần còn lại của HomeUI.
- Nút [Về nhà] ở M1 và M3, đưa người chơi về nhà mình.
- ProfileRules thêm: kệ, đổi chỗ, cho ăn, thả bọ, mua bằng xu, đặt đồ trang trí.
- PlayerData thêm: nhịp cộng xu từ kệ, trạng thái đang đấu và khoá bọ. U3 kiểm thử khoá này bằng dữ liệu dựng sẵn; U4 là nơi dùng thật.
- 12 nhà trong file bản đồ, mỗi nhà có kệ và 8 chỗ đặt đồ.
- Nút thao tác của M4, và màn hình M5, M6, M7, M8, M17 (món giá xu), M18.

**Chốt trước khi viết kiểm thử:** cấp tối đa, mốc kinh nghiệm, xu từ kệ, giá thức ăn, giá vợt, xu khi thả bọ.

**Ghi chú:** đây là phần lớn nhất. Nếu khi thiết kế chi tiết thấy quá lớn thì làm theo thứ tự kệ, cho ăn, rồi tới mua bằng xu, nhưng vẫn duyệt và commit một lần.

## U4: u4-duels

**Mục đích:** hai người đấu trọn một trận bằng hình tạm, và biết trận đấu có vui không.

**Làm ra:**
- Battle, Duels, DuelUI.
- BeetleData thêm chỉ số loài và sát thương; Progression thêm thưởng và giới hạn 3 trận.
- ProfileRules thêm: ghi và dọn trận có thưởng.
- Màn hình M9 tới M13; đồng hồ lượt và bốn nút chiêu.
- Mục mời đấu trong bảng nhỏ `[=]`, và việc ẩn HUD từ lúc vào trận tới khi đóng kết quả.

**Chốt trước khi viết kiểm thử:** chỉ số từng loài, sát thương, mức thưởng.

**Cần chủ dự án:** chơi thử hai người và ghi nhận "đạt" thì phần này mới đóng.

## U5: u5-shop

**Mục đích:** bán đủ bốn món Robux, trả tiền thì chắc chắn nhận được đúng một lần.

**Làm ra:**
- Shop, ShopUI.
- ProfileRules thêm: áp dụng và dọn hoá đơn, vé, thời gian mật; Progression thêm hệ số x2 và thời gian mật.
- PlayerData thêm: nhịp trừ mật, thao tác đổi rồi chờ lưu xong.
- Màn hình M14, M15, món giá Robux trong M17, đồng hồ mật và nút cửa hàng trên M1.
- Nhãn x2 trên M5 và M13.

**Không bắt đầu khi** câu hỏi về ProfileStore ở U1 chưa có câu trả lời đạt.

**Cần chủ dự án:** tạo món hàng trong game thử nghiệm và chốt giá. Đây là việc liên quan tiền thật nên luôn phải hỏi.

## U6: u6-polish

**Mục đích:** đủ tốt để ra công khai.

**Làm ra:**
- 12 mô hình bọ thay hình tạm, từng con một, chủ dự án duyệt từng con.
- Âm thanh cho mọi kết quả và từng chiêu; mục bật tắt tiếng trong bảng nhỏ `[=]`.
- Sáu gợi ý người mới; gợi ý đầu tiên dùng lại mũi tên của U2.
- Telemetry thêm các bước đầu của người chơi mới.
- Đo và sửa cho đạt mức chạy mượt trên điện thoại, cả khi đủ 12 nhà và 11 nhân vật giả.
- Đánh dấu hết bảng `accessibility-checklist.md` và thử mọi màn hình ở hai ngôn ngữ.

**Ghi chú:** tài liệu thiết kế yêu cầu thử một mô hình bọ ngay sau phần việc 1 để biết công cụ có đủ đẹp không. Đó chỉ là một lần thử, không đưa vào game; kế hoạch triển khai sẽ xếp chỗ cho nó.

**Cần chủ dự án:** duyệt từng mô hình, đo trên điện thoại của mình.

## Áp dụng cho mọi phần

- Luật viết kiểm thử Lune trước; server và màn hình kiểm tra trong Studio theo danh sách.
- Mỗi loại yêu cầu mới từ máy người chơi phải đăng ký ở Gateway và có một lần thử gửi sai.
- Mọi chữ lấy từ Strings, đủ hai ngôn ngữ ngay khi viết.
- Nút từ 44x44 điểm, không thông tin nào chỉ dựa vào màu.
- Chỉ thêm trường vào hồ sơ, không đổi nghĩa trường cũ.
- Một phần đã duyệt thì giữ nguyên; phần sau chỉ thêm vào các file dùng chung.

## Assumptions & Open Questions

- [assumption] Việc phát hành công khai không nằm trong phần nào ở đây; Delivery Planning sẽ xếp sau U6.
- [assumption] Độ lớn chỉ để so các phần với nhau, không phải ước lượng thời gian.
