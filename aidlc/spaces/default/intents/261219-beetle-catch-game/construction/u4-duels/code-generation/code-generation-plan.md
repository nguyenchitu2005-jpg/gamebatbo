# Code Generation Plan: u4-duels

## Summary

- Builds: mời đấu, chọn bọ, trận đấu theo lượt với bốn chiêu, hai bọ đưa về cùng cấp, thưởng xu và kinh nghiệm, giới hạn 3 trận có thưởng mỗi giờ
- Touches: `src/shared`, `src/server`, `src/client`, `tests`, `place/gamebatbo.rbxl`
- Tests: thêm khoảng 45 bài kiểm thử luật chạy bằng Lune, gồm đủ 16 cặp chiêu và nhiều trận mô phỏng, và một danh sách thử hai người trong Studio

## Căn cứ

Theo `functional-spec.md`, `rules.md`, `entities.md` của phần này và C1 tới C4, C6, C7 trong `contract-summary.md`. Luật trong `src/shared` viết kiểm thử trước; server và giao diện viết code trước rồi thử trong Studio. Không thêm trường nào vào hồ sơ đã lưu.

## Các bước

- [x] **Step 1: Chạy được kiểm thử của phần này.** Xác nhận `lune run tests Battle BeetleData Progression ProfileRules Requests Strings` chạy được trước bài kiểm thử đầu tiên. (US4.3)
- [x] **Step 2: Kiểm thử rồi viết chỉ số và con số trận đấu.** Thêm vào `tests/BeetleData.spec.luau`, rồi `src/shared/BeetleData.luau`: chỉ số 12 loài, sát thương, mức thưởng, các mốc thời gian. (US4.2, US4.5, BR2.4, BR5.1)
- [x] **Step 3: Kiểm thử rồi viết luật trận đấu.** `tests/Battle.spec.luau`, rồi `src/shared/Battle.luau`: đưa về cùng cấp (giữ mức chênh 10% ở mọi cấp), 16 cặp chiêu, sức, các bước của trận và thời gian. (US4.2, US4.3, US4.4, BR2.2, BR2.3, BR3.1, BR3.2, BR3.3, BR3.4, BR3.5, BR3.6, BR4.1, BR4.2)
- [x] **Step 4: Kiểm thử rồi viết thưởng và giới hạn.** `duelReward`, `rewardsLeft` trong `src/shared/Progression.luau`; `applyDuelReward` trong `src/shared/ProfileRules.luau`. (US4.5, BR5.1, BR5.2, BR5.3, BR5.4)
- [x] **Step 5: Kiểm thử rồi thêm yêu cầu và chữ.** Các yêu cầu `duel.*` ở C3 trong `src/shared/Requests.luau`; chữ của M9 tới M13 ở hai ngôn ngữ trong `src/shared/Strings.luau`. (US4.1, US7.1, BR1.5, BR3.3)
- [x] **Step 6: Server.** `src/server/Duels.luau`: lời mời, chọn bọ, lượt, kết thúc, trao thưởng, rời trận (thưởng người ở lại sau 2 giây), server đóng, đấu lại; nối vào `src/server/Main.server.luau`. (US4.1, US4.2, US4.3, US4.4, US4.5, US7.1, BR1.1, BR1.2, BR1.3, BR1.4, BR1.6, BR2.1, BR4.3, BR4.4)
- [x] **Step 7: Màn hình.** `src/client/DuelUI.luau`: M9 tới M13, mục mời trong `[=]`, gợi ý mời khi tới gần, ẩn HUD. (US4.1, US4.3, US4.4, US4.5, BR6.1, BR6.2)
- [x] **Step 8: Khoá các bảng khác trong trận.** Một cờ chung trong `src/client/Screen.luau`, để túi và nhà không mở được khi đang đấu. (US4.2, BR6.3)
- [x] **Step 9: Chép code vào file bản đồ.** `lune run tools/syncPlace`. (US4.3)
- [x] **Step 10: Kiểm tra trên máy.** Chạy kiểm thử, độ phủ, định dạng, tìm lỗi và dựng thử; sửa tới khi qua hết. (US4.3)
- [ ] **Step 11: Thử trong Studio.** Nếu kết nối được với Studio thì chạy danh sách thử hai người; không thì ghi rõ là chưa thử. (US4.1, US4.4)

## Không làm ở đây

- Không làm câu "Trận trước đã bị huỷ" khi vào lại (một dòng ở M13 của bản thiết kế màn hình): trận chỉ nằm trong bộ nhớ nên lần vào lại không biết có trận trước hay không, và làm được thì phải thêm trường vào hồ sơ.
- Không làm tiếng kêu đếm giờ và làm đẹp trận đấu: thuộc U6.
- Lần chơi thử hai người của chủ dự án không chặn U5; vẫn phải có trước khi U6 làm đẹp.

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
