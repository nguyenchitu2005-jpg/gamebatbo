# Code Summary: u3-homes

Bước 1 tới 12 của kế hoạch đã xong. **Bước 13 (thử trong Studio) chưa chạy** vì không có Studio nào kết nối, nên chưa có hành vi nào của server hay màn hình được kiểm chứng trên Roblox thật.

## File đã tạo hoặc đổi

| Nơi | Tạo mới | Sửa |
|---|---|---|
| `src/shared` | `Progression` | `BeetleData`, `ProfileRules`, `Requests`, `Strings` |
| `src/server` | `Homes`, `Activity` | `PlayerData`, `Main.server` |
| `src/client` | `Screen`, `HomeWorld`, `FeedUI`, `ShopUI`, `ShelfUI` | `HomeUI`, `CatchUI`, `Main.client` |
| `tests` | `Progression.spec`, `Activity.spec` | `BeetleData.spec`, `ProfileRules.spec`, `Requests.spec`, `Strings.spec` |
| `place` | | `gamebatbo.rbxl`: 12 nhà, 5 hình đồ trang trí tạm |

Không thêm trường nào vào hồ sơ đã lưu.

## Kết quả kiểm tra

| Lệnh | Kết quả |
|---|---|
| `lune run tests` | 160 đạt, 0 hỏng (trước phần này 95) |
| `lune run tools/coverage` | 100% số dòng của `src/shared`, mức tối thiểu 80% |
| `stylua --check src tests tools` | Qua |
| `selene src tests tools` | 0 lỗi, 0 cảnh báo |
| `rojo sourcemap` | Qua |

Luật trong `src/shared` được viết kiểm thử trước và đã hỏng trước khi có code. `Activity` là module thuần ở server, viết cùng lúc với kiểm thử.

Đọc lại file bản đồ sau khi ghi: vật thể cũ còn nguyên, đủ 40 chỗ bọ, 12 nhà không chồng lên nhau hay lên rừng, đi bộ được tới cả 12 nhà, 32 script giống hệt `src`.

## Khác với kế hoạch hoặc thiết kế

- `PlayerData` có thêm hàm `onChanged` mà C2 chưa ghi: Homes cần biết khi hồ sơ đổi để dựng lại nhà.
- Phải đứng ở nhà mình mới được lên kệ, đổi bọ, đổi chỗ và trang trí; cất vào túi và cho ăn làm được ở bất kỳ đâu. Đây chỉ là chặn trên màn hình, server không kiểm tra vị trí vì thiết kế không yêu cầu.
- Cửa hàng đồ xu (M17) mở thành bảng riêng chồng lên M8.
- Bảng tên nhà chỉ ghi tên hiển thị của chủ.
- Bố cục nhà: hai hàng, mỗi hàng 6, ở phía nam, rừng ở phía bắc. Thiết kế chỉ ghi "cạnh rừng".

## Chưa chạy, và lý do

| Việc | Lý do |
|---|---|
| Danh sách thử tay trong Studio, mục 1 tới 11 | Không có Studio kết nối |
| Cấp và dọn nhà, nhịp cộng xu, kệ, cho ăn, thả, mua đồ, xem nhà người khác | Cần Studio |
| Hai người chơi cùng lúc, yêu cầu gian lận, bố cục điện thoại | Cần Studio |
| Kiểm tra kiểu `--!strict` | Máy chưa có công cụ kiểm tra kiểu của Luau |

Bảng truy vết ghi OK nghĩa là đã có code, chưa phải đã thử trên Roblox.

## Sửa sau lượt xem lại code

Lượt xem lại kết luận đạt, với 1 lỗi lớn và 3 lỗi nhỏ. Đã sửa cả bốn:

- Bọ trên kệ giờ có bảng tên (loài, bậc, số sao, cấp) theo ngôn ngữ của người xem, hiện khi đứng trong 30 stud. Bản đầu thiếu phần này.
- Chạm hai lần khi chọn bọ cho kệ không còn gửi hai yêu cầu và đóng nhầm bảng Nhà.
- Bảng xem nhà người khác tự vẽ lại khi chủ đổi bọ hoặc rời game.
- `onChanged` đã được ghi vào C2.

Sau khi sửa: 160 đạt, 0 hỏng; `stylua`, `selene` sạch; file bản đồ đã chép lại code. Phần sửa chưa được thử trong Studio.
