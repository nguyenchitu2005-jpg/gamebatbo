# External Dependency Map

Những việc không tự làm được bằng code, và chặn phần nào. "Bolt" (B1 tới B6) là một lượt xây dựng trọn một phần của game, theo `bolt-plan.md`.

## Việc của chủ dự án

| # | Việc | Cần trước | Nếu chưa có |
|---|---|---|---|
| D1 | Tạo kho GitHub riêng tư và cho phép đẩy code lên | Nên có trước B1; bắt buộc trước khi dựng kiểm thử tự động | Vẫn làm được, nhưng code chỉ nằm trên một máy |
| D2 | Tạo game thử nghiệm riêng tư trên Roblox, bật quyền API cho Studio | B1 | Viết được code, nhưng không chứng minh được việc lưu thật nên B1 chưa thể duyệt |
| D3 | Mở Roblox Studio và kết nối với công cụ MCP | Phần thử của B1 trở đi | Phải thử bằng tay |
| D4 | Xem một mô hình bọ thử | Sau B1, trước B6 | Không chặn B2 tới B5 |
| D5 | Chơi thử bắt bọ | Duyệt B2 | B3 chưa bắt đầu |
| D6 | Chơi thử đấu bọ với người thứ hai, hoặc chế độ hai người trong Studio | Duyệt B4 | B5 chưa bắt đầu |
| D7 | Tạo món hàng trong game thử nghiệm và chốt giá | B5 | Chỉ thử được bằng dữ liệu giả |
| D8 | Duyệt từng mô hình trong 12 mô hình; đo trên điện thoại | B6 | Chưa phát hành được |
| D9 | Tạo game công khai, đặt giá thật, bấm phát hành | Sau B6 | Chưa phát hành được |

D1, D2, D7 và D9 cần tài khoản của chủ dự án. D7 và D9 liên quan tới tiền thật. Không việc nào trong số này được làm thay khi chưa có sự đồng ý.

## Thứ lấy từ bên ngoài

| # | Thứ cần | Cần ở | Ghi chú |
|---|---|---|---|
| E1 | Thư viện ProfileStore | B1 | Tải từ kho gốc của tác giả, ghi lại phiên bản và giấy phép, đọc qua trước khi chép vào |
| E2 | StyLua và selene, qua Rokit | B1 | Chưa cài trên máy này; ghim phiên bản |
| E3 | Luau CLI để thử đo độ phủ | B1 | Chưa cài trên máy này |
| E4 | Dịch vụ lưu, thanh toán, chính sách và thống kê của Roblox | B1, B5, B6 | Cách xử lý khi hỏng ở mục C9 của `contract-summary.md` |
| E5 | Công cụ tạo mô hình trong Studio | Sau B1, và B6 | Có thể có giới hạn số lần dùng; chưa kiểm tra |

Đã có sẵn trên máy: Rokit, Rojo 7.8.0, Lune 0.11.2 và Git. Công cụ dòng lệnh của GitHub chưa có; không bắt buộc, vì có thể tạo kho trên trang web.

## Không có

Không phụ thuộc nhóm khác, dữ liệu của bên thứ ba hay hạn chót bên ngoài nào.
