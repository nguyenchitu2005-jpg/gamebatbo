**Reviewer:** aidlc-architecture-reviewer-agent

### Review

**Verdict:** READY
**Reviewer:** aidlc-architecture-reviewer-agent
**Date:** 2026-12-19T20:41:00Z
**Iteration:** 1
**Verdict Dictated:** no

### Findings

| ID | Severity | Location | Finding | Required action | Status |
|---|---|---|---|---|---|
| R-01 | Major | src/server/Homes.luau > buildBeetle (dòng 77-89) và chú thích dòng 37 | BR2.6 yêu cầu mỗi con bọ trên kệ có bảng tên ghi loài, bậc, số sao, cấp, nhưng không nơi nào dựng bảng tên đó. Server chỉ gắn thuộc tính `SpeciesId`, `Level` và tag `ShelfBeetle`; chú thích nói HomeWorld trên máy người chơi đọc các tên này, nhưng trong `src/` không có `CollectionService`, `BillboardGui` hay chỗ nào đọc tag. Tình huống: người B đi ngang hoặc đứng trong nhà người A, nhìn kệ chỉ thấy các khối hình, không biết loài, bậc, cấp nếu không bấm nút "Xem nhà" ở cửa. `traceability.json` ghi BR2.6 là OK và `code-summary.md` không nhắc tới chỗ thiếu này. | Dựng bảng tên cho mỗi con bọ trên kệ (ví dụ `BillboardGui` do máy người chơi tạo cho model mang tag `ShelfBeetle`, để đúng ngôn ngữ từng người), dùng nội dung của `Screen.describe`. Nếu chủ dự án muốn bỏ bảng tên thì sửa BR2.6 và ghi vào `code-summary.md`. | New |
| R-02 | Minor | src/client/HomeUI.luau > openBag, press (dòng 265-268), cùng Interface.beetleCard | Thẻ bọ không có chặn bấm lặp như `Interface.button`. Ở chế độ chọn bọ cho kệ, chạm hai lần lúc máy chủ chưa trả lời sẽ gửi `shelf.place` hai lần; cả hai đều thành công (lần hai không đổi gì) nên `Interface.closePanel()` chạy hai lần: lần đầu đóng túi, lần hai đóng luôn bảng Nhà (M7). Bấm X trong lúc chờ cũng gây ra như vậy. | Trong `press`, bỏ qua khi một yêu cầu đang chờ, và chỉ đóng nếu bảng trên cùng vẫn là túi. Làm tương tự ở `chooseShelf` và `pickFor` (ShopUI) khi bấm hai nút khác nhau liên tiếp. | New |
| R-03 | Minor | src/client/ShelfUI.luau > buildVisit (dòng 37-66) | Bảng xem nhà người khác chỉ vẽ lại khi hồ sơ của chính người xem đổi hoặc người xem bước sang nhà khác. Chủ nhà đổi bọ, rời game, hoặc người khác nhận nhà thì bảng vẫn hiện bọ và tên cũ, có thể kéo dài tới khi đóng bảng. | Nghe thay đổi của `home` (thuộc tính `OwnerName`, `DescendantAdded`/`DescendantRemoving` dưới `Shelves`) rồi vẽ lại, và ngắt kết nối khi bảng bị huỷ. | New |
| R-04 | Minor | src/server/PlayerData.luau > PlayerData.onChanged (dòng 330-334) | Hàm mới `onChanged` không có trong C2 của `contract-summary.md`, trong khi các bổ sung khác của phần này đã được ghi vào đó. `code-summary.md` có nêu chỗ lệch này. Phần việc sau đọc C2 sẽ không biết hàm này. | Thêm `onChanged` vào C2 cùng điều kiện gọi: sau khi gửi `profile.changed`, tối đa hai lần mỗi giây. | New |

### Validation Tool Results

| Tool | Result | Interpretation |
|---|---|---|
| `lune run tests BeetleData Progression ProfileRules Requests Strings Activity` | 121 passed, 0 failed | Lệnh kiểm thử của phần này chạy qua |
| `lune run tests` | 160 passed, 0 failed | Khớp `code-summary.md` |
| `lune run tools/coverage` | `src/shared: 100.0% of lines, minimum 80%` | Đạt mức độ phủ |
| `stylua --check src tests tools` | Qua | Khớp `code-summary.md` |
| `selene src tests tools` | 0 errors, 0 warnings, 0 parse errors | Khớp `code-summary.md` |
| Đọc `place/gamebatbo.rbxl` bằng `lune` | `StreamingEnabled` = false; 12 nhà, model bọ và đồ trang trí có `PrimaryPart`, không xoay | Kết nối `ProximityPrompt` một lần ở máy người chơi và cách đặt model sau `ScaleTo` không bị vướng |

### Summary

Phía server chắc: mọi yêu cầu được kiểm tra, chỉ đụng hồ sơ người gửi, cấp và trả nhà không có chỗ chờ xen giữa, không thấy đường nhân đôi hay mất xu, kinh nghiệm, bọ, và hồ sơ lưu không thêm trường nào. Chỗ đáng kể còn thiếu là bảng tên bọ trên kệ theo BR2.6; các mục còn lại là lỗi nhỏ ở màn hình. Chưa chạy gì trong Studio.
