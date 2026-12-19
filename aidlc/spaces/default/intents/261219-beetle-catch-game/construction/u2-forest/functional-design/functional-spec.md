# Functional Spec: u2-forest

Cách phần việc U2 hoạt động: khu rừng, bọ hoang riêng từng người, rón rén, canh giờ và túi. Thực hiện US2.1 tới US2.4, phần chơi thử của US6.3 và phần bắt bọ của US7.1 trong `stories.md`, theo `unit-of-work.md`, `unit-of-work-story-map.md`, `requirements.md`, `components.md` và `contract-summary.md`.

## Vòng đời của một con bọ hoang

```mermaid
stateDiagram-v2
  [*] --> Calm: xuất hiện
  Calm --> Watched: chủ vào tầm 30
  Watched --> Calm: chủ ra khỏi tầm 30
  Watched --> InReach: chủ vào tầm 10
  InReach --> Watched: chủ ra quá 12
  InReach --> [*]: vung trúng, caught
  InReach --> [*]: trượt lần 3 hoặc đầy do trượt, misses
  Watched --> [*]: cảnh giác đầy, fast hoặc near
  InReach --> [*]: cảnh giác đầy, fast hoặc near
  Calm --> [*]: quá 90 giây, timeout
```

<!-- Text fallback: Bọ xuất hiện ở trạng thái bình tĩnh; chủ vào tầm 30 thì bị chú ý; vào tầm 10 thì thanh canh giờ chạy, ra quá 12 thì dừng; vung trúng thì bắt được; trượt lần 3 thì bay; cảnh giác đầy thì bay vì đi nhanh hoặc lại gần; 90 giây không ai tới thì đổi con khác. -->

## Luồng 1: Bọ xuất hiện

1. Hồ sơ sẵn sàng thì server tạo 4 con cho người đó, mỗi con: chọn chỗ (BR1.4), quay loài (BR1.2), gửi `wild.added` chỉ cho chủ (BR1.3).
2. "Có mật" là `luckSecondsLeft` lớn hơn 0 tại lúc quay. U2 chỉ đọc; U5 mới bán và trừ giờ.
3. Máy của chủ dựng hình tạm tại chỗ đó. Máy người khác không nhận được gì nên không thể thấy.
4. Con nào biến mất thì gửi `wild.removed`, 4 giây sau tạo con mới.
5. Rời game thì xoá hết bọ hoang của người đó, và mọi lần tạo đang hẹn giờ bị bỏ.

**Vào lại màn hình:** máy người chơi có thể chưa kịp nghe khi server gửi `wild.added` đầu tiên. Roblox giữ các thông báo này tới khi có người nghe, như đã dùng với `profile.changed` ở U1.

## Luồng 2: Tới gần

1. 10 lần mỗi giây, server đo khoảng cách và tốc độ của từng người (BR2.5), rồi tính cảnh giác của từng con trong tầm 30 (BR2.1 tới BR2.3).
2. Mức cảnh giác đổi thì gửi `wild.alert`; không đổi thì không gửi.
3. Đầy thì bọ bay: gửi `wild.removed` kèm lý do (BR2.4), màn hình hiện lý do 2 giây.
4. Nhân vật đang không có (vừa ngã, đang hồi sinh) thì coi như ở ngoài mọi tầm.

**Kiểm tra bằng số:** chạy tốc độ 16 từ ngoài tầm 30 thì sau 1 giây thanh đầy, khi còn cách khoảng 14, nên chạy thẳng thì không tới được tầm 10. Đi vừa vừa ở tốc độ 12 thì tới tầm 10 khi thanh đã khoảng 71%: vẫn bắt được nhưng chỉ được trượt một lần. Đây là chủ ý. Rón rén tốc độ 7 thì cảnh giác không tăng và có khoảng từ 4 tới 10 để đứng vung vợt.

## Luồng 3: Vung vợt

```text
Máy người chơi                    Server
--------------                    ------
vào tầm 10                        ghi giờ bắt đầu, gửi wild.bar
vạch chạy theo giờ bắt đầu
bấm nút -> catch.swing  ------->  đủ điều kiện? (BR3.5)
vạch dừng, chờ                    chấm tại giờ đã bù trễ (BR3.4)
                        <-------  trúng: addBeetle, wild.removed caught
trúng: hiện M3                    trượt: cảnh giác tăng (BR3.6)
trượt: "Trượt rồi!", vạch chạy tiếp
```

- Máy người chơi dừng vạch ở chỗ vừa bấm để thấy ngay phản hồi, nhưng kết quả chỉ theo trả lời của server. Quá 5 giây không có trả lời thì vạch chạy tiếp.
- Trả lời và `wild.removed` có thể tới theo thứ tự bất kỳ. M3 hiện khi trả lời là trúng; bọ chỉ biến mất khi có `wild.removed`.
- Tên loài trên M3 lấy từ `wild.added` đã nhận trước đó.
- **Giờ chấm:** hai phía cùng dùng giờ đồng bộ của Roblox. Người bấm với độ trễ 200 ms có yêu cầu tới server chậm khoảng 100 ms, nên server lùi lại đúng chừng đó. Giới hạn 0,2 giây để mạng giả chậm không có lợi thêm.
- **Cách đo:** `Player:GetNetworkPing` cho độ trễ đi về; server dùng một nửa. Con số này có sai số vài chục mili giây, nên vùng chấm rộng hơn vùng vẽ 0,05 giây ở mỗi mép.
- **Bậc khó nhất, độ trễ 200 ms:** vùng Huyền thoại 9% dài 135 ms mỗi lượt vạch đi qua. Thêm hai mép thì được 235 ms, tức là bấm đúng giữa vùng vẫn trúng khi phép đo lệch tới khoảng 117 ms. Bấm đúng mép vùng vẽ vẫn trúng khi lệch tới 50 ms. Có một bài kiểm thử cho phép tính này.
- **Rủi ro chấp nhận:** script bấm tự động có thể bấm đúng lúc, vì máy người chơi phải biết giờ bắt đầu để vẽ vạch. Không chặn được hẳn, và bọ có được cũng không làm lệch trận đấu vì hai bên luôn được đưa về cùng cấp.

## Luồng 4: Túi

1. Ô túi trên M1 đếm bọ có `shelf` trống từ hồ sơ, hiện "Túi 12/30"; đầy thì "Đầy 30/30" kèm dấu cảnh báo.
2. Bấm [Túi] mở M4: sắp theo bậc (hiếm trước) hoặc theo cấp; bằng nhau thì con mới hơn đứng trước.
3. Túi trống thì hiện "Chưa có bọ nào" và nút [Chỉ đường vào rừng].
4. Nút đó bật mũi tên từ chỗ nhân vật tới `Workspace.Forest.Entrance`; cách cửa rừng dưới 15 đơn vị thì mũi tên tắt.

## Màn hình

| Màn hình | Ở U2 |
|---|---|
| M1 | Thêm ô túi, nút [Túi], nút [Rón rén] đổi trạng thái bật tắt; gỡ nút thử và bảng mẫu của U1 |
| M2 | Đủ. Hiện con gần nhất trong tầm 30; thanh canh giờ và nút Vung vợt khi trong tầm 10. [Rời đi] ẩn M2 của con đó tới khi ra khỏi tầm 30 |
| M3 | Đủ, trừ [Về nhà] ẩn tới U3 |
| M4 | Chỉ xem và sắp xếp; ba nút dưới thuộc U3 |

Bấm để vung: nút trên màn hình, chuột trái, phím cách hoặc nút R2 của tay cầm, chỉ khi thanh đang hiện. Khi đó phím cách không làm nhân vật nhảy.

## Khu rừng trong file bản đồ

- `Workspace.Forest.Spots`: 40 chỗ, trên thân cây hoặc gốc cây, cách nhau ít nhất 12 đơn vị, đi bộ tới được.
- `Workspace.Forest.Entrance`: một Part không chắn đường, ở cửa rừng.
- `ReplicatedStorage.BeetleModels`: 12 hình tạm, tên trùng `modelName`, mỗi loài khác nhau về màu và kích thước. Loài thiếu mô hình thì server báo lỗi rõ tên lúc khởi động.
- Tắt chế độ chỉ tải một phần bản đồ, vì bản đồ nhỏ và mũi tên cần thấy cửa rừng từ xa.

## Quan hệ dữ liệu

```mermaid
erDiagram
  RarityTier ||--|{ Species : "gồm"
  Species ||--o{ WildBeetle : "là loài của"
  Species ||--o{ Beetle : "là loài của"
  PlayerProfile ||--o{ Beetle : "chứa"
```

<!-- Text fallback: Mỗi bậc gồm nhiều loài; mỗi loài có nhiều bọ hoang và nhiều bọ đã bắt; hồ sơ chứa nhiều bọ đã bắt. -->

## Tóm tắt luật

BR1 loài và tỉ lệ, BR2 cảnh giác, BR3 canh giờ, BR4 túi, BR5 màn hình. Chi tiết ở `rules.md`.

## Chơi thử

| Câu hỏi | Trả lời |
|---|---|
| Ai ghi nhận | Chủ dự án, bằng lời trong cuộc trò chuyện; ghi vào `code-summary.md` của phần này |
| Khi nào | Bất kỳ lúc nào sau khi U2 code xong; hạn chót là trước khi U6 làm mô hình thật (AC6.3.1) |
| Phần nào chờ | Chỉ U6. U3, U4, U5 không chờ, vì chủ dự án đã chọn làm tự động |
| Chưa đạt thì sao | Sửa U2 ngay, trước khi làm tiếp phần đang dở; phần nào đã xây trên chỗ bị đổi thì sửa cùng lúc và chạy lại toàn bộ kiểm thử |

Trước lúc đó U2 được ghi là "code xong, chưa chơi thử", không ghi là "đạt".

## Bổ sung vào quy ước chung

- C8: thêm `Workspace.Forest.Entrance`.
- C5: thêm `weights(hasLuck)` dùng chung cho bảng tỉ lệ và lượt quay. Thêm hàm chấm `isHit`.
- C4: thêm ba vợt `bamboo`, `iron`, `silver` (tre, sắt, bạc, đúng tên ở M8) với giá khởi điểm 300, 2000, 8000 xu; U3 bán và có thể chỉnh giá.
