# Entities: u3-homes

Dữ liệu của phần việc U3, theo `unit-of-work.md`, `unit-of-work-story-map.md`, `stories.md`, `requirements.md`, `components.md` và C1, C2, C4, C6, C8 trong `contract-summary.md`. U3 không thêm trường nào vào hồ sơ đã lưu; các trường đã có sẵn từ U1.

```yaml
entities:
  - name: HomeSlot
    description: Một trong 12 căn nhà; chỉ server giữ, không lưu
    attributes:
      - { name: homeNumber, type: integer, required: true, unique: true, min: 1, max: 12 }
      - { name: ownerUserId, type: integer, required: false, unique: true, constraints: "trống khi chưa có chủ" }
    relationships:
      - { to: PlayerProfile, cardinality: "0 hoặc 1 tới 0 hoặc 1", direction: "nhà có chủ" }
  - name: Food
    description: Một loại thức ăn mua bằng xu, dùng ngay, không cất trong túi
    attributes:
      - { name: id, type: text, required: true, unique: true, enum: [small, medium, large] }
      - { name: nameKey, type: text, required: true }
      - { name: coinPrice, type: integer, required: true, constraints: "lớn hơn 0" }
      - { name: xp, type: integer, required: true, constraints: "lớn hơn 0" }
  - name: Cosmetic
    description: Đồ trang trí hoặc hình vợt. U3 chỉ tạo đồ trang trí giá xu
    attributes:
      - { name: id, type: text, required: true, unique: true }
      - { name: nameKey, type: text, required: true }
      - { name: kind, type: text, required: true, enum: [decor, racketSkin] }
      - { name: coinPrice, type: integer, required: false, constraints: "có đúng một trong hai: coinPrice hoặc productKey" }
      - { name: productKey, type: text, required: false }
  - name: DecorPlacement
    description: Một món đang đặt ở một chỗ; nằm trong decorSlots của hồ sơ
    attributes:
      - { name: slot, type: text, required: true, unique: true, enum: ["1", "2", "3", "4", "5", "6", "7", "8"] }
      - { name: cosmeticId, type: "mã món", required: true, unique: true }
    relationships:
      - { to: Cosmetic, cardinality: "nhiều tới 1", direction: "chỗ đặt dùng món" }
  - name: Activity
    description: Người chơi đang bận việc gì trong một trận, đúng như C2; chỉ server giữ, không lưu
    attributes:
      - { name: userId, type: integer, required: true, unique: true }
      - { name: state, type: text, required: true, enum: [picking, inDuel, viewingResult] }
      - { name: duelId, type: text, required: true }
      - { name: beetleId, type: text, required: false, constraints: "con bọ đang bị khoá; trống khi chưa chọn và khi đang xem kết quả" }
      - { name: since, type: "giờ đồng bộ", required: true }
```

## Giá trị cân bằng

| Số | Giá trị |
|---|---|
| Cấp tối đa | 20 |
| Kinh nghiệm từ cấp n lên n + 1 | 25 x (n + 1) |
| Xu mỗi phút theo bậc | 2, 3, 4, 6, 10, cộng 10% mỗi cấp |
| Xu khi thả theo bậc | 5, 10, 20, 40, 100, cộng 25% mỗi cấp |
| Thức ăn nhỏ, vừa, lớn | +10 giá 20; +50 giá 90; +200 giá 320 |
