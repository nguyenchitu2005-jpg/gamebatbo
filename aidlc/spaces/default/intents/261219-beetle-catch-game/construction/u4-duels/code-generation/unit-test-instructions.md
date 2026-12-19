# Unit Test Instructions: u4-duels

## Chuẩn bị

```bash
rokit install
```

Không cần Studio hay mạng để chạy kiểm thử.

## Chạy kiểm thử của phần này

```bash
lune run tests Battle BeetleData Progression ProfileRules Requests Strings
```

Tên sau `tests` là tên bộ kiểm thử. Có bài hỏng thì lệnh kết thúc với mã lỗi và in tên bài.

## Mức cần đạt

- Đủ 16 cặp chiêu, mỗi cặp kiểm cả hai bên.
- Mọi trận mô phỏng với chuỗi chiêu có hạt giống cố định kết thúc trong 15 lượt; có trường hợp thắng, thua, hoà, hết giờ lượt, rời trận, huỷ lúc chọn bọ.
- Cùng hai bọ và cùng chuỗi chiêu cho cùng kết quả.
- Chỉ số sau khi làm tròn giữ mức chênh tối đa 10% ở mọi cấp từ 1 tới 20.
- Giới hạn thưởng: trận thứ 3 và thứ 4, đúng mốc 60 phút, hai hồ sơ lệch nhau, gọi lại cùng `duelId`.
- Phần trao thưởng không đổi số bọ và vật phẩm.
- Ít nhất 80% số dòng của `src/shared` được chạy qua. Đây là mức của cả dự án, Build and Test kiểm tra trên toàn bộ bộ kiểm thử bằng `lune run tools/coverage`.
- `src/server` và `src/client` không có mức phần trăm; thử bằng tay theo danh sách dưới.

## Giả lập

Không giả lập dịch vụ Roblox. Luật trận đấu nhận thời gian từ ngoài và không dùng số ngẫu nhiên.

## Dữ liệu thử

Hồ sơ mẫu tạo bằng `ProfileRules.newProfile()` rồi thêm bọ và trận đã thưởng ngay trong bài kiểm thử.

## Danh sách thử tay trong Studio (hai người chơi)

1. Mời, huỷ, từ chối, để hết 15 giây: cả hai thấy đúng lý do.
2. Nhận lời, chọn bọ: không thấy con của đối thủ; để một bên không chọn quá 20 giây.
3. Đấu trọn một trận: đồng hồ khớp, chiêu đối thủ chỉ hiện sau lượt, không đủ sức thì nút Hất tắt.
4. Cấp chênh nhau: hai bên hiện cùng cấp; sau trận cấp thật không đổi.
5. Một người bấm thoát; một người đóng game giữa trận: người kia thấy màn thắng.
6. Đấu 4 trận liền: trận thứ 4 được báo trước và không có thưởng.
7. Tắt server giữa trận rồi vào lại: xu, kinh nghiệm và số trận không đổi.
8. Gửi yêu cầu bằng bọ của người khác, chiêu lượt cũ, trận không phải của mình: đều bị từ chối.
9. Trong trận: không thấy HUD, không mở được túi hay nhà.
10. Chơi trên khung hình điện thoại: bốn nút chiêu và đồng hồ đọc được, không đè nút nhảy.

Hỏi chủ dự án sau khi chơi: trận đấu có vui không.
