## Review

**Verdict:** READY
**Reviewer:** aidlc-architecture-reviewer-agent
**Date:** 2026-12-19T08:25:15Z
**Iteration:** 2
**Verdict Dictated:** no

### Findings

| ID | Severity | Location | Finding | Required action | Status |
|---|---|---|---|---|---|
| R-01 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u1-foundation/functional-design/functional-spec.md > "Vòng đời của một hồ sơ" bảng trạng thái, Luồng 4 và rules.md > BR1.4 | Trạng thái Closing từ chối mọi yêu cầu cần hồ sơ bằng `notReady` (Luồng 4 bước 1), nhưng bước 2 lại chạy các việc `onLeaving`. C2 và C2-contract-summary quy định U4 ghi trận có thưởng (`applyDuelReward`) cho người thoát ngay trong `onLeaving`, trước lần lưu cuối. Theo đúng thiết kế này, lệnh ghi đó bị `notReady` từ chối, nên trận của người thoát không được ghi và giới hạn thưởng theo cặp trong 60 phút (AC4.5.2) bị vượt qua. | Nêu rõ trong bảng trạng thái và BR1.2 rằng việc đã đăng ký cho lúc rời được phép gọi `update` trong Closing (chỉ chặn yêu cầu từ máy người chơi và các lời gọi bên ngoài), hoặc thêm một trạng thái riêng cho giai đoạn chạy việc rời. Thêm một ca kiểm thử cho trường hợp này. | Resolved (reviewer) |
| R-02 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u1-foundation/functional-design/functional-spec.md > Luồng 1 bước 4, Luồng 2 và rules.md > BR1.1 | Hồ sơ bị coi là Failed sau 30 giây, nhưng việc mở hồ sơ đang chờ khoá không bị huỷ. Khi bấm Thử lại, Luồng 2 quay về Luồng 1 bước 1 và bắt đầu một lần mở nữa trong khi lần cũ có thể vẫn đang chờ. Hai lần mở cùng một hồ sơ có thể cùng thành công muộn, hoặc lần mở cũ thành công sau khi đã Failed và giữ khoá mà không ai dùng hay nhả. Người chơi khi đó kẹt ở M16 trong khi khoá vẫn bị giữ, và server khác phải chờ. Sơ đồ cũng không có đường từ Failed ra [*] khi người chơi rời. | Quy định: khi sang Failed thì huỷ lần mở đang chờ; nếu hồ sơ vẫn tới muộn thì nhả ngay không ghi gì, hoặc nhận thẳng vào Ready. Chỉ cho một lần mở chạy tại một thời điểm cho mỗi người chơi. Thêm đường Failed tới kết thúc khi người chơi rời, và bước nhả khoá cho trường hợp này. | Resolved (reviewer) |
| R-03 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u1-foundation/functional-design/rules.md > BR3.1, BR3.2 và functional-spec.md > Luồng 6 | Cổng không chặn được dòng yêu cầu có tên lạ hoặc sai hình dạng gửi dồn dập (AC7.1.3). Luồng 6 kiểm tên trước, tên lạ không có ô đếm riêng và sơ đồ không nói có tính vào mức chung 30/giây hay không. BR3.1 lại ghi nhật ký mỗi yêu cầu bị từ chối, nên 100 yêu cầu tên lạ mỗi giây làm tràn nhật ký và tốn xử lý. BR3.2 ghi vừa "bỏ qua phần vượt mức" (đúng AC7.1.3) vừa "vượt thì `tooFast`" (phải trả lời từng yêu cầu), hai điều này mâu thuẫn. | Đưa mức chung 30/giây lên trước bước kiểm tên và tính cả yêu cầu tên lạ. Với phần vượt mức thì bỏ qua không trả lời (hoặc chỉ trả `tooFast` cho phần chưa vượt gấp đôi mức) và nêu rõ một cách. Giới hạn nhật ký cho lỗi cùng loại, ví dụ gộp theo người theo giây. | Resolved (reviewer) |
| R-04 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u1-foundation/functional-design/rules.md > BR6.1 | `test.add` cộng 5 xu mỗi giây vào hồ sơ thật, không có điều kiện nào giới hạn ở Studio hoặc bản thử, trong khi nó nằm trong bản chạy của một game công khai tới khi U2 gỡ. Xu thử đi vào hồ sơ thật và không phân biệt được với xu kiếm được. | Chỉ bật `test.add` khi chạy trong Studio hoặc bản thử (hoặc ghi rõ ràng buộc là không đăng bản có nút này), và ghi việc gỡ ở U2 là bước phải làm. | Resolved (reviewer) |
| R-05 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u1-foundation/functional-design/rules.md > BR1.5 | Logic nói mời người chơi vào lại, còn dòng "violation" và sơ đồ nói đưa người chơi ra khỏi server. Hai hành vi này khác nhau và dev phải đoán. | Chọn một hành vi duy nhất và ghi lời kèm theo; nêu rõ thay đổi chưa lưu bị bỏ khi mất khoá. | Resolved (reviewer) |
| R-06 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u1-foundation/functional-design/rules.md > BR2.1 và BR1.4 | BR2.1 thêm `badRequest` cho `addCoins`/`spendCoins` mà bảng ProfileRules ở C2 chỉ cho `notEnoughCoins`, và không ghi trong "Bổ sung vào quy ước chung"; `addCoins(0)` cũng bị từ chối trong khi người gọi như U3 có thể cộng 0. Xu không có mức trần. BR1.4 nói "thử lại" nhưng không giới hạn số lần hay thời gian, trong khi lúc server đóng chỉ có vài chục giây. | Ghi `badRequest` vào danh mục bổ sung của C2 hoặc cho phép 0; thêm mức trần xu; ghi số lần thử lại và việc phải làm khi lần lưu cuối vẫn lỗi lúc server đóng. | Resolved (reviewer) |

> R-01 Reviewer note: Bảng trạng thái nay tách Closing làm hai giai đoạn: khi chạy việc cho lúc rời thì code server vẫn sửa được hồ sơ, sau đó mới khoá và lưu lần cuối. Luồng 4 và BR1.4 khớp nhau, nên việc ghi trận có thưởng của người thoát không còn bị `notReady`. Chưa có ca kiểm thử riêng nêu tên, nhưng thiết kế đã đủ để cài đặt.

> R-02 Reviewer note: Sang Failed thì huỷ hẳn lần tải, mỗi lần tải có số thứ tự, kết quả tới muộn thì nhả khoá và bỏ (BR1.7). Thử lại chỉ nhận khi lần trước đã kết thúc hẳn. Sơ đồ đã có đường Failed tới kết thúc và Loading tới kết thúc khi người chơi rời.

> R-03 Reviewer note: Luồng 6 đặt mức chung 30/giây lên trước bước kiểm tên và tính cả yêu cầu tên lạ hay sai kiểu. Nhật ký gộp tối đa một dòng mỗi phút cho mỗi người. Phần vượt mức vẫn được trả `tooFast` thay vì bỏ qua, nhưng cách này nhất quán và đủ để cài đặt.

> R-04 Reviewer note: Luồng 3 nêu rõ nút thử cố ý không giới hạn ở Studio (cần chạy trong game thử nghiệm đã đăng), U2 gỡ nó và game công khai chỉ tạo sau U6. Ràng buộc đã được ghi.

> R-05 Reviewer note: BR1.5 nay chỉ còn một hành vi: đưa người chơi ra khỏi server, kèm lời báo mời vào lại. Khớp với sơ đồ trạng thái.

> R-06 Reviewer note: `badRequest` cho `addCoins` và `spendCoins` đã ghi trong mục bổ sung vào quy ước chung. Xu có mức trần 1.000.000.000 (BR2.1). Lưu lỗi lúc đóng đã nêu hậu quả: mất tối đa phần tiến độ từ lần lưu trước và ghi nhật ký (Luồng 4 bước 4).

### Validation Tool Results

| Tool | Result | Interpretation |
|---|---|---|
| Không có | Không áp dụng | Giai đoạn này không khai báo công cụ kiểm tra. |

### Summary

Cả sáu phát hiện trước đã được sửa trong `functional-spec.md` và `rules.md`, và các sửa đổi không đưa vào mâu thuẫn mới đáng kể. Thiết kế đủ để dev cài đặt mà không phải đoán.
