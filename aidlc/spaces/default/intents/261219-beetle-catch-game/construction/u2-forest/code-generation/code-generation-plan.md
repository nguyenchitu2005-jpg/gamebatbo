# Code Generation Plan: u2-forest

## Summary

- Builds: khu rừng với bọ riêng từng người, rón rén, thanh canh giờ, bắt bọ vào túi và màn hình xem túi, tất cả bằng hình tạm
- Touches: `src/shared`, `src/server`, `src/client`, `tests`, `tools`, `place/gamebatbo.rbxl`
- Tests: thêm khoảng 30 bài kiểm thử luật chạy bằng Lune, gồm quay 1.000.000 lần với hạt giống cố định, và một danh sách thử tay trong Studio

## Căn cứ

Theo `functional-spec.md`, `rules.md`, `entities.md` của phần này và C1 tới C5, C7, C8 trong `contract-summary.md`. Luật trong `src/shared` viết kiểm thử trước; server và giao diện viết code trước rồi thử trong Studio. Không thêm trường nào vào hồ sơ đã lưu.

## Các bước

- [x] **Step 1: Gỡ đồ thử của U1.** Bỏ yêu cầu `test.add`, nút thử, chữ `test.add` và bảng mẫu phím P; giữ `addCoins`. (US2.4)
- [x] **Step 2: Chạy được kiểm thử của phần này.** Xác nhận `lune run tests Spawn BeetleData ProfileRules Requests Strings` chạy được trước bài kiểm thử đầu tiên. (US2.1)
- [x] **Step 3: Kiểm thử rồi viết danh mục.** `tests/BeetleData.spec.luau`, rồi thêm vào `src/shared/BeetleData.luau`: 5 bậc, 12 loài, 4 vợt, con số bắt bọ. (US2.1, BR1.1, BR3.3)
- [x] **Step 4: Kiểm thử rồi viết luật bắt bọ.** `tests/Spawn.spec.luau`, rồi `src/shared/Spawn.luau`: `weights`, `oddsTable`, `rollSpecies`, `nextAlert`, `barPosition`, `hitZone`, `isHit`. (US2.1, US2.2, US2.3, BR1.2, BR2.1, BR2.2, BR2.3, BR3.2, BR3.3, BR3.4, BR3.6)
- [x] **Step 5: Kiểm thử rồi viết túi.** Thêm bài vào `tests/ProfileRules.spec.luau`, rồi `addBeetle` và cách đếm chỗ trong `src/shared/ProfileRules.luau`. (US2.4, BR4.1, BR4.2)
- [x] **Step 6: Kiểm thử rồi thêm yêu cầu và chữ.** `catch.swing` trong `src/shared/Requests.luau`; chữ của M1 tới M4, tên bậc, loài, vợt ở hai ngôn ngữ trong `src/shared/Strings.luau`. (US2.3, US7.1, BR3.5)
- [x] **Step 7: Server.** `src/server/Forest.luau`: tạo và dọn bọ hoang, đo vị trí và tốc độ, cảnh giác, thanh canh giờ, chấm vung vợt, báo lỗi rõ khi thiếu vật thể trong bản đồ; nối vào `src/server/Main.server.luau`. (US2.1, US2.2, US2.3, US7.1, BR1.3, BR1.4, BR1.5, BR2.4, BR2.5, BR3.1, BR3.4, BR3.5, BR3.6, BR4.3)
- [x] **Step 8: Màn hình bắt bọ.** `src/client/CatchUI.luau`: dựng bọ của riêng mình, M2, M3, bấm bằng nút, chuột, phím cách, tay cầm. (US2.2, US2.3, BR5.1, BR5.2)
- [x] **Step 9: Rón rén, túi và chỉ đường.** `src/client/Sneak.luau`, `src/client/HomeUI.luau` (chỉ phần xem túi của M4), `src/client/ForestArrow.luau`; thêm `rarityTag` và `beetleCard` vào `src/client/Interface.luau`. (US2.2, US2.4, BR2.6, BR5.2, BR5.3)
- [x] **Step 10: Bản đồ.** Thêm rừng, 40 chỗ bọ xuất hiện, cửa rừng và 12 hình tạm vào `place/gamebatbo.rbxl`. (US2.1, US6.3)
- [x] **Step 11: Công cụ chép code vào file bản đồ.** `tools/syncPlace.luau`, để file `.rbxl` mở lên là chơi được với code mới nhất mà không cần nối Rojo. (US2.1)
- [x] **Step 12: Kiểm tra trên máy.** Chạy kiểm thử, độ phủ, định dạng, tìm lỗi và dựng thử; sửa tới khi qua hết. (US2.1)
- [ ] **Step 13: Thử trong Studio.** Nếu kết nối được với Studio thì chạy danh sách thử tay; không thì ghi rõ là chưa thử. (US2.2, US2.3, US7.1)

## Không làm ở đây

- Không làm mô hình bọ thật, âm thanh và gợi ý cho người mới: thuộc U6.
- Không có nút [Về nhà], kệ, cho ăn, thả bọ, mua vợt: thuộc U3. Vì vậy túi đầy 30 con thì chưa có cách lấy lại chỗ cho tới U3.
- Lần chơi thử của chủ dự án không chặn U3 tới U5, vì chủ dự án đã chọn làm tự động; vẫn phải có trước khi làm mô hình thật ở U6.

## Testing Contract

```json
{
  "version": 1,
  "methodology": "custom",
  "source": "team",
  "ordering": "Với luật chơi trong `src/shared/`, viết kiểm thử từ tài liệu thiết kế trước rồi mới viết code; với `src/server/` và `src/client/`, viết code trước rồi kiểm tra trong Studio theo danh sách trước khi xin duyệt phần việc.",
  "scope": "mvp",
  "test_strategy": "standard",
  "project_type": "greenfield",
  "applicable_notes": [
    {
      "layer": "org",
      "text": "We treat tests as a first-class deliverable in every Bolt. The specific\nmethodology (TDD, BDD, ATDD, or classic test-after) is affirmed at\npractices-discovery and recorded in `team.md` under this heading with explicit\n`Methodology` and `Ordering` fields; Code Generation resolves those fields\nindependently from coverage, tooling, and scope notes.\n\nWhen no posture has been affirmed, our default per scope is:\n- **Methodology**: test-after\n- **Ordering**: implement each applicable testable layer, then write and run\n  that layer's tests.\n- `mvp`, `enterprise`, `feature`, `infra` add an 80% line-coverage\n  floor and CI execution before merge.\n- `bugfix`, `security-patch` add a targeted regression for the specific\n  bug/vulnerability and require the existing suite to remain green.\n- `express` uses the Minimal strategy: requirement-driven unit tests (one per\n  requirement, with a happy-path floor per component); existing tests remain\n  green.\n- `poc`, `refactor`, `workshop`, `classic` add no extra new-test floor and require the\n  existing suite to remain green.\n\nThe active `Test Strategy` still applies in every scope and determines test\nvolume/types. Scope floors are additive; they never reduce or replace the\nselected strategy.\n\nBuild and Test verifies defined coverage floors and affirmed quality targets;\nthey may not be weakened to make a step pass.\n\nAffirm a stricter posture in `team.md` if the team commits to one."
    },
    {
      "layer": "team",
      "text": "- **Methodology**: custom\n- **Ordering**: Với luật chơi trong `src/shared/`, viết kiểm thử từ tài liệu thiết kế trước rồi mới viết code; với `src/server/` và `src/client/`, viết code trước rồi kiểm tra trong Studio theo danh sách trước khi xin duyệt phần việc.\n- **Methodology evidence**: Kết quả đúng của luật chơi đã có sẵn trong tài liệu thiết kế nên viết được kiểm thử trước; code phụ thuộc Roblox không chạy được ngoài Studio.\n- **Bắt buộc ngay từ đầu:** mọi luật chơi trong `docs/y-tuong-game.md` đều có kiểm thử Lune chạy qua, tối thiểu là toàn bộ dòng \"Logic\" ở mục \"Kiểm tra\" của tài liệu đó. Luật chơi viết thành logic thuần trong `src/shared/` để kiểm thử được.\n- **Việc phải làm trong phần việc 1:** chạy thử công cụ đo độ phủ của Luau (`luau --coverage`) trên chính bộ kiểm thử của dự án. Để thử được, bài kiểm thử luật chơi không gọi thư viện `@lune/...`. Phải có kết quả thử rồi mới xin duyệt phần việc 1.\n- **Nếu đo được:** từ đó trở đi, ít nhất 80% số dòng trong `src/shared/` phải được kiểm thử chạy qua, tính trên toàn bộ bộ kiểm thử. Mức này cộng thêm vào yêu cầu về luật chơi ở trên, không thay thế nó.\n- **Nếu không đo được:** dừng lại, báo lý do và để chủ dự án quyết. Không tự bỏ, hạ hay đổi mức 80%; cho tới khi có câu trả lời thì ghi là chưa đo được, không ghi là đã đạt.\n- `src/server/` và `src/client/` không có mức phần trăm. Danh sách kiểm tra trong Studio gồm: chơi thử qua MCP sau mỗi phần, trận đấu hai người chơi, gửi yêu cầu gian lận và xác nhận server từ chối, lưu dữ liệu thật trên bản riêng tư.\n- Bài kiểm thử quay tỉ lệ số lượng lớn dùng hạt giống ngẫu nhiên cố định, để không lúc qua lúc hỏng."
    }
  ],
  "obligations": {
    "strategy": "standard",
    "strategy_volume": [
      "Five to eight tests per component.",
      "Unit tests plus integration tests for key boundaries.",
      "Add E2E, performance, or security tests when requirements demand them."
    ],
    "scope_floor": [
      "Meet an 80% line-coverage floor.",
      "Run the selected tests in CI before merge."
    ],
    "combination_rule": "Apply every selected-strategy obligation and every scope-floor obligation; neither replaces the other, and a targeted scope regression may add the narrowest necessary test type beyond the strategy default."
  },
  "plan_profile": {
    "methodology": "custom",
    "runner_step": "Bootstrap the minimal test runner/configuration and record the exact unit-scoped command.",
    "runner_ready_before_first_test": true,
    "testable_layers": [
      "Data model / database behavior",
      "Repository / data access",
      "Business logic",
      "API / endpoint",
      "Frontend behavior"
    ],
    "steps": [
      "Project structure and production configuration skeleton.",
      "Bootstrap the minimal test runner/configuration and record the exact unit-scoped command.",
      "Custom ordering - Với luật chơi trong `src/shared/`, viết kiểm thử từ tài liệu thiết kế trước rồi mới viết code; với `src/server/` và `src/client/`, viết code trước rồi kiểm tra trong Studio theo danh sách trước khi xin duyệt phần việc.",
      "Implementation and tests - preserve that exact ordering; do not convert it to layer-local TDD.",
      "Environment/build configuration.",
      "Documentation and traceability."
    ]
  },
  "input_sha256": "sha256:c397bd97a8d1d6892958a93a75e5519256e3839cdea688f8b43de36809efec3f",
  "contract_sha256": "sha256:332fb8402f1595f9e7244cda5c6fae08fe331b1d7210945cb5b00d4cea94b1ca"
}
```
