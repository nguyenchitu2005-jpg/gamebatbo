# Entities: u5-shop

Dữ liệu của phần việc U5, theo `unit-of-work.md`, `unit-of-work-story-map.md`, `stories.md`, `requirements.md`, `components.md` và `contract-summary.md`. Không thêm trường mới vào hồ sơ: `ownedPasses`, `luckSecondsLeft`, `receipts` đã có từ U1.

```yaml
entities:
  - name: Product
    description: Một món bán bằng Robux, khai trong BeetleData
    attributes:
      - { name: productKey, type: text, required: true, unique: true }
      - { name: kind, type: text, required: true, enum: [luck, pass] }
      - { name: seconds, type: integer, required: false, constraints: "chỉ có ở luck" }
  - name: StoreIds
    description: Mã hàng trên Roblox theo từng game, vì game thử và game công khai có mã khác nhau
    attributes:
      - { name: gameId, type: integer, required: true, unique: true }
      - { name: ids, type: "productKey tới mã số", required: true }
  - name: ReceiptRecord
    description: Hoá đơn đã cộng, lưu trong hồ sơ
    attributes:
      - { name: purchaseId, type: text, required: true, unique: true }
      - { name: productKey, type: text, required: true }
      - { name: grantedAt, type: "giờ tuyệt đối", required: true }
  - name: PendingPurchase
    description: Hộp thanh toán đang mở; chỉ trong bộ nhớ server
    attributes:
      - { name: userId, type: integer, required: true }
      - { name: productKey, type: text, required: true }
      - { name: openedAt, type: "giờ tuyệt đối", required: true }
```

## Danh sách món

| `productKey` | Loại | Giá khởi điểm (đặt trên Roblox) | Tác dụng |
|---|---|---|---|
| `extraSpace` | Vé vĩnh viễn | 199 | 12 kệ, 80 chỗ túi |
| `doubleXp` | Vé vĩnh viễn | 299 | x2 kinh nghiệm |
| `luck30` | Món mua nhiều lần | 49 | Mật may mắn 30 phút |
| `goldTree` | Vé vĩnh viễn | 99 | Đồ trang trí |
| `fountain` | Vé vĩnh viễn | 99 | Đồ trang trí |
| `goldNet` | Vé vĩnh viễn | 99 | Hình vợt vàng |
| `starNet` | Vé vĩnh viễn | 99 | Hình vợt sao |

Giá chỉ đặt trên trang Roblox, không ghi trong code. Bảy món này chỉ được tạo khi chủ dự án đồng ý.
