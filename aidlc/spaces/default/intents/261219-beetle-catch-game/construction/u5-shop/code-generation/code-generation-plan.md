# Code Generation Plan: u5-shop

## Summary

- Builds: cửa hàng Robux (thêm chỗ, x2 kinh nghiệm, Mật may mắn, đồ đẹp), bảng tỉ lệ 12 loài, cấp hàng đúng một lần
- Touches: `src/shared`, `src/server`, `src/client`, `tests`, `place/gamebatbo.rbxl`
- Tests: thêm khoảng 20 bài kiểm thử luật chạy bằng Lune (hoá đơn gửi hai lần, cộng dồn mật, vé) và một danh sách mua thử trong Studio; không tạo món hay đặt giá trên Roblox

## Căn cứ

Theo `functional-spec.md`, `rules.md`, `entities.md` của phần này và C1 tới C3, C5, C6, C9 trong `contract-summary.md`. Luật trong `src/shared` viết kiểm thử trước; server và giao diện viết code trước rồi thử trong Studio. Không thêm trường nào vào hồ sơ đã lưu. Cách gọi thanh toán của Roblox phải đối chiếu với tài liệu hiện hành trước khi viết.

## Các bước

- [x] **Step 1: Chạy được kiểm thử của phần này.** Xác nhận `lune run tests BeetleData Progression ProfileRules Requests Strings` chạy được. (US5.4)
- [x] **Step 2: Kiểm thử rồi viết danh sách món.** 7 món, mã hàng theo game để trống, 4 món đồ đẹp trong `src/shared/BeetleData.luau`. (US5.1, US5.5, BR1.2)
- [x] **Step 3: Kiểm thử rồi viết luật cấp hàng.** `applyReceipt`, `grantPass`, `useLuck` trong `ProfileRules`; `addLuck` trong `Progression`; tỉ lệ theo loài trong `Spawn`. (US5.2, US5.3, US5.4, BR2.2, BR3.3, BR4.1, BR4.2, BR4.4, BR5.1, BR5.2)
- [x] **Step 4: Kiểm thử rồi thêm yêu cầu và chữ.** `shop.status`, `shop.buy` trong `Requests`; chữ của M14, M15, M17 ở hai ngôn ngữ. (US5.1, US5.3, BR1.3, BR6.1)
- [x] **Step 5: Server.** `src/server/Shop.luau`: mở mua, hoá đơn (chờ hồ sơ mở xong), vé, chính sách vật phẩm ngẫu nhiên, trạng thái chờ, cây vợt cầm tay; nhịp trừ mật trong `PlayerData`; nối vào `Main`. (US5.1, US5.3, US5.4, BR1.1, BR2.1, BR3.1, BR3.2, BR4.3)
- [x] **Step 6: Màn hình.** M14, M15, món Robux trong M17, nút cửa hàng và đồng hồ mật, nhãn x2 ở M5. (US5.3, BR4.4, BR6.2)
- [x] **Step 7: File bản đồ.** 2 hình đồ trang trí tạm rồi `lune run tools/syncPlace`. (US5.5)
- [x] **Step 8: Kiểm tra trên máy.** Kiểm thử, độ phủ, định dạng, tìm lỗi, dựng thử; sửa tới khi qua hết. (US5.4)
- [ ] **Step 9: Thử trong Studio.** Nếu có Studio kết nối; mua thật chỉ thử được khi đã có mã hàng. (US5.4)

## Không làm ở đây

- Không tạo món, không đặt giá, không đăng game: việc của chủ dự án, hỏi riêng.
- Không làm đẹp cửa hàng và đồ trang trí: thuộc U6.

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
