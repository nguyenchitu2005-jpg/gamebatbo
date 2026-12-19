# Functional Spec: u1-foundation

Cách phần việc U1 hoạt động. Thực hiện US1.1, US1.2, US1.3, phần bảng chữ của US6.2 và phần cổng của US7.1 trong `stories.md`, theo `unit-of-work.md`, `unit-of-work-story-map.md`, `requirements.md`, `components.md` và `contract-summary.md`.

## Vòng đời của một hồ sơ

```mermaid
stateDiagram-v2
  [*] --> Loading: người chơi vào
  Loading --> Ready: mở được
  Loading --> Failed: quá 30 giây hoặc lỗi
  Failed --> Loading: bấm Thử lại
  Ready --> Closing: rời game hoặc server đóng
  Ready --> Lost: server khác giành khoá
  Loading --> [*]: rời game khi đang tải, huỷ lần tải
  Failed --> [*]: rời game
  Closing --> [*]: đã lưu và nhả khoá
  Lost --> [*]: đưa người chơi ra
```

<!-- Text fallback: Vào game thì Loading; mở được thành Ready, không được thành Failed; Failed bấm Thử lại thì quay về Loading; Ready rời game thành Closing rồi kết thúc sau khi lưu; mất khoá thành Lost và người chơi bị đưa ra. -->

| Trạng thái | Yêu cầu từ máy người chơi | Code server sửa hồ sơ | Ghi vào nơi lưu |
|---|---|---|---|
| Loading, Failed | Từ chối, `notReady` | Từ chối, `notReady` | Không |
| Ready | Được | Được | Định kỳ và khi được yêu cầu |
| Closing, đang chạy các việc cho lúc rời | Từ chối, `notReady` | **Được**, để ghi những việc phải ghi trước khi đóng | Chưa |
| Closing, sau khi các việc đó xong | Từ chối, `notReady` | Từ chối, `notReady` | Một lần cuối |
| Lost | Từ chối, `notReady` | Từ chối, `notReady` | Không |

Các việc cho lúc rời không được chờ đợi gì bên trong, nên cả bước đó xong ngay trong một nhịp.

## Luồng 1: Vào game

1. Server ghi nhận người chơi, chuyển sang Loading, bắt đầu mở hồ sơ (BR1.1).
2. Mở được: thêm trường còn thiếu (BR1.3). Nếu người chơi đã rời trong lúc chờ thì nhả khoá ngay.
3. Chuyển sang Ready, chạy các việc đã đăng ký cho lúc sẵn sàng, gửi `profile.changed`.
4. Không mở được trong 30 giây: **huỷ hẳn lần tải đó**, chuyển sang Failed, gửi `profile.failed`, ghi nhật ký (BR1.2, BR5.1).
   Mỗi lần tải có một số thứ tự. Kết quả của lần tải đã huỷ mà vẫn tới muộn thì nhả khoá ngay, không bao giờ được dùng (BR1.7).
5. Máy người chơi tự gọi `profile.get` khi khởi động, vì thông báo có thể tới trước khi màn hình sẵn sàng. `notReady` thì hiện "Đang tải"; nhận `profile.failed` thì hiện M16.

## Luồng 2: Thử lại

1. Người chơi bấm Thử lại ở M16, máy gửi `profile.retry`.
2. Server chỉ nhận khi đang ở Failed và lần tải trước đã kết thúc hẳn, rồi quay về Luồng 1 bước 1 với số thứ tự mới. Trạng thái khác thì từ chối với `busy`.
3. Sau 3 lần không được, M16 đổi lời thành mời thoát và vào lại; nút vẫn bấm được.

## Luồng 3: Nút thử

1. Bấm nút: nút tắt, gửi `test.add` (BR8.2).
2. Gateway kiểm tra loại, kiểu và tốc độ (BR3.1, BR3.2).
3. Server cộng 1 xu bằng hàm cộng xu chung (BR6.1, BR2.1).
4. Trả lời số xu mới; `profile.changed` được gửi theo nhịp chung (BR2.3).
5. Màn hình hiện số xu từ hồ sơ mới, không tự cộng (BR8.1). Nút bật lại.

Nút này phải chạy được trong game thử nghiệm đã đăng, nên không giới hạn riêng cho Studio. Nó không tới được người chơi thật: U2 gỡ nó, còn game công khai chỉ được tạo sau U6.

## Luồng 4: Rời game

1. Chuyển sang Closing, từ chối mọi yêu cầu mới từ máy người chơi.
2. Chạy các việc đã đăng ký cho lúc rời. Các việc này vẫn sửa được hồ sơ. Việc nào lỗi thì ghi nhật ký và chạy tiếp việc sau.
3. Khoá mọi đường sửa, lưu lần cuối và nhả khoá (BR1.4). Server đóng thì làm vậy cho mọi người còn lại, trong thời gian Roblox cho phép.
4. Lưu lỗi thì thư viện tự thử lại với khoảng chờ tăng dần. Hết thời gian mà chưa được thì mất tối đa phần tiến độ từ lần lưu trước, và ghi nhật ký.

## Luồng 5: Đổi rồi chờ lưu

1. Áp dụng thay đổi. Bị từ chối thì trả về lý do, không lưu.
2. Yêu cầu lưu ngay, chờ báo "đã lưu" của lần lưu bắt đầu **sau** thay đổi. Lần lưu đang chạy sẵn không được tính, vì có thể chưa có thay đổi này.
3. Xong thì trả về giá trị. Quá 30 giây hoặc hồ sơ đóng thì `saveFailed` (BR1.6).

U1 chưa có ai dùng luồng này ngoài lần thử; U5 là nơi dùng thật.

## Luồng 6: Nhận một yêu cầu

```text
chưa vượt mức chung? -> tên đã đăng ký? -> chưa vượt mức riêng? -> đúng kiểu? -> xử lý -> trả lời
        |                     |                    |                  |            |
     tooFast              badRequest            tooFast          badRequest   lỗi: serverError
```

- Mức chung được kiểm tra trước tiên, nên yêu cầu tên lạ hay sai kiểu gửi dồn dập cũng bị chặn.
- Yêu cầu bị từ chối vẫn tính vào mức gửi.
- Nhật ký về yêu cầu bị từ chối được gộp: tối đa một dòng mỗi phút cho mỗi người, kèm số lần. Gửi dồn dập không làm ngập nhật ký.

## Màn hình

| Màn hình | Nội dung ở U1 |
|---|---|
| M1 | Ô xu, bảng nhỏ `[=]` còn trống nên ẩn, nút thử "Thử: +1 xu" |
| Đang tải | Chữ "Đang tải bộ sưu tập", không có nút nào |
| M16 | Lời báo, nút Thử lại |
| Khung hỏi lại, bảng nổi | Có sẵn cho phần sau, thử bằng một màn hình mẫu trong Studio |

## Quan hệ dữ liệu

```mermaid
erDiagram
  PlayerProfile ||--o{ Beetle : "chứa"
  PlayerProfile ||--o{ ReceiptRecord : "chứa"
  PlayerProfile ||--o{ RewardedDuel : "chứa"
  PlayerProfile ||--|| ClientProfile : "tạo ra"
```

<!-- Text fallback: Một hồ sơ chứa nhiều bọ, hoá đơn và trận có thưởng, và tạo ra một bản cho máy người chơi. -->

## Tóm tắt luật

BR1 hồ sơ, BR2 xu, BR3 cổng, BR4 chữ, BR5 nhật ký, BR6 nút thử, BR7 kiểm thử, BR8 giao diện. Chi tiết ở `rules.md`.

## Điều đã thử trước khi thiết kế

- **ProfileStore** (bản ngày hôm nay của tác giả): có lệnh lưu ngay và có tín hiệu báo sau khi lưu xong kèm bản đã lưu. Luồng 5 làm được, không cần phương án dự phòng. Vẫn phải thử với nơi lưu thật.
- **Đo độ phủ của Luau** 0.751: chạy được trên máy này và cho kết quả từng dòng. Mức 80% áp dụng được.
- **Kiểu chữ đủ dấu tiếng Việt:** chưa thử, cần xem trong Studio.

## Bổ sung vào quy ước chung

Thiết kế này thêm vào C3 yêu cầu `profile.retry` (không có nội dung, tối đa 1 lần mỗi giây) thêm lý do `serverError`, và thêm `badRequest` cho `addCoins` và `spendCoins` ở C2.
