# Integration Test Instructions

Các chỗ nối giữa server, máy người chơi và dịch vụ Roblox chỉ thử được trong Studio. Danh sách từng phần nằm trong `unit-test-instructions.md` và `code-summary.md` của phần đó.

## Chuẩn bị

1. Mở `place/gamebatbo.rbxl` bằng Studio.
2. Tạo game thử riêng tư và bật quyền API cho Studio để thử lưu dữ liệu thật.
3. Phần đấu cần hai người chơi (Test, 2 người).
4. Đặt số người tối đa của game là 12.

## Kịch bản xuyên phần

1. Người mới: vào game, được cấp nhà, thấy gợi ý, vào rừng, rón rén, bắt một con.
2. Về nhà, đặt bọ lên kệ, chờ xu, cho ăn lên cấp, mua vợt.
3. Hai người mời đấu, đấu trọn trận, nhận thưởng; một người thoát giữa trận khác.
4. Thoát rồi vào lại: bọ, xu, đồ và vé còn nguyên.
5. Gửi yêu cầu gian lận: server từ chối, dữ liệu không đổi.
6. Cửa hàng Robux khi chưa có mã: mọi món ghi "Chưa mở bán".
7. Nghe đủ mười tiếng; tắt tiếng.

Đạt khi cả bảy kịch bản chạy đúng và Output không có lỗi.
