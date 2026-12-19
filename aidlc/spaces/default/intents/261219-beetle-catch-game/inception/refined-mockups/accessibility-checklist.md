# Accessibility Checklist

Theo NFR10 và US6.8 trong `requirements.md` và `stories.md`, cộng độ tương phản theo WCAG 2.1 mức AA. WCAG viết cho trang web, nên chỉ lấy các mục áp dụng được cho game Roblox.

Ô trống nghĩa là chưa kiểm tra; đánh dấu khi thử trong Studio hoặc trên điện thoại.

## Nhìn

| # | Điều kiện | Cách kiểm tra | Màn hình |
|---|---|---|---|
| [ ] A1 | Chữ có tương phản từ 4,5; thanh và viền từ 3 | Tính từ mã màu ở `design-system-mapping.md` | Tất cả |
| [ ] A2 | Bậc hiếm nhận ra được khi không có màu | Chụp màn hình, đổi sang đen trắng | M2, M3, M4, M7, M11, M15 |
| [ ] A3 | Máu, sức, cảnh giác, kinh nghiệm luôn kèm số | Nhìn từng thanh | M2, M5, M12 |
| [ ] A4 | Vùng trúng khác phần còn lại bằng viền và vạch chéo | Chụp, đổi sang đen trắng | M2 |
| [ ] A5 | Không gì nhấp nháy quá 3 lần mỗi giây | Quay màn hình lúc còn 3 giây và lúc ra chiêu | M2, M12 |
| [ ] A6 | Chữ không tràn hoặc bị cắt ở cả hai ngôn ngữ | Mở từng màn hình bằng tiếng Việt và tiếng Anh | Tất cả |
| [ ] A7 | Chữ quan trọng từ cỡ 18 trở lên | So với bảng cỡ chữ | Tất cả |

## Thao tác

| # | Điều kiện | Cách kiểm tra | Màn hình |
|---|---|---|---|
| [ ] B1 | Nút từ 44x44 điểm, cách nhau từ 8 điểm | Đo trong Studio ở cỡ màn hình điện thoại nhỏ nhất | Tất cả |
| [ ] B2 | Không nút nào đè lên cần di chuyển và nút nhảy | Thử trên điện thoại | M1, M2 |
| [ ] B3 | Trên máy tính làm được mọi việc bằng bàn phím và chuột | Chơi một vòng: bắt, đặt kệ, cho ăn, đấu, mở cửa hàng | Tất cả |
| [ ] B4 | Phím 1 tới 4 chọn đúng chiêu | Đấu thử | M12 |
| [ ] B5 | Việc không lấy lại được luôn có hỏi lại | Thả bọ, thoát trận | M6, M12 |

## Hiểu

| # | Điều kiện | Cách kiểm tra | Màn hình |
|---|---|---|---|
| [ ] C1 | Nút tắt luôn ghi lý do | Thử thiếu xu, túi đầy, thiếu sức, đang đấu | M2, M4, M5, M7, M8, M12 |
| [ ] C2 | Lỗi nói rõ chuyện gì và làm gì tiếp | Giả lập lỗi tải và lỗi thanh toán | M14, M16 |
| [ ] C3 | Tắt tiếng vẫn biết mọi kết quả | Chơi một vòng khi tắt tiếng | M2, M5, M12, M13 |
| [ ] C4 | Bật giảm chuyển động thì không còn hiệu ứng trượt và nảy | Bật trong cài đặt Roblox | Tất cả |

## Giới hạn đã biết

- **Hai việc có giới hạn thời gian** là bấm đúng lúc và lượt 8 giây. Đây là luật chơi đã chốt, nên không có cách kéo dài. Trong trận, hết giờ tính là Thủ chứ không thua ngay.
- **Trình đọc màn hình:** chưa đặt mục tiêu hỗ trợ ở bản đầu.
- **Tay cầm console:** ngoài phạm vi.
