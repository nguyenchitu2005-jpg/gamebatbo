# Practices Discovery — Questions

## Q1. [Phát triển] Đưa code vào nhánh chính và bản sao lưu

Hiện toàn bộ lịch sử code chỉ nằm trên máy của bạn, chưa có kho GitHub. Code đã duyệt nên vào nhánh `main` bằng cách nào, và có cần bản sao ngoài máy không?

- A. Đưa thẳng vào `main`, và có một kho GitHub riêng tư làm bản sao lưu; kiểm thử tự động chạy sau khi code đã vào `main`
- B. Kho GitHub riêng tư, mỗi phần việc là một pull request (bản đề nghị gộp code); kiểm thử tự động phải qua thì mới được gộp
- C. Đưa thẳng vào `main`, chỉ giữ trên máy, chưa dùng GitHub
- D. Not yet defined
- X. Other (please specify)

[Answer]: A. Đưa thẳng vào `main`, và có một kho GitHub riêng tư làm bản sao lưu; kiểm thử tự động chạy sau khi code đã vào `main`

## Q2. [Phát triển] Làm một lát cắt mỏng chạy xuyên suốt trước

Có làm một lát cắt mỏng chạy xuyên suốt trước không? Đây là một bản tối thiểu chạy được từ đầu đến cuối (walking skeleton), làm trước để chứng minh các mảnh ghép nối được với nhau rồi mới thêm tính năng thật.

- A. Có, dùng chính phần việc 1: đồng bộ code bằng Rojo, một nút thử do server quyết định, lưu được dữ liệu khi thoát ra vào lại, một bài kiểm thử Lune
- B. Không, làm lần lượt các phần việc, không có mốc kiểm tra riêng
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Có, dùng chính phần việc 1: đồng bộ code bằng Rojo, một nút thử do server quyết định, lưu được dữ liệu khi thoát ra vào lại, một bài kiểm thử Lune

## Q3. [Phát triển] Mức kiểm thử bắt buộc

Mặc định của quy trình là 80% số dòng code phải được kiểm thử chạy qua. Chưa tìm được cách đo con số này bằng Lune 0.11.2, và code phụ thuộc Roblox không chạy được ngoài Studio. Mức bắt buộc nên là gì?

- A. Mọi luật chơi trong tài liệu thiết kế đều có kiểm thử, viết trước code; thử công cụ đo Luau ở phần việc 1, đo được thì giữ 80% cho `src/shared/`, không đo được thì hỏi lại bạn; phần server và giao diện kiểm tra trong Studio theo danh sách
- B. Mọi luật chơi đều có kiểm thử, viết sau code; bỏ hẳn con số 80%; phần còn lại kiểm tra trong Studio
- C. Giữ nguyên 80% cho toàn bộ code, tìm công cụ đo khác trước khi bắt đầu
- D. Not yet defined
- X. Other (please specify)

[Answer]: A. Mọi luật chơi trong tài liệu thiết kế đều có kiểm thử, viết trước code; thử công cụ đo Luau ở phần việc 1, đo được thì giữ 80% cho `src/shared/`, không đo được thì hỏi lại bạn; phần server và giao diện kiểm tra trong Studio theo danh sách

## Q4. [Phát triển] Định dạng và kiểm tra lỗi code tự động

Công cụ tự động nào phải chạy qua thì code mới được gộp?

- A. StyLua (định dạng) và selene (tìm lỗi), ghim phiên bản trong `rokit.toml`, thêm `--!strict` ở đầu mỗi file; không áp dụng cho thư viện chép vào
- B. Chỉ StyLua, còn lại dựa vào cảnh báo của Studio
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. StyLua (định dạng) và selene (tìm lỗi), ghim phiên bản trong `rokit.toml`, thêm `--!strict` ở đầu mỗi file; không áp dụng cho thư viện chép vào

## Q5. [Phát hành] Nơi thử trước khi tới người chơi

Bản mới được thử ở đâu trước khi người chơi nhận được, và ai quyết định phát hành?

- A. Một game Roblox thử nghiệm riêng tư, tách dữ liệu với game công khai; đăng bằng tay sau mỗi phần được duyệt; bạn quyết định phát hành sau khi qua danh sách kiểm tra và đã tập khôi phục bản cũ một lần
- B. Một game duy nhất, để riêng tư cho tới ngày ra mắt rồi cập nhật thẳng; dữ liệu thử và dữ liệu thật dùng chung
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Một game Roblox thử nghiệm riêng tư, tách dữ liệu với game công khai; đăng bằng tay sau mỗi phần được duyệt; bạn quyết định phát hành sau khi qua danh sách kiểm tra và đã tập khôi phục bản cũ một lần

## Consolidated Summary Confirmation

- Lưu code: đưa thẳng vào `main`, có kho GitHub riêng tư làm bản sao lưu; kiểm thử tự động chạy sau khi code đã vào `main` (Q1)
- Lát cắt xuyên suốt: có, dùng chính phần việc 1 (Q2, tôi chọn)
- Kiểm thử: mọi luật chơi có kiểm thử viết trước code; thử công cụ đo ở phần việc 1, đo được thì giữ 80% cho `src/shared/`, không thì hỏi lại bạn; server và giao diện kiểm tra trong Studio (Q3)
- Kiểm tra code tự động: StyLua và selene, thêm `--!strict` (Q4, tôi chọn)
- Phát hành: game thử nghiệm riêng tư tách dữ liệu, đăng bằng tay, bạn quyết định phát hành sau danh sách kiểm tra và một lần tập khôi phục (Q5, tôi chọn)

Does this all look correct before I generate the artifact?

- Looks correct
- Request changes

[Answer]: Looks correct
