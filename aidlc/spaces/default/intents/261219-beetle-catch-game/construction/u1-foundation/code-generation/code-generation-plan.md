# Code Generation Plan: u1-foundation

## Summary

- Builds: khung dự án, lưu dữ liệu bằng ProfileStore, cổng nhận yêu cầu, chữ hai ngôn ngữ, giao diện nền và một nút thử cộng xu
- Touches: `src/shared`, `src/server`, `src/client`, `tests`, `tools`, `place/gamebatbo.rbxl`, `default.project.json`, `rokit.toml`, `.gitattributes`
- Tests: khoảng 35 bài kiểm thử luật chạy bằng Lune, đo độ phủ từ 80%, và một danh sách thử tay trong Studio

## Căn cứ

Theo `functional-spec.md`, `rules.md`, `entities.md` của phần này và C1, C2, C3, C7, C8 trong `contract-summary.md`. Luật trong `src/shared` viết kiểm thử trước; server và giao diện viết code trước rồi thử trong Studio.

## Các bước

- [x] **Step 1: Khung dự án.** `default.project.json` nối `src/shared`, `src/server`, `src/client` vào đúng chỗ trong Roblox; `stylua.toml`, `selene.toml`; thêm StyLua 2.7.0, selene 0.33.0 và Luau 0.751 vào `rokit.toml`; thêm vào `.gitattributes` quy tắc LF cho `.luau` và `binary` cho `.rbxl`. (US1.3)
- [x] **Step 2: Chỗ chạy kiểm thử.** `tests/init.luau` chạy bằng `lune run tests`, kết thúc với mã lỗi khi có bài hỏng và in tên bài; các bài không gọi thư viện `@lune/...`. (US1.3, BR7.1)
- [x] **Step 3: Kiểm thử rồi viết luật hồ sơ.** `tests/ProfileRules.spec.luau`, rồi `src/shared/Types.luau`, `src/shared/BeetleData.luau` (sức chứa và vợt gỗ) và `src/shared/ProfileRules.luau`: `newProfile`, `upgrade`, `toClient`, `addCoins`, `spendCoins`. Hồ sơ có đúng các trường của PlayerProfile trong `entities.md`. (US1.1, BR1.3, BR2.1, BR2.2, BR2.3)
- [x] **Step 4: Kiểm thử rồi viết luật yêu cầu.** `tests/Requests.spec.luau`, rồi `src/shared/Requests.luau`: danh sách yêu cầu, kiểm tra kiểu, đếm tốc độ theo từng người và từng loại. (US7.1, BR3.1, BR3.2, BR3.3)
- [x] **Step 5: Kiểm thử rồi viết chữ.** `tests/Strings.spec.luau`, rồi `src/shared/Strings.luau`: bảng chữ, chọn ngôn ngữ, điền giá trị, đủ câu cho mọi mã lý do. (US6.2, BR4.1, BR4.2)
- [x] **Step 6: Đo độ phủ.** `tools/coverage.luau` chạy cùng bộ kiểm thử bằng Luau, tính trên mọi file của `src/shared`, hỏng khi dưới 80%. (US1.3, BR7.2)
- [x] **Step 7: Thư viện lưu.** Chép ProfileStore vào `src/server/vendor/ProfileStore.luau` từ kho gốc của tác giả, bản commit `45c9847`, kèm giấy phép và ghi chú nguồn. (US1.1)
- [x] **Step 8: Server.** `src/server/Telemetry.luau`, `Gateway.luau`, `PlayerData.luau`, `Main.server.luau`: vòng đời hồ sơ, lưu ngay và chờ lưu xong, thử lại khi tải lỗi, việc khi rời game, gửi hồ sơ tối đa 2 lần mỗi giây, xử lý `profile.get`, `profile.retry`, `test.add`. Lần tải quá hạn bị huỷ và nhả khoá; việc khi rời game vẫn sửa được hồ sơ. (US1.1, US1.2, US7.1, BR1.1, BR1.2, BR1.4, BR1.5, BR1.6, BR1.7, BR3.4, BR5.1, BR6.1)
- [x] **Step 9: Máy người chơi.** `src/client/Network.luau`, `Interface.luau`, `Main.client.luau`: HUD với ô xu, bảng nổi, khung hỏi lại, nút, thanh, "Đang tải", M16 và nút thử. (US1.2, BR8.1, BR8.2)
- [x] **Step 10: File bản đồ.** Dựng `place/gamebatbo.rbxl` ban đầu có nền và chỗ đứng. (US1.1)
- [x] **Step 11: Kiểm tra trên máy.** Chạy kiểm thử, độ phủ, định dạng, tìm lỗi và dựng thử file game; sửa tới khi qua hết. (US1.3)
- [ ] **Step 12: Thử trong Studio.** Nếu Studio đang mở và kết nối được: bấm nút thử, gửi yêu cầu sai và dồn dập, giả lập lỗi tải. Không kết nối được thì ghi rõ là chưa thử. (US1.1, US1.2, US7.1)

## Không làm ở đây

- Không tạo game trên Roblox, không tạo kho GitHub, không commit. Các việc này chờ chủ dự án.
- Việc lưu thật chỉ chứng minh được trong game thử nghiệm do chủ dự án tạo.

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
