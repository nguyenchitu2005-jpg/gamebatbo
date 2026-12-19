# Risk and Sequencing Rationale

Vì sao làm theo thứ tự ở `bolt-plan.md`. "Bolt" là một lượt xây dựng trọn một phần của game.

## Cách xếp thứ tự

Dùng cách **walking skeleton first** (Cockburn): làm trước một bản mỏng chạy từ đầu tới cuối để chứng minh các mảnh nối được với nhau, rồi mới thêm tính năng.

Sau bản mỏng đó, `unit-of-work-dependency.md` chỉ cho phép một thứ tự, vì mỗi phần cần mọi phần trước nó. Do vậy không chấm điểm xếp hạng (kiểu WSJF, tức chia giá trị và độ gấp cho độ lớn): điểm số không đổi được gì. Không có chỗ nào đi lệch thứ tự phụ thuộc.

Thứ tự này cũng trùng với thứ tự chủ dự án đã chốt trong thiết kế.

## Rủi ro và nơi phát hiện sớm nhất

| # | Rủi ro | Khả năng | Ảnh hưởng | Phát hiện ở | Cách xử lý |
|---|---|---|---|---|---|
| K1 | ProfileStore không báo được lúc lưu xong | Thấp | Cao | B1 | Dùng phương án dự phòng trong `contract-summary.md`; người mua mật vẫn dùng được ngay |
| K2 | Mô hình bọ tạo tự động không đủ đẹp | Trung bình | Trung bình | Sau B1 | Đổi nguồn mô hình trước B6; B2 tới B5 dùng hình tạm nên không bị chặn |
| K3 | Bắt bọ không vui | Trung bình | Cao | B2 | Chỉnh số trong file dữ liệu và chơi lại; chưa đạt thì dừng ở đây, chưa tốn công cho nhà và đấu |
| K4 | Mạng chậm làm người bấm đúng bị tính trượt | Trung bình | Cao | B2 | Thử với độ trễ giả lập 200 ms; chỉnh mức bù |
| K5 | B3 quá lớn | Trung bình | Trung bình | Bước thiết kế của B3 | Làm theo ba chặng: kệ, cho ăn, cửa hàng xu |
| K6 | Đấu bọ không vui, hoặc một chiêu luôn có lợi | Trung bình | Cao | B4 | Mô phỏng nhiều trận bằng Lune trước khi chơi thử; chỉnh số |
| K7 | Cộng trùng hoặc mất món đã trả tiền | Thấp | Rất cao | B5 | Kiểm thử gửi lại hoá đơn; mua thử thật trước khi công khai |
| K8 | Chính sách Roblox về vật phẩm ngẫu nhiên thay đổi | Thấp | Cao | B5 và trước phát hành | Đọc lại chính sách ở hai thời điểm đó; mật có thể tắt riêng mà không ảnh hưởng phần khác |
| K9 | Điện thoại giật khi đông người | Trung bình | Trung bình | B6, nên đo thử ngay từ B3 | Giảm số vật thể và hình ở nhà xa |
| K10 | Công cụ đo độ phủ không dùng được | Trung bình | Thấp | B1 | Dừng lại và hỏi chủ dự án, không tự bỏ mức 80% |
| K11 | Máy hỏng khi chưa có kho GitHub | Thấp | Rất cao | Ngay bây giờ | Tạo kho riêng tư sớm, lý tưởng là trước B1 |

## Ba điểm nên dừng lại cân nhắc

1. **Sau B1:** nếu K1 xảy ra, quyết định phương án cho cửa hàng.
2. **Sau B2:** nếu bắt bọ chưa vui sau vài lần chỉnh, xem lại cách chơi trước khi làm tiếp.
3. **Sau B4:** nếu đấu bọ chưa vui, cân nhắc phát hành với phần sưu tập là chính.

## Lo ngại chưa có cách giải trong bản này

Lúc mới ra mắt server vắng, người chơi có thể không tìm được đối thủ. Đấu với máy đã được chốt là việc đầu tiên của bản sau.
