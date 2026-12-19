# Constraint Register

Dựa trên `intent-statement.md` và các câu trả lời đã xác nhận ở `feasibility-questions.md`.

## Ràng buộc kỹ thuật

| Ràng buộc | Chi tiết |
|---|---|
| Toolchain cố định | Rojo 7.8.0 và Lune 0.11.2, pin qua `rokit.toml`; không tự ý nâng cấp phiên bản ngoài kế hoạch |
| Lưu trữ dữ liệu | Bắt buộc dùng ProfileStore (chưa có trong dự án, thêm ở Phần việc 1) để khoá phiên, tránh mất/nhân đôi bọ hoặc xu |
| Thẩm quyền server | Mọi quyết định (bọ xuất hiện, bắt trúng/trượt, kết quả trận, giao dịch) phải được server tính và xác nhận; client chỉ gửi ý định |
| Không có dịch vụ bên ngoài Roblox | Chỉ dùng DataStoreService (qua ProfileStore) và MarketplaceService; không tích hợp hệ thống ngoài Roblox |
| Hiệu năng trên di động | Phần việc 6 yêu cầu game chạy tốt trên điện thoại — ràng buộc hiệu năng cần theo dõi xuyên suốt, không chỉ ở cuối dự án |

## Ràng buộc tổ chức

| Ràng buộc | Chi tiết |
|---|---|
| Một người phát triển | Không có nhóm; người phát triển vừa là người quyết định phạm vi/ưu tiên duy nhất, vừa là người thực hiện |
| Không có mốc thời gian cố định | Tiến độ theo thời gian rảnh của người phát triển, không có deadline bên ngoài áp đặt |
| Kỹ năng Rojo còn mới | Người phát triển đã quen Luau/Roblox Studio nhưng lần đầu dùng quy trình đồng bộ Rojo |
| Không có rào cản công cụ/quyền truy cập hiện tại | Đã có đủ công cụ và quyền cần thiết tại thời điểm đánh giá này |

## Ràng buộc quy định/tuân thủ

| Ràng buộc | Chi tiết |
|---|---|
| Cấm cơ chế cá cược trong PvP | Đấu bọ giữa người chơi không được cược bọ hay vật phẩm vĩnh viễn, theo chính sách Roblox |
| Công bố tỉ lệ vật phẩm ngẫu nhiên trả phí | Phải hiện bảng tỉ lệ trước khi mua và khi đang dùng "mật may mắn"; phải ẩn tính năng này nếu `ArePaidRandomItemsRestricted` trả về true hoặc không kiểm tra được |
| Không có yêu cầu tuân thủ nào khác được biết thêm | Tại thời điểm đánh giá này, không có yêu cầu quy định nào khác được xác định ngoài hai điểm trên |

## Assumptions & Open Questions

None.
