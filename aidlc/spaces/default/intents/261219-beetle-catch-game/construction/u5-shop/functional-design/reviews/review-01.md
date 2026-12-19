**Reviewer:** aidlc-architecture-reviewer-agent

### Review

**Verdict:** NOT-READY
**Reviewer:** aidlc-architecture-reviewer-agent
**Date:** 2026-12-19T22:08:55Z
**Iteration:** 1
**Verdict Dictated:** no

### Findings

| ID | Severity | Location | Finding | Required action | Status |
|---|---|---|---|---|---|
| R-01 | Critical | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u5-shop/functional-design/rules.md > BR2.1 | Hồ sơ chưa mở thì BR2.1 trả `NotProcessedYet` ngay. Roblox gọi `ProcessReceipt` đúng lúc người chơi vào server và không tự thử lại theo giờ: chỉ gọi lại khi người đó mua thêm một món nhiều lần khác hoặc vào lại. Hồ sơ tải bất đồng bộ (tối đa 30 giây, còn chờ lần chơi trước nhả khoá). Kịch bản: trả tiền mật, rớt mạng, vào lại; hoá đơn tới trước khi hồ sơ mở, bị từ chối, cả buổi chơi không có mật; lần vào sau có thể lặp lại y hệt. Trả tiền mà không nhận được, trái AC5.4.2. | `ProcessReceipt` phải chờ (được phép yield) tới khi hồ sơ của người mua sẵn sàng rồi mới cộng; chỉ trả `NotProcessedYet` khi người đó rời server, hoặc lưu không xong. Tải hồ sơ lỗi thì vẫn chờ để `profile.retry` còn cứu được. Sửa BR2.1, dòng tình huống lỗi trong functional-spec.md, và bước 2 của "Thứ tự bắt buộc của một hoá đơn" trong contract-summary.md. | New |
| R-02 | Major | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u5-shop/functional-design/rules.md > BR4.4 | Bảng M15 chỉ có tỉ lệ theo bậc (`Spawn.oddsTable`). Chính sách vật phẩm ngẫu nhiên trả phí của Roblox đòi công bố số của mọi kết quả có thể ra, tổng đúng 100%; ở đây kết quả là 12 loài (`Spawn.rollSpecies` chia đều trong bậc). Người chơi không biết Hercules hay Atlas chiếm bao nhiêu, game có thể bị xử lý vi phạm. Số lẻ khi dùng mật (tổng trọng số 115) làm tròn cũng có thể không cộng đủ 100%. | M15 ghi thêm, dưới mỗi bậc, tên các loài và tỉ lệ mỗi loài (tỉ lệ bậc chia số loài), cả gốc và khi dùng mật, tính từ cùng dữ liệu với `rollSpecies`; chốt số chữ số làm tròn và câu "tỉ lệ đã làm tròn". | New |
| R-03 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u5-shop/functional-design/rules.md > BR3.2, BR1.3 | "Thử lại vài lần" không có số lần và khoảng cách; kết quả "chưa có" có thể còn nằm trong bộ nhớ đệm khoảng 10 giây, thử dồn thì người đã trả tiền bị báo vào lại game. Không nói trạng thái chờ được bỏ lúc nào khi hộp đóng với "đã mua", và có xử lý tín hiệu mua vé tới sau 120 giây không. Máy bị sửa có thể bắn tín hiệu giả liên tục, mỗi lần kéo theo một chuỗi gọi Roblox. | Ghi rõ lịch thử (ví dụ trải quá 15 giây), mỗi người mỗi món chỉ một chuỗi kiểm tra cùng lúc, vẫn kiểm tra khi trạng thái chờ đã hết hạn, và bỏ trạng thái chờ khi nào. | New |
| R-04 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u5-shop/functional-design/rules.md > BR3.1 | Hỏi vé lỗi lúc vào game thì không hỏi lại. Người mua vé trên trang web (chưa có trong `ownedPasses`) gặp lỗi tạm thời sẽ mất quyền lợi cả buổi chơi. | Thử lại vài lần có giãn cách khi lỗi, và ghi log. | New |
| R-05 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u5-shop/functional-design/functional-spec.md > Cần chủ dự án | Không nói `luck30` phải tắt bán ngoài game (trang cửa hàng của experience). Nếu bật, người bị hạn chế hoặc chưa xem bảng tỉ lệ vẫn mua được, và BR4.3 vẫn cộng. | Thêm vào việc tạo món: không bật bán ngoài game cho `luck30`. | New |
| R-06 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u5-shop/functional-design/rules.md > BR2.1 | Không rule nào nói ghi log khi xử lý hoá đơn lỗi, dù NFR8 yêu cầu; hoá đơn kẹt (món lạ, lỗi trong lúc cộng) sẽ không ai thấy. | Ghi `Telemetry.report` cho mỗi đường trả `NotProcessedYet` và bọc callback bằng `pcall`, không kèm thông tin cá nhân. | New |
| R-07 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u5-shop/functional-design/rules.md > BR4.2 | `runTicks` hiện chỉ gửi hồ sơ khi có đủ một đồng xu; không ai nói việc trừ mật cũng phải gửi, nên đồng hồ mật trên M1 và M15 có thể đứng yên khi không có bọ trên kệ. | Ghi rõ nhịp trừ mật cũng gửi `profile.changed` (hoặc máy người chơi tự đếm lùi). | New |

### Validation Tool Results

| Tool | Result | Interpretation |
|---|---|---|
| Đối chiếu tay với `src/` và tài liệu Roblox (MarketplaceService, paid-random-items) | Không chạy công cụ nào khác | Việc cấp một lần (BR2.2 với `updateAndSave`) và không cấp miễn phí cho máy bị sửa (BR2, BR3.2) khớp với code hiện có. |

### Summary

Đường cấp hàng chống cấp đôi và chống giả mạo ổn, nhưng BR2.1 từ chối hoá đơn đúng lúc Roblox gửi lại (lúc vào game), nên người đã trả tiền có thể không nhận được. Bảng tỉ lệ cũng cần xuống tới từng loài trước khi bán mật.
