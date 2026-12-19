# Interaction Spec

Cách hoạt động của các thành phần trong `mockups.md`, theo `requirements.md` và `stories.md`. Mã M là số màn hình.

## Quy tắc chung

| Chủ đề | Quy tắc |
|---|---|
| Bảng nổi | Mỗi lúc một bảng. Mở bảng mới thì đóng bảng cũ. Khung hỏi lại là ngoại lệ duy nhất được nằm trên bảng |
| Quay lại bảng trước | Bảng mở từ một bảng khác thì khi đóng sẽ quay lại bảng đó, đúng chỗ đang chọn. Áp dụng cho M4, M5, M17 và M18 |
| Đóng bảng | Nút X, hoặc phím B trên máy tính. Không dùng phím Escape vì Roblox dùng phím đó cho trình đơn riêng |
| Gửi yêu cầu | Bấm là nút tắt ngay và ghi "Đang xử lý" tới khi server trả lời. Sau 5 giây không có trả lời thì hỏi lại server trạng thái hiện tại rồi mới bật nút: đã xong thì hiện kết quả, chưa thì báo "Chưa được, hãy thử lại" |
| Ngoại lệ của mốc 5 giây | Mua bằng Robux: nút giữ "Đang xử lý" tới khi Roblox trả kết quả, không bao giờ tự bật lại. Chọn chiêu: đã chốt thì không mở lại; lượt kết thúc theo đồng hồ của server |
| Kết quả | Chỉ đổi xu, bọ, kệ trên màn hình sau khi server xác nhận |
| Lời mời tới khi đang mở bảng | Lời mời hiện ở cạnh trên, bảng không bị đóng |
| Vào trận | Đóng mọi bảng, trừ hộp thanh toán của Roblox |
| Chuyển động | Dưới 0,3 giây; người chơi bật giảm chuyển động trong Roblox thì bỏ hiệu ứng trượt và nảy |

## Button

| Field | Value |
|---|---|
| Mô tả | Nút hành động; mỗi bảng có tối đa một nút chính |
| Dùng ở | Mọi màn hình |

| Trạng thái | Cách hiện |
|---|---|
| default | Nền đặc, chữ rõ |
| hover, focus | Viền đậm 3 điểm |
| pressed | Thu nhỏ còn 96% |
| disabled | Nền xám, chữ ghi lý do ("Thiếu 70 xu"), không để nút mờ mà không nói vì sao |
| loading | Chữ "Đang xử lý" |

**Tiếp cận:** tối thiểu 44x44 điểm, cách nhau ít nhất 8 điểm; nút chính trên điện thoại cao 56 điểm.

## BeetleCard

| Field | Value |
|---|---|
| Mô tả | Ô một con bọ: hình, tên, bậc, cấp |
| Dùng ở | M4, M7, M11 |

| Trạng thái | Cách hiện |
|---|---|
| default | Tên, nhãn bậc, cấp |
| selected | Viền đậm và dấu tích |
| busy | Nhãn "Đang đấu", không chọn được |
| empty | Khung nét đứt, "(trống)" hoặc nút Đặt bọ |

Tên dài quá một dòng thì cắt bằng dấu ba chấm, và hiện đủ ở dòng "Đã chọn".

## RarityTag

Luôn gồm ba phần: màu nền, tên bậc, số sao. Không bao giờ chỉ hiện màu. Dùng ở M2, M3, M4, M5, M7, M11, M15.

## AlertBar

| Field | Value |
|---|---|
| Mô tả | Mức cảnh giác của bọ, từ 0 tới 100% |
| Dùng ở | M2 |

- Tăng khi đi nhanh hoặc quá gần, giảm dần khi đứng yên hoặc lùi ra.
- Từ 70% hiện thêm biểu tượng "!" cạnh con số.
- Giá trị do server tính; màn hình chỉ làm mượt giữa hai lần nhận.

## TimingBar

| Field | Value |
|---|---|
| Mô tả | Vạch chạy qua lại; bấm khi vạch nằm trong vùng trúng |
| Dùng ở | M2 |

| Trạng thái | Cách hiện |
|---|---|
| hidden | Chưa trong tầm |
| running | Vạch chạy đều |
| resolving | Vạch dừng ở chỗ vừa bấm, chờ server |
| hit, miss | Vùng trúng sáng lên, hoặc chữ "Trượt rồi!" |

- Bấm nút Vung vợt, bấm chuột trái, hoặc phím cách khi thanh đang hiện. Khi đó phím cách không làm nhân vật nhảy.
- Server tự tính vị trí vạch (NFR3). Cách bù độ trễ mạng để người bấm đúng không bị tính trượt thuộc về thiết kế chức năng của phần việc 2.
- Vùng trúng có viền và vạch chéo, không chỉ khác màu.

## DuelTimer

| Field | Value |
|---|---|
| Mô tả | Đồng hồ lượt 8 giây, gồm số và thanh |
| Dùng ở | M12 |

- Số là phần chính, thanh là phụ.
- Còn 3 giây: đổi màu, hiện biểu tượng chuông, kêu một tiếng mỗi giây. Không nhấp nháy.
- Tính theo giờ server. Hết giờ mà chưa chọn thì nút Thủ tự sáng và ghi "Hết giờ: Thủ".

## MovePicker

| Field | Value |
|---|---|
| Mô tả | Bốn chiêu: Húc, Kẹp, Thủ, Hất |
| Dùng ở | M12 |

| Trạng thái | Cách hiện |
|---|---|
| available | Bốn nút có biểu tượng, tên và số phím |
| locked | Chiêu đã chọn có viền đậm; ba nút kia tắt |
| notEnough | Hất ghi "Cần 3 sức" |
| reveal | Hiện chiêu của cả hai và số máu mất trong 2 giây |

- Phím 1 tới 4 chọn chiêu. Giữ ngón tay hoặc rê chuột vào nút thì hiện chiêu đó thắng gì, thua gì.
- Bấm là chốt, không đổi được. Server chỉ báo cho đối thủ là "đã chọn".

## ConfirmDialog

Dùng khi thả bọ (M6) và thoát trận (M12). Nút an toàn đứng trước và được chọn sẵn. Bấm ra ngoài khung không tính là đồng ý.

## HintToast

| Tình huống | Khoá | Hiện ở |
|---|---|---|
| Vào game, chưa vào rừng | `hint.forest` | M1 |
| Lần đầu tới gần bọ | `hint.beetle` | M2 |
| Lần đầu về nhà khi có bọ | `hint.home` | M7 |
| Lần đầu mở Cho ăn | `hint.feed` | M5 |
| Lần đầu chọn bọ để đấu | `hint.duel` | M11 |
| Lần đầu mở cửa hàng Robux | `hint.shop` | M14 |

Mỗi gợi ý hiện một lần cho mỗi tài khoản, và không chặn thao tác nào.

## Bố cục theo màn hình

| Màn hình | Bố cục |
|---|---|
| Điện thoại ngang, cao dưới 500 điểm | Bảng chiếm gần hết chiều rộng; danh sách cuộn; hàng nút dưới luôn thấy; chừa lỗ camera và góc bo |
| Máy tính bảng | Như điện thoại, bảng rộng tối đa 900 điểm |
| Máy tính | Bảng ở giữa; hiện số phím trên nút |

Cần di chuyển ở góc trái dưới và nút nhảy ở góc phải dưới của Roblox không bao giờ bị nút khác đè lên.

## Assumptions & Open Questions

- [assumption] Thời gian chờ 5 giây, mốc 70% và 2 giây xem kết quả lượt là số khởi điểm, chỉnh sau khi chơi thử.
- [assumption] Phím B để đóng bảng có thể trùng với phím của Roblox; kiểm tra trong Studio ở phần việc 2.
