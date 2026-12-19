# Unit Test Instructions: u5-shop

## Chuẩn bị

```bash
rokit install
```

Không cần Studio hay mạng để chạy kiểm thử.

## Chạy kiểm thử của phần này

```bash
lune run tests BeetleData Progression ProfileRules Requests Strings Spawn
```

## Mức cần đạt

- Cùng một `purchaseId` xử lý hai lần chỉ cộng một lần; danh sách hoá đơn không quá 100.
- Còn 10 phút mua thêm thành 40 phút; trừ thời gian không xuống dưới 0.
- Cấp vé hai lần không đổi gì; thêm chỗ cho 12 kệ và 80 chỗ; x2 nhân đôi.
- Tỉ lệ 12 loài cộng đúng 100,00% ở cả hai cột và khớp với hàm quay bọ.
- Vợt đẹp và đồ Robux không đổi vùng trúng hay tỉ lệ.
- Ít nhất 80% số dòng của `src/shared` được chạy qua (`lune run tools/coverage`).
- `src/server` và `src/client` thử bằng tay.

## Giả lập

Không giả lập dịch vụ Roblox trong kho code.

## Danh sách thử tay trong Studio

1. Chưa có mã hàng: mọi món ghi "Chưa mở bán", không lỗi trong Output.
2. Có mã trong game thử: mua đủ 7 món; huỷ một lần, không được cộng gì.
3. Mua mật hai lần: thời gian cộng dồn; thoát rồi vào lại còn nguyên.
4. Bảng tỉ lệ hiện trước khi mua và khi bấm đồng hồ.
5. Mua vé: 12 kệ, 80 chỗ; x2 ở cho ăn và đấu; vào lại vẫn còn.
6. Trong trận không thấy nút cửa hàng.
7. Vợt đẹp: người khác thấy màu vợt đổi, vùng trúng như cũ.
8. Gửi `shop.buy` món lạ hoặc khi đang đấu: bị từ chối.
