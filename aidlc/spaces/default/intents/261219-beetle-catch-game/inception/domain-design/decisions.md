# Architecture Decisions

Các quyết định lớn phía sau `components.md`, dựa trên `requirements.md`, `stories.md` và `team-practices.md`. Trạng thái của mọi mục là Proposed cho tới khi chủ dự án duyệt giai đoạn này.

## ADR-001: Tách luật chơi khỏi phần phụ thuộc Roblox

- **Context** — NFR9 đòi mọi luật chơi có kiểm thử Lune, mà code gọi dịch vụ Roblox không chạy ngoài Studio. Thiết kế đã đặt sẵn `src/shared` cho luật thuần.
- **Decision** — Spawn, Battle, Progression, ProfileRules và Strings không gọi dịch vụ Roblox nào. Thời gian và nguồn ngẫu nhiên được truyền vào. Code server chỉ nối các luật này với Roblox.
- **Consequences**
  - Được: kiểm thử nhanh, cố định được hạt giống, client và server dùng chung một công thức.
  - Mất: phải truyền thêm tham số; phần nối với Roblox vẫn phải thử bằng tay trong Studio.
  - Bảo mật: client có trong tay công thức, nhưng server không tin kết quả client tính.
- **Alternatives Rejected**
  - Viết luật ngay trong code server: ít file hơn nhưng không kiểm thử được ngoài Studio.
  - Giả lập dịch vụ Roblox trong Lune: tốn công giữ bản giả lập đúng với bản thật.

## ADR-002: ProfileRules giữ luật, PlayerData là cửa duy nhất

- **Context** — Bốn phần của game cùng sửa xu và bọ. Sai sót ở đây là mất bọ, nhân đôi xu hoặc cộng trùng hoá đơn (FR1.3, FR4.5, FR8.7).
- **Decision** — ProfileRules định nghĩa hình dạng hồ sơ và mọi thao tác hợp lệ. Chỉ PlayerData giữ hồ sơ đang mở và gọi ProfileRules. Các phần khác chỉ gọi PlayerData.
- **Consequences**
  - Được: các điều luôn đúng được kiểm thử ở một chỗ; thêm trường dữ liệu mới chỉ sửa một nơi.
  - Mất: PlayerData có nhiều phần phụ thuộc vào, nên đổi giao diện của nó ảnh hưởng rộng.
  - Bảo mật: không có đường nào sửa xu mà không qua kiểm tra.
- **Alternatives Rejected**
  - Mỗi phần tự sửa dữ liệu của mình: nhanh lúc đầu, nhưng không ai đảm bảo một con bọ chỉ ở một nơi.
  - Đặt luật trong PlayerData: đúng cấu trúc cũ, nhưng kéo luật hoá đơn ra khỏi tầm kiểm thử Lune.

## ADR-003: Bọ hoang nằm trên server, hình chỉ dựng ở máy của chủ

- **Context** — FR2.2 đòi không ai thấy hay bắt được bọ của người khác. Vật thể đặt trong thế giới chung của Roblox thì mọi người đều thấy.
- **Decision** — Forest chỉ giữ dữ liệu bọ hoang trong bộ nhớ server và gửi cho đúng chủ của nó. CatchUI dựng hình trên máy người đó.
- **Consequences**
  - Được: riêng tư thật sự; server không phải đồng bộ hình cho 12 người, có lợi cho NFR1 và NFR2.
  - Mất: người khác thấy bạn vung vợt vào khoảng trống.
  - Bảo mật: người gian lận chỉ thấy bọ của chính mình; kết quả vẫn do server chấm.
- **Alternatives Rejected**
  - Đặt bọ trong thế giới chung rồi ẩn ở máy người khác: máy đã bị sửa vẫn thấy hết.
  - Bọ chung cho cả server: thiết kế đã loại vì không thể hiện đúng tỉ lệ khi có mật.

## ADR-004: Một cổng duy nhất cho mọi yêu cầu từ máy người chơi

- **Context** — NFR3 và NFR4 đòi chặn yêu cầu giả và gửi dồn dập ở mọi phần của game.
- **Decision** — Network giữ quy ước dùng chung cho hai phía. Mọi yêu cầu tới server đi qua Gateway, phần chỉ có trên server. Loại yêu cầu chưa đăng ký, sai kiểu dữ liệu hoặc vượt tốc độ bị bỏ ngay. Phần xử lý vẫn tự kiểm tra quyền sở hữu, khoảng cách và trạng thái.
- **Consequences**
  - Được: không phần nào quên giới hạn tốc độ; có một chỗ để xem yêu cầu bất thường.
  - Mất: lỗi trong Gateway ảnh hưởng cả game, nên phải thử kỹ từ phần việc 1.
  - Bảo mật: hai lớp, kiểu và tốc độ ở cổng, quyền và luật ở phần xử lý.
- **Alternatives Rejected**
  - Gộp cổng và quy ước vào một file dùng chung: máy người chơi không đọc được phần ghi lỗi trên server nên sẽ hỏng.
  - Mỗi phần tự tạo đường truyền và tự kiểm tra: dễ sót một chỗ.
  - Dùng thư viện mạng ngoài: thêm phụ thuộc cho việc chỉ cần một file.

## ADR-005: Vạch canh giờ tính từ thời điểm bắt đầu, server là người chấm

- **Context** — Người chơi phải thấy vạch chạy mượt, nhưng server phải tự tính vị trí vạch. Giữa hai bên có độ trễ mạng.
- **Decision** — Server chọn lúc bắt đầu và gửi đi. Hai bên dùng cùng công thức trong Spawn để biết vạch ở đâu. Khi người chơi bấm, server tính vị trí theo giờ của mình, có bù độ trễ trong một giới hạn cố định do server đo.
- **Consequences**
  - Được: hình chạy mượt mà không phải gửi vị trí liên tục; không tin vị trí do client báo.
  - Mất: bù quá ít thì mạng chậm bị thiệt, bù quá nhiều thì có kẽ hở. Giới hạn bù phải chốt và thử ở phần việc 2.
  - Bảo mật: thời điểm bấm do client tự khai không được dùng làm căn cứ chấm.
- **Alternatives Rejected**
  - Client báo trúng hay trượt: gian lận dễ dàng, trái quy tắc bắt buộc của dự án.
  - Server gửi vị trí vạch liên tục: giật trên mạng chậm và tốn đường truyền.

## ADR-006: Trận đấu chỉ nằm trong bộ nhớ server

- **Context** — Trận dài nhất khoảng hai phút rưỡi. Giả định A4 nói server tắt thì huỷ trận.
- **Decision** — Duels giữ lời mời và trận trong bộ nhớ; các bước và mốc thời gian của trận là luật thuần ở Battle. PlayerData giữ trạng thái "đang đấu" để khoá bọ và để cửa hàng từ chối; trạng thái được nhả ở mọi cách kết thúc, chậm nhất 30 giây sau trận. Hồ sơ chỉ thay đổi một lần khi trận kết thúc, mỗi bên một lần. Trận có thưởng được ghi vào hồ sơ của cả hai.
- **Consequences**
  - Được: server tắt giữa trận thì không có gì phải dọn; không tốn lượt lưu theo từng lượt đấu.
  - Mất: hai hồ sơ được ghi riêng, nên có lúc chỉ một bên được lưu. Quy tắc "một bên ghi đủ 3 là không thưởng" ở FR7.2 giữ giới hạn vẫn an toàn.
  - Bảo mật: chiêu đã chốt nằm ở server và không gửi đi trước khi lượt kết thúc.
- **Alternatives Rejected**
  - Lưu trạng thái trận để đấu tiếp sau khi vào lại: phức tạp, trong khi luật đã nói thoát là thua.
  - Dùng một nơi lưu chung giữa các server cho giới hạn thưởng: thêm một chỗ có thể hỏng.

## ADR-007: Chỉ xác nhận hoá đơn sau khi đã lưu

- **Context** — FR8.7 và quy tắc bắt buộc: ghi hoá đơn vào hồ sơ trước khi xác nhận với Roblox. Đây là chỗ liên quan tiền thật.
- **Decision** — Shop nhờ PlayerData áp dụng hoá đơn, chờ lưu xong, rồi mới xác nhận. Hoá đơn đã có trong hồ sơ thì chỉ xác nhận lại, không cộng thêm. Hồ sơ chưa mở hoặc lưu lỗi thì không xác nhận. Không mở thanh toán khi đã có món mua một lần hoặc đang có giao dịch chưa xong của cùng món. Phần việc 1 phải kiểm chứng ProfileStore lưu ngay và báo lúc lưu xong; không đạt thì xem lại quyết định này.
- **Consequences**
  - Được: mất kết nối hay server tắt ở bất kỳ lúc nào cũng không mất tiền và không cộng trùng.
  - Mất: người chơi có thể chờ thêm một chút mới thấy món hàng; hồ sơ phải giữ danh sách hoá đơn gần đây.
  - Tuân thủ: mật chỉ mở thanh toán khi PolicyService trả lời là không bị hạn chế; không trả lời được coi như bị hạn chế.
- **Alternatives Rejected**
  - Xác nhận ngay rồi lưu sau: nhanh hơn nhưng mất món hàng nếu server tắt đúng lúc đó.
  - Lưu hoá đơn ở một nơi riêng: hai nơi có thể lệch nhau.

## ADR-008: Bảng chữ nằm trong code

- **Context** — FR9.2 đòi hai ngôn ngữ và kiểm thử báo khi thiếu câu.
- **Decision** — Strings giữ bảng khoá với bản tiếng Việt và tiếng Anh trong `src/shared`. Mọi màn hình lấy chữ qua khoá.
- **Consequences**
  - Được: có lịch sử Git, kiểm thử được bằng Lune, sửa chữ không cần mở Studio.
  - Mất: sửa một câu phải đăng lại game; thêm ngôn ngữ thứ ba phải thêm một cột.
  - Bảo mật: không ảnh hưởng.
- **Alternatives Rejected**
  - Công cụ dịch có sẵn của Roblox: tự nhận thêm ngôn ngữ, nhưng bảng chữ nằm ngoài Git và không kiểm thử được bằng Lune.
  - Viết thẳng chữ trong từng màn hình: phải sửa lại toàn bộ khi thêm ngôn ngữ.
