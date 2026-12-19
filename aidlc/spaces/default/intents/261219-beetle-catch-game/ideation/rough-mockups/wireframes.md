# Wireframes (bản phác thô)

Dựa trên `intent-statement.md` (người chơi phổ thông trên Roblox), `scope-document.md` (6 phần việc của bản đầu), `intent-backlog.md` (thứ tự ưu tiên), thiết kế đã chốt trong `docs/y-tuong-game.md` và các câu trả lời ở `rough-mockups-questions.md`.

**Cách đọc:** chữ trong khung viết không dấu để các cột thẳng hàng; giao diện thật dùng chữ có dấu. Tên bọ, tên người chơi, số xu, số cấp và phần trăm máu chỉ là ví dụ. Những điểm ghi **(đề xuất)** chưa có trong thiết kế đã chốt, bạn có thể đổi.

## Quy ước chung

- **Phong cách:** tươi sáng, dễ thương, nhiều màu (Q2).
- **Thiết bị:** máy tính và điện thoại; không tối ưu riêng cho tay cầm (Q3).
- **Bậc hiếm luôn có ba dấu hiệu:** màu, tên bậc và số sao, để người mù màu vẫn phân biệt được (Q4). Cách dùng số sao là đề xuất.

| Bậc | Thường | Khá | Hiếm | Cực hiếm | Huyền thoại |
|---|---|---|---|---|---|
| Ký hiệu (đề xuất) | `*` | `**` | `***` | `****` | `*****` |

- **Điện thoại (đề xuất):** nút chính nằm ở nửa dưới, trong tầm ngón cái, không đè lên cần di chuyển và nút nhảy của Roblox; mỗi nút tối thiểu 44x44 điểm.

## Cấu trúc thông tin

```
HUD chung (luon hien khi di lai)
  |
  +-- Bat bo        (mo khi toi gan bo trong rung)
  +-- Nha           (mo khi dung o ke trong nha)
  |     +-- Tui bo
  |     +-- Cho an
  |     +-- Trang tri
  +-- Dau bo        (mo khi moi hoac duoc moi)
  |     +-- Chon bo
  |     +-- Tran dau
  |     +-- Ket qua
  +-- Cua hang Robux
        +-- Bang ti le Mat may man
```

## Màn hình 1: HUD chung

```
+------------------------------------------------+
| Xu: 1250   Tui: 12/30            Mat: 24:10    |
|                                                |
|    (the gioi 3D: rung / nha / nguoi choi khac) |
|                                                |
| [ Goi y: Di cham lai de bo khong canh giac ]   |
|                                                |
| [Tui]        [Cua hang]        [Ve nha]        |
+------------------------------------------------+
```

- "Mật" chỉ hiện khi mật may mắn đang có tác dụng; bấm vào để mở bảng tỉ lệ, vì thiết kế yêu cầu hiện tỉ lệ cả khi đang dùng.
- Dòng gợi ý là phần hướng dẫn người mới (Q5): hiện ở lần đầu gặp từng tình huống, không có màn hình hướng dẫn riêng.
- **Trạng thái khác:** đang tải dữ liệu thì hiện "Đang tải bộ sưu tập" và chưa cho bắt, đấu hay mua. Không tải được thì báo rõ và mời vào lại game. Túi đầy thì số "30/30" kèm chữ "Đầy".
- **Tiếp cận:** không có tiêu đề (lớp phủ); vùng trên là trạng thái, vùng dưới là điều hướng; bàn phím bắt đầu từ nút Túi.

## Màn hình 2: Bắt bọ

```
+------------------------------------------------+
| Bo: Hiem [***]                       [Roi di]  |
|                                                |
| Canh giac: [#########-----------] 45%          |
|                                                |
| (bo tren than cay, 3D)                         |
|                                                |
| Canh gio:  |------[=====]----^-------|         |
|               [  VUNG VOT  ]                   |
+------------------------------------------------+
```

- Thanh cảnh giác đầy thì bọ bay mất. Đi nhanh hoặc lại quá gần làm thanh tăng.
- Thanh canh giờ chỉ hiện khi đã tới đủ gần. Vùng `[=====]` hẹp dần theo bậc hiếm.
- **Trạng thái khác:** bắt được thì hiện tên bọ, bậc và nút "Cất vào túi". Bọ bay mất thì nói lý do ("Bạn đi quá nhanh"). Túi đầy thì báo trước khi vung vợt, kèm lối về nhà.
- **Tiếp cận:** tiêu đề cấp 2 là tên và bậc bọ; vùng chính là hai thanh; phím vung vợt đặt sẵn, không cần di chuột. Mức cảnh giác có số phần trăm, không chỉ dựa vào màu.

## Màn hình 3: Nhà và trưng bày

```
+------------------------------------------------+
| Nha cua: Ban                   Ke: 2/6         |
| +-----------+ +-----------+ +-----------+      |
| | Bo A      | | Bo B      | | (trong)   |      |
| | Hiem ***  | | Kha **    | | [Dat bo]  |      |
| | Cap 7     | | Cap 3     | |           |      |
| +-----------+ +-----------+ +-----------+      |
|                                                |
| Xu tu ke: dang sinh (khi ban online)           |
| [Cho an]  [Doi bo]  [Trang tri]  [Tui 12/30]   |
+------------------------------------------------+
```

- Khung vẽ 3 trên 6 kệ; các kệ còn lại cuộn hoặc xếp hàng thứ hai.
- Cho ăn hiện trước giá xu và lượng kinh nghiệm nhận được; bọ lên cấp thì to ra ngay trên kệ.
- **Trạng thái khác:** chưa có bọ thì hiện "Chưa có bọ nào. Vào rừng bắt con đầu tiên" kèm nút chỉ đường. Không đủ xu thì nút Cho ăn tắt và ghi số xu còn thiếu. Ghé nhà người khác thì chỉ xem, không có hàng nút dưới.
- **Tiếp cận:** tiêu đề cấp 1 là tên nhà, cấp 2 là từng kệ; vùng chính là lưới kệ; bàn phím bắt đầu từ kệ đầu tiên.

## Màn hình 4: Mời đấu và chọn bọ

```
+------------------------------------------------+
| Loi moi dau tu: NguoiChoiB                     |
|                                                |
| Chon 1 bo de dau:                              |
| [Bo A - Hiem *** - Cap 7]                      |
| [Bo B - Kha **   - Cap 3]                      |
|                                                |
| Hai bo se duoc dua ve cap cua con thap hon     |
|     [Tu choi]              [Vao dau]           |
+------------------------------------------------+
```

- Câu "đưa về cấp của con thấp hơn" giải thích luật cân bằng trước khi vào trận.
- **Trạng thái khác:** bên kia từ chối, rời server hoặc đang đấu thì báo và đóng. Chưa có bọ thì nút Vào đấu tắt, kèm lối vào rừng. Cặp này đã nhận thưởng đủ 3 trận trong giờ thì báo trước là trận này không có thưởng.
- **Tiếp cận:** tiêu đề cấp 1 là lời mời; vùng chính là danh sách bọ; bàn phím bắt đầu từ con bọ đầu tiên.

## Màn hình 5: Trận đấu

```
+------------------------------------------------+
|                 THOI GIAN: 6                   |
|           [##################------]           |
|                                                |
| BAN: Bo A                DOI THU: Bo C         |
| Mau [######----] 60%     Mau [########--] 80%  |
| Suc [****-] 4/5          Suc [*----] 1/5       |
|                                                |
| Luot 4/15   Luot truoc: ban Huc, doi thu Hat   |
| [1 HUC]  [2 KEP]  [3 THU]  [4 HAT -3 suc]      |
+------------------------------------------------+
```

- Đồng hồ 8 giây lớn nhất và nằm trên cùng (Q6), vì hết giờ tính là Thủ.
- Nút Hất tắt khi chưa đủ 3 sức, kèm số sức còn thiếu.
- Chọn xong thì nút sáng lên và hiện "Đang chờ đối thủ"; không lộ chiêu của nhau trước khi lượt kết thúc.
- **Gợi ý khắc chế (đề xuất):** giữ hoặc rê vào một chiêu thì hiện "Húc thắng Kẹp, Kẹp thắng Thủ, Thủ thắng Húc".
- **Trạng thái khác:** sắp hết giờ thì đồng hồ đổi màu và nhấp nháy chậm, dưới 3 lần mỗi giây. Đối thủ thoát thì trận kết thúc, báo bạn thắng. Nút thoát hỏi lại, vì thoát tính là thua.
- **Tiếp cận:** tiêu đề cấp 1 là đồng hồ; vùng trên là trạng thái, vùng dưới là chiêu; phím 1 đến 4 chọn chiêu. Máu và sức đều có số.

## Màn hình 6: Kết quả trận

```
+------------------------------------------------+
|                  BAN THANG!                    |
|                                                |
| Mau con lai: 45%  -  20%                       |
| Thuong: +xu, +kinh nghiem                      |
| Da nhan thuong voi nguoi nay: 2/3 tran/gio     |
|                                                |
|     [Dau lai]              [Ve rung]           |
+------------------------------------------------+
```

- Ba kết quả: thắng, thua, hoà. Bên thua vẫn thấy phần xu và kinh nghiệm của mình.
- **Trạng thái khác:** hết lượt nhận thưởng thì dòng thưởng ghi "Không có thưởng, đã đủ 3 trận với người này trong giờ".
- **Tiếp cận:** tiêu đề cấp 1 là kết quả bằng chữ; vùng chính là phần thưởng; bàn phím bắt đầu từ nút Đấu lại.

## Màn hình 7: Cửa hàng Robux

```
+------------------------------------------------+
| CUA HANG ROBUX                           [X]   |
|                                                |
| +6 ke, +50 cho tui      (vinh vien)  [Mua]     |
| x2 kinh nghiem          (vinh vien)  [Da mua]  |
| Mat may man 30 phut     (mua lai)    [Xem]     |
| Trang tri, vot dep      (vinh vien)  [Xem]     |
+------------------------------------------------+
```

- Giá Robux chưa được chốt trong thiết kế nên khung chưa ghi số; giao diện thật hiện giá ngay trên nút mua.
- Mật may mắn không có nút mua thẳng: phải mở bảng tỉ lệ trước.
- **Trạng thái khác:** khi Roblox hạn chế vật phẩm ngẫu nhiên trả phí, hoặc không kiểm tra được, dòng Mật may mắn biến mất hẳn. Mua lỗi hoặc huỷ thì báo "Chưa mua, bạn không bị trừ Robux" chỉ khi Roblox xác nhận giao dịch không thành công.
- **Tiếp cận:** tiêu đề cấp 1 là tên cửa hàng, cấp 2 là từng món; vùng chính là danh sách; bàn phím bắt đầu từ món đầu tiên, phím thoát để đóng.

## Màn hình 8: Bảng tỉ lệ Mật may mắn

```
+------------------------------------------------+
| MAT MAY MAN - 30 PHUT                    [X]   |
|                                                |
| Bac                 Goc      Khi dung          |
| Thuong *            60%      52,17%            |
| Kha **              25%      21,74%            |
| Hiem ***            10%      17,39%            |
| Cuc hiem ****       4%       6,96%             |
| Huyen thoai *****   1%       1,74%             |
|                                                |
|     [Huy]                  [Mua - Robux]       |
+------------------------------------------------+
```

- Số lấy đúng từ bảng tỉ lệ đã chốt. Mở lại được từ HUD khi đang dùng; lúc đó hiện thời gian còn lại.
- **Tiếp cận:** tiêu đề cấp 1 là tên món; vùng chính là bảng; bàn phím bắt đầu từ nút Huỷ để tránh mua nhầm.

## Assumptions & Open Questions

- [assumption] Giá Robux của bốn sản phẩm chưa có trong thiết kế; cần chốt trước khi làm cửa hàng.
- [assumption] Bậc hiếm hiện ra ngay khi tới gần bọ, trước khi bắt. Thiết kế chưa nói rõ điểm này.
- [assumption] Cho phép bắt đầu mời đấu bằng cách tới gần và chọn người chơi khác; thiết kế chỉ nói "mời người chơi khác".
