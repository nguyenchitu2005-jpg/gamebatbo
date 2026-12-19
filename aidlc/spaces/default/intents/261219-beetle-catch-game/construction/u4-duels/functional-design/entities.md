# Entities: u4-duels

Dữ liệu của phần việc U4, theo `unit-of-work.md`, `unit-of-work-story-map.md`, `stories.md`, `requirements.md`, `components.md` và C1 tới C4, C6 trong `contract-summary.md`. Lời mời và trận chỉ nằm trong bộ nhớ server (ADR-006). U4 không thêm trường nào vào hồ sơ đã lưu; `rewardedDuels` đã có sẵn từ U1.

```yaml
entities:
  - name: DuelInvite
    description: Một lời mời đang chờ trả lời; không lưu
    attributes:
      - { name: inviteId, type: text, required: true, unique: true }
      - { name: fromUserId, type: integer, required: true, unique: true }
      - { name: toUserId, type: integer, required: true, unique: true, constraints: "khác fromUserId" }
      - { name: expiresAt, type: "giờ đồng bộ", required: true }
  - name: Duel
    description: Một trận đang chọn bọ hoặc đang đấu; không lưu
    attributes:
      - { name: duelId, type: text, required: true, unique: true, constraints: "không trùng giữa các server, vì được ghi vào hồ sơ" }
      - { name: phase, type: text, required: true, enum: [picking, fighting, showingTurn, ended] }
      - { name: turn, type: integer, required: true, min: 0, max: 15 }
      - { name: endsAt, type: "giờ đồng bộ", required: true }
      - { name: outcome, type: "kết quả và lý do", required: false }
    relationships:
      - { to: Fighter, cardinality: "1 tới 2", direction: "trận gồm hai bên" }
  - name: Fighter
    description: Một bên trong trận, với chỉ số đã đưa về cùng cấp
    attributes:
      - { name: userId, type: integer, required: true }
      - { name: beetleId, type: text, required: false, constraints: "trống cho tới khi chọn" }
      - { name: health, type: integer, required: true, min: 0 }
      - { name: maxHealth, type: integer, required: true, min: 1 }
      - { name: attack, type: integer, required: true, min: 1 }
      - { name: stamina, type: integer, required: true, default: 0, min: 0, max: 5 }
      - { name: lockedMove, type: text, required: false, enum: [ram, grab, guard, toss] }
    relationships:
      - { to: Beetle, cardinality: "0 hoặc 1 tới 1", direction: "bên đấu dùng bọ" }
  - name: RewardedDuel
    description: Một trận có thưởng, đã lưu trong hồ sơ theo C1
    attributes:
      - { name: duelId, type: text, required: true, unique: true }
      - { name: opponentUserId, type: integer, required: true }
      - { name: rewardedAt, type: "giờ tuyệt đối", required: true, constraints: "bị dọn sau 60 phút" }
```

## Chỉ số loài

Tổng máu và sức đánh theo bậc là 200, 205, 210, 215, 220. Loài mạnh nhất hơn loài yếu nhất đúng 10%.

| Bậc | Loài | Máu | Sức đánh |
|---|---|---|---|
| Thường | `ladybird` | 110 | 90 |
| Thường | `dung` | 120 | 80 |
| Thường | `click` | 90 | 110 |
| Thường | `chafer` | 100 | 100 |
| Khá | `longhorn` | 95 | 110 |
| Khá | `weevil` | 115 | 90 |
| Khá | `tiger` | 90 | 115 |
| Hiếm | `stag` | 100 | 110 |
| Hiếm | `jewel` | 110 | 100 |
| Cực hiếm | `rhino` | 110 | 105 |
| Cực hiếm | `atlas` | 105 | 110 |
| Huyền thoại | `hercules` | 110 | 110 |

## Giá trị cân bằng

| Số | Giá trị |
|---|---|
| Chỉ số tăng mỗi cấp | 5% của chỉ số gốc; làm tròn sức đánh và tổng, máu là phần còn lại (BR2.3) |
| Sát thương D | sức đánh chia 5 |
| Thắng, hoà, thua | 80, 50, 30 xu; 60, 40, 25 kinh nghiệm |
| Lời mời, chọn bọ, lượt | 15, 20, 8 giây |
| Hiện kết quả lượt | 2 giây |
