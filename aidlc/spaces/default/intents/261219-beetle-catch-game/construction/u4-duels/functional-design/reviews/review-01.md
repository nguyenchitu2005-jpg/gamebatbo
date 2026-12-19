**Reviewer:** aidlc-architecture-reviewer-agent

### Review

**Verdict:** READY
**Reviewer:** aidlc-architecture-reviewer-agent
**Date:** 2026-12-19T20:46:32Z
**Iteration:** 1
**Verdict Dictated:** no

### Findings

| ID | Severity | Location | Finding | Required action | Status |
|---|---|---|---|---|---|
| R-01 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u4-duels/functional-design/rules.md > BR2.3, BR2.4 | Làm tròn riêng máu và sức đánh theo cấp làm vỡ mức 10% của AC4.2.3 ở mọi cấp chẵn từ 2 tới 20. Ví dụ cấp 2: `hercules` là 116 + 116 = 232, `dung` là 126 + 84 = 210, chênh 10,48%. Kịch bản: hai người đấu bằng bọ cấp 2 thì loài mạnh nhất hơn loài yếu nhất quá mức cho phép, trong khi BR2.4 chỉ so tổng gốc (200 tới 220) nên kiểm thử vẫn qua. | Đổi số hoặc cách làm tròn để tỉ lệ không quá 1,10 ở cả cấp 1 tới 20 (ví dụ không làm tròn máu và sức đánh, chỉ làm tròn sát thương; hoặc hạ chỉ số gốc của bọ mạnh nhất cho có khoảng dư), và cho BR2.4 kiểm thử chỉ số sau khi quy cấp ở mọi cấp. | New |
| R-02 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u4-duels/functional-design/functional-spec.md > Người chơi rời và server đóng | Cách nhận ra server đóng dựa vào `ProfileStore.IsClosing`, cờ này chỉ bật khi hàm `BindToClose` của thư viện đã chạy. Thiết kế giả định nó chạy trước `PlayerRemoving` của người đầu tiên, nhưng không nêu gì bảo đảm thứ tự đó (người soát chưa thử trên Roblox). Kịch bản: server đóng, người A bị ngắt trước khi cờ bật; A bị ghi thua, B nhận 80 xu và trận tính vào giới hạn 3 trận, trái AC4.4.5. | Thử thứ tự này trong game thử nghiệm và ghi vào danh sách kiểm tra Studio; nêu cách dự phòng nếu `PlayerRemoving` tới trước (ví dụ Duels tự đăng ký thêm `BindToClose`, hoặc chủ dự án chấp nhận rủi ro này và ghi rõ). | New |
| R-03 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u4-duels/functional-design/functional-spec.md > Luồng 3: Một lượt | Trong 2 giây hiện kết quả chưa có trạng thái nào nói lượt N đã tính xong: `turn` vẫn là N. Kịch bản: chiêu của lượt N tới trễ sau khi đã tính (người đó bị tính Thủ), BR3.3 vẫn cho chốt; nếu cả hai chỗ chốt đã xoá và cả hai máy gửi lại thì lượt bị tính hai lần. | Ghi rõ lượt đã tính thì mọi `duel.move` của lượt đó nhận `expired` cho tới khi lượt mới bắt đầu, và thêm một kiểm thử Battle cho trường hợp này. | New |
| R-04 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u4-duels/functional-design/functional-spec.md > Luồng 4: Kết thúc và thưởng, bước 4 | [Đấu lại] gần như không dùng được: cả hai đang `viewingResult` nên BR1.1 trả `busy`, và `mockups.md` M13 bảo tắt nút khi người kia đang bận. Kịch bản: hai người cùng ở màn hình kết quả, cả hai thấy nút tắt; ai bấm [Đóng] thì mất nút. | Ghi rõ [Đấu lại] gửi `duel.closeResult` trước, và quyết định người kia đang xem kết quả của chính trận đó có nhận được lời mời lại hay không. | New |
| R-05 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u4-duels/functional-design/rules.md > BR6.2, BR6.3 | Chưa nói bằng cách nào DuelUI báo cho HomeUI, ShelfUI và FeedUI (đã duyệt, C7 không có hàm cho việc này) biết con nào đang đấu. Bảng mở sau khi vào trận, ví dụ M7 từ lời nhắc ở cửa nhà, cũng không bị chặn. Kịch bản: đang đấu vẫn mở được M7, bấm [Cho ăn] rồi nhận `busy` thay vì thấy nút tắt ghi "Đang đấu". | Nêu hàm hoặc dữ liệu dùng chung mà U4 thêm cho các màn hình đó, và quyết định có chặn mở bảng trong trận hay không. | New |
| R-06 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u4-duels/functional-design/rules.md > BR5.1, BR5.3 | Chưa nói Duels hay `applyDuelReward` gọi `gainedXp`; người thua rời trận được gọi với 0 xu trong khi `addCoins(0)` từ chối `badRequest`. Kịch bản: cả hai nơi cùng nhân đôi nên người có vé nhận gấp 4, hoặc lần ghi trận của người rời trả về lỗi và trận không được ghi. | Ghi rõ Duels tính `xp` đã nhân hệ số trước khi gọi, và `applyDuelReward` chấp nhận xu và kinh nghiệm bằng 0 mà vẫn ghi trận; thêm kiểm thử cho cả hai. | New |

### Validation Tool Results

| Tool | Result | Interpretation |
|---|---|---|
| Tính tỉ lệ tổng chỉ số ở cấp 1 tới 20 (python) | FAIL ở cấp 2, 4, ..., 20 (1,1048 tới 1,1026) | Xác nhận phát hiện Major thứ nhất |
| Đọc `ProfileStore.luau` | `IsClosing` đặt bên trong `BindToClose` của thư viện | Thứ tự so với `PlayerRemoving` chưa được kiểm chứng |

### Summary

Thiết kế khớp với C2, C3 và code hiện có, đủ để làm. Trước khi viết kiểm thử nên sửa số hoặc cách làm tròn chỉ số, và kiểm chứng cách nhận ra server đóng.
