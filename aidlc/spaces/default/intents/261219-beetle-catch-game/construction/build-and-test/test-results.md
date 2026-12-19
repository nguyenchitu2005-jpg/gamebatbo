# Test Results

Chạy ngày 2026-12-20 trên commit `2454407`, theo `code-generation-plan.md`, `unit-test-instructions.md` và `code-summary.md` của sáu phần.

## Dựng

| Lệnh | Mã thoát |
|---|---|
| `rojo sourcemap default.project.json` | 0 |
| `rojo build default.project.json` | 0 |

## Kiểm thử

| Lệnh | Kết quả | Mã thoát |
|---|---|---|
| `lune run tests` (bao trùm mọi bộ kiểm thử của sáu phần) | 213 đạt, 0 hỏng, 0 bỏ qua | 0 |
| `lune run tools/coverage` | `src/shared` 100% số dòng | 0 |
| `stylua --check src tests tools` | Qua | 0 |
| `selene src tests tools` | 0 lỗi, 0 cảnh báo | 0 |

Độ phủ theo file: Battle 147/147, BeetleData 71/71, FrozenCopy 9/9, ProfileRules 258/258, Progression 55/55, Requests 79/79, Spawn 88/88, Strings 290/290, Types 28/28.

## Kiểm tra trong Studio

**Chưa chạy.** Không có Studio nào kết nối (`list_roblox_studios` trả về danh sách rỗng). Chưa có bằng chứng nào cho thấy server hay màn hình chạy đúng trên Roblox trong đợt này.

## Target Verification Matrix

| Target ID | Actual | Evidence | Owning Stage | Verdict |
|---|---|---|---|---|
| T1 | 100% | `lune run tools/coverage`, mã thoát 0 | build-and-test | Met |
| T2 | 213 đạt, 0 hỏng | `lune run tests`, mã thoát 0 | build-and-test | Met |
| T3 | stylua và selene sạch | Hai lệnh trên, mã thoát 0 | build-and-test | Met |
| T4 | CI chưa lập | Kế hoạch có CI Pipeline ở bước sau | ci-pipeline | N/A |
| T5 | Chưa chạy | Không có Studio kết nối | build-and-test | Unverified |

## Kết luận

**Chưa đạt:** T5 ở trạng thái `Unverified`. Đã thử kết nối Studio hai lần, không được. Lỗi không nằm ở code được sinh ra, nên không có việc sửa code nào giải quyết được: cần chủ dự án mở Studio và chơi thử.

## Quyết định của chủ dự án

Ngày 2026-12-20, chủ dự án chọn chấp nhận chưa đạt T5: chưa thử trong Studio. Việc thử vẫn còn nợ và chưa được phát hành.
