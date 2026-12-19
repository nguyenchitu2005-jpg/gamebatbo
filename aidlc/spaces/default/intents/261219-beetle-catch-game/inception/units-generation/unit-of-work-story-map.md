# Story Map

Câu chuyện nào do phần nào làm, theo `stories.md` và `unit-of-work.md`.

| Story | Units | Directory | Phần đó làm gì |
|---|---|---|---|
| US1.1 | U1 | u1-foundation | Lưu, khoá phiên, nâng cấp hồ sơ; thử bằng hồ sơ dựng sẵn có đủ mọi mục; AC1.1.3 thử lại với món Robux thật ở U5 |
| US1.2 | U1 | u1-foundation | Màn hình lỗi tải, không ghi đè, nhật ký lỗi |
| US1.3 | U1 | u1-foundation | Bộ kiểm thử Lune và lần thử đo độ phủ |
| US2.1 | U2 | u2-forest | Quay loài theo tỉ lệ, bọ riêng từng người; AC2.1.2 thử bằng hệ số mật truyền vào, thử lại với mật thật ở U5 |
| US2.2 | U2 | u2-forest | Cảnh giác và lý do bọ bay |
| US2.3 | U2 | u2-forest | Vạch canh giờ và chấm kết quả |
| US2.4 | U2 | u2-forest | Túi và sức chứa; AC2.4.3 thử lại khi có kệ ở U3 |
| US3.1 | U3 | u3-homes | Cấp và trả nhà |
| US3.2 | U3 | u3-homes | Kệ, dời và đổi chỗ; mức 12 kệ và 80 chỗ thử bằng hồ sơ dựng sẵn |
| US3.3 | U3 | u3-homes | Ghé nhà, chỉ xem |
| US3.4 | U3 | u3-homes | Xu từ kệ |
| US3.5 | U3 | u3-homes | Cho ăn và lên cấp |
| US3.6 | U3 | u3-homes | Thả bọ |
| US3.7 | U3 | u3-homes | Vợt và đồ trang trí mua bằng xu |
| US4.1 | U4 | u4-duels | Lời mời hai phía |
| US4.2 | U4 | u4-duels | Chọn bọ, cùng cấp |
| US4.3 | U4 | u4-duels | Lượt đấu |
| US4.4 | U4 | u4-duels | Mọi cách kết thúc |
| US4.5 | U4 | u4-duels | Thưởng và giới hạn |
| US5.1 | U5 | u5-shop | Vé thêm chỗ, giá, huỷ, không bán khi đang đấu |
| US5.2 | U5 | u5-shop | Vé x2 |
| US5.3 | U5 | u5-shop | Mật và bảng tỉ lệ |
| US5.4 | U5 | u5-shop | Hoá đơn |
| US5.5 | U5 | u5-shop | Đồ đẹp giá Robux |
| US6.1 | U6 | u6-polish | Sáu gợi ý |
| US6.2 | U1; U6 | u1-foundation; u6-polish | U1 làm bảng chữ và kiểm thử thiếu câu; U6 thử mọi màn hình ở hai ngôn ngữ |
| US6.3 | U2; U4; U6 | u2-forest; u4-duels; u6-polish | U2 và U4 cần ghi nhận "đạt" khi chơi thử; U6 làm và duyệt 12 mô hình |
| US6.4 | U6 | u6-polish | Âm thanh |
| US6.5 | U6 | u6-polish | Đo trên điện thoại |
| US6.6 | U6 | u6-polish | Các bước đầu và tỉ lệ quay lại |
| US6.7 | U6 | u6-polish | Đo khi server đầy |
| US6.8 | U6 | u6-polish | Đánh dấu hết bảng kiểm tra; mỗi phần trước đã tự theo quy tắc chung |
| US7.1 | U1; U2; U4; U5 | u1-foundation; u2-forest; u4-duels; u5-shop | U1 chặn sai kiểu và dồn dập; U2 chặn bắt gian; U4 chặn dùng bọ người khác; U5 chặn nhận món chưa trả tiền |

## Câu chuyện trải nhiều phần

US6.2, US6.3 và US7.1. Mỗi phần chỉ chịu trách nhiệm cho việc ghi ở cột cuối.

## Màn hình thuộc phần nào

| Màn hình | Phần |
|---|---|
| M1 HUD | U1 làm khung, ô xu và khung bảng nhỏ `[=]`; U2 thêm ô túi; U3 thêm nút Về nhà; U4 thêm mục mời đấu và việc ẩn HUD trong trận; U5 thêm đồng hồ mật và nút cửa hàng; U6 thêm gợi ý và mục bật tắt tiếng |
| M2, M3 | U2; U3 bật nút Về nhà ở M3 |
| M4 | U2 làm phần xem và nút chỉ đường, nằm trong HomeUI; U3 thêm ba nút thao tác |
| M5, M6, M7, M8, M18 | U3; riêng khung hỏi lại của M6 do U1 làm, nhãn x2 ở M5 do U5 làm |
| M9, M10, M11, M12, M13 | U4; riêng nhãn x2 ở M13 do U5 làm |
| M14, M15 | U5 |
| M16 | U1 |
| M17 | U3 làm danh sách và món giá xu; U5 thêm món giá Robux |

| Thành phần ở `interaction-spec.md` | Phần |
|---|---|
| Button, ConfirmDialog, bảng nổi | U1 |
| BeetleCard, RarityTag, AlertBar, TimingBar | U2 |
| DuelTimer, MovePicker | U4 |
| HintToast | U6 |

## Thứ tự làm trong mỗi phần

1. Chốt con số còn thiếu và viết vào BeetleData.
2. Viết kiểm thử Lune rồi viết luật trong `src/shared`.
3. Viết phần server và đăng ký yêu cầu ở Gateway.
4. Viết màn hình và chữ hai ngôn ngữ.
5. Thử trong Studio theo danh sách, gồm cả gửi yêu cầu sai.
6. Đăng lên game thử nghiệm, chủ dự án thử và duyệt, rồi commit.

## Kiểm tra độ phủ

33 câu chuyện đều có phần thực hiện; mỗi phần trong 6 phần có ít nhất 3 câu chuyện. Không có câu chuyện nào bị hoãn ra ngoài.
