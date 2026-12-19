# Feasibility Assessment

Dựa trên `intent-statement.md` (mục tiêu: phát hành công khai game Roblox bắt/nuôi/đấu bọ cánh cứng, có doanh thu Robux, phạm vi mvp) và các câu trả lời đã xác nhận ở `feasibility-questions.md`.

## Tính khả thi kỹ thuật

- **Nền tảng và công cụ đã chọn phù hợp với quy mô dự án.** Luau/Roblox Studio, đồng bộ code bằng Rojo (7.8.0, pin qua `rokit.toml`), kiểm thử logic thuần ngoài Studio bằng Lune — đây là bộ công cụ phổ biến cho dự án Roblox một người, không cần hạ tầng ngoài Roblox.
- **Người phát triển đã có kinh nghiệm Luau/Roblox Studio nhưng lần đầu dùng Rojo** để đồng bộ code vào Studio. Đây là một đường học tập (learning curve) nhưng không phải rủi ro chặn dự án, vì Phần việc 1 (khung dự án và lưu dữ liệu) trong `docs/y-tuong-game.md` đã đóng vai trò làm quen với quy trình này trước khi vào các phần phức tạp hơn.
- **Lưu dữ liệu bằng ProfileStore** (chưa có trong dự án, sẽ chép vào `src/server/vendor/` ở Phần việc 1) giải quyết đúng rủi ro mất/nhân đôi dữ liệu người chơi nhờ khoá phiên — phù hợp với yêu cầu "vào ra vẫn còn dữ liệu" của Phần việc 1.
- **Server quyết định mọi thứ** (bắt bọ, kết quả trận, xu, giao dịch) là hướng kỹ thuật đúng cho một game có giao dịch Robux: giảm rủi ro gian lận từ client, dù đòi hỏi viết thêm việc kiểm tra ở server (khoảng cách, tốc độ gửi, quyền sở hữu).
- **Không có hệ thống/dịch vụ bên ngoài Roblox cần tích hợp**, nên không phát sinh rủi ro tích hợp bên thứ ba.

Kết luận: dự án khả thi về mặt kỹ thuật với bộ công cụ và kiến trúc đã chọn; rủi ro kỹ thuật chính nằm ở chất lượng mô hình 3D tự động sinh và ở việc kiểm tra chống gian lận cho cơ chế bắt/đấu theo thời gian thực, không nằm ở nền tảng công nghệ.

## Phân tích rủi ro

| Rủi ro | Mức độ | Ghi chú |
|---|---|---|
| Mô hình bọ 3D tạo tự động qua công cụ Studio có thể không đủ đẹp | Trung bình | Đã được chính tài liệu thiết kế nêu; giảm thiểu bằng cách duyệt 1 mô hình ngay sau Phần việc 1 trước khi tạo 11 loài còn lại |
| Lần đầu dùng Rojo để đồng bộ code | Thấp–Trung bình | Không chặn dự án; Phần việc 1 vừa là bước làm quen quy trình |
| Kiểm tra chống gian lận cho cơ chế bắt (bấm đúng lúc) và đấu theo lượt | Trung bình | Server phải tự tính vị trí thanh cảnh giác và xác nhận thời điểm bấm, không tin dữ liệu từ client |
| Không có mốc thời gian cố định | Thấp | Là lựa chọn có chủ đích của người phát triển (dự án một người, làm theo thời gian rảnh), không phải rủi ro ngoài kiểm soát |

## Assumptions & Open Questions

None.
