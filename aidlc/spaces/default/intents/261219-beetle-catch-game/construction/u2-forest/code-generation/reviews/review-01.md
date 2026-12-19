## Review

**Verdict:** READY
**Reviewer:** aidlc-architecture-reviewer-agent
**Date:** 2026-12-19T14:11:12Z
**Iteration:** 1
**Verdict Dictated:** no

### Findings

| ID | Severity | Location | Finding | Required action | Status |
|---|---|---|---|---|---|
| R-01 | Major | tools/syncPlace.luau > đoạn ghi file cuối (`fs.writeFile(PLACE, content)`) và đoạn kiểm tra trước khi ghi | Công cụ đọc cả bản đồ bằng Lune, ghi lại bằng `serializePlace`, rồi ghi thẳng đè lên `place/gamebatbo.rbxl`. Bản đồ hiện có khu rừng chưa commit (git báo `M place/gamebatbo.rbxl`), nên đây là bản duy nhất. Bước kiểm tra "trước khi ghi" chỉ so nguồn của các script; nếu Lune làm rơi thuộc tính của vật thể (Lune không đọc nổi cả `Part.Position`, phải dùng `CFrame.Position`), kiểm tra này vẫn qua. Không có bản sao lưu và không ghi qua file tạm rồi đổi tên, nên ghi dở hoặc đổi sai thì mất bản đồ. Ngoài ra file `syncPlace.rbxl` ở thư mục gốc còn lại nếu lỗi xảy ra giữa lúc dựng và lúc xoá. Script nào đã bị xoá khỏi `src` vẫn nằm lại trong bản đồ. | Trước khi ghi, chép file hiện có sang `place/gamebatbo.rbxl.bak` (hoặc ghi ra file tạm rồi đổi tên). Thêm bước so cây vật thể ngoài script (số lượng và tên các vật thể con của Workspace, ReplicatedStorage.BeetleModels, Forest.Spots) giữa bản đọc vào và bản sắp ghi, và dừng nếu khác. Xoá file dựng tạm cả khi lỗi. Ghi rõ trong tiêu đề file rằng script đã xoá khỏi `src` không bị gỡ khỏi bản đồ. | New |
| R-02 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u2-forest/code-generation/code-summary.md > mục "Kết quả kiểm tra", dòng "Thử thêm rồi bỏ ... 32 kiểm tra phía server và 49 phía máy người chơi" | Kết quả mô phỏng này được nêu như bằng chứng nhưng không có trong kho code và không có lệnh nào để chạy lại, nên người duyệt không kiểm chứng được. Luồng bắt bọ ở server (không chờ giữa lúc kiểm tra và xoá, trả lời khi bọ đã bị gỡ) không có bài kiểm thử nào trong `tests/`. | Ghi rõ đây là kết quả không kiểm chứng được, hoặc đưa bộ mô phỏng vào `tools/`. Danh sách thử tay trong Studio phải gồm hai mục: hai lần vung cùng lúc vào một bọ chỉ cho một con vào túi, và vung ngay lúc bọ bị gỡ vì `timeout` hoặc `fast`. | New |
| R-03 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u2-forest/code-generation/traceability.json > coverage của AC2.2.2, AC2.2.3, AC2.4.4, BR2.6, BR5.1, BR5.2 | Các dòng này ghi `OK` dù code-summary.md nói chưa có hành vi nào được thử trên Roblox thật (bước 13 chưa chạy). Chỉ AC6.3.1 ghi `Deferred`. Người đọc bảng truy vết sẽ hiểu là đã kiểm chứng. | Với các mục chỉ thử được trong Studio (cú Sneak, thanh canh giờ, phím cách, mũi tên, bố cục điện thoại), ghi `Deferred` kèm mục thử tay tương ứng, hoặc ghi chú trong cột đích rằng chưa thử trong Studio. | New |
| R-04 | Minor | src/server/Forest.luau > `measureSpeed` (cửa sổ 0,5 giây) | Vị trí nhân vật trên server cập nhật theo gói mạng. Nếu gói tới trễ hơn 0,5 giây (điện thoại, mạng yếu), nhiều mẫu giống hệt nhau rồi một bước nhảy dồn vào cửa sổ: người đi 7 đơn vị/giây bị tính trên 9 và bọ bay với lý do "quá nhanh" dù họ đang rón rén. Cửa sổ chỉ giữ ít nhất hai mẫu nên không chặn được trường hợp này. | Bỏ qua việc tăng cảnh giác khi khoảng giữa hai lần vị trí thật sự đổi quá lớn so với bước chạy bình thường, hoặc chỉ tính tốc độ trên các mẫu có vị trí đổi. Thêm một mục thử tay với độ trễ mạng giả 1 giây khi rón rén. | New |
| R-05 | Minor | src/server/Forest.luau > `pickSpot` / `spawnBeetle` | `distanceTo(nil, spot)` trả vô cực, nên khi nhân vật đang chết (không có vị trí) mọi chỗ đều qua điều kiện "cách người chơi ít nhất 35 đơn vị" của BR1.4. Bọ có thể xuất hiện ngay cạnh chỗ hồi sinh. | Khi chưa có vị trí, hoãn việc sinh bọ (đẩy lại `spawnsDueAt`) thay vì chọn chỗ không giới hạn. | New |
| R-06 | Minor | src/client/CatchUI.luau > `wild.bar` và `findTarget` | Server không báo khi dừng thanh (ra quá 12), nên máy giữ `startedAt` cũ. Vào lại trong 10 đơn vị thì máy vẽ thanh theo mốc cũ và cho vung, cho tới khi `wild.bar` mới tới. Trong lúc đó server trả `tooFar` (cũng không tính trượt) và marker chạy sai pha khoảng 0,1 tới 0,3 giây. | Xoá `startedAt` ở máy khi `isInReach` chuyển sang false, hoặc để server gửi `wild.bar` với `startedAt = nil` khi dừng thanh. | New |
| R-07 | Minor | src/client/CatchUI.luau > `swing` và Network.request | Khi không có trả lời trong 5 giây mà server vẫn bắt được, thông báo `wild.removed` với cause `caught` tới sau khi hàm vung đã kết thúc; không có chỗ nào mở khung "Bắt được rồi!". Code-summary.md đã nêu điều này, nhưng người chơi chỉ thấy túi tăng. | Có thể chấp nhận. Nếu chủ dự án muốn, mở M3 trong `onRemoved` khi `cause == "caught"` và không có vung nào đang chờ. | New |
| R-08 | Minor | src/server/Forest.luau > `Forest.swing` và `src/server/Main.server.luau` | Kiểu của `--!strict` chưa được kiểm (máy chưa có công cụ kiểm kiểu, đã nêu trong code-summary.md). `return added` trả `Result<string>` ở chỗ cần `Result<SwingResult>`; chỉ nhánh lỗi được dùng nên có thể đúng, nhưng chưa có công cụ nào xác nhận. | Chạy `luau-analyze` hoặc chạy trong Studio trước khi duyệt phần việc, hoặc ghi vào danh sách thử tay. | New |

### Validation Tool Results

| Tool | Result | Interpretation |
|---|---|---|
| `lune run tests` | 95 passed, 0 failed | Khớp với code-summary.md. |
| `lune run tests BeetleData Spawn` (lệnh trong unit-test-instructions.md) | 30 passed, 0 failed | Cách gọi theo tên bộ kiểm thử chạy được. |
| `lune run tools/coverage` | `src/shared`: 100,0% số dòng, mức tối thiểu 80% | Đạt. Chỉ đo `src/shared`; `Forest.luau` và các file client không có kiểm thử tự động. |
| `stylua --check src tests tools` | Qua (không có đầu ra lỗi) | Đạt. |
| `selene src tests tools` | 0 errors, 0 warnings, 0 parse errors | Đạt. |
| Đọc bản đồ bằng Lune (chỉ đọc) | Có `Workspace.Forest.Entrance`, 40 chỗ trong `Spots` (cặp gần nhất cách 17,3), 12 mô hình trong `ReplicatedStorage.BeetleModels` có đủ tên loài, tất cả bộ phận `Anchored` và không va chạm | Khớp với những gì `readMap` đòi và với code-summary.md. |

### Summary

Luồng bắt bọ ở server không có chỗ chờ giữa lúc kiểm tra, thêm vào túi và xoá bọ, và máy người chơi thoát được mọi trạng thái treo nhờ hạn trả lời 5 giây, nên không tìm thấy lỗi chặn. Điểm đáng sửa nhất là `tools/syncPlace.luau`: nó ghi đè bản đồ chưa commit mà không sao lưu và chỉ kiểm tra script; các điểm còn lại là Minor.
