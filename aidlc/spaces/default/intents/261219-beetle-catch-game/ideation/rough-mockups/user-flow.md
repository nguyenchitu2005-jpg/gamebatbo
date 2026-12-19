# User Flow

Dựa trên `intent-statement.md`, `scope-document.md`, `intent-backlog.md` và `docs/y-tuong-game.md`. Số màn hình khớp với `wireframes.md`.

## Vòng chơi chính

```
[Vao game]
    |
    v
[Duoc cap nha trong]
    |
    v
[Vao rung] <-----------------------------+
    |                                    |
    v                                    |
[Bat bo] --bo bay mat--> [Tim con khac] -+
    |                                    |
    | bat duoc                           |
    v                                    |
[Cat vao tui]                            |
    |                                    |
    v                                    |
[Ve nha: dat len ke, cho an] ------------+
    |                                    |
    v                                    |
[Moi nguoi khac dau bo]                  |
    |                                    |
    v                                    |
[Nhan xu va kinh nghiem] ----------------+
```

Mô tả bằng chữ: người chơi vào game, được cấp nhà, vào rừng bắt bọ, mang về trưng bày và cho ăn, đem đi đấu, rồi dùng xu và kinh nghiệm để nuôi tiếp. Cửa hàng Robux mở được từ HUD ở mọi lúc ngoài trận đấu và không nằm trên đường bắt buộc.

## Luồng 1: Bắt con bọ đầu tiên

- **Người thực hiện:** người chơi mới
- **Bắt đầu khi:** vào game lần đầu

1. HUD (màn hình 1) -> người chơi nhìn quanh -> gợi ý chỉ đường vào rừng.
2. Trong rừng -> thấy bọ của riêng mình -> gợi ý "Đi chậm lại".
3. Bắt bọ (màn hình 2) -> rón rén tới gần -> thanh canh giờ hiện ra.
4. Bắt bọ -> bấm Vung vợt đúng lúc -> server xác nhận, hiện tên và bậc bọ.
5. Cất vào túi -> gợi ý về nhà đặt lên kệ.

- **Kết quả:** con bọ đầu tiên nằm trong túi.
- **Khi có lỗi:**
  - Thanh cảnh giác đầy -> bọ bay mất, nói lý do -> tìm con khác.
  - Túi đầy -> báo trước khi vung vợt -> về nhà sắp xếp.

## Luồng 2: Trưng bày và cho ăn

- **Người thực hiện:** người chơi đã có ít nhất một con bọ
- **Bắt đầu khi:** về tới nhà mình

1. Nhà (màn hình 3) -> chọn kệ trống -> mở túi.
2. Túi -> chọn bọ -> bọ xuất hiện trên kệ, bắt đầu sinh xu khi chủ online.
3. Nhà -> chọn Cho ăn -> trừ xu, bọ nhận kinh nghiệm, lên cấp thì to ra.

- **Kết quả:** người khác ghé nhà thấy được bộ sưu tập.
- **Khi có lỗi:**
  - Không đủ xu -> nút tắt, ghi số xu còn thiếu -> chờ kệ sinh xu hoặc đi đấu.
  - Hết kệ -> đổi bọ đang trưng bày, hoặc xem gói thêm kệ.

## Luồng 3: Đấu bọ

- **Người thực hiện:** hai người chơi cùng server
- **Bắt đầu khi:** một người mời, người kia nhận

```
[Moi] --> [Ca hai chon bo] --> [Luot: 8 giay] --> [Tinh ket qua luot]
  |                                 ^                     |
  | tu choi                         |    con mau va       |
  v                                 +---- chua du 15 -----+
[Dong]                                                    |
                                                          | het mau, du 15 luot
                                                          | hoac co nguoi thoat
                                                          v
                                                     [Ket qua]
```

Mô tả bằng chữ: sau khi nhận lời mời, hai bên chọn bọ rồi lặp các lượt 8 giây, cho tới khi một bên hết máu, đủ 15 lượt hoặc có người thoát, rồi sang màn hình kết quả.

1. Mời đấu (màn hình 4) -> mỗi bên chọn 1 bọ -> hai bọ được đưa về cấp của con thấp hơn.
2. Trận đấu (màn hình 5) -> hai bên chọn chiêu cùng lúc trong 8 giây -> server công bố kết quả lượt.
3. Lặp lại, tối đa 15 lượt -> sau đó bên còn nhiều phần trăm máu hơn thắng, bằng nhau thì hoà.
4. Kết quả (màn hình 6) -> cả hai nhận xu và kinh nghiệm, bên thắng nhiều hơn.

- **Kết quả:** cả hai có thưởng, không ai mất bọ.
- **Khi có lỗi:**
  - Không chọn kịp -> tính là Thủ -> trận tiếp tục.
  - Một bên thoát -> tính là thua -> bên kia thấy màn hình thắng.
  - Cặp này đã đủ 3 trận có thưởng trong giờ -> báo trước khi vào -> vẫn đấu được, không có thưởng.

## Luồng 4: Mua Mật may mắn

- **Người thực hiện:** người chơi muốn tăng tỉ lệ gặp bọ hiếm
- **Bắt đầu khi:** mở Cửa hàng từ HUD

1. Cửa hàng (màn hình 7) -> chọn Xem ở Mật may mắn -> mở bảng tỉ lệ.
2. Bảng tỉ lệ (màn hình 8) -> bấm Mua -> Roblox hiện hộp xác nhận thanh toán.
3. Thanh toán xong -> server ghi hoá đơn rồi mới cộng -> HUD hiện thời gian còn lại.

- **Kết quả:** tỉ lệ mới có tác dụng trong 30 phút, chỉ cho người mua.
- **Khi có lỗi:**
  - Bị hạn chế vật phẩm ngẫu nhiên hoặc không kiểm tra được -> món này không hiện.
  - Huỷ thanh toán -> quay lại bảng tỉ lệ, không cộng gì.
  - Mất kết nối sau khi trả tiền -> hoá đơn được xử lý lại khi vào game, chỉ cộng một lần.

## Assumptions & Open Questions

- [assumption] Cửa hàng bị khoá trong lúc đấu để không che đồng hồ 8 giây. Thiết kế chưa nói rõ điểm này.
- [assumption] Vẫn cho đấu khi đã hết lượt nhận thưởng. Thiết kế chỉ giới hạn phần thưởng, không cấm đấu.
