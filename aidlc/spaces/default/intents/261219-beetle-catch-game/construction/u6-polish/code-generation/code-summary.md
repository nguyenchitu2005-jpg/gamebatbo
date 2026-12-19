# Code Summary: u6-polish

Bước 1 tới 6 của kế hoạch đã xong. **Bước 7 (thử trong Studio) chưa chạy** vì không có Studio nào kết nối. 12 mô hình bọ, đo trên điện thoại và việc làm đẹp được để lại như kế hoạch.

## File đã tạo hoặc đổi

| Nơi | Tạo mới | Sửa |
|---|---|---|
| `src/shared` | | `BeetleData`, `ProfileRules`, `Requests`, `Strings` |
| `src/server` | | `PlayerData`, `Telemetry`, `Main.server`, `Duels` |
| `src/client` | `Hints`, `Sounds` | `CatchUI`, `DuelUI`, `FeedUI`, `HomeWorld`, `ShopUI`, `Main.client` |
| `tests` | | 4 file kiểm thử tương ứng |
| `place` | | `gamebatbo.rbxl`: chép code mới, 38 script |

Không thêm trường nào vào hồ sơ đã lưu.

## Kết quả kiểm tra

213 bài đạt, 0 hỏng; `src/shared` 100% số dòng; `stylua`, `selene`, `rojo sourcemap` qua.

## Khác với thiết kế hoặc kế hoạch

- Thêm `ProfileRules.reachedSteps` để luật nhận biết bước đầu kiểm thử được.
- Dòng khắc chế chiêu ở màn chọn bọ giờ là gợi ý `duel`, hiện một lần.
- Âm thanh dùng `AudioPlayer` theo API mới của Roblox.
- Gợi ý `shop` chỉ hiện ở cửa hàng Robux.
- Câu gợi ý `forest` giữ nguyên văn đã duyệt "Đi theo mũi tên vào rừng", nhưng lúc hiện thì không có mũi tên. Chờ chủ dự án quyết đổi câu hay đổi lúc hiện.
- Người chơi đã có sẵn dữ liệu được ghi các bước đã đạt ở lần vào đầu tiên sau bản này.

## Chưa chạy

Toàn bộ danh sách thử trong Studio: sáu gợi ý, mười tiếng và nút tắt, sự kiện thống kê. Kiểu `--!strict` chưa kiểm vì máy không có công cụ.

## Sau lượt xem lại code

Đạt, không có lỗi logic. Cần thử trong Studio: mười tiếng có nạp được không (nếu không thì im lặng, code không báo). Để lại: người thoát trong nửa giây sau khi đạt một bước thì bước được ghi ở lần vào sau.
