## Review

**Verdict:** READY
**Reviewer:** aidlc-architecture-reviewer-agent
**Date:** 2026-12-19T09:08:19Z
**Iteration:** 1
**Verdict Dictated:** no

### Findings

| ID | Severity | Location | Finding | Required action | Status |
|---|---|---|---|---|---|
| R-01 | Minor | src/server/PlayerData.luau > `load`, vòng chờ `openSessions[key]` và nhánh `outcome == "ignore"` | Vòng chờ trước khi tải chỉ nhìn `openSessions`, mà `openSessions` chỉ có phiên đã mở xong hồ sơ. Một lần tải đã bị huỷ (người chơi rời giữa lúc tải) nhưng `StartSessionAsync` vẫn còn chạy thì không được đếm, vì `entries[player]` đã bị xoá nên `Session.isLoadRunning` của nó không ai đọc. Người chơi vào lại nhanh trên cùng server sẽ có một lần `StartSessionAsync` thứ hai cùng khoá chạy song song. Thư viện có thể báo "already loaded in this session" (người chơi thấy M16 một lần, bấm Thử lại được) hoặc hai hồ sơ cùng khoá tranh nhau. Tôi không chứng minh được hồ sơ nào thắng, nên không nâng lên Major. | Khi rời game lúc còn đang tải, ghi lại phiên đó vào một bảng theo khoá cho tới khi `loadReturned` chạy, và vòng chờ cũng chờ bảng đó. Hoặc ghi vào danh sách thử tay ở Studio: rời và vào lại trong 2 giây lúc đang tải. | New |
| R-02 | Minor | src/server/PlayerData.luau > `ProfileStore.OnError` handler và `watchProfile` (`openSessions[key]`) | Lỗi DataStore được tính cho phiên đang nằm trong `openSessions[key]`. Lần lưu cuối của phiên cũ cùng khoá thử lại nhiều lần (thư viện bắn `OnError` mỗi lần thử rồi còn bắn `OnAfterSave` khi xong) có thể bị tính cho phiên mới của cùng người chơi sau khi vào lại nhanh. Khi đó `savesFailed` của phiên mới tăng mà không có `OnSave` tương ứng, `savesInFlight` âm, `successesNeeded` thấp hơn thật, và `updateAndSave` có thể báo thành công mà chưa có lần lưu nào chứa thay đổi. Điều kiện hẹp: phiên mới chỉ mở được sau khi khoá của phiên cũ đã nhả, tức là lần lưu cũ thường đã xong. Hiện chưa có chỗ nào gọi `updateAndSave` (U5 sẽ gọi). | Trước khi U5 dùng `updateAndSave`, chặn `savesInFlight` không xuống dưới 0 (hoặc chỉ cộng `savesFailed` khi `savesInFlight > 0`), và thêm một bài kiểm thử cho `Session` về trường hợp đó. | New |
| R-03 | Minor | aidlc/spaces/default/intents/261219-beetle-catch-game/construction/u1-foundation/code-generation/code-summary.md > "Chưa chạy", "Kết quả kiểm tra" | Bước 12 (Studio) chưa chạy: chưa có bằng chứng trên Roblox thật cho các điểm mà Lune không kiểm được. Gồm: `require("./...")` kiểu chuỗi trong Script và ModuleScript do Rojo dựng; tên `ReplicatedStorage.Remotes.Request/Notify` trong file `.rbxl`; hành vi thật của tín hiệu ProfileStore; thoát và vào lại còn dữ liệu (điều kiện đạt của lát cắt khung). Hai câu "thử 20 chỗ sai đều bị bắt" và "9 tình huống trên dịch vụ giả lập đều qua" không nằm trong repo nên tôi không chạy lại được. Tôi chỉ đối chiếu mã `PlayerData.luau` với nguồn `ProfileStore.luau` (thứ tự `OnSave`, `OnLastSave`, `OnSessionEnd`, `OnAfterSave`; `EndSession` chạy đồng bộ tới `OnLastSave`; `Cancel`) và thấy khớp. | Chủ dự án chạy danh sách thử tay (mục 1 tới 6) trước khi coi U1 là xong. Trong code-summary, ghi rõ hai kết quả mô phỏng là chưa kiểm chứng lại được. | New |
| R-04 | Minor | src/server/vendor/ProfileStore.luau (đã tự in cảnh báo có khoá hồ sơ) và code-summary.md > "Điều cần biết" mục 1 | BR5.1 đạt một phần: thư viện in mã người chơi ra nhật ký. Code-summary đã nói thẳng điều này. | Người duyệt quyết định chấp nhận nhật ký chỉ chủ game xem được, hoặc ghi lại làm điều kiện cho U6. | New |

### Validation Tool Results

| Tool | Result | Interpretation |
|---|---|---|
| `lune run tests ProfileRules Requests Strings` | 36 passed, 0 failed | Lệnh kiểm thử đã ghi của phần việc: qua. |
| `lune run tests` | 54 passed, 0 failed | Khớp với code-summary (54). |
| `lune run tools/coverage` | BeetleData 6/6, FrozenCopy 9/9, ProfileRules 50/50, Requests 52/52, Strings 57/57, Types 28/28; src/shared 100.0%, mức tối thiểu 80% | Đạt. Công cụ tính từng dòng theo `luau --coverage`, file không có bài thử vẫn tính là chưa phủ. |
| `stylua --check src tests tools` | Thoát với mã 0, không báo gì | Đạt. |
| `selene src tests tools` | 0 errors, 0 warnings, 0 parse errors | Đạt. |

Các chỗ tôi đã dò mà không thấy lỗi: cổng yêu cầu loại NaN, vô cực, bảng lồng, trường thừa, chuỗi quá 100 ký tự hoặc sai UTF-8, Instance (đều qua `type` và `utf8.len`); giới hạn chung chạy trước kiểm tra tên. Hàm C7 và C2 của U1 có đủ và đúng dạng trong contract-summary. Tên vật thể khớp C8, và file `.rbxl` có chuỗi `SpawnLocation`. Trường hợp người chơi rời, thời gian chờ tải 30 giây, Thử lại và kết quả tải đến muộn đều đi qua `Session` đúng như bài kiểm thử mô tả. Không thấy chỗ nào dùng bảng hồ sơ sau khi phiên đã đóng: `read` và `update` đều chặn bằng `Session.canEdit`.

### Summary

Không thấy lỗi nghiêm trọng hay lớn: mã dùng đúng các tín hiệu của ProfileStore như nguồn của nó định nghĩa, toàn bộ lệnh kiểm tra chạy qua, và phần phủ của `src/shared` đạt 100%. Còn bốn điểm nhỏ, trong đó hai điểm (tải bị huỷ rồi vào lại nhanh, đếm lỗi lưu theo khoá) nên xử lý trước khi U5 dựa vào `updateAndSave`, và phần kiểm chứng trên Studio thật vẫn là việc của chủ dự án.
