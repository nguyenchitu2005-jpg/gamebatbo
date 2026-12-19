# Requirements

Dựa trên `intent-statement.md`, `scope-document.md`, `team-practices.md`, thiết kế đã chốt trong `docs/y-tuong-game.md` và các câu trả lời ở `requirements-analysis-questions.md`.

**Cách đọc cột Nguồn:**
- **TK** là `docs/y-tuong-game.md`.
- **Q1** đến **Q7** là câu trả lời ở giai đoạn này.
- **PT-Q4** và **PT-Q5** là câu trả lời ở giai đoạn phác thảo giao diện.
- **CLV** là `team-practices.md`.
- **Đề xuất** là điểm tôi thêm vào để yêu cầu kiểm tra được; bạn có thể đổi.

Mọi con số cân bằng game là giá trị khởi điểm, nằm chung trong một file dữ liệu.

## Intent analysis

Mục tiêu là phát hành công khai một game Roblox mà người chơi phổ thông muốn quay lại: bắt bọ, nuôi và khoe bộ sưu tập, rồi đem đi đấu. Doanh thu đến từ bốn món Robux không làm ai thắng nhờ trả tiền.

- **Loại yêu cầu:** sản phẩm mới, nhiều thành phần, một người làm.
- **Độ rõ:** luật chơi đã chốt gần hết; phần còn thiếu chủ yếu là luật ở các tình huống hiếm và con số cân bằng.
- **Đo thành công:** tỉ lệ quay lại ngày hôm sau, theo dõi xu hướng, chưa đặt ngưỡng.

## Functional requirements

Tất cả đều bắt buộc cho bản phát hành đầu tiên, theo `scope-document.md`.

### FR1: Dữ liệu người chơi

| ID | Yêu cầu | Đạt khi | Nguồn |
|---|---|---|---|
| FR1.1 | Lưu bọ, cấp, xu, kệ, đồ trang trí, món đã mua và thời gian mật còn lại | Thoát ra, vào lại thì mọi mục còn nguyên | TK |
| FR1.2 | Không cho chơi khi chưa tải được dữ liệu | Giả lập lỗi tải: người chơi thấy thông báo, không bắt, đấu hay mua được, và dữ liệu cũ không bị ghi đè | Đề xuất |
| FR1.3 | Mỗi lúc chỉ một server được sửa dữ liệu của một người | Vào server thứ hai ngay sau khi rời server đầu: không mất và không nhân đôi bọ, xu | TK |

### FR2: Bắt bọ

| ID | Yêu cầu | Đạt khi | Nguồn |
|---|---|---|---|
| FR2.1 | Có 12 loài chia 5 bậc: 4 Thường, 3 Khá, 2 Hiếm, 2 Cực hiếm, 1 Huyền thoại | Kiểm thử đếm đúng số loài từng bậc | TK |
| FR2.2 | Mỗi người có bọ riêng | Hai người đứng cạnh nhau: không ai thấy hoặc bắt được bọ của người kia | TK |
| FR2.3 | Bậc xuất hiện theo tỉ lệ gốc 60, 25, 10, 4, 1%; khi dùng mật thì nhân đôi trọng số từ bậc Hiếm trở lên | Tổng bằng 100%; quay 1.000.000 lần với hạt giống cố định, mỗi bậc lệch không quá 0,2 điểm phần trăm | TK |
| FR2.4 | Đi nhanh hoặc lại quá gần làm thanh cảnh giác tăng; đầy thanh thì bọ bay mất | Chạy tới thì bọ bay; đi chậm thì tới gần được; màn hình nói lý do khi bọ bay | TK |
| FR2.5 | Tới đủ gần thì bấm đúng lúc để bắt; bậc càng hiếm, vùng trúng càng hẹp | Bấm trong vùng thì bắt được, ngoài vùng thì trượt; độ rộng vùng giảm dần qua cả 5 bậc | TK |
| FR2.6 | Hiện tên bậc và số sao trước khi vung vợt | Cả 5 bậc hiện đúng tên và sao khi tới gần | Q3, PT-Q4 |
| FR2.7 | Bọ bắt được vào túi; túi đầy thì không bắt được. Bọ trên kệ không tính vào số chỗ của túi | Ở 29/30 bắt được; ở 30/30 bị chặn và báo trước khi vung vợt; túi 30/30 mà đưa một con lên kệ thì còn 29/30 và bắt tiếp được | TK; cách tính chỗ là Đề xuất |

### FR3: Nhà và trưng bày

| ID | Yêu cầu | Đạt khi | Nguồn |
|---|---|---|---|
| FR3.1 | Vào game được cấp một nhà trống trong 12 nhà; rời game thì nhà được trả lại | 12 người vào cùng server có 12 nhà khác nhau; một người rời, người mới nhận được nhà đó | TK |
| FR3.2 | Mặc định có 6 kệ; đặt, đổi và cất bọ được. Mỗi con bọ ở đúng một nơi: trong túi hoặc trên một kệ | Một con bọ không thể nằm trên hai kệ; cất bọ khi túi đầy bị chặn và có thông báo; có tối đa 36 con, hoặc 92 con khi có vé thêm chỗ | TK; cách tính chỗ là Đề xuất |
| FR3.3 | Người khác ghé nhà và xem được bộ sưu tập | Người ghé thấy đúng bọ, bậc, cấp; không thấy nút chỉnh sửa và server từ chối mọi yêu cầu sửa của họ | TK |
| FR3.4 | Bọ trên kệ sinh xu khi chủ đang online | Xu tăng khi online; thoát một giờ rồi vào lại thì không có xu của giờ đó | TK |
| FR3.5 | Đặt được đồ trang trí mua bằng xu hoặc Robux vào 8 chỗ cố định trong nhà | Đồ đã đặt còn đúng chỗ sau khi vào lại; một món không ở hai chỗ; cất đi không làm mất món | TK; 8 chỗ cố định là Đề xuất |

### FR4: Túi, nuôi và xu

| ID | Yêu cầu | Đạt khi | Nguồn |
|---|---|---|---|
| FR4.1 | Túi mặc định 30 chỗ, hiện tên, bậc và cấp từng con | Hiện đúng khi có 0, 1 và 30 con; túi trống có lời chỉ đường vào rừng | TK |
| FR4.2 | Mua thức ăn bằng xu và cho bọ ăn để nhận kinh nghiệm | Trước khi bấm thấy giá và kinh nghiệm nhận được; thiếu xu thì nút tắt và ghi số xu còn thiếu; không cho ăn được con đang đấu | TK; khoá khi đang đấu là Đề xuất, để cấp không đổi giữa trận |
| FR4.3 | Đủ kinh nghiệm thì lên cấp và to ra | Kiểm thử đúng mốc, ngay dưới mốc, nhảy nhiều cấp một lần và ở cấp tối đa | TK |
| FR4.4 | Thả bọ để nhận ít xu, có hỏi lại | Hộp hỏi nêu tên, bậc, cấp; không thả được con trên kệ hoặc đang đấu | Q4 |
| FR4.5 | Xu dùng mua thức ăn, vợt và đồ trang trí cơ bản | Xu không bao giờ âm; bấm mua hai lần liên tiếp chỉ trừ đúng số món nhận được | TK |
| FR4.6 | Ai cũng có sẵn một vợt gỗ miễn phí với vùng trúng gốc. Có 3 loại vợt mua bằng xu, mua một lần, mỗi lúc dùng một cái; vợt tốt hơn làm vùng trúng rộng hơn, tối đa thêm 15% | Kiểm thử độ rộng vùng trúng cho từng loại vợt ở cả 5 bậc: vẫn giảm dần theo bậc, không vượt 115% mức gốc; tỉ lệ bậc ở FR2.3 không đổi với mọi loại vợt | TK có vợt mua bằng xu; số loại và tác dụng là Đề xuất |

### FR5: Mời đấu

| ID | Yêu cầu | Đạt khi | Nguồn |
|---|---|---|---|
| FR5.1 | Mời một người chơi khác trong cùng server | Người mời thấy trạng thái đang chờ và huỷ được; người được mời thấy tên người mời | TK |
| FR5.2 | Lời mời hết hạn sau 15 giây | Hết hạn, từ chối, rời server hoặc đang bận: người mời nhận đúng lý do | Q6 |
| FR5.3 | Mỗi bên chọn 1 bọ của mình, ở trong túi hoặc trên kệ; bọ trên kệ vẫn ở trên kệ trong lúc đấu. Hai bên chọn cùng lúc trong 20 giây | Không chọn được bọ của người khác; người chỉ có bọ trên kệ vẫn đấu được; người không có bọ thì nút Vào đấu tắt; quá 20 giây mà có bên chưa chọn thì huỷ trận, không ai thua | TK; chọn bọ trên kệ và hạn 20 giây là Đề xuất |
| FR5.4 | Mỗi người chỉ ở trong một trận tại một thời điểm | Đang đấu thì không nhận hay gửi được lời mời | Đề xuất |

### FR6: Trận đấu

Gọi D là sát thương đủ của một đòn.

| ID | Yêu cầu | Đạt khi | Nguồn |
|---|---|---|---|
| FR6.1 | Mỗi lượt 8 giây, hai bên chọn cùng lúc; hết giờ tính là Thủ | Không chọn thì lượt tính Thủ; không bên nào biết chiêu của bên kia trước khi lượt kết thúc | TK |
| FR6.2 | Húc thắng Kẹp, Kẹp thắng Thủ, Thủ thắng Húc: bên thắng gây D và không mất máu. Húc gặp Húc, Kẹp gặp Kẹp: mỗi bên nhận nửa D. Thủ gặp Thủ: không ai mất máu. Hất gặp Húc hoặc Kẹp: Hất gây 2D và nhận D. Hất gặp Thủ: Hất gây nửa D. Hất gặp Hất: mỗi bên nhận 2D | Kiểm thử đủ 16 cặp chiêu | TK |
| FR6.3 | Sức bắt đầu từ 0, mỗi lượt cộng 1, tối đa 5; Hất tốn 3 sức | Không đủ 3 sức thì nút Hất tắt và server từ chối chiêu Hất | TK |
| FR6.4 | Trận kết thúc khi có bên hết máu hoặc sau 15 lượt; sau 15 lượt bên còn nhiều % máu hơn thắng, bằng nhau thì hoà | Mọi trận mô phỏng kết thúc trong 15 lượt; có kiểm thử cho thắng, thua và hoà | TK |
| FR6.5 | Hai bọ được đưa về cấp của con thấp hơn | Cấp 20 gặp cấp 5: cả hai dùng chỉ số cấp 5; cấp thật không đổi sau trận | TK |
| FR6.6 | Bọ hiếm mạnh hơn bọ thường tối đa 10% tổng chỉ số ở cùng cấp | Kiểm thử so tổng chỉ số của cả 12 loài | TK |
| FR6.7 | Thoát trận tính là thua | Một bên ngắt kết nối: bên còn lại thấy màn hình thắng; nút thoát có hỏi lại | TK |
| FR6.8 | Trong trận không có may rủi | Chạy lại cùng một chuỗi chiêu cho cùng một kết quả | TK |

### FR7: Phần thưởng đấu

| ID | Yêu cầu | Đạt khi | Nguồn |
|---|---|---|---|
| FR7.1 | Cả hai nhận xu và kinh nghiệm, bên thắng nhiều hơn | Màn hình kết quả ghi đúng số đã cộng | TK |
| FR7.2 | Mỗi cặp chỉ được thưởng 3 trận mỗi giờ; hết lượt vẫn đấu được và được báo trước | Trận thứ 4 trong giờ không có thưởng, kể cả khi hai người đã đổi server. Số trận ghi trong hồ sơ của cả hai người; chỉ cần một bên ghi đủ 3 thì không thưởng | TK, Q6; nơi ghi là Đề xuất |
| FR7.3 | Không cược bọ hay vật phẩm vĩnh viễn | Sau mọi kết quả, số bọ và vật phẩm vĩnh viễn của hai bên không đổi | TK |

### FR8: Cửa hàng Robux

| ID | Yêu cầu | Đạt khi | Nguồn |
|---|---|---|---|
| FR8.1 | Bán bốn món, giá khởi điểm 199, 299, 49 và 99 Robux; giá hiển thị lấy từ Roblox | Đổi giá trên Roblox thì game hiện giá mới mà không sửa code | TK, Q2 |
| FR8.2 | Vé thêm 6 kệ và 50 chỗ túi, mua một lần | Sau khi mua có 12 kệ, 80 chỗ; mua rồi thì hiện "Đã mua" | TK |
| FR8.3 | Vé x2 kinh nghiệm, mua một lần | Cùng một nguồn kinh nghiệm cho số gấp đôi; luật cùng cấp ở FR6.5 vẫn áp dụng | TK |
| FR8.4 | Mật may mắn có tác dụng 30 phút; mua thêm thì cộng dồn; chỉ trừ thời gian khi ở trong game | Còn 10 phút, mua thêm thành 40 phút; thoát một giờ rồi vào lại vẫn còn 40 phút | TK, Q5 |
| FR8.5 | Hiện bảng tỉ lệ gốc và tỉ lệ khi dùng trước khi mua và trong lúc đang dùng | Không có đường mua mật nào bỏ qua bảng; số trong bảng lấy từ cùng dữ liệu với lúc quay | TK |
| FR8.6 | Ẩn mật nếu `ArePaidRandomItemsRestricted` là true hoặc không kiểm tra được | Giả lập cả hai trường hợp: món không hiện và server từ chối mở giao dịch | TK |
| FR8.7 | Ghi hoá đơn vào hồ sơ trước khi xác nhận với Roblox | Xử lý một hoá đơn hai lần chỉ cộng một lần; mất kết nối sau khi trả tiền thì vào lại vẫn nhận được | TK |
| FR8.8 | Bán đồ trang trí và vợt đẹp, mua một lần, chỉ để đẹp | Vợt đẹp chỉ đổi hình của cây vợt đang dùng; đổi hình không đổi vùng trúng, thanh cảnh giác hay tỉ lệ | TK |
| FR8.9 | Huỷ hoặc lỗi thanh toán thì không cộng gì và có thông báo | Huỷ giao dịch: dữ liệu không đổi | Đề xuất |
| FR8.10 | Khoá cửa hàng trong trận đấu | Không có nút cửa hàng từ lúc vào trận tới khi đóng màn hình kết quả, và server từ chối mở giao dịch mới trong lúc đó; giao dịch đã mở trước khi vào trận vẫn được xử lý đúng theo FR8.7 | Q6; giao dịch đang mở là Đề xuất |

### FR9: Người chơi mới và ngôn ngữ

| ID | Yêu cầu | Đạt khi | Nguồn |
|---|---|---|---|
| FR9.1 | Hiện gợi ý ở lần đầu của sáu tình huống: vào rừng, gặp bọ, về nhà, cho ăn, đấu, mở cửa hàng | Tài khoản mới thấy mỗi gợi ý đúng một lần; vào lại không thấy lại | TK, PT-Q5 |
| FR9.2 | Chữ trong game có tiếng Việt và tiếng Anh, chọn theo tài khoản; ngôn ngữ khác thấy tiếng Anh | Kiểm thử báo lỗi nếu có câu thiếu một trong hai bản; mọi màn hình không tràn chữ ở cả hai | Q1 |

### FR10: Mô hình và âm thanh

| ID | Yêu cầu | Đạt khi | Nguồn |
|---|---|---|---|
| FR10.1 | Phần bắt bọ và đấu bọ dùng hình tạm cho tới khi chủ dự án chơi thử thấy vui | Có xác nhận của chủ dự án sau phần việc 2 và phần việc 4 | TK |
| FR10.2 | Có 12 mô hình bọ, chủ dự án duyệt từng con; con đầu tiên đạt mới làm các loài còn lại | Có ghi nhận duyệt cho đủ 12 loài | TK |
| FR10.3 | Có âm thanh cho bắt trúng, bắt trượt, bọ bay, lên cấp, từng chiêu, thắng và thua | Nghe được đủ các âm thanh trên; tắt tiếng thì vẫn chơi được bình thường | TK; danh sách là Đề xuất |

### FR11: Đo lường

| ID | Yêu cầu | Đạt khi | Nguồn |
|---|---|---|---|
| FR11.1 | Xem được tỉ lệ người chơi quay lại ngày hôm sau, theo từng ngày | Chủ dự án mở được biểu đồ theo ngày của game | TK |
| FR11.2 | Ghi lại các bước đầu của người chơi mới: vào game, bắt con đầu, đặt lên kệ, đấu trận đầu, mua lần đầu | Mỗi bước ghi một lần cho mỗi người; xem được số người tới từng bước | Đề xuất, để biết người chơi bỏ ở đâu |

## Non-functional requirements

| ID | Yêu cầu | Đạt khi | Nguồn |
|---|---|---|---|
| NFR1 | Hiệu năng trên điện thoại | Trung bình từ 30 khung hình mỗi giây trong rừng và trong trận, đo 5 phút trên điện thoại của chủ dự án, không văng game | Q7 |
| NFR2 | Sức chứa | Trong game thử nghiệm, server dựng 11 nhân vật giả đi lại và 12 nhà có đủ bọ trên kệ; đo trên điện thoại của chủ dự án vẫn đạt NFR1 | TK; cách kiểm tra là Đề xuất |
| NFR3 | Bảo mật: server quyết định mọi kết quả | Gửi yêu cầu bắt từ xa, dùng bọ của người khác, đặt thời điểm bấm giả, mua không trả tiền: server từ chối hết và dữ liệu không đổi | TK, CLV |
| NFR4 | Bảo mật: chặn gửi dồn dập | Gửi 100 yêu cầu trong 1 giây: phần vượt mức bị bỏ qua, người chơi khác không bị ảnh hưởng | TK; con số là Đề xuất |
| NFR5 | Phản hồi | Với độ trễ mạng 200 ms, kết quả vung vợt hiện trong 1 giây | Đề xuất |
| NFR6 | Độ tin cậy của dữ liệu | Server tắt đột ngột: mất tối đa 5 phút tiến độ, không mất món đã mua bằng Robux | Đề xuất |
| NFR7 | Dữ liệu tương thích ngược | Bản mới chỉ thêm trường; hồ sơ tạo bởi bản trước mở được, và bản trước mở được hồ sơ của bản mới | CLV |
| NFR8 | Theo dõi lỗi | Lỗi lưu, lỗi tải và lỗi xử lý hoá đơn đều được ghi lại, không kèm thông tin cá nhân | Đề xuất |
| NFR9 | Kiểm thử | Mọi luật ở FR2.1, FR2.3, FR2.5, FR4.3, FR4.6, FR6, FR7.2 và FR8.7 có kiểm thử Lune chạy qua. Nếu công cụ đo ở phần việc 1 dùng được thì ít nhất 80% số dòng của `src/shared/` được kiểm thử; nếu không đo được thì dừng lại hỏi chủ dự án, theo `team-practices.md` | CLV |
| NFR10 | Tiếp cận | Không thông tin nào chỉ thể hiện bằng màu; nút trên điện thoại tối thiểu 44x44 điểm; không nhấp nháy quá 3 lần mỗi giây; chọn chiêu được bằng phím | PT-Q4; các con số là Đề xuất |

## Constraints

- **Nền tảng:** Roblox, Luau; chỉ dùng dịch vụ của Roblox, không có hệ thống bên ngoài.
- **Công cụ:** Rojo 7.8.0, Lune 0.11.2; lưu dữ liệu bằng ProfileStore. Thư viện này chưa có trong dự án và phải được thêm ở phần việc 1.
- **Chính sách:** không cá cược; công bố tỉ lệ vật phẩm ngẫu nhiên trả phí.
- **Tổ chức:** một người làm, không có hạn chót; giữ thứ tự 6 phần việc.
- **Phát hành:** cần hai game Roblox và một kho GitHub riêng tư; tạo chúng cần tài khoản và sự đồng ý của chủ dự án.

## Assumptions

| # | Giả định | Lý do |
|---|---|---|
| A1 | Sức được cộng ở đầu mỗi lượt, nên Hất dùng được sớm nhất ở lượt 3 | Thiết kế chỉ nói "mỗi lượt +1" |
| A2 | Hai bên cùng hết máu trong một lượt thì hoà | Theo cùng cách xử lý "bằng nhau thì hoà" |
| A3 | Người thoát giữa trận không nhận thưởng; người ở lại nhận thưởng thắng, và trận này tính vào giới hạn 3 trận | Tránh việc vào rồi thoát để cày; thiết kế chỉ nói thoát là thua |
| A4 | Server tắt giữa trận thì trận bị huỷ, không ai thắng hay thua | Không phải lỗi của người chơi |
| A5 | "Mỗi giờ" ở FR7.2 là 60 phút gần nhất, không phải theo giờ đồng hồ | Tránh đấu dồn 6 trận quanh mốc giờ |
| A6 | Vé x2 áp dụng cho mọi nguồn kinh nghiệm: cho ăn và đấu | Thiết kế không giới hạn nguồn |
| A7 | Hất gặp Thủ thì bên Hất không mất máu | Thiết kế chỉ nói sát thương của Hất |
| A8 | Mật đã mua vẫn dùng hết hạn nếu sau đó người chơi bị hạn chế vật phẩm ngẫu nhiên | Đã trả tiền; cần kiểm tra lại với chính sách của Roblox khi làm cửa hàng |
| A9 | Số liệu quay lại ngày hôm sau lấy từ trang thống kê sẵn có của Roblox | Không phải tự xây; cần xác nhận khi có game thử nghiệm |

## Out of scope

- Trao đổi bọ, lai giống, xếp hạng theo mùa, nhiều khu rừng.
- Đấu với máy: ưu tiên đầu tiên cho bản sau.
- Tối ưu riêng cho tay cầm console.
- Ngôn ngữ ngoài tiếng Việt và tiếng Anh.
- Màn hình hướng dẫn riêng cho người mới.

## Open questions

Các con số dưới đây phải có giá trị khởi điểm trước khi viết kiểm thử của phần việc tương ứng, và sẽ chỉnh sau hai lần chơi thử:

- **Trước phần việc 2 (bắt bọ):** tốc độ và khoảng cách làm bọ cảnh giác; độ rộng vùng trúng của từng bậc và từng loại vợt.
- **Trước phần việc 3 (nhà và nuôi):** cấp tối đa, kinh nghiệm cần cho mỗi cấp, xu sinh ra theo bậc và cấp, giá thức ăn, giá vợt, xu khi thả bọ.
- **Trước phần việc 4 (đấu bọ):** chỉ số của từng loài, giá trị D, thưởng trận đấu.

Các điểm khác:

- **Tên 12 loài bọ** bằng tiếng Việt và tiếng Anh chưa có.
- **Số món trang trí và vợt đẹp** ở bản đầu chưa chốt.
