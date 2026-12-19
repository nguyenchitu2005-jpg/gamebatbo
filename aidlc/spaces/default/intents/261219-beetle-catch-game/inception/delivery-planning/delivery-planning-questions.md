# Delivery Planning — Questions

Trong tài liệu này, "Bolt" là một lượt xây dựng trọn một phần của game, kết thúc bằng thứ chạy được.

## Q1. [Điều phối] Làm gì trước

Nên làm phần rủi ro nhất, phần có giá trị nhất, hay một lát mỏng chạy xuyên suốt trước?

- A. Lát mỏng chạy xuyên suốt trước, rồi theo thứ tự 6 phần trong thiết kế
- B. Phần rủi ro nhất trước
- C. Phần có giá trị nhất trước
- D. Not yet defined
- X. Other (please specify)

[Answer]: A. Lát mỏng chạy xuyên suốt trước, rồi theo thứ tự 6 phần trong thiết kế

Lý do: đây là thứ tự chủ dự án đã chốt, và mỗi phần cần mọi phần trước nó nên không có thứ tự khác hợp lệ.

## Q2. [Điều phối] Chấm điểm để xếp hạng

Có cần chấm điểm giá trị, độ gấp và độ lớn để xếp thứ tự không?

- A. Không, vì chỉ có một thứ tự hợp lệ
- B. Có
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Không, vì chỉ có một thứ tự hợp lệ

Lý do: điểm số không đổi được kết quả.

## Q3. [Điều phối] Độ lớn của mỗi Bolt

Mỗi Bolt gồm bao nhiêu phần việc?

- A. Đúng một phần việc
- B. Gộp vài phần
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Đúng một phần việc

Lý do: mỗi phần được duyệt là một commit.

## Q4. [Điều phối] Làm song song

Có làm nhiều Bolt cùng lúc không?

- A. Không, lần lượt
- B. Có
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Không, lần lượt

Lý do: các phần nối đuôi nhau và file bản đồ không gộp được.

## Q5. [Điều phối] Việc phải chờ bên ngoài

Có gì ngoài tầm của người viết code có thể làm chậm không?

- A. Có: các việc chỉ chủ dự án làm được bằng tài khoản của mình, và các lần chơi thử
- B. Không
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Có: các việc chỉ chủ dự án làm được bằng tài khoản của mình, và các lần chơi thử

Lý do: tạo game Roblox, kho GitHub và món hàng đều cần đăng nhập; danh sách ở `external-dependency-map.md`.

## Q6. [Điều phối] Điều đáng lo nhất

Điều gì nên được kiểm chứng sớm nhất?

- A. Lưu dữ liệu và chờ lưu xong, rồi tới chất lượng mô hình bọ, rồi tới việc trò bắt bọ có vui không
- B. Thanh toán Robux
- C. Tốc độ trên điện thoại
- D. Not yet defined
- X. Other (please specify)

[Answer]: A. Lưu dữ liệu và chờ lưu xong, rồi tới chất lượng mô hình bọ, rồi tới việc trò bắt bọ có vui không

Lý do: sai ở lưu dữ liệu thì phải sửa mọi phần sau; hai điều còn lại quyết định có nên làm tiếp như thiết kế hay không.
