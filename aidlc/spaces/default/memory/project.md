# Project-Level Rules

> Project-specific specialisation and corrections. Loaded after `org.md` and
> `team.md` as strict-additive guidance.
> Populated by practices-discovery and the self-learning loop.
>
> Use sparingly: most teams don't need a project layer. Reach for it
> only when this specific project needs stable, durable guidance beyond the
> team practice (for example, package-specific release checks or an additional
> regression suite for a legacy component).

## Way of Working

- All generated documents and question files for this project are written in Vietnamese (tiếng Việt). Code, identifiers, and file/folder names stay in English.
- AI-DLC is the primary workflow for this project: ideation, requirements, planning, design and approval gates run through AI-DLC's own stages, not through other coding skills/plugins. Other installed coding skills (e.g. the `superpowers` plugin) may be used only inside a Code Generation stage for implementation sub-tasks such as writing tests, debugging, or a pre-completion verification pass — never to redo planning or approval gates AI-DLC already owns, to avoid two systems asking overlapping questions or producing conflicting plans.

## Walking Skeleton

<!-- Project-specific specialisation. Example: -->
<!-- The walking skeleton must exercise the legacy service adapter as well -->
<!-- as the new service boundary. -->

## Testing Posture

<!-- Project-specific specialisation. -->

## Guard Policy

<!-- Project-specific. Mode: strict, relaxed, or off. Strict here holds for every intent, whatever one person asks in chat; relaxed or off here applies to every intent whose policy came from its scope, unless the person sets another; changing this line changes it. A section under the retired Change Control heading, written by an earlier release, is still read. -->

## Deployment

<!-- Project-specific specialisation. -->

## Code Style

<!-- Project-specific specialisation. -->

## Tech Stack

- Roblox experience, Luau. Source lives in `src/` and syncs to Studio via Rojo (`default.project.json`); the place file is `place/gamebatbo.rbxl`. Toolchain pinned via Rokit (`rokit.toml`): rojo 7.8.0, lune 0.11.2.
- Player data persistence: ProfileStore (vendored under `src/server/vendor/`).
- Pure game logic (catch odds, battle resolution, progression) lives in `src/shared/` so it is testable outside Roblox via Lune (`tests/`, run with `lune run tests`).
- Server is authoritative for spawns, catch resolution, battle outcomes, currency and purchases; clients only send intents.

## Decided

<!-- Decisions made in earlier stages that should not be re-asked. -->
<!-- Format: DECIDED: [decision] (Stage [slug], [date]) -->
- DECIDED: Full game design is fixed in `docs/y-tuong-game.md` (catch mechanic, 5 rarity tiers with stated odds, per-player private beetle spawns, 12 houses/display shelves, turn-based duel rules with level-equalization and no wagering, the four Robux products). Stages should read that file and ask only about what it leaves open, not re-litigate it. (pre-workflow, 2026-12-19)
- DECIDED: 3D beetle models are generated with Roblox Studio's built-in model-generation tool via the Studio MCP connection, reviewed one-by-one by the human before the remaining species are made. (pre-workflow, 2026-12-19)
- DECIDED: PvP duels never wager a beetle or any permanent item; only currency/XP rewards differ by win/loss, per Roblox's gambling policy. (pre-workflow, 2026-12-19)

## Scope Overrides

<!-- Custom scope rules for this project. -->

## Forbidden

<!-- Populated by practices-discovery affirmation gate. -->
<!-- Format: - NEVER [behavior] (affirmed [date]) -->
<!-- Example: - NEVER throw exceptions across service layer boundaries (affirmed 2026-05-17) -->

- NEVER cho cược bọ hoặc bất kỳ vật phẩm vĩnh viễn nào trong trận đấu giữa người chơi; thắng và thua chỉ khác nhau ở lượng xu và kinh nghiệm. (affirmed 2026-12-19)

## Mandated

<!-- Populated by practices-discovery affirmation gate. -->
<!-- Format: - ALWAYS [behavior] (affirmed [date]) -->
<!-- Example: - ALWAYS use Result<T,E> for fallible operations in service layer (affirmed 2026-05-17) -->

- ALWAYS để server quyết định bọ nào xuất hiện, bắt trúng hay không, kết quả trận, xu và giao dịch; máy người chơi chỉ gửi ý định, còn server kiểm tra khoảng cách, tốc độ gửi, quyền sở hữu và tự tính vị trí thanh canh giờ. (affirmed 2026-12-19)

- ALWAYS lưu dữ liệu người chơi bằng ProfileStore. (affirmed 2026-12-19)

- ALWAYS ghi hoá đơn Robux vào hồ sơ người chơi trước khi xác nhận, để một hoá đơn xử lý hai lần chỉ cộng một lần. (affirmed 2026-12-19)

- ALWAYS hiện bảng tỉ lệ của Mật may mắn trước khi mua và khi đang dùng. (affirmed 2026-12-19)

- ALWAYS ẩn Mật may mắn nếu `ArePaidRandomItemsRestricted` là true hoặc không kiểm tra được. (affirmed 2026-12-19)

- ALWAYS commit một lần và lưu lại file `.rbxl` khi một phần việc được duyệt. (affirmed 2026-12-19)

- ALWAYS để chủ dự án duyệt từng mô hình bọ một; con đầu tiên phải được duyệt rồi mới làm các loài còn lại. (affirmed 2026-12-19)

- ALWAYS dùng hình tạm cho phần bắt bọ và phần đấu bọ; chỉ làm đẹp sau khi chủ dự án chơi thử và thấy vui. (affirmed 2026-12-19)

## Corrections

<!-- Project-specific corrections from human feedback. -->
<!-- Format: NEVER/ALWAYS [behavior] (learned [date]) -->
