# Code Summary: u5-shop

Bước 1 tới 8 của kế hoạch đã xong. **Bước 9 (thử trong Studio) chưa chạy** vì không có Studio nào kết nối, nên server và màn hình chưa từng chạy trên Roblox thật. Chưa tạo món, đặt giá hay đăng game.

## File đã tạo hoặc đổi

| Nơi | Tạo mới | Sửa |
|---|---|---|
| `src/shared` | | `BeetleData`, `ProfileRules`, `Progression`, `Spawn`, `Requests`, `Strings` |
| `src/server` | `Shop` | `Main.server`, `PlayerData` |
| `src/client` | | `Main.client`, `ShopUI` |
| `tests` | | 6 file kiểm thử tương ứng |
| `place` | | `gamebatbo.rbxl`: 2 hình tạm `goldTree`, `fountain`, chép code mới |

Không thêm trường nào vào hồ sơ đã lưu.

## Kết quả kiểm tra

| Lệnh | Kết quả |
|---|---|
| `lune run tests` | 206 đạt, 0 hỏng (trước phần này 191) |
| `lune run tools/coverage` | 100% số dòng của `src/shared`, mức tối thiểu 80% |
| `stylua --check src tests tools` | Qua |
| `selene src tests tools` | 0 lỗi, 0 cảnh báo |
| `rojo sourcemap` | Qua |

## Khác với thiết kế ban đầu, theo tài liệu chính thức của Roblox

- Kiểm vé bằng `GetPassOwnershipAsync().Owned`, không dùng `UserOwnsGamePassAsync` vì hàm đó trả có cả khi đang dùng thử miễn phí. **Cần thử trong Studio** rằng hàm này chạy được.
- Tỉ lệ hiện 4 chữ số thập phân thay vì 2.
- Giữ `ProcessReceipt` (Roblox có hàm mới hơn là `BindReceiptHandler`).

## Chủ dự án cần làm trước khi bán

- Tạo 7 món trong game thử, đặt giá, đưa mã vào `BeetleData.storeIds`.
- Để tắt dùng thử miễn phí cho 6 vé, và để Mật may mắn không bán ngoài game.
- Mua thử đủ 7 món.

## Chưa chạy

| Việc | Lý do |
|---|---|
| Danh sách thử tay, mục 1 tới 8; `Shop`, M14, M15, M17, đồng hồ mật, cây vợt | Không có Studio kết nối |
| Mua thật | Chưa có mã hàng |
| Kiểm tra kiểu `--!strict` | Máy chưa có công cụ kiểm tra kiểu của Luau |

Chưa làm gợi ý lần đầu khi mở cửa hàng (thuộc U6). Đồng hồ mật nhảy theo nhịp 10 giây. Bảng truy vết ghi OK nghĩa là đã có code, chưa phải đã thử trên Roblox.

## Sửa sau lượt xem lại code

Lượt xem lại kết luận đạt, với 1 lỗi lớn và 4 lỗi nhỏ. `GetPassOwnershipAsync` được xác nhận là có thật.

- Lỗi lớn đã sửa: vé mua xong sau 120 giây, hoặc mua từ cửa hàng có sẵn của Roblox, giờ vẫn được hỏi lại và cấp ngay; mở cửa hàng cũng hỏi lại vé còn thiếu.
- **Khi tạo Mật may mắn phải để "Unlisted"** (ẩn khỏi cửa hàng của Roblox), nếu không người chơi mua được mà không qua bảng tỉ lệ.
- Để lại: mật đã trả tiền nhưng hoá đơn chậm quá 120 giây vẫn hiện "Đã hết thời gian"; rời game thì dưới 10 giây mật cuối không bị trừ; nếu bật dùng thử vé thì người dùng thử thấy câu "Nếu đã trả tiền, hãy thoát rồi vào lại".

Sau khi sửa: `stylua`, `selene` sạch; file bản đồ đã chép lại code. Phần sửa chưa được thử trong Studio.
