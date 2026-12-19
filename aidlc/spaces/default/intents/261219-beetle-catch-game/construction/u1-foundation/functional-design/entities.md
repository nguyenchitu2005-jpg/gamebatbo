# Entities: u1-foundation

Dữ liệu phần việc U1 tạo ra, theo `unit-of-work.md`, `components.md`, `requirements.md`, `stories.md` và C1 trong `contract-summary.md`. U1 tạo đủ mọi trường của hồ sơ ngay từ đầu; phần sau chỉ dùng tới.

```yaml
entities:
  - name: PlayerProfile
    description: Mọi thứ của một người chơi, lưu qua nhiều lần chơi. Khoá ở nơi lưu là mã người chơi.
    attributes:
      - { name: schemaVersion, type: integer, required: true, default: 1, min: 1 }
      - { name: coins, type: integer, required: true, default: 0, min: 0 }
      - { name: coinRemainder, type: decimal, required: true, default: 0, min: 0, max: "dưới 1" }
      - { name: beetles, type: "bảng theo beetleId", required: true, default: rỗng }
      - { name: nextBeetleNumber, type: integer, required: true, default: 1, min: 1 }
      - { name: ownedRackets, type: "tập mã vợt", required: true, default: "vợt gỗ" }
      - { name: activeRacket, type: "mã vợt", required: true, default: "vợt gỗ", constraints: "phải có trong ownedRackets" }
      - { name: ownedCosmetics, type: "tập mã món", required: true, default: rỗng }
      - { name: activeRacketSkin, type: "mã món", required: false }
      - { name: decorSlots, type: "bảng theo số chỗ viết dạng chữ", required: true, default: rỗng }
      - { name: ownedPasses, type: "tập mã vé", required: true, default: rỗng }
      - { name: luckSecondsLeft, type: decimal, required: true, default: 0, min: 0 }
      - { name: receipts, type: "danh sách ReceiptRecord", required: true, default: rỗng, max: 100 }
      - { name: rewardedDuels, type: "danh sách RewardedDuel", required: true, default: rỗng }
      - { name: seenHints, type: "tập khoá gợi ý", required: true, default: rỗng }
      - { name: funnelSteps, type: "tập khoá bước", required: true, default: rỗng }
    constraints:
      - Trường lạ do bản mới hơn ghi vào được giữ nguyên khi lưu
    relationships:
      - { to: Beetle, cardinality: "1 tới nhiều", direction: "hồ sơ chứa bọ" }
      - { to: ReceiptRecord, cardinality: "1 tới nhiều", direction: "hồ sơ chứa hoá đơn" }
      - { to: RewardedDuel, cardinality: "1 tới nhiều", direction: "hồ sơ chứa trận" }
  - name: ClientProfile
    description: Bản của hồ sơ gửi cho máy người chơi. Không có receipts, rewardedDuels, funnelSteps, schemaVersion, coinRemainder và nextBeetleNumber.
    attributes: []
    relationships:
      - { to: PlayerProfile, cardinality: "1 tới 1", direction: "tạo từ hồ sơ" }
  - name: RequestRule
    description: Một loại yêu cầu mà máy người chơi được gửi.
    attributes:
      - { name: name, type: text, required: true, unique: true }
      - { name: fields, type: "bảng tên trường tới kiểu", required: true }
      - { name: perSecond, type: integer, required: true, min: 1 }
  - name: TextEntry
    description: Một câu chữ ở hai ngôn ngữ.
    attributes:
      - { name: key, type: text, required: true, unique: true }
      - { name: vi, type: text, required: true }
      - { name: en, type: text, required: true }
    constraints:
      - Hai bản có cùng tập chỗ trống
```

Chỉ PlayerProfile được lưu. Beetle, ReceiptRecord và RewardedDuel có hình dạng như C1; U1 khai báo nhưng chưa tạo con nào.
