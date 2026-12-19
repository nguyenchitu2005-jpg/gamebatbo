# Unit Test Instructions: u1-foundation

## Chuẩn bị

```bash
rokit install
```

Lệnh này cài đúng các bản đã ghim trong `rokit.toml`: Lune, Rojo, StyLua, selene và Luau. Không cần Studio hay mạng để chạy kiểm thử.

## Chạy kiểm thử của phần này

```bash
lune run tests ProfileRules Requests Strings
```

Tên sau `tests` là tên bộ kiểm thử cần chạy; không ghi tên nào thì chạy tất cả. Có bài hỏng thì lệnh kết thúc với mã lỗi và in tên bài.

## Mức cần đạt

- 5 tới 8 bài cho mỗi bộ trở lên, gồm đường đúng và ít nhất hai trường hợp biên hoặc lỗi.
- Ít nhất 80% số dòng của `src/shared` được chạy qua. Đây là mức của cả dự án, Build and Test kiểm tra trên toàn bộ bộ kiểm thử bằng `lune run tools/coverage`.
- `src/server` và `src/client` không có mức phần trăm; thử bằng tay theo danh sách dưới.

## Giả lập

Không giả lập dịch vụ Roblox. Luật nhận hồ sơ, thời gian và số ngẫu nhiên từ ngoài, nên bài kiểm thử truyền thẳng giá trị vào.

## Dữ liệu thử

Hồ sơ mẫu tạo bằng `ProfileRules.newProfile()` rồi đổi các trường cần thiết ngay trong bài. Có một hồ sơ mẫu đầy đủ mọi trường và một hồ sơ của "bản mới hơn" có trường lạ.

## Danh sách thử tay trong Studio

1. Vào game: thấy "Đang tải" rồi thấy ô xu.
2. Bấm nút thử 5 lần: xu tăng đúng 5.
3. Gửi 100 yêu cầu `test.add` trong 1 giây: xu tăng không quá 5.
4. Gửi yêu cầu tên lạ, thừa trường, sai kiểu: đều bị từ chối, xu không đổi.
5. Giả lập lỗi tải: thấy M16, không bấm được gì khác, nút Thử lại hoạt động.
6. Trong game thử nghiệm đã đăng: thoát ra, vào lại, xu còn nguyên.
