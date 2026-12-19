# Evidence

## Quyết định từ phỏng vấn

Chủ dự án tự trả lời Q1 và Q3. Q2, Q4 và Q5 do AI chọn theo lời dặn "bạn hãy tự chọn cái tốt và thích hợp nhất theo kế hoạch của tôi". Sau đó chủ dự án đã xác nhận toàn bộ bản tóm tắt ("Looks correct").

| Câu | Quyết định | Ai chọn |
|---|---|---|
| Q1 | Đưa thẳng vào `main`; kho GitHub riêng tư làm bản sao lưu; kiểm thử tự động chạy sau khi code đã vào `main` | Chủ dự án |
| Q2 | Làm lát cắt xuyên suốt trước, dùng chính phần việc 1 | AI chọn, chủ dự án xác nhận |
| Q3 | Mọi luật chơi có kiểm thử viết trước code; thử công cụ đo ở phần việc 1, đo được thì giữ 80% cho `src/shared/`, không đo được thì hỏi lại; server và giao diện kiểm tra trong Studio theo danh sách | Chủ dự án |
| Q4 | StyLua, selene và `--!strict`; không áp dụng cho thư viện chép vào | AI chọn, chủ dự án xác nhận |
| Q5 | Game thử nghiệm riêng tư tách dữ liệu; đăng bằng tay; chủ dự án quyết định phát hành sau danh sách kiểm tra và một lần tập khôi phục | AI chọn, chủ dự án xác nhận |

## Chi tiết chưa hỏi riêng chủ dự án

Các dòng dưới đây có trong `team-practices.md` nhưng không nằm trong câu hỏi hay bản tóm tắt đã xác nhận. Duyệt tài liệu là chấp nhận luôn các dòng này; muốn bỏ hoặc đổi dòng nào thì nói ở cổng duyệt.

| Mục | Chi tiết | Lý do |
|---|---|---|
| Way of Working | Chạy kiểm thử, định dạng và kiểm tra lỗi trên máy trước khi đưa code vào `main` | Đẩy thẳng thì kiểm thử trên GitHub chạy sau, nên cần một bước chặn lỗi trước |
| Way of Working | Đẩy `main` lên GitHub sau mỗi phần được duyệt | Giữ bản sao luôn gần với bản trên máy |
| Way of Working | Nhánh tạm của AI-DLC được gộp thành một commit (squash) | Giữ nguyên cách làm mặc định của AI-DLC |
| Way of Working | Không sửa trong Studio những script do Rojo quản lý | Rojo có thể ghi đè phần sửa trong Studio |
| Way of Working | `.rbxl` lưu thẳng trong Git dạng `binary`; mỗi lúc chỉ một nhánh được sửa; chuyển sang Git LFS khi vượt 50 MB | Git không trộn được file này; GitHub cảnh báo file trên 50 MiB, chặn file trên 100 MiB |
| Walking Skeleton | Lát cắt chỉ đạt khi chủ dự án tự xác nhận vào lại vẫn còn dữ liệu | Không có lệnh nào kiểm tra thay được |
| Testing Posture | Bài kiểm thử luật chơi không gọi thư viện `@lune/...` | Nếu gọi thì không chạy được trên công cụ đo |
| Testing Posture | Phải có kết quả thử công cụ đo rồi mới xin duyệt phần việc 1 | Để mức 80% không bị bỏ quên |
| Testing Posture | Hạt giống ngẫu nhiên cố định cho bài quay tỉ lệ | Để bài không lúc qua lúc hỏng |
| Deployment | Lập game thử nghiệm ngay ở phần việc 1 | Thử lưu dữ liệu thật cần một bản đã đăng ở chế độ riêng tư |
| Deployment | Game công khai tắt quyền API cho Studio và chỉ lập khi sắp phát hành | Tránh Studio ghi nhầm vào dữ liệu thật |
| Deployment | Mã vé và sản phẩm Robux chọn theo game đang chạy | Hai game có mã khác nhau |
| Deployment | Không dùng `rojo upload` | Bản dựng từ `src/` thiếu bản đồ và mô hình |
| Deployment | Sáu mục cụ thể trong danh sách kiểm tra trước khi phát hành | Ghép từ mục "Kiểm tra" và bảng phần việc của tài liệu thiết kế |
| Deployment | Tag Git `release-<số>` kèm số phiên bản Roblox | Biết bản đang chạy ứng với code nào |
| Deployment | Bước thử ngay sau khi đăng bản công khai | Đăng xong chưa có nghĩa là game chạy được |
| Deployment | Bốn bước xử lý khi bản mới bị lỗi | Có sẵn cách làm, không phải nghĩ lúc đang hỏng |
| Deployment | Chỉ thêm trường dữ liệu, không xoá và không đổi ý nghĩa trường cũ | Khôi phục bản cũ không đưa dữ liệu người chơi về như trước |
| Code Style | StyLua cấu hình mặc định với `syntax = "Luau"`; selene với `std = "roblox"` | Cấu hình ít nhất để chạy đúng với Roblox |
| Code Style | Quy ước đặt tên, đuôi `.luau`, xuống dòng LF | Khớp với tên file trong tài liệu thiết kế; tránh khác biệt giả giữa các máy |

## Đã xem những gì

Người dẫn (`aidlc-pipeline-deploy-agent`) làm một mình; không có agent hỗ trợ nên không có file đóng góp.

| Nguồn | Thấy gì |
|---|---|
| Git | Một nhánh `main`, một commit (`45e5b35`), không có kho từ xa. Chưa đủ lịch sử để suy ra thói quen làm việc |
| File ngoài khung AI-DLC | `.gitattributes`, `.gitignore`, `.mcp.json`, `docs/y-tuong-game.md`, `rokit.toml`. Chưa có `src/`, `tests/`, `place/`, `.github/`, `default.project.json` |
| `.mcp.json` | Chỉ có lệnh mở Studio MCP, không chứa khoá bí mật |
| `rokit.toml` | rojo 7.8.0 và lune 0.11.2; cả hai chạy được trên máy này. Chưa có StyLua và selene |
| `team.md` | Chưa có nội dung được xác nhận |
| `org.md` | Nguồn của các mặc định gợi ý, không phải sự thật về chủ dự án |
| `project.md`, `docs/y-tuong-game.md` | Các quyết định đã chốt và cách kiểm tra |
| `constraint-register.md`, `scope-document.md`, `raid-log.md`, `feasibility-assessment.md` | Một người làm, không có hạn chót, cả 6 phần đều bắt buộc, Rojo còn mới với chủ dự án |
| `.claude/scopes/aidlc-mvp.md`, `aidlc-state.md` | `skeleton: on`; có chạy giai đoạn `ci-pipeline`; toàn bộ phase Operation bị bỏ qua |

Dự án mới hoàn toàn (greenfield) nên không có tài liệu đầu vào từ bước Reverse Engineering (`code-structure`, `technology-stack`, `dependencies`, `code-quality-assessment`, `architecture`, `business-overview`).

## Chỗ khác với mặc định của org.md

| Mặc định | Đã chọn | Vì sao | Phương án không chọn |
|---|---|---|---|
| Đưa thay đổi vào `main` bằng pull request | Đẩy thẳng | Không có người duyệt thứ hai; cổng duyệt AI-DLC là bước xem lại | Mỗi phần việc một pull request |
| Viết code trước, kiểm thử sau | Luật chơi: kiểm thử trước. Phần còn lại: code trước, kiểm tra trong Studio | Kết quả đúng (16 cặp chiêu, tỉ lệ từng bậc) đã có trong tài liệu thiết kế | Viết kiểm thử sau cho mọi phần |
| 80% số dòng code | Mọi luật chơi có kiểm thử; 80% cho `src/shared/` nếu đo được | Công cụ đã ghim không đo được (xem bên dưới) | Giữ 80% cho toàn bộ code; hoặc bỏ hẳn 80% |
| CI chạy trước khi gộp | CI chạy sau khi đẩy | Đi cùng lựa chọn đẩy thẳng | Dùng pull request để CI chặn trước |
| Gộp là tự đăng lên staging | Đăng bằng tay từ Studio lên game thử nghiệm | Bản đồ nằm trong `.rbxl`, không dựng được từ `src/` | Tự động đăng `.rbxl` qua Open Cloud |
| Hai người ký duyệt bản production | Chủ dự án quyết định, kèm danh sách kiểm tra và tập khôi phục | Chỉ có một người | Một game duy nhất rồi cập nhật thẳng |
| Prettier, ESLint... | StyLua và selene | Công cụ mặc định không dành cho Luau | Chỉ StyLua |

Hai lựa chọn **yếu hơn** mặc định: CI chạy sau khi code đã vào `main` (Q1), và không có con số phần trăm cho `src/server/`, `src/client/` (Q3). Cả hai do chủ dự án tự chọn.

## Độ phủ dòng code: đo được hay không

- **Đã chạy thử trên máy này (ở bước nháp):** thư viện `@lune/luau` của lune 0.11.2 chỉ có `load` và `compile`; `debug` chỉ có `info` và `traceback`. `compile` nhận tuỳ chọn `coverageLevel` mà không báo lỗi, nhưng không thấy hàm nào để đọc số lần mỗi dòng được chạy. `lune --help` cũng không có lệnh đo độ phủ.
- **Kết luận:** chưa thấy cách nào đo độ phủ bằng riêng rojo và lune đã ghim.
- **Đọc trong mã nguồn, chưa chạy thử:** Luau CLI có cờ `--coverage`, ghi file `coverage.out` với các bản ghi kiểu lcov.
- **Chưa biết:** Luau CLI có cài được bằng Rokit không; bộ kiểm thử có chạy được trên cả Lune lẫn Luau CLI không. Đây là điều phần việc 1 phải thử.
- Code gọi API của Roblox không chạy ngoài Studio, nên con số nào đo được cũng chỉ nói về `src/shared/`.

## Căn cứ kỹ thuật

**Đã xác minh với tài liệu chính thức (2026-12-19, ở bước nháp)**

| Điều | Nguồn |
|---|---|
| Khôi phục phiên bản tạo một phiên bản mới nhưng không tự đăng; phải mở trong Studio, đăng, rồi khởi động lại server | [Version History](https://create.roblox.com/docs/projects/version-history.md) |
| Studio dùng chung kho dữ liệu với game thật; Roblox khuyên bật quyền API trên một bản thử nghiệm riêng | [Data stores](https://create.roblox.com/docs/cloud-services/data-stores.md) |
| Open Cloud đăng được `.rbxl`, nhưng không cập nhật `PartOperation`, `SurfaceAppearance`, `EditableMesh`, `EditableImage`, `BaseWrap` | [Place publishing](https://create.roblox.com/docs/cloud/guides/usage-place-publishing) |
| Danh sách loại file Rojo nhận có `.rbxm`, `.rbxmx`, không có `.rbxl` | [Rojo sync details](https://rojo.space/docs/v7/sync-details/) |
| Rojo hỗ trợ `.luau` từ bản 7.2.0 | [Rojo changelog](https://raw.githubusercontent.com/rojo-rbx/rojo/master/CHANGELOG.md) |
| GitHub cảnh báo file trên 50 MiB và chặn file trên 100 MiB | [GitHub large files](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github) |
| StyLua hỗ trợ Luau, có `--check` và `.styluaignore`; bản mới nhất 2.7.0 | [StyLua](https://github.com/JohnnyMorganz/StyLua) |
| selene có thư viện chuẩn `roblox`, cần mạng để tạo lần đầu nhưng ghim lại được; bản mới nhất 0.33.0 | [selene: Roblox](https://kampfkarren.github.io/selene/roblox.html) |
| Luau CLI có `--coverage` | [Repl.cpp](https://github.com/luau-lang/luau/blob/master/CLI/src/Repl.cpp), [Coverage.cpp](https://github.com/luau-lang/luau/blob/master/CLI/src/Coverage.cpp) |

**Suy ra hoặc dựa trên hiểu biết chung, chưa xác minh**

- Khôi phục phiên bản không đưa dữ liệu người chơi về trạng thái cũ. Trang Version History không nói gì về điều này; cách làm đã chọn giả định trường hợp an toàn hơn.
- Vé vĩnh viễn và sản phẩm Robux thuộc về từng game, nên hai game có mã khác nhau.
- `rojo upload` sẽ thay bản đồ bằng bản chỉ có code. Suy ra từ danh sách loại file ở trên, chưa thử.
- StyLua và selene cài được bằng Rokit. Trang của Rokit chỉ nói có lệnh `rokit add`; chưa thử vì bước này không được cài gì.
- selene hiểu hết cú pháp Luau và bỏ qua được thư mục `vendor/`.
- File `.rbxl` đủ nhỏ để lưu thẳng trong Git. Phụ thuộc việc mô hình tạo trong Studio được lưu thành tài nguyên trên Roblox hay nằm trong file; xem lại sau khi thử mô hình đầu tiên.

## Chưa chắc chắn và chỗ cần để ý

- **Kho GitHub và hai game Roblox chưa tồn tại.** Tạo chúng cần tài khoản và sự đồng ý của chủ dự án. Cho tới khi có kho GitHub, lịch sử code vẫn chỉ nằm trên một máy và chưa có kiểm thử tự động sau khi đẩy. Thiếu game thử nghiệm thì phần việc 1 chưa thử được lưu dữ liệu thật.
- **ProfileStore chưa có trong kho.** `constraint-register.md`, `raid-log.md` và `feasibility-assessment.md` ghi là đã vendor, `project.md` cũng ghi nó nằm ở `src/server/vendor/`, nhưng thư mục này chưa tồn tại. Phải chép vào ở phần việc 1.
- **Công cụ đã ghim không chứng minh được bước thoát ra, vào lại.** rojo và lune không tự vào game, thoát rồi vào lại được. Lệnh kiểm tra dùng ở cuối lát cắt vì vậy chỉ chứng minh phần logic; phần dữ liệu cần chủ dự án tự xác nhận.
- **Việc phát hành không thuộc giai đoạn nào.** Scope `mvp` bỏ qua phase Operation, trong khi bản đầu tiên là bản công khai có thu tiền. Mục Deployment trong `team-practices.md` là nơi duy nhất ghi quy trình này, nên Delivery Planning cần xếp việc phát hành vào kế hoạch.
- **Công cụ vẫn in mức mặc định của scope.** Khi tới bước viết code, bản hợp đồng kiểm thử của AI-DLC luôn ghi "80% line-coverage floor" và "CI before merge" cho scope `mvp`. Khi đó đọc kèm mục Testing Posture và Way of Working để áp dụng đúng phạm vi chủ dự án đã chọn.
- **Cấu hình GitHub Actions thuộc giai đoạn `ci-pipeline`,** nằm sau khi viết code và kiểm thử. Trước đó, bước chạy trên máy là lớp kiểm tra duy nhất.
- **Một phần việc có thể thành nhiều Unit.** Tài liệu thiết kế nói mỗi phần một commit, còn AI-DLC tạo một commit cho mỗi Unit. Units Generation cần giữ mỗi phần là một Unit, hoặc chủ dự án chấp nhận nhiều commit cho một phần.
- **Nhánh tích hợp.** `project.md` có nội dung ở mục "Way of Working" nhưng không có dòng `Integration branch`. Công cụ có thể yêu cầu đọc và ghi nhận điều này trước khi dùng giá trị trong `team.md`.
- **Quy tắc về mô hình bọ đã được viết lại cho rõ.** Bản nháp có thể hiểu thành phải duyệt xong tất cả rồi mới làm tiếp. Bản hiện tại theo `project.md` và tài liệu thiết kế: làm thử một con, duyệt xong mới làm 11 con còn lại, và con nào cũng phải được duyệt.
- **Một số quy tắc trùng ý với mục khác của `project.md`** (server quyết định, ProfileStore, không cược, duyệt mô hình). `discovered-rules.md` nhắc lại vì hai mục "Mandated" và "Forbidden" đang trống; chủ dự án có thể bỏ nếu thấy thừa.
