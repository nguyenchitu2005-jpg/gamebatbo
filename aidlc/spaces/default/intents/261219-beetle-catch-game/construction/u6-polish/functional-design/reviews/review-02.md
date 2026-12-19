**Reviewer:** aidlc-architecture-reviewer-agent

### Review

**Verdict:** READY
**Reviewer:** aidlc-architecture-reviewer-agent
**Date:** 2026-12-19T22:45:49Z
**Iteration:** 2
**Verdict Dictated:** no

### Findings

| ID | Severity | Location | Finding | Required action | Status |
|---|---|---|---|---|---|
| R-01 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/rules.md > BR2.1 trigger (bước `firstDuel`) | BR2.1 chỉ xét các bước khi hồ sơ sẵn sàng hoặc đổi. Vào trận không đổi gì trong hồ sơ: `PlayerData.startDuel` chỉ ghi `Activity` trong bộ nhớ, và `rewardedDuels` chỉ ghi lúc kết thúc trận có thưởng, lại bị dọn sau 60 phút. Trận hết lượt thưởng hoặc trận bị thoát sẽ không bao giờ ghi `firstDuel`, trái AC6.6.2. | Ghi rõ `firstDuel` được đánh dấu ngay lúc trận bắt đầu (`Duels.startMatch`, cho cả hai người). Các bước khác ghi rõ suy ra từ trường nào: `nextBeetleNumber > 1`; có con bọ có `shelf`; `receipts` không rỗng hoặc `ownedPasses` không rỗng. | Resolved (reviewer) |
| R-02 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/rules.md > BR2.1 logic | `markStep` không bao giờ từ chối, mà `PlayerData.update` cứ `ok` là `queueSend`, rồi `queueSend` gọi lại `onChanged`. Làm đúng câu chữ "hồ sơ đổi thì gọi markStep" sẽ thành vòng lặp vô tận, gửi `profile.changed` 2 lần mỗi giây cho mọi người chơi. | Ghi rõ: đọc `funnelSteps` bằng `PlayerData.read` trước, chỉ gọi `update` với `markStep` khi điều kiện đúng và bước chưa được ghi. | Resolved (reviewer) |
| R-03 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/functional-spec.md > Các bước đầu | Phễu onboarding của Roblox tự tính mọi bước trước là đã xong khi một bước sau được ghi ("If for some reason you skip a step in a funnel, the earlier steps automatically complete"). Năm bước này không bắt buộc theo thứ tự: người mua trước khi đấu, hoặc đấu trước khi đặt kệ, sẽ được tính là đã làm cả việc họ chưa làm. Số liệu "bước nào mất nhiều người nhất" (AC6.6.3) sẽ sai. | Chỉ để trong phễu các bước thật sự nối tiếp (ví dụ `join`, `firstCatch`), còn `firstShelve`, `firstDuel`, `firstPurchase` ghi bằng sự kiện riêng; hoặc chỉ gửi một bước khi mọi bước trước đã ghi và nói rõ số liệu khi đó có nghĩa gì. | Resolved (reviewer) |
| R-04 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/functional-spec.md > Gợi ý, khoá `forest` | "Lần đầu nhận bọ hoang" không phải lúc vào rừng. `Forest.addOwner` đặt mọi lượt sinh bọ đến hạn ngay, nên `wild.added` tới ngay sau khi vào game, lúc người chơi còn ở chỗ xuất phát. Gợi ý rừng hiện sai tình huống (AC6.1.1) và được đánh dấu đã thấy trước khi người chơi tới rừng. | Đổi lúc hiện thành khi người chơi lần đầu tới gần `Workspace.Forest.Entrance` hoặc tới gần một con bọ hoang, theo vị trí trên máy người chơi. | Resolved (reviewer) |
| R-05 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/rules.md > BR1.2 | Quy ước C2 nói `markHint` không từ chối, và bảng `Requests.rules` chỉ kiểm tra kiểu, không kiểm tra giá trị. Chưa nói chỗ nào trả `badRequest` và danh sách 6 khoá nằm đâu. | Ghi rõ handler `hint.seen` kiểm tra khoá theo một danh sách trong `src/shared`, dùng chung cho hai phía. | Resolved (reviewer) |
| R-06 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/functional-spec.md > Âm thanh | Chưa liệt kê tệp tiếng và cao độ cho 10 tiếng, chưa nói khi một lượt đấu có hai chiêu thì phát tiếng nào, theo thứ tự nào. | Thêm bảng tên tiếng, tệp, cao độ; chốt cách phát ở `duel.turnResult`. | Resolved (reviewer) |
| R-07 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/rules.md > BR2.1 "lỗi gửi được bỏ qua" | Bỏ qua hoàn toàn thì không biết khi nào số liệu không gửi được. | Ghi lỗi bằng `Telemetry.report`, người chơi không bị ảnh hưởng. | Resolved (reviewer) |
| R-08 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/traceability.json > AC6.6.1 | AC6.6.1 ghi `OK` trỏ tới BR2.1, nhưng BR2.1 không làm gì cho tỉ lệ quay lại. Trang thống kê của Roblox tự tính. | Đổi thành `N/A` kèm lý do đó. | Resolved (reviewer) |
| R-09 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/functional-spec.md > Âm thanh | Cả bốn tệp trong bảng (`electronicpingshort.wav`, `clickfast.wav`, `swoosh.wav`, `snap.mp3`) không có trong thư mục `content/sounds` của bản Roblox Studio và Roblox Player đang cài trên máy này. Thư mục đó chỉ còn `action_*`, `impact_*`, `oof.ogg`, `ouch.ogg`, `volume_slider.ogg`. Làm theo bảng thì rất có thể cả 10 tiếng đều im, không đạt AC6.4.1 và AC6.4.2. | Thay bảng bằng tệp có thật, ví dụ `action_jump.mp3`, `action_jump_land.mp3`, `action_get_up.mp3`, `impact_water.mp3`, `impact_explosion_03.mp3`, `volume_slider.ogg`, `ouch.ogg`, với cao độ khác nhau. Khi viết code, thử trong Studio rằng từng tệp tải được (`Sound.IsLoaded`). | New |

> R-01 Reviewer note: `firstDuel` ghi lúc trận bắt đầu cho cả hai người; bốn bước kia đã ghi rõ trường nhận biết.

> R-02 Reviewer note: Đọc `funnelSteps` trước khi sửa hồ sơ, nên không còn vòng lặp.

> R-03 Reviewer note: Đổi sang sự kiện riêng `step_<tên>`, không dùng phễu có thứ tự.

> R-04 Reviewer note: Gợi ý `forest` hiện khi tới gần cửa rừng hoặc bọ hoang trong 30 stud.

> R-05 Reviewer note: Sáu khoá nằm trong `BeetleData.hintKeys`, bộ kiểm yêu cầu trả `badRequest`. `Requests.matchesFields` hiện chỉ kiểm kiểu, nên lúc viết code phải thêm phép kiểm giá trị.

> R-06 Reviewer note: Đã có bảng tiếng, tệp, cao độ và cách phát ở lượt đấu. Tệp chọn trong bảng có vấn đề mới, xem dưới.

> R-07 Reviewer note: Lỗi gửi được ghi bằng `Telemetry.report`.

> R-08 Reviewer note: AC6.6.1 đổi thành `Deferred` kèm lý do Roblox tự tính.

### Validation Tool Results

| Tool | Result | Interpretation |
|---|---|---|
| Không chạy công cụ kiểm | Không có | Đối chiếu tay với `src/`, `stories.md`, `contract-summary.md` và thư mục cài Roblox trên máy. |

### Summary

Tám nhận xét trước đã được xử lý. Còn một lỗi Major do bảng tiếng mới trỏ tới tệp không còn đi kèm Roblox; cần đổi tên tệp trước khi viết code, không phải đổi thiết kế.
