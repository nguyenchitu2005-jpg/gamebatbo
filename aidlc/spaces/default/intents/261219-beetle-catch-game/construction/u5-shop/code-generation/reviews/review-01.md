**Reviewer:** aidlc-architecture-reviewer-agent

### Review

**Verdict:** READY
**Reviewer:** aidlc-architecture-reviewer-agent
**Date:** 2026-12-19T22:38:31Z
**Iteration:** 1
**Verdict Dictated:** no

### Findings

| ID | Severity | Location | Finding | Required action | Status |
|---|---|---|---|---|---|
| R-01 | Major | src/server/Shop.luau > onPassPromptFinished (dòng 141-145), cùng pendingOf (dòng 57-63) | Người chơi đã trả tiền vé nhưng không nhận được cho tới khi vào lại game, và không có thông báo đúng. Tín hiệu "đã mua" bị bỏ qua khi server không còn giao dịch chờ. Tình huống 1: hộp thanh toán mở quá 120 giây (ví dụ người chơi mua thêm Robux ngay trong hộp) rồi mua vé; lúc đó `entry` đã hết hạn, người chơi vừa thấy "Đã hết thời gian", tiền bị trừ mà không có gì. Tình huống 2: theo tài liệu Roblox, mọi game có sẵn Shop trong game liệt kê các vé ("Passes are always listed and can't be unlisted"); mua ở đó thì server không có giao dịch chờ nên không hỏi lại (việc Shop có phát `PromptGamePassPurchaseFinished` hay không thì chưa kiểm chứng được). | Với tín hiệu `wasPurchased = true` của một vé có mã mà người đó chưa có, vẫn hỏi `GetPassOwnershipAsync` dù không có giao dịch chờ (mỗi người mỗi món chỉ một lượt hỏi cùng lúc, có giãn cách; tín hiệu giả chỉ tốn lượt hỏi, không cấp được gì). Thêm đường không phụ thuộc tín hiệu: khi mở cửa hàng (`shop.status`) hỏi lại, có giới hạn tần suất, các vé chưa có. Sửa câu tương ứng ở BR3.2. Thêm mục thử trong Studio: mua vé sau khi chờ quá 2 phút, và mua vé từ Shop của Roblox. | New |
| R-02 | Minor | src/server/Shop.luau > task.delay trong buy (dòng 261-267) và PromptProductPurchaseFinished (dòng 351-357) | Mật đã trả tiền mà hoá đơn tới chậm hoặc lưu không xong (`saveFailed`) thì sau 120 giây người chơi thấy "Đã hết thời gian", dù tín hiệu `isPurchased = true` đã tới. Người chơi dễ tưởng mất tiền và mua thêm lần nữa. | Khi `isPurchased` là true, đánh dấu giao dịch đang xác nhận hoặc khi hết hạn thì báo câu "chưa xác nhận được, hãy vào lại game" thay cho "Đã hết thời gian". | New |
| R-03 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u5-shop/code-generation/code-summary.md > Chủ dự án cần làm trước khi bán | Lời dặn "để Mật may mắn không bán ngoài game" chưa đủ rõ. Theo tài liệu Roblox, món để "Listed" còn hiện trong Shop ngay trong game, nên người chơi mua được mật mà không qua bảng tỉ lệ và không qua kiểm tra `ArePaidRandomItemsRestricted`; hoá đơn đó vẫn được cộng. | Ghi rõ: Mật may mắn phải để "Unlisted" (Hide from Shop) trong Creator Hub > Monetization > Shop, kiểm tra trước khi bán, và thêm mục này vào danh sách thử tay. Ghi thêm rằng vé không ẩn khỏi Shop được. | New |
| R-04 | Minor | src/server/PlayerData.luau > runTicks (dòng 110-129) | Thời gian mật chỉ trừ ở mỗi nhịp 10 giây; phần lẻ khi rời game không bị trừ. Người thoát và vào lại trước nhịp đầu tiên được dùng mật mà không tốn thời gian (mỗi lần vào lại có bọ mới được quay với tỉ lệ mật). | Trừ nốt số giây từ nhịp cuối khi người chơi rời (trước lần lưu cuối), hoặc ghi chú `shortcut:` chấp nhận tối đa 10 giây mỗi lượt. | New |
| R-05 | Minor | src/server/Shop.luau > onPassPromptFinished, vòng hỏi (dòng 150-166) | Chỉ khi chủ dự án bật dùng thử vé: bắt đầu dùng thử cũng phát `wasPurchased = true`, người chơi chờ khoảng 41 giây rồi thấy "Nếu đã trả tiền, hãy thoát rồi vào lại game" dù không trả gì. | Nếu câu trả lời là `Owned = false` và `Active = true` thì bỏ giao dịch chờ và không báo câu đó; hoặc giữ nguyên và coi việc tắt dùng thử là điều kiện bắt buộc trước khi bán. | New |

### Validation Tool Results

| Tool | Result | Interpretation |
|---|---|---|
| `lune run tests BeetleData Progression ProfileRules Requests Strings Spawn` | 160 passed, 0 failed | Lệnh của phần này qua. |
| `lune run tests` | 206 passed, 0 failed | Khớp số ghi trong code-summary.md. |
| `lune run tools/coverage` | `src/shared: 100.0% of lines, minimum 80%` | Đạt mức độ phủ. `src/server` và `src/client` không được kiểm thử tự động. |
| Đối chiếu `GetPassOwnershipAsync` | Có trong API dump (bản sao cộng đồng MaximumADHD/Roblox-Client-Tracker): `(user: Player, gamePassId: int64) -> Dictionary`, Yields, Security None. Trang hướng dẫn Passes chính thức ghi các trường `Owned`, `Active`, và server hỏi được mọi người chơi. Trang tham chiếu MarketplaceService chưa liệt kê. | Cách cấp vé trong code đúng tên, đúng tham số, đúng trường trả về. Chưa chạy thử trên Roblox. |
| Đối chiếu các lời gọi khác | `ProcessReceipt`, `PromptProductPurchase`, `PromptGamePassPurchase`, `PromptGamePassPurchaseFinished`, `PromptProductPurchaseFinished`, `GetProductInfoAsync`, `GetPolicyInfoForPlayerAsync` khớp chữ ký trong tài liệu chính thức. | Không thấy lời gọi sai. Cách hiện tỉ lệ (4 chữ số, câu ghi chú làm tròn) khớp chính sách vật phẩm ngẫu nhiên. |

Chưa kiểm: nội dung file `place/gamebatbo.rbxl` (hai mô hình `goldTree`, `fountain`).

### Summary

Đường hoá đơn và việc chống cấp trùng, cấp khống là chắc: chỉ xác nhận sau khi lưu, tín hiệu từ máy người chơi không tự cấp được gì. Điểm cần cân nhắc trước khi bán là vé mua ngoài cửa sổ 120 giây hoặc từ Shop của Roblox chỉ được cấp ở lần vào sau.
