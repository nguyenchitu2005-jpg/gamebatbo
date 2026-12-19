# Intent Capture & Framing — Questions

## Sources

- [desc] Initial description: "Làm game Roblox bắt, nuôi và đấu bọ cánh cứng theo docs/y-tuong-game.md. Các quyết định trong file đó đã chốt, chỉ hỏi những gì còn thiếu."
- [scope] Workflow-selected scope: `mvp`.
- [memory:M1] `aidlc/spaces/default/memory/project.md#Decided`: "DECIDED: Full game design is fixed in `docs/y-tuong-game.md` (catch mechanic, 5 rarity tiers with stated odds, per-player private beetle spawns, 12 houses/display shelves, turn-based duel rules with level-equalization and no wagering, the four Robux products). Stages should read that file and ask only about what it leaves open, not re-litigate it. (pre-workflow, 2026-12-19)"
- [memory:M2] `aidlc/spaces/default/memory/project.md#Decided`: "DECIDED: 3D beetle models are generated with Roblox Studio's built-in model-generation tool via the Studio MCP connection, reviewed one-by-one by the human before the remaining species are made. (pre-workflow, 2026-12-19)"
- [memory:M3] `aidlc/spaces/default/memory/project.md#Decided`: "DECIDED: PvP duels never wager a beetle or any permanent item; only currency/XP rewards differ by win/loss, per Roblox's gambling policy. (pre-workflow, 2026-12-19)"

## Q1. [Sản phẩm] Thước đo thành công cụ thể

`docs/y-tuong-game.md` nói sẽ "đo số người ở lại" nhưng không nêu con số mục tiêu. Mục tiêu thành công cho bản đầu tiên (ví dụ: tỉ lệ người chơi quay lại ngày hôm sau, số người chơi đồng thời, doanh thu Robux mỗi tháng) là gì?

- A. Chưa có con số cụ thể — chỉ cần phát hành được và chơi vui là đủ cho bản đầu
- B. Có mục tiêu giữ chân người chơi (ví dụ % quay lại ngày hôm sau) — nêu rõ ở câu trả lời
- C. Có mục tiêu doanh thu Robux — nêu rõ ở câu trả lời
- D. Not yet defined
- X. Other (please specify)

[Answer]: B. Có mục tiêu giữ chân người chơi (ví dụ % quay lại ngày hôm sau)

## Q2. [Sản phẩm] Lý do thực hiện dự án vào lúc này

Điều gì thúc đẩy bạn làm dự án này bây giờ (học làm game Roblox, có ý tưởng muốn hiện thực hoá, tranh thủ cơ hội thị trường, lý do khác)?

- A. Học và luyện kỹ năng phát triển Roblox
- B. Muốn hiện thực hoá ý tưởng game đã ấp ủ, không nhắm trước vào lý do thị trường
- C. Nhắm vào doanh thu/cơ hội thị trường cụ thể
- D. Not yet defined
- X. Other (please specify)

[Answer]: C. Nhắm vào doanh thu/cơ hội thị trường cụ thể

## Q3. [Sản phẩm] Khách hàng mục tiêu

Người chơi mục tiêu là ai (độ tuổi, đã quen thuộc với dòng game nuôi/bắt/đấu trên Roblox hay là người chơi phổ thông)?

- A. Người chơi phổ thông trên Roblox, không nhắm độ tuổi cụ thể
- B. Trẻ em/thiếu niên quen các game nuôi thú ảo
- C. Not identified — chưa xác định nhóm cụ thể
- D. Not applicable
- X. Other (please specify)

[Answer]: A. Người chơi phổ thông trên Roblox, không nhắm độ tuổi cụ thể

## Q4. [Vận hành dự án] Người quyết định phạm vi

Dự án này do một mình bạn quyết định phạm vi và ưu tiên, hay có người khác (người duyệt mô hình bọ, người kiểm thử 2 người chơi, v.v.) cũng có tiếng nói trong việc quyết định phạm vi?

- A. Chỉ một mình bạn quyết định toàn bộ phạm vi và ưu tiên
- B. Có người khác cùng tham gia quyết định — nêu rõ ở câu trả lời
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Chỉ một mình bạn quyết định toàn bộ phạm vi và ưu tiên

## Q5. [Vận hành dự án] Nhịp trao đổi tiến độ

Ngoài việc mỗi phần việc được duyệt thì commit một lần (đã nêu trong `docs/y-tuong-game.md`), bạn có muốn được hỏi duyệt ở những mốc nào khác không (ví dụ: sau mỗi giai đoạn AI-DLC, chỉ ở các cổng duyệt bắt buộc, hay theo yêu cầu khi cần)?

- A. Chỉ cần dừng ở các cổng duyệt bắt buộc của từng giai đoạn AI-DLC, không cần thêm
- B. Muốn được báo cáo tiến độ ngắn ở những mốc khác — nêu rõ ở câu trả lời
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Chỉ cần dừng ở các cổng duyệt bắt buộc của từng giai đoạn AI-DLC, không cần thêm

## Q6. [Sản phẩm] Phạm vi ngoài bản đầu tiên

`docs/y-tuong-game.md` đã liệt kê rõ các mục chưa làm ở bản đầu (trao đổi bọ, lai giống, xếp hạng mùa, nhiều khu rừng, đấu với máy — với đấu máy dự kiến làm ngay sau bản đầu). Ngoài danh sách đó, có điều gì khác bạn chắc chắn muốn loại khỏi bản đầu tiên không?

- A. Không, danh sách trong tài liệu là đầy đủ
- B. Có — nêu rõ ở câu trả lời
- C. Not applicable
- X. Other (please specify)

[Answer]: A. Không, danh sách trong tài liệu là đầy đủ

## Q7. [Sản phẩm] Con số mục tiêu giữ chân người chơi

Theo câu trả lời Q1, bạn muốn có mục tiêu giữ chân người chơi (ví dụ % người chơi quay lại ngày hôm sau, D1 retention). Con số cụ thể là bao nhiêu, hay chưa cần chốt số ngay ở bản đầu?

- A. Chưa cần chốt số cụ thể ngay — chỉ cần đo được và theo dõi xu hướng tăng/giảm
- B. Có con số cụ thể — nêu rõ ở câu trả lời
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Chưa cần chốt số cụ thể ngay — chỉ cần đo được và theo dõi xu hướng tăng/giảm

## Q8. [Sản phẩm] Cơ hội thị trường cụ thể

Theo câu trả lời Q2, bạn nhắm vào một cơ hội thị trường cụ thể. Đó là cơ hội gì (ví dụ: dòng game nuôi/bắt thú ảo đang được ưa chuộng trên Roblox, hoặc một cơ hội khác)?

- A. Dòng game nuôi/bắt/đấu thú ảo đang được ưa chuộng trên Roblox nói chung, không nhắm một xu hướng cụ thể hơn
- B. Có cơ hội cụ thể khác — nêu rõ ở câu trả lời
- C. Not yet defined
- X. Other (please specify)

[Answer]: A. Dòng game nuôi/bắt/đấu thú ảo đang được ưa chuộng trên Roblox nói chung, không nhắm một xu hướng cụ thể hơn

## Consolidated Summary Confirmation

- Mục tiêu thành công: giữ chân người chơi (ví dụ % quay lại ngày hôm sau), chưa chốt con số cụ thể ngay ở bản đầu — chỉ cần đo được và theo dõi xu hướng (Q1, Q7)
- Lý do thực hiện: nhắm vào cơ hội thị trường — dòng game nuôi/bắt/đấu thú ảo đang được ưa chuộng trên Roblox nói chung (Q2, Q8)
- Khách hàng mục tiêu: người chơi phổ thông trên Roblox, không nhắm độ tuổi cụ thể (Q3)
- Người quyết định phạm vi/ưu tiên: chỉ một mình bạn (Q4)
- Nhịp trao đổi tiến độ: chỉ cần dừng ở các cổng duyệt bắt buộc của từng giai đoạn AI-DLC, không cần thêm (Q5)
- Phạm vi ngoài bản đầu: danh sách đã nêu trong `docs/y-tuong-game.md` (trao đổi bọ, lai giống, xếp hạng mùa, nhiều khu rừng, đấu với máy) là đầy đủ, không có mục nào khác cần loại thêm (Q6)

- Looks correct
- Request changes

[Answer]: Looks correct
