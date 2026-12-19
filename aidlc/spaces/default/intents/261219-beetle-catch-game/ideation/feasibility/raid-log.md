# RAID Log (Risks, Assumptions, Issues, Dependencies)

Dựa trên `intent-statement.md` và các câu trả lời đã xác nhận ở `feasibility-questions.md`.

## Risks (Rủi ro)

| # | Rủi ro | Tác động nếu xảy ra | Giảm thiểu |
|---|---|---|---|
| R1 | Mô hình bọ 3D tạo tự động qua công cụ Studio không đủ đẹp | Trải nghiệm hình ảnh kém, cần làm lại nhiều mô hình | Duyệt 1 mô hình ngay sau Phần việc 1; nếu không đạt thì đổi nguồn tạo mô hình trước khi làm 11 loài còn lại |
| R2 | Cơ chế bắt bọ (bấm đúng lúc) và đấu theo lượt bị khai thác nếu server không kiểm tra chặt | Người chơi gian lận, ảnh hưởng công bằng và uy tín game có doanh thu | Server tự tính vị trí thanh cảnh giác, xác nhận thời điểm bấm, kiểm tra khoảng cách/tốc độ gửi/quyền sở hữu như đã chốt trong thiết kế |
| R3 | Lần đầu dùng Rojo có thể làm chậm tiến độ Phần việc 1 | Trễ tiến độ phần khung dự án | Không phải rủi ro chặn dự án vì không có mốc thời gian cố định; Phần việc 1 vốn đã đóng vai trò làm quen quy trình |

## Assumptions (Giả định)

| # | Giả định | Nguồn |
|---|---|---|
| A1 | Người phát triển tiếp tục là người quyết định duy nhất về phạm vi và ưu tiên trong suốt dự án | Câu trả lời Q4 ở giai đoạn Intent Capture |
| A2 | API `ArePaidRandomItemsRestricted` của Roblox hoạt động đúng như tài liệu mô tả tại thời điểm phát hành | `docs/y-tuong-game.md` |
| A3 | Công cụ tạo mô hình có sẵn trong Roblox Studio (qua kết nối MCP) vẫn khả dụng trong suốt quá trình làm 12 loài bọ | Quyết định đã chốt trước khi bắt đầu quy trình (xem `project.md`) |

## Issues (Vấn đề đang mở)

Không có vấn đề nào đang mở tại thời điểm đánh giá này — không có rào cản công cụ hay quyền truy cập theo câu trả lời đã xác nhận.

## Dependencies (Phụ thuộc)

| # | Phụ thuộc | Ghi chú |
|---|---|---|
| D1 | Toolchain Rojo 7.8.0 / Lune 0.11.2, pin qua `rokit.toml` | Cần cài đặt đúng phiên bản trước khi đồng bộ code |
| D2 | Thư viện ProfileStore (chưa có trong dự án, sẽ chép vào `src/server/vendor/` ở Phần việc 1) | Nền tảng lưu dữ liệu người chơi, khoá phiên |
| D3 | Kết nối Studio MCP | Dùng để tạo mô hình bọ và tự động chơi thử/chụp màn hình trong Studio |
| D4 | `docs/y-tuong-game.md` | Nguồn thiết kế đã chốt, đầu vào cho toàn bộ quy trình AI-DLC |

## Assumptions & Open Questions

None.
