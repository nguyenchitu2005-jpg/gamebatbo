# Code Summary: u1-foundation

Bước 1 tới 11 của kế hoạch đã xong. **Bước 12 (thử trong Studio) chưa chạy**, nên chưa có hành vi nào được kiểm chứng trên Roblox thật.

## File đã tạo hoặc đổi

| Nơi | File |
|---|---|
| Cấu hình | `default.project.json`, `stylua.toml`, `.styluaignore`, `selene.toml`; thêm 3 dòng vào `rokit.toml` và 3 dòng vào `.gitattributes` |
| Luật chung, `src/shared` | `Types`, `FrozenCopy`, `BeetleData`, `ProfileRules`, `Requests`, `Strings` |
| Server, `src/server` | `Main.server`, `PlayerData`, `Session`, `Gateway`, `Telemetry`, `LogText`; thư viện ở `vendor/` |
| Máy người chơi, `src/client` | `Main.client`, `Interface`, `LoadScreen`, `Network`, `Theme` |
| Kiểm thử, `tests` | `init`, `RunSpecs`, `Check`, `CoverageEntry` và 5 file `.spec` |
| Công cụ | `tools/coverage.luau` |
| Bản đồ | `place/gamebatbo.rbxl`: nền và chỗ đứng |

## Quyết định chính

- **Tự lưu mỗi 150 giây.** Vòng tự lưu của thư viện có thể kéo dài khi có người rời giữa chừng; 150 giây giữ cho khoảng cách luôn dưới 5 phút (BR1.4).
- **Chờ lưu xong:** chỉ báo thành công khi có một lần lưu chắc chắn bắt đầu sau thay đổi. Lần lưu đang chạy sẵn không được tính. Server khác đã giành khoá thì trả về `saveFailed`.
- **Việc khi rời game** chạy trước lần lưu cuối, dùng chung cho rời game, đóng server và server khác xin hồ sơ.
- **Vào lại nhanh cùng server** thì chờ lần lưu trước xong rồi mới tải, để không đọc dữ liệu cũ.
- **Nhật ký** bỏ tên và mã người chơi khỏi nội dung lỗi; yêu cầu bị từ chối gộp một dòng mỗi phút cho mỗi người.

## Kết quả kiểm tra

Chạy lại trên code cuối, sau khi code viết xong:

| Lệnh | Kết quả |
|---|---|
| `lune run tests` | 55 đạt, 0 hỏng (50 bài luật và 5 mục nạp file) |
| `lune run tools/coverage` | 100% số dòng của `src/shared`, mức tối thiểu 80% |
| `stylua --check src tests tools` | Qua |
| `selene src tests tools` | 0 lỗi, 0 cảnh báo |
| `rojo build` | Dựng được; file thử đã xoá |

Thử thêm rồi bỏ, không nằm trong bộ kiểm thử: cố ý làm sai 20 chỗ trong luật thì cả 20 bị bắt; chạy code server cùng ProfileStore thật trên dịch vụ Roblox giả lập, 9 tình huống đều qua. Đây là mô phỏng, không thay cho thử trên Roblox, và không chạy lại được từ kho code.

## Sửa sau lượt kiểm tra code

- Vào lại nhanh khi lần tải trước chưa kết thúc: nay chờ lần tải đó xong, để thư viện không từ chối và người chơi không thấy M16 oan. Chưa có kiểm thử tự động cho chỗ này vì nó cần dịch vụ Roblox.
- Lỗi nơi lưu không thuộc lần lưu nào của phiên thì không còn bị tính nhầm, nên `updateAndSave` không báo thành công sớm. Có thêm một bài kiểm thử.

## Chưa chạy, và lý do

| Việc | Lý do |
|---|---|
| Danh sách thử tay trong Studio, mục 1 tới 5 | Phiên làm việc chưa dùng được kết nối Studio |
| Thoát ra, vào lại còn dữ liệu, mục 6 | Cần game thử nghiệm riêng tư và chủ dự án xác nhận |
| Giao diện trên điện thoại, dấu tiếng Việt của kiểu chữ | Cần Studio |
| Kiểm tra kiểu của phần dùng đối tượng Roblox | Chỉ kiểm tra được với đối tượng Roblox để kiểu tự do, nên dùng sai kiểu của Roblox chưa bị phát hiện |

## Khác với kế hoạch

- Tách thêm các file nhỏ: `FrozenCopy`, `Session`, `LogText`, `Theme`, `LoadScreen` và hai bộ kiểm thử cho `Session`, `LogText`.
- 50 bài kiểm thử thay vì khoảng 35.
- Hai công cụ chỉ chạy trong Studio: thuộc tính `SimulateLoadFailure` để giả lập lỗi tải, và phím P mở bảng mẫu (U2 gỡ).

## Điều cần biết

1. **BR5.1 mới đạt một phần.** Code của dự án không ghi mã người chơi, nhưng ProfileStore tự in cảnh báo có khoá hồ sơ, tức là mã người chơi. Nhật ký này chỉ chủ game xem được. Giữ nguyên thư viện, không sửa.
2. **Server sập đột ngột:** khoá cũ có thể còn tới khoảng 10 phút, trong lúc đó người chơi thấy M16. Đây là mặc định của thư viện.
