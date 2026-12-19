# Contract Design — Questions

## Q1. [Phát triển] Cách ghi quy ước giữa các phần

Các phần nằm chung một game và gọi nhau bằng hàm Luau, không qua mạng web. Ghi quy ước bằng gì?

- A. Kiểu dữ liệu Luau và bảng yêu cầu, chép thẳng được vào code
- B. Định dạng dành cho dịch vụ web như OpenAPI
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Kiểu dữ liệu Luau và bảng yêu cầu, chép thẳng được vào code

Lý do: `--!strict` bắt được chỗ sai ngay trong Studio; OpenAPI không có công cụ nào ở đây đọc được.

## Q2. [Phát triển] Vị trí của một con bọ được ghi ở đâu

Thiết kế thành phần đang ghi hai nơi: trong từng con bọ và trong danh sách kệ. Hai nơi có thể lệch nhau. Giữ nơi nào?

- A. Chỉ ghi ở con bọ: số kệ, hoặc trống nếu ở trong túi
- B. Chỉ ghi ở danh sách kệ
- C. Giữ cả hai và kiểm tra cho khớp
- D. Not yet defined
- X. Other (please specify)

[Answer]: A. Chỉ ghi ở con bọ: số kệ, hoặc trống nếu ở trong túi

Lý do: một con bọ không thể ở hai nơi, đúng với FR3.2, mà không cần kiểm tra thêm.

## Q3. [Phát triển] Gửi hồ sơ cho máy người chơi thế nào

Khi hồ sơ đổi, server gửi gì cho người chơi đó?

- A. Gửi lại cả hồ sơ, tối đa 2 lần mỗi giây, bỏ phần hoá đơn
- B. Chỉ gửi phần vừa đổi
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Gửi lại cả hồ sơ, tối đa 2 lần mỗi giây, bỏ phần hoá đơn

Lý do: hồ sơ nhỏ, tối đa 92 con bọ; gửi cả gói thì máy người chơi không bao giờ lệch với server.
