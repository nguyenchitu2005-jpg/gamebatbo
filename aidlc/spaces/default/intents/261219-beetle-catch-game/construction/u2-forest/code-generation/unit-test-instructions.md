# Unit Test Instructions: u2-forest

## Chuẩn bị

```bash
rokit install
```

Không cần Studio hay mạng để chạy kiểm thử.

## Chạy kiểm thử của phần này

```bash
lune run tests BeetleData Spawn ProfileRules Requests Strings
```

Tên sau `tests` là tên bộ kiểm thử. Có bài hỏng thì lệnh kết thúc với mã lỗi và in tên bài.

## Mức cần đạt

- 5 tới 8 bài cho mỗi bộ mới trở lên, gồm đường đúng và ít nhất hai trường hợp biên hoặc lỗi.
- Ít nhất 80% số dòng của `src/shared` được chạy qua. Đây là mức của cả dự án, Build and Test kiểm tra trên toàn bộ bộ kiểm thử bằng `lune run tools/coverage`.
- `src/server` và `src/client` không có mức phần trăm; thử bằng tay theo danh sách dưới.

## Giả lập

Không giả lập dịch vụ Roblox. Luật nhận hồ sơ, thời gian và hàm ngẫu nhiên từ ngoài. Bài quay số lượng lớn dùng bộ ngẫu nhiên có hạt giống cố định viết ngay trong bài kiểm thử.

## Dữ liệu thử

Hồ sơ mẫu tạo bằng `ProfileRules.newProfile()`. Bài kiểm thử tỉ lệ so bảng hiển thị với kết quả quay từ cùng dữ liệu.

## Danh sách thử tay trong Studio

1. Chạy thẳng tới bọ: thanh cảnh giác đầy, bọ bay, thấy lý do đi quá nhanh.
2. Rón rén tới gần: tới được tầm vung, thanh canh giờ hiện, thấy tên bậc và sao.
3. Đứng sát bọ khi rón rén: bọ bay, thấy lý do lại quá gần.
4. Bấm trong vùng trúng: hiện M3, túi tăng 1. Bấm ngoài vùng ba lần: bọ bay, thấy lý do trượt nhiều lần.
5. Bật độ trễ mạng giả 200 ms: kết quả hiện trong 1 giây, bấm đúng vùng vẫn trúng.
6. Hai người chơi: không ai thấy hoặc bắt được bọ của người kia.
7. Gửi `catch.swing` từ xa, với mã bọ của người khác, và gửi dồn dập: đều bị từ chối, túi không đổi.
8. Hồ sơ có 29 con rồi 30 con: con thứ 30 bắt được; con thứ 31 bị chặn và báo trước.
9. Túi trống: thấy nút Chỉ đường vào rừng, mũi tên dẫn tới cửa rừng rồi tắt.
10. Chơi trên khung hình điện thoại: nút không che cần di chuyển và nút nhảy.
