# Team-Level Rules

> This team's affirmed practices and corrections. Loaded after `org.md` as
> strict-additive guidance.
> Populated by the practices-discovery affirmation gate. Edit at the gate,
> not directly.

## Way of Working

- **Integration branch**: main
- **Changes reach main**: by direct push
- Làm việc trên một nhánh `main` duy nhất. Nhánh tạm mà AI-DLC tạo ra được gộp thành một commit (squash) rồi đưa vào `main`.
- Bước xem lại là cổng duyệt của AI-DLC. Mỗi phần việc được duyệt thì commit một lần và lưu lại file `.rbxl`.
- Trước khi đưa code vào `main`, chạy trên máy `lune run tests`, kiểm tra định dạng và kiểm tra lỗi; cả ba phải qua.
- Bản sao lưu là một kho GitHub riêng tư, cần lập mới. Việc tạo kho cần tài khoản và sự đồng ý của chủ dự án. Khi đã có kho, đẩy `main` lên sau mỗi phần được duyệt, và kiểm thử tự động chạy lại trên GitHub sau mỗi lần đẩy.
- File trong `src/` là bản gốc của code. Không sửa trong Studio những script do Rojo quản lý.
- `place/gamebatbo.rbxl` lưu thẳng trong Git, khai báo là `binary` trong `.gitattributes`. Tại một thời điểm chỉ một nhánh được sửa file này, vì Git không trộn được hai bản. Chuyển sang Git LFS khi file vượt 50 MB.

## Walking Skeleton

- Làm một lát cắt mỏng chạy xuyên suốt trước. Lát cắt này chính là phần việc 1 (khung dự án và lưu dữ liệu), gồm:
  - Rojo đồng bộ code từ `src/` vào Studio.
  - Một nút thử: máy người chơi gửi ý định, server gọi một hàm trong `src/shared/` để quyết định rồi cộng một giá trị thử.
  - Giá trị đó được lưu bằng ProfileStore; thoát ra, vào lại vẫn còn.
  - Một bài kiểm thử Lune cho chính hàm trong `src/shared/` đó.
- Lát cắt đạt khi đủ hai điều: `lune run tests` chạy qua, và chủ dự án tự xác nhận trong game rằng thoát ra, vào lại vẫn còn dữ liệu. Riêng lệnh kiểm thử không chứng minh được điều thứ hai.

## Testing Posture

- **Methodology**: custom
- **Ordering**: Với luật chơi trong `src/shared/`, viết kiểm thử từ tài liệu thiết kế trước rồi mới viết code; với `src/server/` và `src/client/`, viết code trước rồi kiểm tra trong Studio theo danh sách trước khi xin duyệt phần việc.
- **Methodology evidence**: Kết quả đúng của luật chơi đã có sẵn trong tài liệu thiết kế nên viết được kiểm thử trước; code phụ thuộc Roblox không chạy được ngoài Studio.
- **Bắt buộc ngay từ đầu:** mọi luật chơi trong `docs/y-tuong-game.md` đều có kiểm thử Lune chạy qua, tối thiểu là toàn bộ dòng "Logic" ở mục "Kiểm tra" của tài liệu đó. Luật chơi viết thành logic thuần trong `src/shared/` để kiểm thử được.
- **Việc phải làm trong phần việc 1:** chạy thử công cụ đo độ phủ của Luau (`luau --coverage`) trên chính bộ kiểm thử của dự án. Để thử được, bài kiểm thử luật chơi không gọi thư viện `@lune/...`. Phải có kết quả thử rồi mới xin duyệt phần việc 1.
- **Nếu đo được:** từ đó trở đi, ít nhất 80% số dòng trong `src/shared/` phải được kiểm thử chạy qua, tính trên toàn bộ bộ kiểm thử. Mức này cộng thêm vào yêu cầu về luật chơi ở trên, không thay thế nó.
- **Nếu không đo được:** dừng lại, báo lý do và để chủ dự án quyết. Không tự bỏ, hạ hay đổi mức 80%; cho tới khi có câu trả lời thì ghi là chưa đo được, không ghi là đã đạt.
- `src/server/` và `src/client/` không có mức phần trăm. Danh sách kiểm tra trong Studio gồm: chơi thử qua MCP sau mỗi phần, trận đấu hai người chơi, gửi yêu cầu gian lận và xác nhận server từ chối, lưu dữ liệu thật trên bản riêng tư.
- Bài kiểm thử quay tỉ lệ số lượng lớn dùng hạt giống ngẫu nhiên cố định, để không lúc qua lúc hỏng.

## Guard Policy

<!-- Affirmed by the team. Mode: strict, relaxed, or off. Strict here holds for every intent, whatever one person asks in chat; relaxed or off here applies to every intent whose policy came from its scope, unless project.md or the person sets another; changing this line changes it. A section under the retired Change Control heading, written by an earlier release, is still read. -->

## Deployment

- Có hai game Roblox, cả hai cần lập mới. Việc tạo chúng cần tài khoản và sự đồng ý của chủ dự án.
  - **Game thử nghiệm:** riêng tư, dữ liệu tách khỏi game công khai, bật quyền API cho Studio. Cần có ngay ở phần việc 1 để thử lưu dữ liệu thật.
  - **Game công khai:** tắt quyền API cho Studio. Chỉ lập khi sắp phát hành.
- Mã của vé vĩnh viễn và sản phẩm Robux được chọn theo game đang chạy, vì hai game có mã khác nhau.
- Đăng bằng tay từ Studio lên game thử nghiệm sau mỗi phần được duyệt. Không dùng `rojo upload`, vì bản Rojo dựng từ `src/` không chứa bản đồ và mô hình trong `.rbxl`.
- Chủ dự án là người quyết định phát hành công khai, sau khi qua hết danh sách: kiểm thử Lune, trận hai người, mua thử đủ 4 món, yêu cầu gian lận bị từ chối, bảng tỉ lệ hiện đúng, chạy trên điện thoại.
- Phải tập khôi phục bản cũ một lần trên game thử nghiệm trước lần phát hành công khai đầu tiên.
- Mỗi bản công khai gắn một tag Git `release-<số>`, ghi kèm số phiên bản của Roblox.
- Ngay sau khi đăng bản công khai, thử: vào game, bắt một con bọ, mở cửa hàng, thoát, vào lại còn dữ liệu. Qua bước này mới coi là phát hành xong.
- Khi bản mới bị lỗi:
  1. Nếu đang làm hỏng dữ liệu hoặc thu tiền sai, chuyển game về riêng tư trước.
  2. Khôi phục phiên bản trước trong Version History.
  3. Mở bản đó trong Studio, đăng lại, rồi khởi động lại server. Chỉ khôi phục thôi thì chưa có hiệu lực với người chơi.
  4. Chạy lại bước thử sau khi đăng, rồi đưa `main` và file `.rbxl` về khớp với bản đang chạy.
- Khôi phục phiên bản không được coi là đưa dữ liệu người chơi về trạng thái cũ. Vì vậy mỗi bản chỉ thêm trường dữ liệu mới, không xoá và không đổi ý nghĩa trường cũ, để bản trước vẫn đọc được.

## Code Style

- Định dạng code bằng StyLua, giữ cấu hình mặc định và đặt `syntax = "Luau"`.
- Kiểm tra lỗi bằng selene với `std = "roblox"`.
- Cả hai được ghim phiên bản trong `rokit.toml` như rojo và lune. Chưa qua thì chưa đưa code vào `main`.
- Mỗi file do dự án viết bắt đầu bằng `--!strict`.
- Không áp dụng các quy định trên cho thư viện chép vào ở `src/server/vendor/`.
- Đặt tên: `PascalCase` cho file module, `camelCase` cho biến và hàm, `UPPER_SNAKE_CASE` cho hằng số. Đuôi file là `.luau`, xuống dòng bằng LF và khai báo trong `.gitattributes`.
- Các con số cân bằng game nằm chung trong một file dữ liệu, không rải trong code.
- Code, tên định danh, tên file và thư mục dùng tiếng Anh; tài liệu dùng tiếng Việt.
## Forbidden

<!-- Team-specific forbidden patterns -->

## Mandated

<!-- Team-specific mandates -->

## Corrections

<!-- Self-learning loop appends here. -->
