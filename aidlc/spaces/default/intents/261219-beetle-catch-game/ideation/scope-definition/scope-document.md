# Scope Document

Dựa trên `intent-statement.md` (giai đoạn Intent Capture), `feasibility-assessment.md` và `constraint-register.md` (giai đoạn Feasibility & Constraints), cùng các câu trả lời đã xác nhận ở `scope-definition-questions.md`.

## Trong phạm vi (bản phát hành đầu tiên)

Cả 6 phần việc trong `docs/y-tuong-game.md` đều là must-have cho bản phát hành công khai đầu tiên, theo đúng thứ tự phụ thuộc đã nêu:

1. **Khung dự án & lưu dữ liệu** — vào game, thoát ra, vào lại vẫn còn dữ liệu (ProfileStore)
2. **Rừng & bắt bọ** — bắt được bọ bằng hình tạm; mốc chơi thử đầu tiên
3. **Nhà, trưng bày, cho ăn** — người khác thấy được bộ sưu tập
4. **Đấu bọ** — hai người đấu trọn một trận; mốc chơi thử thứ hai
5. **Cửa hàng Robux** — đủ 4 sản phẩm (thêm kệ/túi, x2 kinh nghiệm, mật may mắn, đồ trang trí), không cộng trùng hoá đơn — **bắt buộc có trước khi phát hành công khai** (Q1)
6. **Hoàn thiện** — cả 5 mục đều must-have (Q2): 12 mô hình bọ đã được người dùng duyệt, âm thanh, hướng dẫn người chơi mới, đo số người ở lại, chạy tốt trên điện thoại

Không có deadline cứng gắn với phần việc nào hay một mốc bên ngoài nào (sự kiện, mùa lễ) (Q3). Thứ tự triển khai giữ nguyên như tài liệu thiết kế (Q4).

## Ngoài phạm vi (bản đầu tiên)

Theo danh sách đã xác nhận đầy đủ ở giai đoạn Intent Capture (Q6) và `docs/y-tuong-game.md`:

- Trao đổi bọ giữa người chơi
- Lai giống bọ
- Xếp hạng theo mùa
- Nhiều khu rừng
- Đấu với máy (PvE) — **ưu tiên làm ngay sau bản phát hành này**, vì lúc mới ra mắt server vắng người, người chơi có thể không tìm được đối thủ để đấu PvP

## Giả định mang sang từ các giai đoạn trước

- Không có mục tiêu giữ chân người chơi bằng con số cụ thể ngay ở bản đầu — chỉ cần đo được và theo dõi xu hướng (từ Intent Capture Q7).
- Người phát triển là người quyết định duy nhất về phạm vi và ưu tiên trong suốt dự án (từ Intent Capture Q4).
- Rủi ro chính đã biết: chất lượng mô hình bọ 3D tự động sinh, và kiểm tra chống gian lận cho cơ chế bắt/đấu theo thời gian thực (từ `feasibility-assessment.md`).

## Assumptions & Open Questions

None.
