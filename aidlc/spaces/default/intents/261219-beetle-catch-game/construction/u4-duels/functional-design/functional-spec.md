# Functional Spec: u4-duels

Cách phần việc U4 hoạt động: mời đấu, chọn bọ, trận đấu theo lượt và thưởng. Thực hiện US4.1 tới US4.5 và phần đấu bọ của US7.1 trong `stories.md`, theo `unit-of-work.md`, `unit-of-work-story-map.md`, `requirements.md`, `components.md` và `contract-summary.md`.

## Vòng đời của một trận

```mermaid
stateDiagram-v2
  [*] --> Invited: gửi lời mời
  Invited --> [*]: từ chối, huỷ, hết 15 giây, một bên rời
  Invited --> Picking: được nhận
  Picking --> Fighting: cả hai đã chọn
  Picking --> Cancelled: hết 20 giây hoặc một bên rời
  Fighting --> Fighting: xong một lượt, chưa ai hết máu, chưa tới lượt 15
  Fighting --> Ended: hết máu, hết 15 lượt hoặc một bên rời
  Fighting --> Cancelled: server đóng hoặc có lỗi
  Ended --> [*]: đóng kết quả hoặc sau 30 giây
  Cancelled --> [*]
```

<!-- Text fallback: Lời mời được nhận thì sang chọn bọ, không thì đóng; cả hai chọn xong thì đấu, hết 20 giây hoặc có người rời thì huỷ; đấu từng lượt tới khi có bên hết máu, đủ 15 lượt hoặc một bên rời; server đóng hoặc có lỗi thì huỷ; xem kết quả xong hoặc sau 30 giây thì hết bận. -->

## Luồng 1: Mời

1. Mở M9 từ bảng nhỏ `[=]`, hoặc tới gần một người rồi bấm gợi ý "Mời đấu". M9 hỏi lại `duel.players` mỗi 3 giây khi đang mở.
2. Gửi `duel.invite`. Server kiểm tra theo BR1.1 và BR1.4, rồi gửi `duel.invited` cho người nhận.
3. Người nhận trả lời, người mời huỷ, hoặc hết giờ: BR1.2, BR1.3.
4. Hết lượt thưởng thì cả hai được báo trước: người mời ở M9, người nhận ở M10. Vẫn mời và đấu được.
5. Người nhận chưa có bọ: nút Nhận tắt, kèm "Vào rừng bắt con đầu tiên".

**Hai người mời nhau cùng lúc:** server xử lý lần lượt, nên lời mời tới trước được mở, người kia nhận `busy` và thấy ngay lời mời đang chờ mình.

## Luồng 2: Chọn bọ

1. Nhận lời thì cả hai vào trạng thái `picking` trong một lần (BR1.6), HUD ẩn, M11 hiện.
2. Chọn và bấm [Vào đấu]: gửi `duel.pick`, con đó bị khoá ngay (BR2.1). Đối thủ chỉ biết là đã chọn.
3. Cả hai xong thì đưa về cùng cấp (BR2.3) và vào lượt 1.

| Ví dụ | Kết quả |
|---|---|
| `hercules` cấp 20 gặp `ladybird` cấp 5 | Cả hai dùng cấp 5, hệ số 1,2: máu 132 và 132, sức đánh 132 và 108, D là 26 và 22 |
| `dung` gặp `click`, cùng cấp 1 | Máu 120 và 90, D là 16 và 22 |

## Luồng 3: Một lượt

```text
Đầu lượt:  sức +1 (tối đa 5), hạn là 8 giây, gửi duel.turn cho từng người
Trong lượt: duel.move -> kiểm tra BR3.3 -> chốt -> báo đối thủ "đã chốt"
Cuối lượt: cả hai đã chốt, hoặc quá hạn 0,25 giây thì người chưa chốt tính là Thủ
           tính theo bảng, trừ 3 sức của bên dùng Hất, gửi duel.turnResult
           kết thúc? -> trao thưởng và gửi duel.ended
           chưa?     -> 2 giây sau bắt đầu lượt mới
```

Bảng 16 cặp, số là sát thương mỗi bên nhận, tính theo D của bên gây:

| Bạn \ Đối thủ | Húc | Kẹp | Thủ | Hất |
|---|---|---|---|---|
| **Húc** | nửa, nửa | 0, D | D, 0 | 2D, D |
| **Kẹp** | D, 0 | nửa, nửa | 0, D | 2D, D |
| **Thủ** | 0, D | D, 0 | 0, 0 | nửa, 0 |
| **Hất** | D, 2D | D, 2D | 0, nửa | 2D, 2D |

Mỗi ô ghi "bạn nhận, đối thủ nhận".

**Trận ngắn nhất và dài nhất:** D khoảng một phần năm máu, nên thắng liên tiếp cần 5 tới 8 lượt. Dài nhất là 15 lượt, mỗi lượt 8 giây và 2 giây hiện kết quả, tức hai phút rưỡi.

## Luồng 4: Kết thúc và thưởng

1. Battle kết luận thắng, thua hoặc hoà (BR4.1, BR4.2), hoặc trận bị huỷ (BR2.2, BR4.3).
2. Tính lượt thưởng còn lại từ hai hồ sơ (BR5.2). Còn lượt thì gọi `applyDuelReward` cho từng bên (BR5.1, BR5.3).
3. Gửi `duel.ended`, nhả bọ, chờ người chơi đóng kết quả (BR4.4).
4. [Đấu lại] đóng kết quả của mình rồi gửi lời mời mới. Đối thủ còn đang xem kết quả của đúng trận đó thì không bị coi là bận: server đóng kết quả của họ và hiện M10. Đây là ngoại lệ duy nhất của luật "có Activity là bận".

| Tình huống | Người ở lại hoặc thắng | Người rời hoặc thua | Tính vào 3 trận |
|---|---|---|---|
| Hết máu, hết lượt | Thưởng thắng | Thưởng thua | Có |
| Hoà | Thưởng hoà | Thưởng hoà | Có |
| Rời khi đang đấu | Thưởng thắng, sau 2 giây | 0 | Có, ghi ở hồ sơ người thắng |
| Rời khi đang chọn bọ | Không có | Không có | Không |
| Hết 20 giây chọn bọ | Không có | Không có | Không |
| Server đóng, có lỗi | Không có | Không có | Không |
| Đã đủ 3 trận trong giờ | Không có | Không có | Không ghi thêm |

## Người chơi rời và server đóng

- **Rời server:** trận đóng ngay trong việc rời game của PlayerData, không ghi gì vào hồ sơ người rời và không chờ gì. Người ở lại thấy màn thắng và nhận thưởng sau 2 giây.
- **Server đóng:** `game:BindToClose` đặt cờ đang đóng và bỏ mọi trận. Thứ tự giữa việc này và việc ngắt từng người không được bảo đảm, nên 2 giây chờ ở trên là chốt chặn: trong một lần tắt server, người ở lại cũng bị ngắt hoặc cờ đã đặt, và không ai được ghi gì. PlayerData không cần hàm mới.
- **Người ở lại tự rời trong 2 giây đó:** mất phần thưởng của trận ấy. Chấp nhận được, vì khoảng này rất ngắn.
- `mockups.md` M13 có câu "Trận trước đã bị huỷ" khi vào lại. ADR-006 không lưu trận nên lần vào lại không biết có trận trước hay không. U4 **không làm câu này**; không có tiêu chí nghiệm thu nào cần tới nó.

## Màn hình

| Màn hình | Ở U4 |
|---|---|
| M1 | Mục Mời đấu trong `[=]`; HUD ẩn trong trận |
| M9, M10, M11, M13 | Đủ |
| M12 | Đủ. Khoảng trống ở giữa hiện hai hình tạm của bọ |
| M4, M7 | Không mở được trong trận (BR6.3); DuelUI đặt một cờ chung trong `Screen` mà việc mở bảng kiểm tra |

- Phím 1 tới 4 chọn chiêu. Trên tay cầm dùng cách chọn nút có sẵn của Roblox.
- Còn 3 giây: đồng hồ đổi màu và hiện biểu tượng chuông. Tiếng kêu thuộc U6.
- Bảng đấu không đóng được bằng phím đóng bảng; muốn rời phải bấm [Thoát] và trả lời hộp hỏi.

## Tình huống chạm nhau

| Tình huống | Kết quả |
|---|---|
| Nhận lời đúng lúc hết hạn | Server xử lý việc nào tới trước; tới sau nhận `expired` |
| Hai chiêu tới gần như cùng lúc | Chiêu thứ hai làm lượt xong; lượt chỉ được tính một lần |
| Chiêu của lượt cũ tới trễ | `expired`, không tính cho lượt mới |
| Bấm thoát khi lượt vừa kết thúc trận | Trận đã xong thì việc thoát chỉ là đóng kết quả |
| Thả, cho ăn, cất con đang đấu | `busy` (U3) |
| Chiêu tới trong lúc đang hiện kết quả lượt | `expired` |
| Xem kết quả rồi được mời | `busy` cho tới khi đóng kết quả hoặc hết 30 giây |
| Một bước của trận gặp lỗi | Trận bị huỷ, cả hai được nhả, lỗi được ghi |

## Quan hệ dữ liệu

```mermaid
erDiagram
  DuelInvite |o--o| Duel : "thành"
  Duel ||--|{ Fighter : "gồm hai"
  Fighter |o--|| Beetle : "dùng"
  PlayerProfile ||--o{ RewardedDuel : "ghi"
```

<!-- Text fallback: Một lời mời có thể thành một trận; mỗi trận gồm hai bên, mỗi bên dùng một con bọ; hồ sơ ghi nhiều trận có thưởng. -->

## Chơi thử

Giống U2: chủ dự án chơi thử hai người và nói "đạt" sau khi code xong, muộn nhất là trước khi U6 làm đẹp. U5 không chờ. Trước lúc đó U4 ghi là "code xong, chưa chơi thử".

## Bổ sung vào quy ước chung

- C2: người đang xem kết quả vẫn nhận được lời mời đấu lại từ đối thủ vừa đấu.
- C3: `duel.inviteClosed` dùng các lý do `declined`, `duelCancelled`, `left`, `expired`.
- C4: `Species.stats` nhận giá trị thật ở bảng trên.
