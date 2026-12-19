# Functional Spec: u3-homes

Cách phần việc U3 hoạt động: nhà, kệ, xu từ kệ, cho ăn, thả bọ, mua bằng xu và đồ trang trí. Thực hiện US3.1 tới US3.7 trong `stories.md`, theo `unit-of-work.md`, `unit-of-work-story-map.md`, `requirements.md`, `components.md` và `contract-summary.md`.

## Vòng đời của một căn nhà

```mermaid
stateDiagram-v2
  [*] --> Empty
  Empty --> Owned: hồ sơ của người chơi sẵn sàng
  Owned --> Owned: chủ đổi kệ hoặc đồ trang trí, dựng lại chỗ khác biệt
  Owned --> Empty: chủ rời game, dọn nhà rồi bỏ chủ
```

<!-- Text fallback: Nhà đang trống; khi hồ sơ của một người sẵn sàng thì nhà có chủ; chủ đổi kệ hoặc đồ trang trí thì server dựng lại phần khác biệt; chủ rời game thì nhà được dọn và trống trở lại. -->

## Luồng 1: Vào game và về nhà

1. Hồ sơ sẵn sàng: cấp nhà (BR1.1), dựng bọ và đồ trang trí, đưa nhân vật về nhà, gửi `home.assigned`.
2. Bấm [Về nhà] ở M1 hoặc M3: gửi `home.goTo` (BR1.3). Nhân vật đang không có thì trả lời `notReady`.
3. Ngã rồi hồi sinh: đứng ở nhà mình.
4. Rời game: dọn nhà rồi trả lại (BR1.2).

**Số người tối đa 12** là cài đặt của game trên Roblox, không nằm trong code. Chủ dự án đặt khi tạo game; server ghi lỗi lúc khởi động nếu số đó lớn hơn số nhà.

## Luồng 2: Kệ

1. Mọi thay đổi đi qua PlayerData và ProfileRules, rồi server so hồ sơ với những gì đang dựng trong nhà (BR2.6).
2. Đặt và đổi: BR2.2. Cất: BR2.4.
3. Kệ 7 tới 12 bị ẩn cho tới khi có vé thêm chỗ.

| Trước | Thao tác | Sau |
|---|---|---|
| A trong túi, kệ 1 trống | đặt A lên 1 | A ở kệ 1 |
| A ở kệ 1, kệ 2 trống | đặt A lên 2 | A ở kệ 2, kệ 1 trống |
| A trong túi đầy, B ở kệ 1 | đặt A lên 1 | A ở kệ 1, B trong túi, túi vẫn đầy |
| A ở kệ 1, B ở kệ 2 | đặt A lên 2 | A ở kệ 2, B ở kệ 1 |
| A ở kệ 1, túi đầy | cất A | `bagFull`, không đổi |

## Luồng 3: Xu từ kệ

1. PlayerData có một nhịp chung 10 giây cho mỗi hồ sơ đang mở. U3 dùng để cộng xu (BR3.1, BR3.2); U5 thêm phần trừ giờ của mật.
2. Có ít nhất 1 xu tròn mới gửi hồ sơ mới cho người chơi.
3. Màn hình M7 hiện số xu mỗi phút bằng cùng công thức.

**Kiểm tra bằng số:** 6 con bọ thường cấp 1 cho 12 xu mỗi phút, đủ mua vợt tre (300 xu) sau 25 phút. Một con Huyền thoại cấp 20 cho 29 xu mỗi phút.

## Luồng 4: Cho ăn

1. Mở M5, chọn loại thức ăn: hiện giá, kinh nghiệm nhận được, cấp và xu sau khi ăn. Tất cả tính trên máy người chơi bằng Progression.
2. Bấm cho ăn: gửi `beetle.feed`, server kiểm tra theo BR4.2.
3. Trả lời có cấp mới. Cao hơn cấp cũ thì hiện "Lên cấp" 2 giây; bọ trên kệ được dựng lại to hơn.

| Ví dụ | Kết quả |
|---|---|
| Cấp 3, 50/100, thêm 50 | Cấp 4, 0/125 |
| Cấp 3, 50/100, thêm 49 | Cấp 3, 99/100 |
| Cấp 1, 0/50, thêm 200 | Trừ 50, 75, còn 75: cấp 3, 75/100 |
| Cấp 19, 490/500, thêm 200 | Cấp 20, kinh nghiệm 0, phần dư bỏ |

Từ cấp 1 tới 20 cần 5.225 kinh nghiệm, tốn khoảng 8.400 xu bằng thức ăn lớn. Phần dư ở lần cho ăn cuối bị bỏ, và M5 ghi "Cấp tối đa" ở dòng "Sau khi ăn" để người chơi chọn loại nhỏ hơn.

## Luồng 5: Thả bọ

1. Chỉ từ túi. Bấm [Thả bọ] mở hộp hỏi M6 (BR5.2).
2. Xác nhận thì gửi `beetle.release`; trả lời có số xu đã nhận.
3. Trong lúc hộp hỏi đang mở, con bọ có thể đã đổi (ví dụ vừa lên kệ). Server kiểm tra lại từ đầu nên cùng lắm là bị từ chối.

**Không lời được:** con Huyền thoại cấp 20 thả ra được 575 xu, ít hơn nhiều số xu đã cho ăn.

## Luồng 6: Mua và dùng

1. `coins.buy` cho vợt và đồ trang trí có giá xu (BR6.1). Bấm hai lần thì lần hai nhận `alreadyOwned`.
2. Món chỉ bán Robux không mua được bằng xu. U3 chưa hiện món Robux; U5 thêm vào cùng danh sách.
3. Đổi vợt có tác dụng từ lần canh giờ kế tiếp và cả thanh đang hiện, vì server đọc vợt lúc chấm.
4. Đặt đồ trang trí: BR6.3, BR6.4.

| Món | Mã | Giá |
|---|---|---|
| Vợt tre, sắt, bạc (đã có trong danh mục từ U2) | `bamboo`, `iron`, `silver` | 300, 2.000, 8.000 |
| Đèn lồng | `lantern` | 300 |
| Ghế gỗ | `bench` | 500 |
| Chậu cây | `plant` | 800 |
| Thảm lá | `rug` | 1.200 |
| Giếng đá | `well` | 2.500 |

## Khoá bọ đang đấu

PlayerData thêm `Activity` và các hàm `startDuel`, `lockBeetle`, `beginFight`, `showResult`, `clearActivity`, `activityOf` đúng như C2. Phần ghi nhớ trạng thái là logic thuần ở server, có kiểm thử bằng dữ liệu dựng sẵn. U3 chỉ đọc `activityOf` để biết con nào bị khoá (BR5.3) và có cho về nhà không (BR1.3); U4 là nơi gọi các hàm còn lại. Rời game thì trạng thái mất theo.

| Trạng thái | Bọ bị khoá | Về nhà |
|---|---|---|
| `picking`, chưa chọn | Không có | `busy` |
| `picking`, đã chọn; `inDuel` | Con đã chọn | `busy` |
| `viewingResult` | Không có | `busy` |

Ở U3, màn hình chưa biết trước con nào đang đấu, vì chưa có trận nào. Nút vẫn bấm được và hiện "Đang đấu" khi server trả về `busy`. U4 tắt nút trước bằng `DuelView`.

## Màn hình

| Màn hình | Ở U3 |
|---|---|
| M1, M3 | Hiện nút [Về nhà] |
| M4 | Thêm [Lên kệ], [Cho ăn], [Thả bọ]; chế độ chọn bọ cho M7 |
| M5, M6, M7, M8, M18 | Đủ |
| M17 | Đồ trang trí giá xu; tab Vợt đẹp ghi "Chưa có món nào" tới U5 |

- M7 mở bằng nút [Nhà] trên M1, hoặc bằng nút gợi ý của Roblox tại cửa mỗi nhà.
- Đang ở nhà nào là theo vị trí nhân vật so với nền nhà. Máy người chơi tự tính, vì chỉ dùng để chọn màn hình.

## Trong file bản đồ

- 12 nhà theo C8, cạnh rừng, giống nhau, đánh số từ 1 tới 12.
- `ReplicatedStorage.DecorModels`: 5 hình tạm, tên trùng mã món.
- Mỗi nhà có thêm `Base` (nền, để biết ai đang đứng trong nhà) và `Sign` (bảng ghi tên chủ).
- Thiếu vật thể nào thì server báo lỗi rõ tên lúc khởi động.

## Tình huống chạm nhau

| Tình huống | Kết quả |
|---|---|
| Người chơi rời đúng lúc đang được cấp nhà | Hồ sơ đã đóng thì không ghi chủ; đã ghi chủ rồi thì việc rời game dọn nhà đó. Không có nhà nào bị giữ bởi người đã đi |
| Chủ rời game khi đang dựng kệ | Việc dựng kiểm tra chủ nhà trước mỗi lần; chủ đã đổi thì dừng |
| Cho ăn và nhịp cộng xu cùng lúc | Mỗi thay đổi hồ sơ chạy trọn rồi mới tới thay đổi sau |
| Gửi hai yêu cầu thả cùng một con | Lần hai nhận `notFound`, chỉ cộng xu một lần |
| Đang mang vé thêm chỗ, kệ 7 tới 12 có bọ | Vé không bao giờ bị gỡ, nên không có lúc nào kệ biến mất khi còn bọ |

## Quan hệ dữ liệu

```mermaid
erDiagram
  HomeSlot |o--o| PlayerProfile : "có chủ là"
  PlayerProfile ||--o{ Beetle : "chứa"
  PlayerProfile ||--o{ DecorPlacement : "đặt"
  Cosmetic ||--o{ DecorPlacement : "là món của"
```

<!-- Text fallback: Mỗi nhà có tối đa một chủ và mỗi người có tối đa một nhà; hồ sơ chứa nhiều bọ và nhiều chỗ đặt đồ; mỗi chỗ đặt đồ là một món trang trí. -->

## Bổ sung vào quy ước chung

- C6: thêm `coinsPerMinute(beetle)`, `releaseCoins(beetle)` và `sizeOf(level)`, để màn hình và server dùng chung.
- C8: thêm `Base`, `Sign` trong mỗi nhà và `ReplicatedStorage.DecorModels`.
- C2: `placeBeetle` trả `busy` cả khi con ở kệ đích bị khoá.
- C3: `home.goTo` có thể trả `busy`, `notFound` (chưa có nhà) và `notReady` (nhân vật đang không có).
