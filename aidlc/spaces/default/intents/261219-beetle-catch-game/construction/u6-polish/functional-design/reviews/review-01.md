**Reviewer:** aidlc-architecture-reviewer-agent

### Review

**Verdict:** NOT-READY
**Reviewer:** aidlc-architecture-reviewer-agent
**Date:** 2026-12-19T22:43:50Z
**Iteration:** 1
**Verdict Dictated:** no

### Findings

| ID | Severity | Location | Finding | Required action | Status |
|---|---|---|---|---|---|
| R-01 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/rules.md > BR2.1 trigger (bước `firstDuel`) | BR2.1 chỉ xét các bước khi hồ sơ sẵn sàng hoặc đổi. Vào trận không đổi gì trong hồ sơ: `PlayerData.startDuel` chỉ ghi `Activity` trong bộ nhớ, và `rewardedDuels` chỉ ghi lúc kết thúc trận có thưởng, lại bị dọn sau 60 phút. Trận hết lượt thưởng hoặc trận bị thoát sẽ không bao giờ ghi `firstDuel`, trái AC6.6.2. | Ghi rõ `firstDuel` được đánh dấu ngay lúc trận bắt đầu (`Duels.startMatch`, cho cả hai người). Các bước khác ghi rõ suy ra từ trường nào: `nextBeetleNumber > 1`; có con bọ có `shelf`; `receipts` không rỗng hoặc `ownedPasses` không rỗng. | New |
| R-02 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/rules.md > BR2.1 logic | `markStep` không bao giờ từ chối, mà `PlayerData.update` cứ `ok` là `queueSend`, rồi `queueSend` gọi lại `onChanged`. Làm đúng câu chữ "hồ sơ đổi thì gọi markStep" sẽ thành vòng lặp vô tận, gửi `profile.changed` 2 lần mỗi giây cho mọi người chơi. | Ghi rõ: đọc `funnelSteps` bằng `PlayerData.read` trước, chỉ gọi `update` với `markStep` khi điều kiện đúng và bước chưa được ghi. | New |
| R-03 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/functional-spec.md > Các bước đầu | Phễu onboarding của Roblox tự tính mọi bước trước là đã xong khi một bước sau được ghi ("If for some reason you skip a step in a funnel, the earlier steps automatically complete"). Năm bước này không bắt buộc theo thứ tự: người mua trước khi đấu, hoặc đấu trước khi đặt kệ, sẽ được tính là đã làm cả việc họ chưa làm. Số liệu "bước nào mất nhiều người nhất" (AC6.6.3) sẽ sai. | Chỉ để trong phễu các bước thật sự nối tiếp (ví dụ `join`, `firstCatch`), còn `firstShelve`, `firstDuel`, `firstPurchase` ghi bằng sự kiện riêng; hoặc chỉ gửi một bước khi mọi bước trước đã ghi và nói rõ số liệu khi đó có nghĩa gì. | New |
| R-04 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/functional-spec.md > Gợi ý, khoá `forest` | "Lần đầu nhận bọ hoang" không phải lúc vào rừng. `Forest.addOwner` đặt mọi lượt sinh bọ đến hạn ngay, nên `wild.added` tới ngay sau khi vào game, lúc người chơi còn ở chỗ xuất phát. Gợi ý rừng hiện sai tình huống (AC6.1.1) và được đánh dấu đã thấy trước khi người chơi tới rừng. | Đổi lúc hiện thành khi người chơi lần đầu tới gần `Workspace.Forest.Entrance` hoặc tới gần một con bọ hoang, theo vị trí trên máy người chơi. | New |
| R-05 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/rules.md > BR1.2 | Quy ước C2 nói `markHint` không từ chối, và bảng `Requests.rules` chỉ kiểm tra kiểu, không kiểm tra giá trị. Chưa nói chỗ nào trả `badRequest` và danh sách 6 khoá nằm đâu. | Ghi rõ handler `hint.seen` kiểm tra khoá theo một danh sách trong `src/shared`, dùng chung cho hai phía. | New |
| R-06 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/functional-spec.md > Âm thanh | Chưa liệt kê tệp tiếng và cao độ cho 10 tiếng, chưa nói khi một lượt đấu có hai chiêu thì phát tiếng nào, theo thứ tự nào. | Thêm bảng tên tiếng, tệp, cao độ; chốt cách phát ở `duel.turnResult`. | New |
| R-07 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/rules.md > BR2.1 "lỗi gửi được bỏ qua" | Bỏ qua hoàn toàn thì không biết khi nào số liệu không gửi được. | Ghi lỗi bằng `Telemetry.report`, người chơi không bị ảnh hưởng. | New |
| R-08 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u6-polish/functional-design/traceability.json > AC6.6.1 | AC6.6.1 ghi `OK` trỏ tới BR2.1, nhưng BR2.1 không làm gì cho tỉ lệ quay lại. Trang thống kê của Roblox tự tính. | Đổi thành `N/A` kèm lý do đó. | New |

### Validation Tool Results

| Tool | Result | Interpretation |
|---|---|---|
| Không chạy công cụ | Không có | Đối chiếu tay với `src/`, `stories.md`, `contract-summary.md` và trang tài liệu funnel-events của Roblox. |

### Summary

Phần gợi ý và âm thanh gọn và làm được. Phần số liệu các bước đầu chưa làm theo được: `firstDuel` không có chỗ kích hoạt, có nguy cơ vòng lặp ghi hồ sơ, và phễu sẽ đếm sai; thêm vào đó gợi ý rừng hiện sai lúc.
