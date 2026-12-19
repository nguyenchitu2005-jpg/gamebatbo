# Entities: u2-forest

Dữ liệu của phần việc U2, theo `unit-of-work.md`, `unit-of-work-story-map.md`, `stories.md`, `requirements.md`, `components.md` và C1, C3, C4, C5 trong `contract-summary.md`. U2 không thêm trường nào vào hồ sơ đã lưu.

```yaml
entities:
  - name: RarityTier
    description: Một bậc hiếm
    attributes:
      - { name: id, type: text, required: true, unique: true, enum: [common, uncommon, rare, epic, legendary] }
      - { name: nameKey, type: text, required: true }
      - { name: stars, type: integer, required: true, min: 1, max: 5 }
      - { name: baseWeight, type: decimal, required: true, constraints: "lớn hơn 0" }
      - { name: luckMultiplier, type: decimal, required: true, min: 1 }
      - { name: hitZoneWidth, type: decimal, required: true, constraints: "lớn hơn 0, nhỏ hơn 1, giảm dần theo bậc" }
  - name: Species
    description: Một loài bọ
    attributes:
      - { name: id, type: text, required: true, unique: true }
      - { name: nameKey, type: text, required: true }
      - { name: tierId, type: "mã bậc", required: true }
      - { name: modelName, type: text, required: true }
      - { name: stats, type: "máu và sức đánh", required: true, constraints: "U2 đặt một mức chung cho mọi loài; U4 cân bằng lại" }
    relationships:
      - { to: RarityTier, cardinality: "nhiều tới 1", direction: "loài thuộc bậc" }
  - name: WildBeetle
    description: Một con bọ hoang của riêng một người chơi; chỉ server giữ, không lưu
    attributes:
      - { name: wildId, type: text, required: true, unique: true }
      - { name: ownerUserId, type: integer, required: true }
      - { name: speciesId, type: "mã loài", required: true }
      - { name: position, type: "vị trí", required: true }
      - { name: alertLevel, type: decimal, required: true, default: 0, min: 0, max: 1 }
      - { name: barStartedAt, type: "giờ đồng bộ", required: false, constraints: "trống khi chủ ở ngoài tầm vung" }
      - { name: missCount, type: integer, required: true, default: 0, min: 0, max: 3 }
      - { name: spawnedAt, type: "giờ đồng bộ", required: true }
    relationships:
      - { to: Species, cardinality: "nhiều tới 1", direction: "con bọ thuộc loài" }
  - name: Beetle
    description: Bọ đã bắt, nằm trong hồ sơ như C1. U2 là nơi đầu tiên tạo ra, với cấp 1 và kinh nghiệm 0
    attributes: []
```

## Danh mục 12 loài

| Bậc | Mã loài | Tiếng Việt | Tiếng Anh |
|---|---|---|---|
| Thường | `ladybird` | Bọ rùa | Ladybird |
| Thường | `dung` | Bọ hung | Dung Beetle |
| Thường | `click` | Bổ củi | Click Beetle |
| Thường | `chafer` | Cánh cam | Green Chafer |
| Khá | `longhorn` | Xén tóc | Longhorn Beetle |
| Khá | `weevil` | Vòi voi | Weevil |
| Khá | `tiger` | Bọ hổ | Tiger Beetle |
| Hiếm | `stag` | Kẹp kìm | Stag Beetle |
| Hiếm | `jewel` | Bọ ngọc | Jewel Beetle |
| Cực hiếm | `rhino` | Kiến vương | Rhinoceros Beetle |
| Cực hiếm | `atlas` | Bọ Atlas | Atlas Beetle |
| Huyền thoại | `hercules` | Bọ Hercules | Hercules Beetle |

`modelName` trùng với mã loài.
