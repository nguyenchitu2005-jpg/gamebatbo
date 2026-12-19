# Functional Spec: u5-shop

Cửa hàng Robux: bán bốn loại món, trả tiền thì nhận được đúng một lần. Thực hiện US5.1 tới US5.5, theo `unit-of-work.md`, `unit-of-work-story-map.md`, `stories.md`, `requirements.md`, `components.md` và `contract-summary.md`.

## Hai đường cấp hàng

```mermaid
flowchart TD
  A[shop.buy] --> B{kiểm tra BR1}
  B -- không đạt --> C[từ chối]
  B -- đạt --> D[hộp thanh toán của Roblox]
  D -- không mua --> E[shop.result: purchaseCancelled]
  D -- vé --> F[hỏi Roblox có vé chưa] --> G[grantPass]
  D -- mật --> H[Roblox gửi hoá đơn] --> I[applyReceipt rồi chờ lưu] --> J[PurchaseGranted]
```

<!-- Text fallback: shop.buy qua kiểm tra thì mở hộp thanh toán; không mua thì báo huỷ; vé thì hỏi lại Roblox rồi mới ghi; mật thì chờ hoá đơn, ghi, lưu xong mới xác nhận. -->

## Thành phần

| Nơi | Việc |
|---|---|
| `src/server/Shop.luau` | `shop.status`, `shop.buy`, `ProcessReceipt`, kiểm vé khi vào game, PolicyService, trạng thái chờ, cây vợt cầm tay |
| `ProfileRules` | `applyReceipt`, `grantPass`, `useLuck` |
| `Progression` | `addLuck` |
| `PlayerData` | Nhịp 10 giây sẵn có trừ thêm thời gian mật |
| `ShopUI` | M14, M15, món Robux trong M17, nút cửa hàng và đồng hồ mật trên M1; nhãn x2 ở M5 |
| `BeetleData` | Danh sách món, mã hàng theo game (để trống), 4 món đồ đẹp |
| File bản đồ | 2 hình tạm: cây vàng, đài phun |

## Mã hàng và lúc chưa tạo món

Mã hàng để trống cho tới khi chủ dự án tạo món trong game thử. Trong lúc đó mọi món ghi "Chưa mở bán" và `shop.buy` trả về `notFound`. Code chạy được mà không cần món nào; muốn thử mua thật thì cần mã.

## Tình huống lỗi

| Tình huống | Kết quả |
|---|---|
| Mất kết nối sau khi trả tiền mật | Roblox gửi lại hoá đơn ở lần vào sau; server chờ hồ sơ mở xong rồi cộng |
| Lưu không xong | Chưa xác nhận; lần gửi lại thấy `purchaseId` đã có thì không cộng thêm |
| Mua vé nhưng Roblox chưa xác nhận kịp | Báo vào lại game; BR3.1 cấp |
| Mua xong khi đang đấu | Vẫn cấp, không đụng tới trận |
| Hỏi giá lỗi | Nút tắt, thử lại khi mở lại bảng |

## Màn hình

- M14 và M15 theo `mockups.md`, riêng M15 liệt kê đủ 12 loài gom theo bậc (BR4.4), cuộn được. Đang dùng mật thì M15 ghi thời gian còn lại.
- M17 thêm 2 đồ trang trí Robux vào tab Trang trí, 2 vợt đẹp và dòng "Hình gốc" vào tab Vợt đẹp.
- Vợt đẹp: nhân vật cầm một cây vợt tạm (cán và vòng), màu theo hình đang dùng, để người khác thấy. Dựng trong `Shop` mỗi lần nhân vật hiện ra.

## Cần chủ dự án

Tạo 7 món trong game thử (2 vé, 4 đồ đẹp, 1 món mua nhiều lần), đặt giá và đưa mã. Đây là việc liên quan tiền thật nên luôn hỏi trước. Khi tạo Mật may mắn phải để tắt bán ngoài game (trang cửa hàng của Roblox), để không ai mua mà bỏ qua bảng tỉ lệ và việc kiểm tra hạn chế. Mua thử đủ món là điều kiện trước khi phát hành.
