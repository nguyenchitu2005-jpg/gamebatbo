# Design System Mapping

Dự án chưa có bộ giao diện sẵn. Bản này đặt ra một bộ nhỏ, dựng từ thành phần có sẵn của Roblox, đủ cho các màn hình ở `mockups.md` và yêu cầu NFR10 trong `requirements.md`. Không thêm thư viện giao diện ngoài.

## Màu

Mọi màu nằm chung trong một file. Cột tương phản tính theo công thức WCAG; chữ cần từ 4,5, hình và thanh cần từ 3.

| Tên | Mã màu | Dùng cho | Đặt cùng | Tương phản |
|---|---|---|---|---|
| `ink` | #2B2140 | Chữ chính | `paper` | 14,22 |
| `paper` | #FFF8E7 | Nền bảng | `ink` | 14,22 |
| `primary` | #1F7A3D | Nút chính | chữ trắng | 5,37 |
| `danger` | #B3261E | Nút thả, thoát | chữ trắng | 6,54 |
| `danger` | #B3261E | Thanh máu | `track` | 4,70 |
| `energy` | #006978 | Thanh sức | `track` | 4,59 |
| `alert` | #B45309 | Thanh cảnh giác | `track` | 3,61 |
| `hitZone` | #1F7A3D | Vùng trúng, có thêm vạch chéo | `track` | 3,86 |
| `xp` | #6A4FB3 | Thanh kinh nghiệm | `track` | 4,47 |
| `highlight` | #FFE9A8 | Nền cột đang áp dụng ở M15, nền dòng gợi ý | `ink` | 12,53 |
| `track` | #E0DAD0 | Nền của thanh, nút tắt | `inkSoft` | 4,85 |
| `inkSoft` | #5F5870 | Chữ phụ | `paper` | 6,36 |

## Màu bậc hiếm

| Bậc | Mã màu | Chữ | Sao | Tương phản |
|---|---|---|---|---|
| Thường | #5E6B73 | trắng | `*` | 5,49 |
| Khá | #2E7D32 | trắng | `**` | 5,13 |
| Hiếm | #1565C0 | trắng | `***` | 5,75 |
| Cực hiếm | #7B1FA2 | trắng | `****` | 8,20 |
| Huyền thoại | #FFC233 | `ink` | `*****` | 9,34 |

## Chữ và khoảng cách

| Tên | Giá trị | Dùng cho |
|---|---|---|
| `title` | 28, đậm | Tiêu đề bảng, kết quả trận |
| `timer` | 48, đậm | Đồng hồ lượt đấu |
| `body` | 18 | Nội dung |
| `small` | 14 | Ghi chú; không dùng cho thông tin quan trọng |
| Khoảng cách | 4, 8, 16, 24 | Mọi khoảng trống |
| Bo góc | 12 | Bảng, nút, ô bọ |

Kiểu chữ: ưu tiên kiểu tròn, thân thiện có sẵn của Roblox. **Phải thử đủ dấu tiếng Việt trước khi chọn** (ví dụ "Cực hiếm", "Huyền thoại", "Đặt bọ"); thiếu dấu thì dùng kiểu mặc định của Roblox.

## Thành phần

| Thành phần ở `interaction-spec.md` | Dựng từ | Ghi chú |
|---|---|---|
| Bảng nổi | `ScreenGui`, `Frame`, `UICorner`, `UISizeConstraint` | Một khung dùng chung cho M4 tới M16 |
| Button | `TextButton`, `UICorner`, `UIStroke` | Một hàm tạo nút dùng chung |
| BeetleCard | `ImageButton`, `TextLabel`, `UIStroke` | Hình bọ là ảnh tạm tới khi có mô hình |
| RarityTag | `TextLabel`, `UICorner` | Một chỗ duy nhất quyết định màu, tên và sao |
| AlertBar, máu, sức, kinh nghiệm | `Frame` lồng `Frame` | Một thanh dùng chung, luôn kèm số |
| TimingBar, DuelTimer | `Frame`, `TextLabel` | Riêng từng cái |
| Danh sách túi, kệ | `ScrollingFrame`, `UIGridLayout` | Tối đa 80 ô, không cần tải từng phần |
| Nút gần người chơi và kệ | `ProximityPrompt` | Có sẵn cho cả chạm và bàn phím |
| Thanh toán | Hộp của Roblox | Không tự vẽ |

## Biểu tượng

Húc, Kẹp, Thủ, Hất, xu, túi, kệ, mật, chuông, cảnh báo. Mỗi biểu tượng luôn đi kèm chữ, trừ nút đóng X.

## Tên trong code

Theo `team-practices.md`: file dùng `PascalCase`, hàm và biến dùng `camelCase`, hằng số dùng `UPPER_SNAKE_CASE`.

## Assumptions & Open Questions

- [assumption] Tên thành phần Roblox ở trên lấy từ hiểu biết chung, chưa chạy thử trong dự án này.
