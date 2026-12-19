# Code Summary: u2-forest

Bước 1 tới 12 của kế hoạch đã xong. **Bước 13 (thử trong Studio) chưa chạy**, nên chưa có hành vi nào được kiểm chứng trên Roblox thật. Trạng thái chơi thử (AC6.3.1): **code xong, chưa chơi thử**.

## File đã tạo hoặc đổi

| Nơi | Tạo mới | Sửa |
|---|---|---|
| `src/shared` | `Spawn` | `BeetleData`, `ProfileRules`, `Requests`, `Strings` |
| `src/server` | `Forest` | `Main.server` |
| `src/client` | `CatchUI`, `Sneak`, `HomeUI`, `ForestArrow` | `Interface`, `Theme`, `Main.client` |
| `tests` | `BeetleData.spec`, `Spawn.spec` | `ProfileRules.spec`, `Requests.spec`, `Strings.spec` |
| `tools` | `syncPlace` | |
| `place` | | `gamebatbo.rbxl`: rừng, 40 chỗ bọ xuất hiện, cửa rừng, 12 hình tạm |

Đồ thử của U1 (`test.add`, nút thử, bảng mẫu phím P) đã gỡ. Không thêm trường nào vào hồ sơ đã lưu.

## Quyết định chính

- **Độ trễ:** tài liệu Roblox ghi `GetNetworkPing` trả về độ trễ đi về, tính bằng giây, nên server dùng một nửa và giới hạn 0,2 giây. Một số bài trên diễn đàn nói con số thật là một chiều. Nếu đúng vậy, người có độ trễ 200 ms được bù thiếu khoảng 50 ms, bằng phần nới ở mỗi mép vùng trúng.
- **Bắt một lần:** thêm bọ vào túi rồi xoá bọ hoang, không có lệnh chờ nào ở giữa. Thêm không thành công thì bọ hoang ở nguyên.
- **Thanh canh giờ ẩn khi đang mở bảng**, để phím cách hoặc cú bấm chuột trong bảng không thành vung vợt. Cần thêm hàm `Interface.isPanelOpen`.
- **`tools/syncPlace`** chép code từ `src` vào file bản đồ, kiểm tra kết quả trước khi ghi, và từ chối nếu thấy file khoá của Studio. Bản cũ được chép vào thư mục tạm của máy trước khi ghi đè.

## Kết quả kiểm tra

| Lệnh | Kết quả |
|---|---|
| `lune run tests` | 95 đạt, 0 hỏng, khoảng 5 giây |
| `lune run tools/coverage` | 100% số dòng của `src/shared`, mức tối thiểu 80% |
| `stylua --check src tests tools` | Qua |
| `selene src tests tools` | 0 lỗi, 0 cảnh báo |
| `rojo sourcemap`, `rojo build` | Qua |

- Bốn nhóm luật mới trong `src/shared` đều có kiểm thử viết trước và hỏng trước khi có code.
- Bài quay 1.000.000 lần chạy hai lượt, có mật và không có mật, hạt giống cố định, khớp bảng tỉ lệ.
- Đọc lại file bản đồ sau khi ghi: vật thể cũ còn nguyên, hai chỗ gần nhau nhất cách 17,3 đơn vị, 24 script giống hệt `src`.
- Thử thêm rồi bỏ, không nằm trong kho code: chạy code thật trên Roblox giả lập, 32 kiểm tra phía server và 49 phía máy người chơi đều qua. Đây là mô phỏng, không thay cho thử trên Roblox, và không chạy lại được từ kho code.

## Sửa sau lượt xem lại code

- `tools/syncPlace` có thêm bản sao lưu, so số vật thể trước và sau, và ghi qua file tạm rồi mới thay file thật.
- Nhân vật đang ngã thì hoãn tạo bọ mới, để bọ không hiện ngay cạnh chỗ hồi sinh.
- Server báo cho máy người chơi khi thanh canh giờ dừng, để thanh cũ không hiện lại sai nhịp.

Bảng truy vết ghi OK nghĩa là đã có code, chưa phải đã thử trên Roblox.

**Để lại, chờ thử trong Studio:** mạng khựng hơn nửa giây có thể làm người đang rón rén bị tính là đi nhanh. Nới cách đo lúc này là đoán mò, nên thử với mạng chậm rồi mới chỉnh.

## Chưa chạy, và lý do

| Việc | Lý do |
|---|---|
| Danh sách thử tay trong Studio, mục 1 tới 10; thêm: hai cú vung cùng lúc vào một con, vung đúng lúc bọ bay, rón rén khi mạng chậm | Phiên làm việc chưa dùng được kết nối Studio |
| Hình bọ đứng đúng hướng trên thân cây, bố cục trên điện thoại, dấu `★`, `⚠` và tiếng Việt | Cần Studio |
| Phím cách không làm nhảy khi thanh hiện, nút L3 và R2 | Cần Studio |
| Trò bắt bọ có vui không | Cần chủ dự án chơi thử |
| Kiểm tra kiểu `--!strict` | Máy chưa có công cụ kiểm tra kiểu của Luau |

## Khác với kế hoạch

- 40 bài kiểm thử mới thay vì khoảng 30.
- Bỏ một bài đã định viết: "không chấm trước lúc thanh bắt đầu". Phần chặn có trong code, nhưng lùi tối đa 0,2 giây không bao giờ tới vùng trúng nên không kết quả nào cho thấy nó có chạy hay không.
- Tên vợt sửa theo màn hình đã duyệt: tre, sắt, bạc; mã `bamboo`, `iron`, `silver`.
- Khi túi đầy, nút Vung vợt ghi "Đầy 30/30", còn câu giải thích nằm trong khung canh giờ.

## Điều cần biết

- Túi đầy 30 con thì chưa có cách lấy lại chỗ cho tới khi có kệ và nút thả bọ ở U3.
- Máy người chơi tự tính mốc 10 và 12 để hiện thanh nên có thể lệch server một chút. Đứng sát mốc 12 mà vung thì có thể thấy "Bạn đứng xa quá", không bị tính trượt.
- Trả lời chậm quá 5 giây mà vẫn bắt trúng thì bọ vẫn vào túi, nhưng khung "Bắt được rồi!" không hiện.
- Nút L3 (rón rén) trùng với nút đặt lại góc nhìn mặc định của Roblox trên tay cầm.
- **Đang mở file bản đồ bản cũ trong Studio thì đóng mà không lưu**, rồi mở lại; nếu lưu sẽ ghi đè mất khu rừng.
