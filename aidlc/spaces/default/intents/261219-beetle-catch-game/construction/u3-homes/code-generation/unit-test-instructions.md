# Unit Test Instructions: u3-homes

## Chuẩn bị

```bash
rokit install
```

Không cần Studio hay mạng để chạy kiểm thử.

## Chạy kiểm thử của phần này

```bash
lune run tests BeetleData Progression ProfileRules Requests Strings Activity
```

Tên sau `tests` là tên bộ kiểm thử. Có bài hỏng thì lệnh kết thúc với mã lỗi và in tên bài.

## Mức cần đạt

- 5 tới 8 bài trở lên cho mỗi nhóm luật mới, gồm đường đúng và ít nhất hai trường hợp biên hoặc lỗi.
- Bắt buộc có: đúng mốc, ngay dưới mốc, nhảy nhiều cấp và cấp tối đa; đủ 5 dòng của bảng kệ trong `functional-spec.md`; mua hai lần liên tiếp; xu không bao giờ âm; 36 và 92 con bọ; mỗi lý do từ chối không làm đổi hồ sơ; gửi mã đồ trang trí vào `skin.use`; các trạng thái của `Activity`.
- Ít nhất 80% số dòng của `src/shared` được chạy qua. Đây là mức của cả dự án, Build and Test kiểm tra trên toàn bộ bộ kiểm thử bằng `lune run tools/coverage`.
- `src/server` và `src/client` không có mức phần trăm; thử bằng tay theo danh sách dưới.

## Giả lập

Không giả lập dịch vụ Roblox. Luật nhận hồ sơ, số giây và mã con bọ bị khoá từ ngoài.

## Dữ liệu thử

Hồ sơ mẫu tạo bằng `ProfileRules.newProfile()` rồi thêm bọ, kệ và vé ngay trong bài kiểm thử.

## Danh sách thử tay trong Studio

1. Vào game: được cấp một nhà, đứng ở nhà mình, bảng tên đúng.
2. Đặt, dời, đổi chỗ, cất bọ; làm lại khi túi đầy.
3. Hai người chơi: khác nhà, thấy đúng bọ, bậc, cấp ở nhà nhau, không có nút sửa.
4. Gửi yêu cầu với mã bọ của người khác, số kệ sai, món không có: đều bị từ chối, không gì thay đổi.
5. Để bọ trên kệ một phút: xu tăng đúng mức ghi ở M7. Thoát vài phút rồi vào lại: không có xu của lúc vắng.
6. Cho ăn tới khi lên cấp: hiện "Lên cấp", bọ to ra.
7. Thả bọ: hộp hỏi ghi đúng số xu, huỷ thì không đổi gì.
8. Mua vợt, bấm hai lần: chỉ trừ xu một lần. Đổi vợt: vùng trúng rộng hơn.
9. Mua, đặt, dời, cất đồ trang trí; thoát rồi vào lại: đồ còn đúng chỗ.
10. Một người rời, người khác vào: nhận nhà vừa trống, không còn bọ của chủ cũ. Vào rồi thoát ngay: nhà không bị giữ.
11. Chơi trên khung hình điện thoại: đọc được chữ, bấm được mọi nút.
