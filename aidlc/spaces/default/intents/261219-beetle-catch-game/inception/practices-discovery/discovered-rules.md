# Discovered Rules

Chỉ gồm ràng buộc cứng mà chủ dự án đã nêu trong `docs/y-tuong-game.md` hoặc `project.md`.

## Mandated

- ALWAYS để server quyết định bọ nào xuất hiện, bắt trúng hay không, kết quả trận, xu và giao dịch; máy người chơi chỉ gửi ý định, còn server kiểm tra khoảng cách, tốc độ gửi, quyền sở hữu và tự tính vị trí thanh canh giờ.
- ALWAYS lưu dữ liệu người chơi bằng ProfileStore.
- ALWAYS ghi hoá đơn Robux vào hồ sơ người chơi trước khi xác nhận, để một hoá đơn xử lý hai lần chỉ cộng một lần.
- ALWAYS hiện bảng tỉ lệ của Mật may mắn trước khi mua và khi đang dùng.
- ALWAYS ẩn Mật may mắn nếu `ArePaidRandomItemsRestricted` là true hoặc không kiểm tra được.
- ALWAYS commit một lần và lưu lại file `.rbxl` khi một phần việc được duyệt.
- ALWAYS để chủ dự án duyệt từng mô hình bọ một; con đầu tiên phải được duyệt rồi mới làm các loài còn lại.
- ALWAYS dùng hình tạm cho phần bắt bọ và phần đấu bọ; chỉ làm đẹp sau khi chủ dự án chơi thử và thấy vui.

## Forbidden

- NEVER cho cược bọ hoặc bất kỳ vật phẩm vĩnh viễn nào trong trận đấu giữa người chơi; thắng và thua chỉ khác nhau ở lượng xu và kinh nghiệm.

## Nguồn của từng quy tắc

| Quy tắc | Nguồn |
|---|---|
| Server quyết định | `docs/y-tuong-game.md`, mục "Kỹ thuật"; `project.md`, mục "Tech Stack" |
| ProfileStore | `docs/y-tuong-game.md`, mục "Kỹ thuật"; `project.md`, mục "Tech Stack" |
| Hoá đơn Robux | `docs/y-tuong-game.md`, mục "Kỹ thuật" và "Kiểm tra" |
| Hiện bảng tỉ lệ; ẩn Mật may mắn | `docs/y-tuong-game.md`, mục "Bán Robux" |
| Commit và lưu `.rbxl` | `docs/y-tuong-game.md`, mục "Các phần việc đề xuất" |
| Duyệt từng mô hình bọ | `project.md`, mục "Decided"; `docs/y-tuong-game.md`, phần việc 6 và mục "Rủi ro" |
| Hình tạm trước | `docs/y-tuong-game.md`, mục "Các phần việc đề xuất" |
| Không cược | `docs/y-tuong-game.md`, mục "Đấu bọ"; `project.md`, mục "Decided" |
