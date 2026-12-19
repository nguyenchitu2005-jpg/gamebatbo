# Code Generation Plan: u6-polish

## Summary

- Builds: sáu gợi ý người mới, ghi các bước đầu của người chơi, mười tiếng và nút bật tắt tiếng
- Touches: `src/shared`, `src/server`, `src/client`, `tests`, `place/gamebatbo.rbxl`
- Tests: thêm khoảng 8 bài kiểm thử luật chạy bằng Lune và một danh sách thử trong Studio

## Căn cứ

Theo `functional-spec.md`, `rules.md`, `frontend-components.md` của phần này và `contract-summary.md`. Luật trong `src/shared` viết kiểm thử trước; server và giao diện viết code trước rồi thử trong Studio. Không thêm trường nào vào hồ sơ đã lưu.

## Các bước

- [x] **Step 1: Chạy được kiểm thử của phần này.** Xác nhận `lune run tests BeetleData ProfileRules Requests Strings` chạy được. (US6.1)
- [x] **Step 2: Kiểm thử rồi viết luật.** `hintKeys` trong `BeetleData`; `markHint`, `markStep` trong `ProfileRules`; `hint.seen` trong `Requests` có kiểm giá trị khoá; chữ của gợi ý và nút tiếng. (US6.1, US6.6, BR1.1, BR1.2, BR2.1)
- [x] **Step 3: Server.** Nhận `hint.seen`; ghi năm bước đầu, gồm lúc trận bắt đầu. (US6.1, US6.6, BR1.2, BR2.1)
- [x] **Step 4: Màn hình.** `Hints`, `Sounds`, mục tiếng trong `[=]`, gọi ở đúng chỗ. (US6.1, US6.4, BR1.1, BR3.1)
- [x] **Step 5: File bản đồ.** `lune run tools/syncPlace`. (US6.4)
- [x] **Step 6: Kiểm tra trên máy.** Kiểm thử, độ phủ, định dạng, tìm lỗi, dựng thử; sửa tới khi qua hết. (US6.1)
- [ ] **Step 7: Thử trong Studio.** Nếu có Studio kết nối; không thì ghi rõ là chưa thử. (US6.4)

## Để lại, chưa làm ở đây

- 12 mô hình bọ và việc làm đẹp: chờ chủ dự án chơi thử phần bắt và đấu rồi nói "đạt".
- Đo trên điện thoại và xem mọi màn hình ở hai ngôn ngữ: cần điện thoại và Studio.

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
