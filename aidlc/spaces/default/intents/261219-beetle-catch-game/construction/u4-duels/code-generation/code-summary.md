# Code Summary: u4-duels

Bước 1 tới 10 của kế hoạch đã xong. **Bước 11 (thử trong Studio) chưa chạy** vì không có Studio nào kết nối, nên server và màn hình chưa từng chạy trên Roblox thật. Trạng thái chơi thử (AC6.3.1): **code xong, chưa chơi thử**.

## File đã tạo hoặc đổi

| Nơi | Tạo mới | Sửa |
|---|---|---|
| `src/shared` | `Battle` | `BeetleData`, `Progression`, `ProfileRules`, `Requests`, `Strings` |
| `src/server` | `Duels` | `Main.server` |
| `src/client` | `DuelUI` | `Screen`, `CatchUI`, `ShelfUI`, `Main.client` |
| `tests` | `Battle.spec` | `BeetleData.spec`, `Progression.spec`, `ProfileRules.spec`, `Requests.spec`, `Strings.spec` |
| `place` | | `gamebatbo.rbxl`: chép code mới, 35 script |

Không thêm trường nào vào hồ sơ đã lưu.

## Kết quả kiểm tra

| Lệnh | Kết quả |
|---|---|
| `lune run tests` | 191 đạt, 0 hỏng (trước phần này 160) |
| `lune run tools/coverage` | 100% số dòng của `src/shared`, mức tối thiểu 80% |
| `stylua --check src tests tools` | Qua |
| `selene src tests tools` | 0 lỗi, 0 cảnh báo |
| `rojo sourcemap` | Qua |

Luật trong `src/shared` được viết kiểm thử trước và đã hỏng trước khi có code. Có đủ 16 cặp chiêu và 200 trận mô phỏng hạt giống cố định.

`Duels` được chạy thử một lần với bộ giả lập Roblox tạm (không nằm trong kho code): mời, hết hạn, yêu cầu gian lận, thắng, đấu lại, thoát, giới hạn thưởng, mất kết nối, server đóng. Đây là mô phỏng, không thay cho thử trên Roblox.

## Khác với kế hoạch hoặc thiết kế

- Khoảng 30 bài kiểm thử mới, không phải khoảng 45.
- Người ở lại nhận màn thắng và thưởng cùng lúc, sau 2 giây.
- Trận bị huỷ chỉ hiện thông báo lý do rồi đóng, không hiện M13.
- [Đấu lại] khi đối thủ đang bận: nút báo lý do sau khi bấm; đối thủ đã rời thì tắt trước.
- Gợi ý khắc chế chiêu hiện mỗi trận; việc chỉ hiện một lần để cho U6.
- Lý do lời mời đóng hiện bằng thông báo chung.
- Trận có thưởng cũ đúng 60 phút thì không còn tính.
- Bọ cấp tối đa thì kinh nghiệm nhận được ghi là 0.

## Chưa chạy, và lý do

| Việc | Lý do |
|---|---|
| Danh sách thử hai người, mục 1 tới 10 | Không có Studio kết nối |
| `DuelUI`: bố cục điện thoại, gợi ý mời khi tới gần, hình bọ trong M12, phím 1 tới 4, tay cầm | Chỉ mới biên dịch |
| Thứ tự giữa `BindToClose` và việc ngắt người chơi | Chỉ thấy được trên Roblox |
| Kiểm tra kiểu `--!strict` | Máy chưa có công cụ kiểm tra kiểu của Luau |

Bảng truy vết ghi OK nghĩa là đã có code, chưa phải đã thử trên Roblox.

## Sửa sau lượt xem lại code

Lượt xem lại kết luận đạt, với 1 lỗi lớn và 7 lỗi nhỏ.

- Lỗi lớn: bấm Huỷ mời đúng lúc lời mời vừa đóng làm màn mời kẹt. Đã sửa.
- Đã sửa thêm 5 lỗi nhỏ: một bên trao thưởng lỗi không còn làm bên kia bị kẹt; hộp hỏi đóng khi trận bắt đầu hoặc kết thúc; người chưa có bọ bấm Mời được chỉ đường vào rừng; trao thưởng thất bại không còn ghi là đã đủ 3 trận; bấm Mời lần hai khi đang chờ bị bỏ qua.
- Để lại: trong 2 giây chờ thưởng sau khi đối thủ rời, bấm chiêu sẽ thấy "Đã hết thời gian".
- Không cần sửa: gợi ý mời không phụ thuộc streaming vì map đang tắt StreamingEnabled.

Sau khi sửa: 191 đạt, 0 hỏng; `stylua`, `selene` sạch; file bản đồ đã chép lại code. Phần sửa chưa được thử trong Studio.
