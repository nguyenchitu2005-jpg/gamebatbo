# User Stories

Dựa trên `requirements.md` và chân dung ở `personas.md`. Nhóm 1 tới 6 ứng với 6 phần việc; nhóm 7 áp dụng cho mọi phần.

**Ưu tiên:** mọi câu chuyện là Must Have, theo phạm vi đã duyệt. Chữ D là sát thương đủ của một đòn.

## Nhóm 1: Khung dự án và lưu dữ liệu

### US1.1: Giữ nguyên tiến độ

Là người sưu tập, tôi muốn mọi thứ của mình còn nguyên khi quay lại, để công sức không bị mất.

**Yêu cầu:** FR1.1, FR1.3, NFR6, NFR7. **Phụ thuộc:** không.

- **AC1.1.1** Given tôi có bọ, xu và đồ trang trí, When tôi thoát rồi vào lại, Then mọi mục còn đúng như trước.
- **AC1.1.2** Given tôi vừa rời một server, When tôi vào ngay server khác, Then không có bọ hay xu nào bị mất hoặc nhân đôi.
- **AC1.1.3** Given server tắt đột ngột, When tôi vào lại, Then tôi mất tối đa 5 phút tiến độ và không mất món đã mua bằng Robux.
- **AC1.1.4** Given hồ sơ của tôi do bản trước tạo ra, When game cập nhật bản mới, Then hồ sơ mở được và không mất mục nào.
- **AC1.1.5** Given hồ sơ đã được bản mới ghi lại, When game quay về bản trước, Then bản trước mở được hồ sơ và không mất mục nào mà bản trước biết.

### US1.2: Không chơi trên dữ liệu hỏng

Là người sưu tập, tôi muốn game báo rõ khi chưa tải được dữ liệu, để không vô tình mất bộ sưu tập.

**Yêu cầu:** FR1.2, NFR8. **Phụ thuộc:** không.

- **AC1.2.1** Given dữ liệu của tôi không tải được, When tôi vào game, Then tôi thấy thông báo và không bắt, đấu hay mua được.
- **AC1.2.2** Given lỗi đó đã xảy ra, When dữ liệu tải lại được, Then bộ sưu tập cũ còn nguyên.
- **AC1.2.3** Given có lỗi lưu, tải hoặc xử lý hoá đơn, When chủ dự án xem nhật ký, Then thấy lỗi đó và không thấy thông tin cá nhân.

### US1.3: Biết luật chơi còn đúng

Là chủ dự án, tôi muốn chạy một lệnh để kiểm tra mọi luật chơi, để sửa code mà không sợ làm hỏng luật cũ.

**Yêu cầu:** NFR9. **Phụ thuộc:** không.

- **AC1.3.1** Given code đang đúng, When tôi chạy `lune run tests`, Then mọi kiểm thử qua.
- **AC1.3.2** Given tôi cố ý sửa sai một luật, When tôi chạy lại, Then có kiểm thử báo hỏng và nêu tên luật đó.
- **AC1.3.3** Given phần việc 1 sắp được duyệt, When tôi xem kết quả thử công cụ đo độ phủ, Then kết quả ghi rõ đo được hay không; nếu không đo được thì có câu hỏi chờ tôi quyết.

## Nhóm 2: Rừng và bắt bọ

### US2.1: Gặp bọ của riêng mình

Là người sưu tập, tôi muốn gặp các loài bọ theo tỉ lệ công bố, để việc tìm bọ hiếm là công bằng.

**Yêu cầu:** FR2.1, FR2.2, FR2.3. **Phụ thuộc:** không.

- **AC2.1.1** Given 12 loài chia 5 bậc, When quay 1.000.000 lần không dùng mật, Then mỗi bậc lệch không quá 0,2 điểm phần trăm so với 60, 25, 10, 4 và 1%.
- **AC2.1.2** Given tôi đang dùng mật, When quay cùng số lần, Then mỗi bậc lệch không quá 0,2 điểm phần trăm so với 52,17, 21,74, 17,39, 6,96 và 1,74%.
- **AC2.1.3** Given người khác đứng cạnh tôi, When bọ của tôi xuất hiện, Then họ không thấy và không bắt được con đó.

### US2.2: Rón rén tới gần

Là người mới, tôi muốn thấy bọ cảnh giác tới mức nào, để biết khi nào phải đi chậm lại.

**Yêu cầu:** FR2.4. **Phụ thuộc:** US2.1.

- **AC2.2.1** Given có bọ trước mặt, When tôi chạy tới, Then thanh cảnh giác đầy và bọ bay mất.
- **AC2.2.2** Given có bọ trước mặt, When tôi đi chậm và giữ khoảng cách, Then tôi tới được tầm vung vợt.
- **AC2.2.3** Given bọ vừa bay mất, When tôi nhìn màn hình, Then tôi thấy lý do là đi quá nhanh hoặc lại quá gần.

### US2.3: Vung vợt đúng lúc

Là người mới, tôi muốn bắt bọ bằng cách bấm đúng lúc, để cảm thấy mình khéo tay.

**Yêu cầu:** FR2.5, FR2.6, NFR5. **Phụ thuộc:** US2.2.

- **AC2.3.1** Given tôi đã tới gần, When thanh canh giờ hiện ra, Then tôi thấy tên bậc và số sao của con bọ.
- **AC2.3.2** Given vạch đang trong vùng trúng, When tôi bấm, Then tôi bắt được bọ; bấm ngoài vùng thì trượt.
- **AC2.3.3** Given năm con bọ ở năm bậc, When so độ rộng vùng trúng, Then bậc càng hiếm vùng càng hẹp.
- **AC2.3.4** Given độ trễ mạng 200 ms, When tôi bấm, Then kết quả hiện trong 1 giây.

### US2.4: Cất bọ vào túi

Là người sưu tập, tôi muốn xem túi và biết còn bao nhiêu chỗ, để không lỡ mất con bọ hiếm.

**Yêu cầu:** FR2.7, FR4.1. **Phụ thuộc:** US2.3.

- **AC2.4.1** Given túi có 29/30 con, When tôi bắt được bọ, Then túi thành 30/30.
- **AC2.4.2** Given túi 30/30, When tôi tới gần bọ, Then tôi được báo túi đầy trước khi vung vợt; nếu vẫn bấm thì không bắt được và bọ ở nguyên chỗ.
- **AC2.4.3** Given túi 30/30, When tôi đưa một con lên kệ, Then túi thành 29/30 và bắt tiếp được.
- **AC2.4.4** Given túi trống, When tôi mở túi, Then tôi thấy lời chỉ đường vào rừng.
- **AC2.4.5** Given túi có 1 hoặc 30 con, When tôi mở túi, Then mỗi con hiện đúng tên, bậc và cấp.

## Nhóm 3: Nhà, trưng bày và nuôi

### US3.1: Có nhà của mình

Là người mới, tôi muốn có ngay một căn nhà, để có chỗ đặt bọ đầu tiên.

**Yêu cầu:** FR3.1. **Phụ thuộc:** US1.1.

- **AC3.1.1** Given server còn nhà trống, When tôi vào game, Then tôi được cấp một nhà không trùng với ai.
- **AC3.1.2** Given server đủ 12 người, When một người rời đi và người mới vào, Then người mới nhận được nhà vừa trống.
- **AC3.1.3** Given server trống, When 12 người cùng vào, Then có 12 nhà khác nhau cho 12 người.

### US3.2: Trưng bày bọ

Là người sưu tập, tôi muốn đặt bọ lên kệ, để khoe những con đẹp nhất.

**Yêu cầu:** FR3.2. **Phụ thuộc:** US3.1.

- **AC3.2.1** Given kệ trống và có bọ trong túi, When tôi đặt bọ, Then bọ rời túi và hiện trên kệ đó.
- **AC3.2.2** Given bọ đang trên một kệ, When tôi đặt nó lên kệ khác, Then nó chỉ còn ở kệ mới.
- **AC3.2.3** Given túi đầy, When tôi cất bọ từ kệ, Then việc cất bị chặn và tôi thấy lý do.
- **AC3.2.4** Given kệ đang có một con, When tôi đặt con khác trong túi lên đó, Then hai con đổi chỗ cho nhau, kể cả khi túi đầy.
- **AC3.2.5** Given tài khoản chưa mua vé, When tôi đặt bọ lên mọi kệ và bắt đầy túi, Then tôi có 6 kệ, 30 chỗ túi và tổng 36 con; có vé thì 12 kệ, 80 chỗ và 92 con.

### US3.3: Ghé nhà người khác

Là người sưu tập, tôi muốn xem nhà của người khác, để so bộ sưu tập và có thêm mục tiêu.

**Yêu cầu:** FR3.3. **Phụ thuộc:** US3.2.

- **AC3.3.1** Given tôi đang ở nhà người khác, When tôi nhìn kệ, Then tôi thấy đúng loài, bậc và cấp từng con.
- **AC3.3.2** Given tôi đang ở nhà người khác, When tôi gửi yêu cầu đổi bọ trên kệ của họ, Then server từ chối và kệ không đổi.

### US3.4: Nhận xu từ bọ trên kệ

Là người sưu tập, tôi muốn bọ trên kệ sinh xu khi tôi đang chơi, để có tiền nuôi tiếp.

**Yêu cầu:** FR3.4. **Phụ thuộc:** US3.2.

- **AC3.4.1** Given tôi có bọ trên kệ, When tôi ở trong game, Then xu tăng theo mức trong file dữ liệu.
- **AC3.4.2** Given tôi thoát game một giờ, When tôi vào lại, Then tôi không có xu của một giờ đó.

### US3.5: Cho bọ ăn

Là người sưu tập, tôi muốn cho bọ ăn để lên cấp và to ra, để thấy công nuôi của mình.

**Yêu cầu:** FR4.2, FR4.3. **Phụ thuộc:** US2.4.

- **AC3.5.1** Given tôi chọn thức ăn, When tôi chưa bấm, Then tôi thấy giá xu và kinh nghiệm sẽ nhận.
- **AC3.5.2** Given bọ sắp đủ kinh nghiệm, When tôi cho ăn vừa đủ mốc, Then bọ lên đúng một cấp và to ra.
- **AC3.5.3** Given lượng kinh nghiệm đủ cho nhiều cấp, When tôi cho ăn, Then bọ lên đúng số cấp và dừng ở cấp tối đa.
- **AC3.5.4** Given tôi thiếu xu, When tôi mở phần cho ăn, Then nút tắt và ghi số xu còn thiếu.
- **AC3.5.5** Given bọ đang đấu, When tôi cho nó ăn, Then việc cho ăn bị chặn.

### US3.6: Thả bọ thừa

Là người sưu tập, tôi muốn thả bọ không cần nữa để lấy ít xu, để có chỗ cho bọ mới.

**Yêu cầu:** FR4.4. **Phụ thuộc:** US2.4.

- **AC3.6.1** Given tôi chọn thả một con, When hộp hỏi hiện ra, Then tôi thấy tên, bậc, cấp và số xu nhận được.
- **AC3.6.2** Given hộp hỏi đang mở, When tôi xác nhận, Then bọ rời túi và xu tăng đúng số đã ghi; bấm huỷ thì không có gì thay đổi.
- **AC3.6.3** Given bọ đang trên kệ hoặc đang đấu, When tôi chọn thả, Then việc thả bị chặn và có lý do.

### US3.7: Tiêu xu mua vợt và đồ trang trí

Là người sưu tập, tôi muốn dùng xu mua vợt tốt hơn và đồ trang trí, để xu có ích.

**Yêu cầu:** FR3.5, FR4.5, FR4.6. **Phụ thuộc:** US3.4.

- **AC3.7.1** Given tôi đủ xu, When tôi bấm mua hai lần liên tiếp, Then xu chỉ trừ đúng số món nhận được và không bao giờ âm.
- **AC3.7.2** Given tôi đổi sang vợt tốt hơn, When tôi bắt cùng một bậc bọ, Then vùng trúng rộng hơn nhưng không vượt 115% mức gốc.
- **AC3.7.3** Given tôi dùng vợt bất kỳ, When so tỉ lệ bậc, Then tỉ lệ không đổi.
- **AC3.7.4** Given tôi đã đặt đồ trang trí, When tôi vào lại, Then đồ còn đúng chỗ.
- **AC3.7.5** Given mục vợt, When tôi mở ra, Then có đủ 3 loại vợt mua bằng xu; loại đã mua ghi "Đã mua" và bấm lại không trừ xu.
- **AC3.7.6** Given tôi có nhiều vợt, When tôi chọn một cái, Then chỉ cái đó được dùng.
- **AC3.7.7** Given từng loại trong 3 loại vợt, When so vùng trúng ở 5 bậc, Then bậc càng hiếm vùng vẫn càng hẹp.

## Nhóm 4: Đấu bọ

### US4.1: Mời người khác đấu

Là người thích đấu, tôi muốn mời người trong server, để có đối thủ ngay.

**Yêu cầu:** FR5.1, FR5.2, FR5.4. **Phụ thuộc:** US2.4.

- **AC4.1.1** Given tôi đã gửi lời mời, When đang chờ, Then tôi thấy tên người được mời và huỷ được.
- **AC4.1.2** Given lời mời đã gửi, When qua 15 giây không có trả lời, Then lời mời đóng ở cả hai bên và tôi thấy lý do.
- **AC4.1.3** Given người kia từ chối, rời server hoặc đang đấu, When điều đó xảy ra, Then tôi thấy đúng lý do.
- **AC4.1.4** Given tôi đang trong trận, When có người mời tôi, Then lời mời không tới được tôi và người mời thấy lý do là tôi đang bận.
- **AC4.1.5** Given có người mời tôi, When lời mời hiện ra, Then tôi thấy tên người mời, thời gian còn lại và hai nút nhận, từ chối.
- **AC4.1.6** Given lời mời còn hạn, When tôi nhận, Then cả hai sang bước chọn bọ; tôi từ chối thì lời mời đóng và không ai vào trận.

### US4.2: Chọn bọ ra trận

Là người thích đấu, tôi muốn chọn bọ và biết hai bên ngang cấp, để thua không phải vì ít tiền hay ít giờ chơi.

**Yêu cầu:** FR5.3, FR6.5, FR6.6. **Phụ thuộc:** US4.1.

- **AC4.2.1** Given tôi có bọ trong túi hoặc trên kệ, When tôi chọn, Then tôi chọn được mọi con của mình và không chọn được bọ của người khác.
- **AC4.2.2** Given cấp 20 gặp cấp 5, When trận bắt đầu, Then cả hai dùng chỉ số cấp 5; sau trận cấp thật không đổi.
- **AC4.2.3** Given 12 loài ở cùng cấp, When so tổng chỉ số, Then loài mạnh nhất hơn loài yếu nhất tối đa 10%.
- **AC4.2.4** Given tôi không có bọ nào, When lời mời tới, Then nút Vào đấu tắt và có lời chỉ đường vào rừng.
- **AC4.2.5** Given hai bên đang chọn bọ cùng lúc, When qua 20 giây mà có bên chưa chọn, Then trận bị huỷ, không ai thua và cả hai thấy lý do.

### US4.3: Đấu theo lượt

Là người thích đấu, tôi muốn chọn chiêu cùng lúc với đối thủ, để thắng nhờ đoán ý.

**Yêu cầu:** FR6.1, FR6.2, FR6.3, FR6.8. **Phụ thuộc:** US4.2.

- **AC4.3.1** Given một lượt bắt đầu, When tôi không chọn trong 8 giây, Then chiêu của tôi tính là Thủ.
- **AC4.3.2** Given tôi đã chọn, When lượt chưa kết thúc, Then đối thủ không biết chiêu của tôi.
- **AC4.3.3** Given đủ 16 cặp chiêu, When tính kết quả, Then sát thương mỗi bên đúng như FR6.2.
- **AC4.3.4** Given tôi có dưới 3 sức, When tôi gửi chiêu Hất, Then server từ chối; đủ 3 sức thì Hất trừ đúng 3.
- **AC4.3.5** Given cùng hai bọ và cùng chuỗi chiêu, When chạy lại trận, Then kết quả giống hệt.

### US4.4: Trận đấu luôn có hồi kết

Là người thích đấu, tôi muốn trận kết thúc rõ ràng kể cả khi đối thủ bỏ đi, để không bị kẹt.

**Yêu cầu:** FR6.4, FR6.7. **Phụ thuộc:** US4.3.

- **AC4.4.1** Given một bên hết máu, When lượt kết thúc, Then bên kia thắng; cả hai cùng hết máu thì hoà.
- **AC4.4.2** Given đã đủ 15 lượt, When so phần trăm máu, Then bên nhiều hơn thắng, bằng nhau thì hoà.
- **AC4.4.3** Given đối thủ mất kết nối, When server nhận ra, Then tôi thấy màn hình thắng.
- **AC4.4.4** Given tôi bấm thoát trận, When hộp hỏi hiện ra, Then tôi được báo thoát tính là thua.
- **AC4.4.5** Given server tắt giữa trận, When hai người vào lại, Then trận coi như huỷ: xu, kinh nghiệm và số trận đã tính thưởng không đổi.

### US4.5: Nhận thưởng sau trận

Là người thích đấu, tôi muốn cả hai bên có thưởng, để thua vẫn muốn đấu tiếp.

**Yêu cầu:** FR7.1, FR7.2, FR7.3. **Phụ thuộc:** US4.4.

- **AC4.5.1** Given trận đã xong, When tôi xem kết quả, Then tôi thấy đúng số xu và kinh nghiệm đã cộng; bên thắng nhiều hơn.
- **AC4.5.2** Given hai người đã nhận thưởng 3 trận trong 60 phút, When đấu trận thứ 4, Then được báo trước và không có thưởng, kể cả sau khi đổi server.
- **AC4.5.3** Given kết quả bất kỳ, When so trước và sau trận, Then số bọ và vật phẩm vĩnh viễn của hai bên không đổi.
- **AC4.5.4** Given đối thủ thoát hoặc mất kết nối giữa trận, When trận kết thúc, Then tôi nhận thưởng thắng, họ không nhận thưởng, và trận này tính vào giới hạn 3 trận.
- **AC4.5.5** Given tôi và A đã đủ 3 trận có thưởng, When tôi đấu với B, Then trận đó vẫn có thưởng.
- **AC4.5.6** Given chỉ hồ sơ của một trong hai người ghi đủ 3 trận, When hai người đấu tiếp, Then trận đó không có thưởng.

## Nhóm 5: Cửa hàng Robux

### US5.1: Mua thêm chỗ chứa

Là người sưu tập, tôi muốn mua thêm kệ và chỗ túi, để giữ được nhiều bọ hơn.

**Yêu cầu:** FR8.1, FR8.2, FR8.9, FR8.10. **Phụ thuộc:** US2.4, US3.2.

- **AC5.1.1** Given tôi mở cửa hàng, When giá trên Roblox đổi, Then tôi thấy giá mới mà game không cần cập nhật.
- **AC5.1.2** Given tôi vừa mua vé thêm chỗ, When tôi quay lại game, Then tôi có 12 kệ, 80 chỗ túi và món này ghi "Đã mua".
- **AC5.1.3** Given hộp thanh toán đang mở, When tôi huỷ hoặc thanh toán lỗi, Then không có gì được cộng và tôi thấy thông báo.
- **AC5.1.4** Given tôi đang trong trận hoặc đang xem kết quả, When tôi tìm nút cửa hàng, Then nút không hiện; đóng màn hình kết quả thì nút hiện lại.
- **AC5.1.5** Given hộp thanh toán đã mở trước khi vào trận, When tôi trả tiền xong trong lúc đấu, Then món được cộng đúng một lần và trận không bị gián đoạn.

### US5.2: Nuôi bọ nhanh hơn

Là người sưu tập, tôi muốn mua x2 kinh nghiệm, để bọ lớn nhanh hơn.

**Yêu cầu:** FR8.3. **Phụ thuộc:** US3.5.

- **AC5.2.1** Given tôi đã mua vé, When bọ nhận kinh nghiệm từ thức ăn hoặc trận đấu, Then số nhận được gấp đôi.
- **AC5.2.2** Given tôi đã mua vé, When tôi đấu với người chưa mua, Then hai bọ vẫn được đưa về cùng cấp.

### US5.3: Dùng Mật may mắn và biết rõ tỉ lệ

Là người sưu tập, tôi muốn thấy tỉ lệ trước khi mua và khi đang dùng, để biết mình trả tiền cho điều gì.

**Yêu cầu:** FR8.4, FR8.5, FR8.6. **Phụ thuộc:** US2.1.

- **AC5.3.1** Given tôi muốn mua mật, When tôi đi tới nút mua bằng bất kỳ đường nào, Then tôi đã thấy bảng tỉ lệ gốc và tỉ lệ khi dùng.
- **AC5.3.2** Given mật còn 10 phút, When tôi mua thêm, Then còn 40 phút.
- **AC5.3.3** Given mật còn 40 phút, When tôi thoát một giờ rồi vào lại, Then vẫn còn 40 phút.
- **AC5.3.4** Given mật đang có tác dụng, When tôi bấm vào đồng hồ mật, Then tôi thấy lại bảng tỉ lệ.
- **AC5.3.5** Given tôi bị hạn chế vật phẩm ngẫu nhiên hoặc game không kiểm tra được, When tôi mở cửa hàng, Then không thấy mật và server từ chối mọi yêu cầu mua.
- **AC5.3.6** Given chủ dự án đổi một con số tỉ lệ trong file dữ liệu, When mở bảng và quay thử, Then bảng và kết quả quay cùng đổi theo số mới.

### US5.4: Trả tiền thì chắc chắn nhận được

Là người sưu tập, tôi muốn món đã trả tiền luôn tới tay đúng một lần, để yên tâm khi mua.

**Yêu cầu:** FR8.7. **Phụ thuộc:** US1.1.

- **AC5.4.1** Given một hoá đơn, When Roblox gửi nó hai lần, Then tôi chỉ được cộng một lần.
- **AC5.4.2** Given tôi mất kết nối ngay sau khi trả tiền, When tôi vào lại, Then tôi nhận được món đã mua.
- **AC5.4.3** Given lưu hồ sơ bị lỗi, When hoá đơn đang xử lý, Then game không xác nhận với Roblox và hoá đơn được gửi lại sau.

### US5.5: Làm đẹp nhà và vợt

Là người sưu tập, tôi muốn mua đồ trang trí và vợt đẹp, để nhà của mình khác biệt.

**Yêu cầu:** FR8.8, FR3.5. **Phụ thuộc:** US3.1.

- **AC5.5.1** Given tôi dùng hình vợt đẹp, When tôi bắt bọ, Then vùng trúng, thanh cảnh giác và tỉ lệ giống hệt khi không dùng.
- **AC5.5.2** Given tôi đã mua một món, When tôi vào lại, Then món đó vẫn dùng được và ghi "Đã mua".

## Nhóm 6: Hoàn thiện

### US6.1: Được chỉ dẫn đúng lúc

Là người mới, tôi muốn có gợi ý ngắn khi gặp điều mới, để tự chơi được mà không phải đọc hướng dẫn.

**Yêu cầu:** FR9.1. **Phụ thuộc:** US2.3, US3.5, US4.3, US5.1.

- **AC6.1.1** Given tài khoản mới, When tôi lần đầu vào rừng, gặp bọ, về nhà, cho ăn, đấu hoặc mở cửa hàng, Then tôi thấy gợi ý của đúng tình huống đó.
- **AC6.1.2** Given tôi đã thấy một gợi ý, When tôi gặp lại tình huống đó hoặc vào lại game, Then gợi ý không hiện nữa.

### US6.2: Chơi bằng ngôn ngữ của mình

Là người mới, tôi muốn đọc chữ bằng ngôn ngữ của tài khoản, để hiểu ngay.

**Yêu cầu:** FR9.2. **Phụ thuộc:** không.

- **AC6.2.1** Given tài khoản tiếng Việt, When tôi vào game, Then mọi chữ là tiếng Việt; tài khoản ngôn ngữ khác thấy tiếng Anh.
- **AC6.2.2** Given một câu thiếu bản dịch, When chạy kiểm thử, Then kiểm thử báo hỏng và nêu câu đó.
- **AC6.2.3** Given màn hình điện thoại, When xem mọi màn hình ở cả hai ngôn ngữ, Then không chữ nào bị tràn hoặc cắt.

### US6.3: Duyệt mô hình bọ

Là chủ dự án, tôi muốn chơi thử bằng hình tạm rồi duyệt từng mô hình, để chỉ bỏ công làm đẹp khi game đã vui.

**Yêu cầu:** FR10.1, FR10.2. **Phụ thuộc:** US2.3, US4.5.

- **AC6.3.1** Given phần việc 2 hoặc phần việc 4 dùng hình tạm, When tôi chơi thử xong, Then phần đó chỉ được đóng khi có ghi nhận "đạt" của tôi; chưa đạt thì sửa và chơi thử lại.
- **AC6.3.2** Given con đầu tiên chưa được duyệt, When tới lượt làm loài khác, Then chưa loài nào được làm tiếp.
- **AC6.3.3** Given sắp phát hành, When tôi xem danh sách, Then đủ 12 loài đều có ghi nhận duyệt.

### US6.4: Nghe được kết quả

Là người mới, tôi muốn có âm thanh cho mỗi kết quả, để biết ngay chuyện gì vừa xảy ra.

**Yêu cầu:** FR10.3. **Phụ thuộc:** US2.3, US4.3.

- **AC6.4.1** Given tiếng đang bật, When bắt trúng, bắt trượt, bọ bay, lên cấp, thắng hoặc thua, Then mỗi việc có âm thanh riêng.
- **AC6.4.2** Given tiếng đang bật, When ra chiêu Húc, Kẹp, Thủ hoặc Hất, Then mỗi chiêu có âm thanh riêng.
- **AC6.4.3** Given tiếng đang tắt, When bất kỳ việc nào ở trên xảy ra, Then màn hình hiện chữ hoặc hình cho đúng việc đó.

### US6.5: Chơi mượt trên điện thoại

Là người mới, tôi muốn game chạy mượt trên điện thoại, để không bỏ cuộc vì giật.

**Yêu cầu:** NFR1. **Phụ thuộc:** US2.3, US4.3.

- **AC6.5.1** Given điện thoại của chủ dự án, When chơi 5 phút trong rừng, Then trung bình từ 30 khung hình mỗi giây và không văng game.
- **AC6.5.2** Given điện thoại của chủ dự án, When đấu liên tục 5 phút, Then trung bình từ 30 khung hình mỗi giây và không văng game.

### US6.6: Biết người chơi có quay lại không

Là chủ dự án, tôi muốn xem người chơi quay lại và bỏ ở bước nào, để biết nên sửa gì trước.

**Yêu cầu:** FR11.1, FR11.2. **Phụ thuộc:** không.

- **AC6.6.1** Given game đã có người chơi, When tôi mở trang thống kê, Then tôi thấy tỉ lệ quay lại ngày hôm sau theo từng ngày.
- **AC6.6.2** Given một người chơi mới, When họ vào game, bắt con đầu, đặt lên kệ, đấu trận đầu hoặc mua lần đầu, Then mỗi bước được ghi đúng một lần.
- **AC6.6.3** Given đã có số liệu, When tôi mở phần các bước đầu, Then tôi thấy số người tới từng bước và biết bước nào mất nhiều người nhất.

### US6.7: Vẫn mượt khi server đầy

Là người sưu tập, tôi muốn game vẫn mượt khi đủ 12 người, để ghé nhà và gặp đối thủ thoải mái.

**Yêu cầu:** NFR2. **Phụ thuộc:** US3.2, US6.5.

- **AC6.7.1** Given game thử nghiệm có 11 nhân vật giả đi lại và 12 nhà đủ bọ trên kệ, When đo trên điện thoại của chủ dự án như US6.5, Then vẫn đạt cùng mức.

### US6.8: Nhìn rõ và dễ bấm

Là người mới, tôi muốn nút dễ bấm và thông tin dễ nhận ra, để chơi được dù màn hình nhỏ hay mắt khó phân biệt màu.

**Yêu cầu:** NFR10. **Phụ thuộc:** US2.3, US4.3.

- **AC6.8.1** Given mọi màn hình trên điện thoại, When đo các nút, Then mỗi nút từ 44x44 điểm trở lên.
- **AC6.8.2** Given xem màn hình ở dạng đen trắng, When nhìn bậc hiếm, máu, sức và mức cảnh giác, Then vẫn phân biệt được.
- **AC6.8.3** Given đang đấu trên máy tính, When bấm phím 1 tới 4, Then chọn đúng chiêu.
- **AC6.8.4** Given bất kỳ màn hình nào, When có hiệu ứng nhấp nháy, Then không quá 3 lần mỗi giây.

## Nhóm 7: Công bằng

### US7.1: Không ai gian lận được

Là người thích đấu, tôi muốn server chặn mọi trò gian lận, để thành tích của mình có ý nghĩa.

**Yêu cầu:** NFR3, NFR4. **Phụ thuộc:** không; kiểm tra lại ở từng phần việc có yêu cầu mới gửi lên server.

- **AC7.1.1** Given một máy đã bị sửa, When nó gửi yêu cầu bắt bọ từ xa hoặc thời điểm bấm giả, Then server từ chối và dữ liệu không đổi.
- **AC7.1.2** Given một máy đã bị sửa, When nó gửi yêu cầu dùng bọ của người khác hoặc nhận món chưa trả tiền, Then server từ chối và dữ liệu không đổi.
- **AC7.1.3** Given một máy gửi 100 yêu cầu trong 1 giây, When server xử lý, Then phần vượt mức bị bỏ qua và người chơi khác không bị ảnh hưởng.

## INVEST và thứ tự

| Tiêu chí | Cách đáp ứng |
|---|---|
| Independent | Mỗi câu chuyện thử riêng được bằng dữ liệu dựng sẵn; cột phụ thuộc chỉ nói thứ tự làm |
| Negotiable | Con số nằm trong file dữ liệu, đổi được sau khi chơi thử |
| Valuable | Mỗi câu chuyện nêu lợi ích cho một chân dung |
| Estimable | Luật đã chốt; con số còn thiếu có hạn chốt ở `requirements.md` |
| Small | Lớn nhất là US3.7 và US4.3; tách nhỏ hơn thì không thử trọn vẹn được |
| Testable | Mọi tiêu chí có kết quả đạt hay không |

Đường dài nhất: US1.1, US2.1 tới US2.4, US4.1 tới US4.5, rồi US6.3. US6.2 nên làm cách lưu chữ ngay từ phần việc 1, để không phải sửa lại mọi màn hình.
