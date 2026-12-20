# Ý tưởng game: bắt, nuôi và đấu bọ cánh cứng (Roblox)

Vòng chơi: vào rừng bắt bọ → nuôi và trưng bày trong nhà → đấu bọ với người khác trong server. Phát hành công khai, có doanh thu. Chủ dự án đã duyệt toàn bộ nội dung dưới đây ngày 2026-12-19.

**Đã chốt**
- Đấu theo lượt, chọn chiêu.
- Bắt bọ bằng cách rón rén rồi vung vợt.
- Nhà nằm cùng bản đồ, cạnh rừng.
- Mô hình bọ tạo bằng công cụ có sẵn trong Studio.
- Bán Robux: thêm chỗ chứa, đồ trang trí, x2 kinh nghiệm, tăng may mắn.

## Thiết kế game

Các con số là giá trị khởi điểm, nằm chung trong một file dữ liệu để dễ chỉnh.

### Bắt bọ
- 20 loài, 5 bậc hiếm (6/5/4/3/2 loài).
- NPC giữ rừng cạnh chỗ xuất hiện giao từng nhiệm vụ (bắt, cho ăn, thắng đấu), thưởng xu, hết vòng thì lặp lại.
- Đi nhanh làm bọ cảnh giác, lại gần hơn 5 đơn vị là bọ bay ngay; đầy thanh cảnh giác thì bọ bay mất. Tới gần được thì bấm nút để vung vợt. Tỉ lệ trúng theo bậc (85/70/55/40/25%), tăng theo vợt, giảm tới 60% khi bọ cảnh giác; nút hiện đúng tỉ lệ. (Đổi ngày 2026-12-20, thay cho thanh canh giờ.)
- **Mỗi người có bọ riêng, người khác không thấy và không giành được.** Lý do: "tăng may mắn" là của từng người. Nếu cả server chung bọ thì không thể hiện đúng tỉ lệ như Roblox yêu cầu.

| Bậc | Thường | Khá | Hiếm | Cực hiếm | Huyền thoại |
|---|---|---|---|---|---|
| Tỉ lệ gốc | 70% | 20% | 7% | 2,5% | 0,5% |
| Khi dùng may mắn (x2 trọng số từ Hiếm trở lên) | 63,64% | 18,18% | 12,73% | 4,55% | 0,91% |

### Nhà và nuôi
- 12 nhà, tối đa 12 người mỗi server. Vào game thì được cấp một nhà trống.
- Mặc định 6 kệ trưng bày và 30 chỗ trong túi. Cho ăn thì bọ lên cấp và to ra.
- Bọ trên kệ sinh xu khi chủ đang online. Xu dùng mua thức ăn, vợt và đồ trang trí cơ bản.

### Đấu bọ
- Mời người chơi khác → mỗi bên chọn 1 bọ → mỗi lượt có 8 giây, hai bên chọn cùng lúc. Hết giờ tính là Thủ, thoát trận tính là thua.
- Không có yếu tố may rủi trong trận.

| Tình huống | Kết quả |
|---|---|
| Húc gặp Kẹp, Kẹp gặp Thủ, Thủ gặp Húc | Bên đứng trước thắng lượt: gây đủ sát thương, không mất máu |
| Húc gặp Húc, Kẹp gặp Kẹp | Cả hai nhận nửa sát thương |
| Thủ gặp Thủ | Không ai mất máu |
| Hất (tốn 3 sức) gặp Húc hoặc Kẹp | Hất gây x2, đồng thời nhận đủ đòn của đối thủ |
| Hất gặp Thủ | Hất chỉ gây nửa sát thương |
| Hất gặp Hất | Cả hai nhận x2 |

- Sức bắt đầu từ 0, mỗi lượt +1, tối đa 5. Sau 15 lượt, bên còn nhiều % máu hơn thắng; bằng nhau thì hoà.
- **Hai bọ được đưa về cấp của con thấp hơn.** Nhờ vậy x2 kinh nghiệm không thành "trả tiền để thắng". Bọ hiếm mạnh hơn bọ thường tối đa 10% tổng chỉ số.
- **Không cược bọ.** Roblox cấm cơ chế cá cược. Cả hai nhận xu và kinh nghiệm, bên thắng nhiều hơn. Mỗi cặp người chơi chỉ được thưởng 3 trận mỗi giờ để chặn cày bằng tài khoản phụ.

### Bán Robux

| Món | Loại | Ghi chú |
|---|---|---|
| +6 kệ, +50 chỗ túi | Vé vĩnh viễn | Không ảnh hưởng thắng thua |
| x2 kinh nghiệm | Vé vĩnh viễn | Đã cân bằng bằng luật cùng cấp |
| Mật may mắn 30 phút | Mua nhiều lần | Hiện bảng tỉ lệ trước khi mua và khi đang dùng. Ẩn nếu `ArePaidRandomItemsRestricted` là true hoặc không kiểm tra được |
| Đồ trang trí, vợt đẹp | Vé vĩnh viễn | Chỉ để đẹp |

### Chưa làm ở bản đầu
Trao đổi bọ, lai giống, xếp hạng mùa, nhiều khu rừng, đấu với máy. **Đấu với máy nên làm đầu tiên sau bản này**, vì lúc mới ra mắt server vắng, người chơi có thể không tìm được đối thủ.

## Kỹ thuật

- **Code nằm trong file, đồng bộ vào Studio bằng Rojo; bản đồ và mô hình nằm trong file `.rbxl`.** Cách này giữ được lịch sử Git và kiểm thử được ngoài Studio, điều mà viết thẳng trong Studio không có.
- **Server quyết định mọi thứ**: bọ nào xuất hiện, bắt trúng hay không, kết quả trận, xu và giao dịch. Máy người chơi chỉ gửi ý định. Server kiểm tra khoảng cách, tốc độ gửi, quyền sở hữu và tự tính vị trí thanh canh giờ.
- **Lưu dữ liệu bằng ProfileStore** (một file, chép vào dự án), vì nó khoá phiên để không mất hoặc nhân đôi bọ. Hoá đơn Robux ghi vào hồ sơ người chơi trước khi xác nhận, nên không cộng trùng.

```
default.project.json, rokit.toml (rojo 7.8.0, lune), .mcp.json
docs/y-tuong-game.md          bản thiết kế ở trên, làm đầu vào cho AI-DLC
src/shared/  BeetleData, Spawn, Battle, Progression    logic thuần, chạy được ngoài Roblox
src/server/  Main, PlayerData, Forest, Homes, Duels, Shop, vendor/ProfileStore
src/client/  Main, CatchUI, HomeUI, DuelUI, ShopUI
tests/       kiểm thử 4 file trong src/shared bằng Lune
place/gamebatbo.rbxl          bản đồ và mô hình
aidlc/                        tài liệu do AI-DLC sinh ra
```

## Các phần việc đề xuất

| # | Phần | Xong khi |
|---|---|---|
| 1 | Khung dự án và lưu dữ liệu | Vào game, thoát ra, vào lại vẫn còn dữ liệu |
| 2 | Rừng và bắt bọ | Bắt được bọ bằng hình tạm; **bạn chơi thử xem có vui không** |
| 3 | Nhà, trưng bày, cho ăn | Người khác thấy bộ sưu tập của bạn |
| 4 | Đấu bọ | Hai người đấu trọn một trận; **bạn chơi thử lần hai** |
| 5 | Cửa hàng Robux | Mua thử trong Studio đủ 4 món, không cộng trùng |
| 6 | Hoàn thiện | 12 mô hình bọ bạn đã duyệt, âm thanh, hướng dẫn người mới, đo số người ở lại, chạy tốt trên điện thoại |

Phần 2 và 4 dùng hình tạm có chủ đích: chỉ làm đẹp sau khi chơi thử thấy vui. Mỗi phần được duyệt thì commit một lần và lưu lại file `.rbxl`.

## Kiểm tra

- **Logic (Lune, chạy `lune run tests`)**: đủ 16 cặp chiêu; mọi trận kết thúc trong 15 lượt; tổng tỉ lệ bằng 100% và tỉ lệ hiển thị khớp kết quả quay thử số lượng lớn; lên cấp; một hoá đơn xử lý hai lần chỉ cộng một lần.
- **Trong Studio qua MCP**: tự bật chơi thử, điều khiển nhân vật, đọc lỗi ở console và chụp màn hình sau mỗi phần.
- **Hai người chơi**: dùng chế độ Server & Clients với 2 người để thử mời đấu, thoát giữa trận và ghé nhà nhau. Có thể cần bạn bấm giúp.
- **Chống gian lận**: gửi yêu cầu sai (bắt từ xa, dùng bọ của người khác, gửi dồn dập) và xác nhận server từ chối.
- **Lưu dữ liệu thật**: cần bản đã đăng lên Roblox ở chế độ riêng tư và bật quyền API cho Studio.

## Rủi ro

- **Mô hình bọ tạo tự động có thể không đủ đẹp.** Thử 1 con ngay sau phần 1; nếu không đạt thì chọn lại nguồn mô hình trước khi làm 11 con còn lại.
- **Chưa thấy AI-DLC nói về tuỳ chọn tiếng Việt.** Tôi dùng quy tắc dự án để yêu cầu; một số tiêu đề có thể vẫn là tiếng Anh.

