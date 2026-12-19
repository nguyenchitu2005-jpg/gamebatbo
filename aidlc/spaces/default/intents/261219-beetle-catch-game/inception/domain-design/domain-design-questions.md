# Domain Design — Questions

## Q1. [Phát triển] Mức bám theo cấu trúc file trong thiết kế

Tài liệu thiết kế đã liệt kê 15 file code. Các yêu cầu viết sau đó cần thêm vài việc chưa có chỗ: luật sửa hồ sơ, cổng nhận yêu cầu, chữ hai ngôn ngữ, ghi lỗi. Xử lý thế nào?

- A. Giữ mọi tên đã có, chỉ thêm thành phần cho việc chưa có chỗ
- B. Chia lại từ đầu theo từng nghiệp vụ nhỏ hơn
- C. Nhét việc mới vào các file đã có
- D. Not yet defined
- X. Other (please specify)

[Answer]: A. Giữ mọi tên đã có, chỉ thêm thành phần cho việc chưa có chỗ

Lý do: cấu trúc đã chốt dùng được; nhét thêm thì các luật về xu và hoá đơn không kiểm thử được ngoài Studio.

## Q2. [Phát triển] Ai được sửa hồ sơ người chơi

Bắt bọ, nhà, đấu và cửa hàng đều làm thay đổi xu và bọ. Ai được sửa?

- A. Chỉ PlayerData; các phần khác yêu cầu nó làm, theo luật nằm ở ProfileRules
- B. Phần nào cần thì tự sửa
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Chỉ PlayerData; các phần khác yêu cầu nó làm, theo luật nằm ở ProfileRules

Lý do: xu không âm, bọ không nhân đôi và hoá đơn không cộng trùng chỉ giữ được khi có một cửa duy nhất.

## Q3. [Phát triển] Cho ăn, thả bọ và cửa hàng xu thuộc phần nào

Các việc này có nên là một thành phần riêng không?

- A. Nằm trong Homes và HomeUI, đúng mục "Nhà và nuôi" của thiết kế
- B. Tách thành một thành phần riêng
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Nằm trong Homes và HomeUI, đúng mục "Nhà và nuôi" của thiết kế

Lý do: chúng được làm và duyệt cùng phần việc 3, và luật đã nằm ở ProfileRules nên Homes vẫn nhỏ.
