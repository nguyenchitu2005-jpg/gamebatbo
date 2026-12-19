**Reviewer:** aidlc-architecture-reviewer-agent

### Review

**Verdict:** READY
**Reviewer:** aidlc-architecture-reviewer-agent
**Date:** 2026-12-19T22:02:39Z
**Iteration:** 1
**Verdict Dictated:** no

### Findings

| ID | Severity | Location | Finding | Required action | Status |
|---|---|---|---|---|---|
| R-01 | Major | src/client/DuelUI.luau:152-161 > nút Huỷ mời (M9) | Khi `duel.cancel` không thành công, lời mời cũ được gán lại (`outgoing = open`) dù server đã đóng nó. Kịch bản 1: B bấm Nhận đúng lúc A bấm Huỷ. `duel.picking` xoá `outgoing`, sau đó trả lời `notFound` của lệnh huỷ gán lại. Kịch bản 2: B từ chối hoặc lời mời hết hạn ngay trước khi lệnh huỷ tới. `duel.inviteClosed` bị bỏ qua vì `outgoing` đang là nil, rồi trả lời `expired` gán lại. Cả hai trường hợp M9 hiện "Đang chờ... 0 giây" và tắt mọi nút Mời (dòng 206-207). Bấm Huỷ lần nữa lại bị từ chối và lại gán lại. Người chơi không mời được ai cho tới khi có người khác mời mình hoặc vào lại game. | Chỉ gán lại khi lời mời còn khả năng mở và chưa có gì thay đổi: `open.expiresAt > now()`, `outgoing == nil` và `duel == nil`. Với `expired` hoặc `notFound` thì không gán lại. Thêm vào `draw()` việc bỏ `outgoing` đã quá `expiresAt` vài giây làm chốt chặn. | New |
| R-02 | Minor | src/server/Duels.luau:286-297 > `finish` | `isFinished` được đặt trước vòng lặp, còn `showResult` và `conclude` chạy xen kẽ theo từng người. Nếu `conclude` của người thứ nhất ném lỗi (trong tick, `pcall` gọi lại `finish` nhưng nó thoát ngay), người thứ hai không được `showResult`: `Activity` giữ nguyên, bọ bị khoá và người đó bận tới khi rời game. Chưa thấy đường nào làm `conclude` lỗi với dữ liệu hợp lệ. | Gọi `showResult` cho cả hai trong một vòng riêng trước, rồi mới `conclude` (bọc từng lần gọi bằng `pcall`). | New |
| R-03 | Minor | src/client/DuelUI.luau:291-299, 403-412 > `closeDuel`, `quit` | Khung hỏi (`Interface.confirm`, thứ tự 20, trên thẻ đấu) không bị đóng khi trận kết thúc hoặc bị huỷ. Hỏi "Thoát trận?" vẫn đè lên M13 hoặc lên thế giới. Người mời đang mở hỏi thả bọ lúc trận bắt đầu cũng giữ khung đó đè lên M11. | Cho `Interface` một hàm đóng câu hỏi đang chờ (trả `false`) và gọi nó trong `closeDuel` và khi vào trận. | New |
| R-04 | Minor | src/server/Duels.luau:290-293 và src/client/DuelUI.luau:568-584 > đối thủ rời trận | Trong 2 giây chờ thưởng, người ở lại không nhận thông báo nào: M12 vẫn chạy đồng hồ, bốn nút chiêu vẫn bật, bấm vào thì hiện "Đã hết thời gian". | Gửi ngay một thông báo cho người ở lại (hoặc khoá nút trên máy khi đối thủ rời), trả thưởng sau 2 giây như cũ. | New |
| R-05 | Minor | src/client/DuelUI.luau:133-140 > `invite` | Người chưa có bọ bấm Mời ở M9 nhận `notFound`, hiện "Không tìm thấy", không cho biết phải đi bắt bọ. | Với `notFound` từ `duel.invite`, hiện `duel.noBeetles`. | New |
| R-06 | Minor | src/client/DuelUI.luau:612-621 > M13 | Mọi trường hợp 0 xu và 0 kinh nghiệm (trừ người tự rời) đều ghi "đã đủ 3 trận trong giờ", kể cả khi `PlayerData.update` thất bại (Duels.luau:262-264) hoặc server đang đóng. | Chỉ hiện dòng này khi `ending.rewardsLeft == 0` và không có thưởng. | New |
| R-07 | Minor | src/client/DuelUI.luau:871-888 > `watchPlayer` | Gợi ý "Mời đấu" chỉ gắn một lần cho mỗi nhân vật. Nếu map bật StreamingEnabled, người ở xa không có `HumanoidRootPart` sau 10 giây, hoặc bộ phận bị stream ra rồi vào lại, sẽ không còn gợi ý. Chưa kiểm được thiết lập của `place/gamebatbo.rbxl` (file nhị phân). | Khi thử trong Studio, thử gợi ý với hai người đứng xa lúc vào; nếu mất thì gắn lại theo `DescendantAdded` của nhân vật. | New |
| R-08 | Minor | src/client/DuelUI.luau:119-131, 201-208 > `invite` | Trong lúc yêu cầu mời đang chờ trả lời, các nút Mời khác vẫn bật. Bấm người thứ hai bị `tooFast` hoặc `busy` sẽ đặt `outgoing = nil`, làm máy quên lời mời đầu vẫn đang mở: mất nút Huỷ và không có thông báo khi nó đóng. | Bỏ qua `invite` khi `outgoing` đang khác nil, hoặc gọi `Screen.redraw()` ngay sau khi gán `outgoing`. | New |

### Validation Tool Results

| Tool | Result | Interpretation |
|---|---|---|
| `lune run tests Battle BeetleData Progression ProfileRules Requests Strings` | 142 đạt, 0 hỏng | Lệnh kiểm thử của phần này qua |
| `lune run tests` | 191 đạt, 0 hỏng | Khớp với code-summary |
| `lune run tools/coverage` | `src/shared` 100.0% số dòng, mức tối thiểu 80% | Đạt mức độ phủ |
| `selene src tests` | 0 lỗi, 0 cảnh báo | Qua |
| `stylua --check src tests` | Không báo gì | Qua |

### Summary

Luật trận đấu, việc khoá và nhả bọ, trao thưởng một lần, và các đường rời trận và server đóng đều đứng vững khi đọc code. Lỗi nên sửa trước khi thử trong Studio là lời mời cũ bị gán lại ở nút Huỷ mời. `Duels` và `DuelUI` chưa chạy trên Roblox và không có kiểm thử tự động trong kho.
