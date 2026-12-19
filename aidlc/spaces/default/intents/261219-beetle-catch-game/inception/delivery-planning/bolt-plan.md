# Bolt Plan

Thứ tự xây dựng game, theo `unit-of-work.md`, `unit-of-work-dependency.md`, `unit-of-work-story-map.md`, `contract-summary.md`, `requirements.md`, `stories.md`, `mockups.md`, `components.md` và `team-practices.md`.

**Bolt** là một lượt xây dựng trọn một phần của game, kết thúc bằng thứ chạy được. Ở đây mỗi Bolt đúng bằng một phần việc.

```text
B1 nền tảng -> thử 1 mô hình bọ -> B2 rừng -> B3 nhà -> B4 đấu -> B5 cửa hàng -> B6 hoàn thiện -> phát hành
```

**Mọi Bolt chỉ xong khi đủ các điều sau:**
- `lune run tests`, kiểm tra định dạng và kiểm tra lỗi đều qua.
- Đã thử trong Studio theo danh sách của phần đó, gồm cả gửi yêu cầu sai và xác nhận server từ chối.
- Đã đăng lên game thử nghiệm và chủ dự án duyệt.
- Một commit, kèm file `place/gamebatbo.rbxl` mới nhất.

Cột "xong khi" dưới đây là phần thêm riêng của từng Bolt.

## B1: Khung dự án và lưu dữ liệu

| Mục | Nội dung |
|---|---|
| Phần việc | U1 (`u1-foundation`) |
| Vai trò | Walking skeleton: bản mỏng nhất chạy từ đầu tới cuối, để chứng minh các mảnh nối được với nhau |
| Chứng minh | Rojo, Studio, Network, Gateway, luật thuần, ProfileStore và nơi lưu thật làm việc cùng nhau |
| Trình diễn | Bấm nút thử thì xu tăng; thoát ra, vào lại vẫn còn |
| Cần trước | Game thử nghiệm riêng tư, đã bật quyền API cho Studio |

**Xong khi:**
- Chủ dự án tự xác nhận thoát ra vào lại vẫn còn dữ liệu, trong game thử nghiệm đã đăng.
- Có câu trả lời bằng thử thật cho ba câu: đo độ phủ được không, ProfileStore có báo lúc lưu xong không, kiểu chữ nào đủ dấu tiếng Việt.
- Giả lập lỗi tải thì hiện M16 và dữ liệu cũ không bị ghi đè.

**Cách xác minh:** chạy các lệnh kiểm tra trên máy, cộng với lần thử tay ở trên. Lệnh tự động không chứng minh được việc lưu thật, nên không thay được lần thử tay.

## Giữa B1 và B2: thử một mô hình bọ

Tài liệu thiết kế yêu cầu thử ngay sau phần việc 1. Tạo **một** mô hình bằng công cụ có sẵn trong Studio, chủ dự án xem và nói đạt hay không. Không đưa vào game.

- **Đạt:** giữ cách làm này cho B6.
- **Không đạt:** chọn lại nguồn mô hình trước B6. B2 tới B5 không bị ảnh hưởng vì dùng hình tạm.

## B2: Rừng và bắt bọ

| Mục | Nội dung |
|---|---|
| Phần việc | U2 (`u2-forest`) |
| Chứng minh | Trò bắt bọ có vui không; server chấm được đúng lúc dù mạng chậm |
| Trình diễn | Vào rừng, rón rén, vung vợt, bọ nằm trong túi |
| Cần trước | B1; con số bắt bọ chốt ở bước thiết kế của phần này |

**Xong khi:**
- Chủ dự án chơi thử bằng hình tạm và ghi nhận "đạt". Chưa đạt thì chỉnh số và chơi lại, chưa sang B3.
- Tỉ lệ 1.000.000 lần quay khớp bảng công bố.
- Hai người đứng cạnh nhau không thấy bọ của nhau.
- Với độ trễ giả lập 200 ms, bấm đúng vùng vẫn được tính trúng và kết quả hiện trong 1 giây.

## B3: Nhà, trưng bày và nuôi

| Mục | Nội dung |
|---|---|
| Phần việc | U3 (`u3-homes`) |
| Chứng minh | Vòng kiếm xu rồi tiêu xu khép kín; sửa hồ sơ phức tạp vẫn không mất hay nhân đôi bọ |
| Trình diễn | Đặt bọ lên kệ, người thứ hai ghé nhà và thấy; cho ăn thì bọ lên cấp và to ra |
| Cần trước | B2 đạt |

**Xong khi:**
- Một người khác thấy đúng bộ sưu tập và không sửa được gì.
- Đủ các mốc 36 con và 92 con bằng hồ sơ dựng sẵn.
- Mọi thao tác bị từ chối không làm đổi hồ sơ.

Đây là Bolt lớn nhất. Làm kệ trước, rồi cho ăn, rồi cửa hàng xu, để có thứ xem được sớm; vẫn duyệt và commit một lần.

## B4: Đấu bọ

| Mục | Nội dung |
|---|---|
| Phần việc | U4 (`u4-duels`) |
| Chứng minh | Trận đấu có vui không; luật cùng cấp có đủ công bằng không |
| Trình diễn | Hai người mời nhau, đấu trọn trận, cùng nhận thưởng |
| Cần trước | B3; hai tài khoản hoặc chế độ hai người chơi trong Studio |

**Xong khi:**
- Chủ dự án chơi thử hai người bằng hình tạm và ghi nhận "đạt".
- Đủ 16 cặp chiêu, và mọi trận mô phỏng kết thúc trong 15 lượt.
- Thử đủ mọi cách kết thúc: hết máu, hết lượt, thoát, mất kết nối, không chọn bọ. Cách nào cũng nhả bọ.

## B5: Cửa hàng Robux

| Mục | Nội dung |
|---|---|
| Phần việc | U5 (`u5-shop`) |
| Chứng minh | Trả tiền thì nhận đúng một lần, kể cả khi mất kết nối |
| Trình diễn | Mua thử đủ bốn món trong game thử nghiệm |
| Cần trước | B4; câu trả lời của B1 về việc chờ lưu xong; chủ dự án tạo món hàng và chốt giá |

**Xong khi:**
- Mua thử đủ 4 loại món, mỗi món cộng đúng một lần.
- Gửi lại cùng một hoá đơn hai lần chỉ cộng một lần.
- Mật bị ẩn khi bị hạn chế và khi không kiểm tra được.
- Nếu phải dùng phương án dự phòng của `updateAndSave`, chủ dự án đã biết và đồng ý.

**Tiền thật:** tạo món và đặt giá luôn phải hỏi chủ dự án.

## B6: Hoàn thiện

| Mục | Nội dung |
|---|---|
| Phần việc | U6 (`u6-polish`) |
| Chứng minh | Người mới tự chơi được; điện thoại chạy đủ mượt khi đông người |
| Trình diễn | Tài khoản mới chơi từ đầu trên điện thoại, không cần ai chỉ |
| Cần trước | B5; nguồn mô hình đã được chấp nhận |

**Xong khi:**
- 12 mô hình đều có ghi nhận duyệt của chủ dự án.
- Trung bình từ 30 khung hình mỗi giây trên điện thoại của chủ dự án, cả khi có 11 nhân vật giả.
- Mọi ô trong `accessibility-checklist.md` được đánh dấu.

## Sau B6: phát hành công khai

Quy trình hiện tại không có giai đoạn riêng cho việc này, nên ghi ở đây để không bị quên. Làm cùng chủ dự án, theo mục Deployment trong `team-practices.md`:

1. Tập khôi phục bản cũ một lần trên game thử nghiệm.
2. Qua hết danh sách trước phát hành: kiểm thử, trận hai người, mua thử 4 món, yêu cầu gian lận bị từ chối, bảng tỉ lệ đúng, chạy trên điện thoại.
3. Kiểm tra lại chính sách hiện hành của Roblox về vật phẩm ngẫu nhiên trả phí, và khai báo nội dung game theo yêu cầu của Roblox.
4. Tạo game công khai, tắt quyền API cho Studio, tạo lại món hàng với giá thật.
5. Chủ dự án quyết định phát hành. Đăng, gắn tag `release-1`.
6. Thử ngay: vào game, bắt một con, mở cửa hàng, thoát, vào lại.

Bước 4 và 5 liên quan tới tiền thật và công khai, nên chỉ làm khi chủ dự án nói rõ là đồng ý.

## Lệnh xác minh

Chưa chốt lệnh xác minh chung, vì hiện chưa có kiểm thử nào để chạy. Khi B1 có bộ kiểm thử, tôi sẽ đề xuất lệnh và xin duyệt một lần. Lệnh đó sẽ không chạy được phần phụ thuộc Roblox.
