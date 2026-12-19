# Functional Spec: u6-polish

Hoàn thiện phần làm được trước khi chủ dự án chơi thử: gợi ý người mới, số liệu các bước đầu và âm thanh. Theo `unit-of-work.md`, `unit-of-work-story-map.md`, `stories.md`, `requirements.md`, `components.md` và `contract-summary.md`.

## Làm bây giờ và để lại

| Việc | Câu chuyện | Trạng thái |
|---|---|---|
| Sáu gợi ý người mới | US6.1 | Làm |
| Số liệu các bước đầu | US6.6 | Làm |
| Âm thanh và bật tắt tiếng | US6.4 | Làm, dùng tiếng có sẵn trong Roblox |
| 12 mô hình bọ | US6.3 | Để lại: chờ chủ dự án nói "đạt" khi chơi thử, cần Studio và duyệt từng con |
| Đo trên điện thoại, đo khi đủ 12 người | US6.5, US6.7 | Để lại: cần điện thoại của chủ dự án |
| Xem chữ hai ngôn ngữ và bảng trợ năng trên máy thật | US6.2, US6.8 | Để lại: cần Studio |

Để lại không có nghĩa là bỏ. Đây vẫn là điều kiện trước khi phát hành công khai.

## Gợi ý

Máy người chơi biết lúc nào tình huống xảy ra, hiện gợi ý nếu `seenHints` chưa có, rồi gửi `hint.seen`. Server ghi vào hồ sơ.

| `hintKey` | Lúc hiện |
|---|---|
| `forest` | Lần đầu tới gần cửa rừng hoặc một con bọ hoang (trong 30 stud) |
| `beetle` | Lần đầu thanh canh giờ hiện |
| `home` | Lần đầu đứng trong nhà mình |
| `feed` | Lần đầu mở bảng cho ăn |
| `duel` | Lần đầu vào bước chọn bọ |
| `shop` | Lần đầu mở cửa hàng |

## Các bước đầu

Mỗi bước là một sự kiện riêng: `AnalyticsService:LogCustomEvent(player, "step_<tên>")`. Không dùng phễu có thứ tự của Roblox, vì phễu coi các bước trước là đã xong khi một bước sau được ghi, mà đấu, đặt kệ và mua không theo thứ tự cố định. Mỗi người chỉ gửi một lần cho mỗi bước, nên số sự kiện là số người tới bước đó.

| Tên | Lúc ghi | Nhận biết bằng |
|---|---|---|
| `join` | Hồ sơ sẵn sàng | Luôn đúng |
| `firstCatch` | Hồ sơ sẵn sàng hoặc đổi | `nextBeetleNumber` lớn hơn 1 |
| `firstShelve` | Hồ sơ sẵn sàng hoặc đổi | Có con bọ có `shelf` |
| `firstDuel` | Trận bắt đầu (`Duels` gọi cho cả hai người) | Vào trận không đổi hồ sơ |
| `firstPurchase` | Hồ sơ sẵn sàng hoặc đổi | `ownedPasses` hoặc `receipts` không rỗng |

Trước khi sửa hồ sơ, đọc `funnelSteps`: đã có thì không làm gì. Nhờ vậy việc ghi không gọi lại chính nó. Lỗi gửi được ghi bằng `Telemetry.report` và không thử lại. Tỉ lệ quay lại ngày hôm sau do trang thống kê của Roblox tự tính.

## Âm thanh

Chỉ ở máy người chơi, dùng tệp đi kèm Roblox (`rbxasset://sounds/...`) với cao độ khác nhau nên không phải tải gì lên.

| Tiếng | Tệp | Cao độ |
|---|---|---|
| Bắt trúng | `volume_slider.ogg` | 1,0 |
| Trượt | `action_jump_land.mp3` | 0,7 |
| Bọ bay | `action_falling.ogg` | 1,6 |
| Lên cấp | `volume_slider.ogg` | 1,5 |
| Thắng | `action_get_up.mp3` | 1,4 |
| Thua | `oof.ogg` | 0,8 |
| Húc | `impact_explosion_03.mp3` | 1,8 |
| Kẹp | `action_jump.mp3` | 1,4 |
| Thủ | `action_footsteps_plastic.mp3` | 0,8 |
| Hất | `impact_water.mp3` | 1,3 |

Khi có kết quả lượt, mỗi máy chỉ phát tiếng chiêu của chính mình. Mục bật tắt nằm trong `[=]`; tắt chỉ giữ trong lần chơi vì không thêm trường vào hồ sơ. Mọi việc có tiếng đều đã có chữ trên màn hình.
