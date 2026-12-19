# Mockups

Bản chi tiết của `wireframes.md` và `user-flow.md`, theo `requirements.md`, `stories.md` và `team-practices.md`.

**Cách đọc:**
- Chữ trong khung viết không dấu để các cột thẳng hàng; chữ thật ở mục "Chữ trên màn hình".
- Khung vẽ cho điện thoại nằm ngang. Máy tính dùng cùng bố cục, bảng rộng tối đa 900 điểm và nằm giữa.
- Tên bọ, tên người chơi, số xu, kinh nghiệm và phần trăm máu chỉ là ví dụ.
- `R$` là chỗ của biểu tượng Robux.
- Cách hoạt động của từng thành phần ở `interaction-spec.md`; màu và chữ ở `design-system-mapping.md`.

## M1: HUD chung

**Câu chuyện:** US2.4, US3.4, US5.3, US6.1

```
+----------------------------------------------------------+
| Xu 1250   Tui 12/30   Mat 24:10                    [=]   |
|                                                          |
|        (the gioi 3D, bo cua rieng ban trong rung)        |
|                                                          |
|        [ Di cham lai de bo khong canh giac  (x) ]        |
|                                                          |
| (can di chuyen)     [Tui]  [Cua hang]  [Ve nha]   (nhay) |
+----------------------------------------------------------+
```

- `[=]` mở bảng nhỏ: bật tắt tiếng, mời đấu.
- "Mật" chỉ hiện khi đang có tác dụng; bấm vào thì mở M15.
- Túi đầy thì ô túi đổi thành "Đầy 30/30" kèm biểu tượng cảnh báo.
- Dòng gợi ý chỉ hiện ở lần đầu gặp tình huống; tự đóng sau 8 giây hoặc khi bấm (x).

## M2: Bắt bọ

**Câu chuyện:** US2.2, US2.3, US2.4

```
+----------------------------------------------------------+
| Hiem ***                                       [Roi di]  |
| Canh giac [#########-----------] 45%                     |
|                                                          |
|                  (bo tren than cay, 3D)                  |
|                                                          |
| Canh gio  |--------[=====]-----^--------|  [ VUNG VOT ]  |
| (can di chuyen)                                  (nhay)  |
+----------------------------------------------------------+
```

- Nút Vung vợt nằm phía trên nút nhảy của Roblox, cách ít nhất 8 điểm.
- Thanh cảnh giác hiện khi tới gần bọ; thanh canh giờ và nút Vung vợt chỉ hiện khi đã trong tầm.
- **Trượt:** hiện "Trượt rồi!", thanh cảnh giác tăng thêm; còn bọ thì vung lại được.
- **Bọ bay:** hiện một trong ba lý do: đi quá nhanh, lại quá gần, hoặc trượt nhiều lần. Tự đóng sau 2 giây.
- **Túi đầy:** nút Vung vợt tắt, phía trên ghi "Túi đầy. Về nhà để có chỗ".

## M3: Bắt được

**Câu chuyện:** US2.3, US2.4

```
+----------------------------------------------------------+
|                     BAT DUOC ROI!                        |
|                 Bo A   Hiem ***   Cap 1                  |
|                 Tui: 13/30                               |
|                 [ Bat tiep ]    [ Ve nha ]               |
+----------------------------------------------------------+
```

- Bọ đã nằm trong túi khi bảng này hiện; đóng bảng không làm mất bọ.
- **Túi vừa đầy:** ghi "Túi: 30/30, đã đầy", [Bắt tiếp] tắt, [Về nhà] thành nút chính.

## M4: Túi bọ

**Câu chuyện:** US2.4, US3.2, US3.6

```
+----------------------------------------------------------+
| Tui bo  13/30        Sap xep: [Bac v]              [X]   |
| +-----------+ +-----------+ +-----------+ +-----------+  |
| | Bo A      | | Bo B      | | Bo C      | | (trong)   |  |
| | Hiem ***  | | Kha **    | | Thuong *  | |           |  |
| | Cap 7     | | Cap 3     | | Cap 1     | |           |  |
| +-----------+ +-----------+ +-----------+ +-----------+  |
| Da chon: Bo B, Kha **, Cap 3                             |
| [Len ke]     [Cho an]     [Tha bo]                       |
+----------------------------------------------------------+
```

- Danh sách cuộn dọc, 4 con mỗi hàng. Sắp theo bậc hoặc cấp.
- Chưa chọn con nào thì ba nút dưới tắt.
- **[Lên kệ]:** đang ở nhà mình thì hiện danh sách kệ để chọn chỗ; kệ đã có bọ thì hai con đổi chỗ. Ở ngoài nhà thì nút tắt, ghi "Về nhà để đặt lên kệ".
- **[Cho ăn]:** mở M5; đóng M5 thì quay lại túi.
- **Trống:** "Chưa có bọ nào" và nút "Chỉ đường vào rừng". Nút này bật mũi tên trên mặt đất dẫn tới rừng, cùng mũi tên của gợi ý đầu tiên (FR9.1, AC2.4.4); tới nơi thì mũi tên tắt.
- **Con đang đấu:** ghi "Đang đấu", ba nút dưới tắt.

## M5: Cho ăn

**Câu chuyện:** US3.5

```
+----------------------------------------------------------+
| Cho an: Bo B, Kha **                              [X]    |
| Cap 3  [##########----------]  50/100 kinh nghiem        |
| ( ) Nho    +10 kinh nghiem     20 xu                     |
| (o) Vua    +50 kinh nghiem     90 xu                     |
| ( ) Lon    +200 kinh nghiem    320 xu                    |
| Sau khi an: Cap 4              Xu con: 1160              |
|                    [ Cho an - 90 xu ]                    |
+----------------------------------------------------------+
```

- Dòng "Sau khi ăn" đổi ngay khi chọn loại khác.
- **Thiếu xu:** nút thành "Thiếu 70 xu" và tắt.
- **Cấp tối đa:** thanh đầy, ghi "Cấp tối đa", nút tắt.
- Có vé x2 thì số kinh nghiệm đã nhân đôi và có nhãn "x2".
- **Vừa lên cấp:** hiện "Lên cấp 4!" cùng biểu tượng mũi tên lên trong 2 giây, và hình con bọ to ra.

## M6: Hỏi lại trước khi thả bọ

**Câu chuyện:** US3.6

```
+----------------------------------------------------------+
| Tha bo nay?                                              |
| Bo B, Kha **, Cap 3                                      |
| Ban nhan 15 xu. Khong lay lai duoc.                      |
|            [ Giu lai ]            [ Tha bo ]             |
+----------------------------------------------------------+
```

- Nút an toàn đứng trước.
- **Thoát trận** dùng cùng khung: "Thoát trận?", "Bạn sẽ thua, không nhận thưởng, và trận này vẫn tính vào 3 trận mỗi giờ.", hai nút [Đấu tiếp] và [Thoát trận].

## M7: Nhà và kệ

**Câu chuyện:** US3.1, US3.2, US3.3, US3.4

```
+----------------------------------------------------------+
| Nha cua ban      Ke 2/6      [Cua hang xu]         [X]   |
| +-----------+ +-----------+ +-----------+                |
| | Bo D      | | Bo E      | | [Dat bo]  |                |
| | Hiem ***  | | Thuong *  | |           |                |
| | Cap 5     | | Cap 2     | |           |                |
| +-----------+ +-----------+ +-----------+                |
| Ke 4 toi 6: cuon xuong                                   |
| Xu tu ke: +6 moi phut khi ban o trong game               |
| [Doi bo] [Doi cho] [Cat vao tui] [Cho an] [Trang tri]    |
+----------------------------------------------------------+
```

- Chọn một kệ trước, rồi mới dùng hàng nút dưới. Chưa chọn kệ có bọ thì các nút này tắt, trừ [Trang trí].
- **[Đặt bọ], [Đổi bọ]:** mở M4 ở chế độ chọn; chọn xong hoặc đóng M4 thì quay lại đúng kệ ở bảng này.
- **[Đổi chỗ]:** bấm rồi bấm kệ khác; kệ đích trống thì bọ dời sang, có bọ thì hai con đổi chỗ.
- **[Cho ăn]:** mở M5 cho con trên kệ; đóng M5 thì quay lại bảng này. Con đang đấu thì nút tắt, ghi "Đang đấu".
- **Thả bọ:** chỉ làm được từ túi. Chọn bọ trên kệ thì có dòng "Cất vào túi trước nếu muốn thả".
- **[Trang trí]:** mở M18.
- **Túi đầy:** [Cất vào túi] tắt, ghi "Túi đầy"; [Đổi bọ] vẫn dùng được.
- **Nhà người khác:** tiêu đề là "Nhà của NguoiChoiB", ẩn dòng xu và cả hàng nút dưới.

## M8: Cửa hàng xu

**Câu chuyện:** US3.7

```
+----------------------------------------------------------+
| Cua hang xu               Xu 1250                  [X]   |
| [Vot]   [Trang tri]                                      |
| Vot go       vung trung goc       Co san                 |
| Vot tre      vung trung +5%       Dang dung              |
| Vot sat      vung trung +10%      2000 xu, thieu 750     |
| Vot bac      vung trung +15%      8000 xu, thieu 6750    |
+----------------------------------------------------------+
```

- Vợt gỗ có sẵn cho mọi người. Vợt đã mua mà không dùng thì ghi "Đã mua" kèm nút [Dùng].
- Đủ xu thì cột phải là nút [Mua 2000 xu]. Giá luôn hiện trên mọi vợt chưa mua.
- Tab Trang trí mở M17.
- Dưới danh sách có câu "Vợt không đổi tỉ lệ gặp bọ hiếm".

## M9: Mời đấu

**Câu chuyện:** US4.1

```
+----------------------------------------------------------+
| Moi dau                                            [X]   |
| NguoiChoiB   het luot thuong     [Moi]                   |
| NguoiChoiC    dang dau            (ban)                  |
| Dang cho NguoiChoiB tra loi... 12 giay      [Huy moi]    |
+----------------------------------------------------------+
```

- Mở từ `[=]` ở HUD, hoặc tới gần một người chơi rồi bấm "Mời đấu".
- "Hết lượt thưởng" hiện cạnh người đã đủ 3 trận có thưởng với bạn trong giờ; vẫn mời được.
- Đang chờ thì mọi nút [Mời] tắt. Hết 15 giây, bị từ chối hoặc người kia rời đi: hiện đúng lý do trong 3 giây.
- **Một mình trong server:** "Chưa có ai khác trong server này".

## M10: Nhận lời mời

**Câu chuyện:** US4.1, US4.5

```
+----------------------------------------------------------+
| NguoiChoiA moi ban dau bo               con 12 giay      |
| Chu y: tran nay khong co thuong (da du 3 tran trong gio) |
|            [ Tu choi ]            [ Nhan ]               |
+----------------------------------------------------------+
```

- Hiện ở cạnh trên, không che giữa màn hình. Dòng "Chú ý" chỉ có khi đã hết lượt thưởng; người mời được báo ở M9.

## M11: Chọn bọ

**Câu chuyện:** US4.2

```
+----------------------------------------------------------+
| Chon bo de dau                              Con 18 giay  |
| (o) Bo A   Hiem ***   Cap 7   trong tui                  |
| ( ) Bo D   Hiem ***   Cap 5   tren ke                    |
| Hai bo se dau o cung cap, theo con thap hon              |
| Doi thu: da chon                        [ Vao dau ]      |
+----------------------------------------------------------+
```

- Chỉ biết đối thủ đã chọn hay chưa, không biết con nào, cho tới khi cả hai xong.
- Lần đầu đấu, gợi ý luật khắc chế hiện ở đây, không hiện trong lượt 8 giây.
- **Chưa có bọ:** nút tắt, kèm "Vào rừng bắt con đầu tiên".

## M12: Trận đấu

**Câu chuyện:** US4.3, US4.4

```
+----------------------------------------------------------+
| Luot 4/15               THOI GIAN 6              [Thoat] |
|            [##################------]                    |
|                                                          |
| BAN: Bo A                     DOI THU: Bo C              |
| Mau [######----] 60%          Mau [########--] 80%       |
| Suc [****-] 4/5               Suc [*----] 1/5            |
| Luot 3: ban Huc, doi thu Hat                             |
| [1 HUC]     [2 KEP]     [3 THU]     [4 HAT, ton 3 suc]   |
+----------------------------------------------------------+
```

- Đồng hồ là phần lớn nhất. Còn 3 giây thì đổi màu và hiện thêm biểu tượng chuông.
- Bấm chiêu là chốt: nút giữ viền đậm, các nút khác tắt, ghi "Đang chờ đối thủ".
- Hai bên cùng chốt thì lượt kết thúc ngay; kết quả lượt hiện 2 giây rồi sang lượt mới.
- Chưa đủ 3 sức: nút Hất tắt, ghi "Cần 3 sức".
- [Thoát] mở khung hỏi lại như M6, đồng hồ vẫn chạy.
- HUD chung bị ẩn trong trận và ở màn hình kết quả, nên không có nút cửa hàng; đóng M13 thì HUD hiện lại.

## M13: Kết quả trận

**Câu chuyện:** US4.4, US4.5

```
+----------------------------------------------------------+
|                       BAN THANG!                         |
|                 Mau con lai: 45% va 20%                  |
|                 +80 xu     +60 kinh nghiem x2            |
|                 Bo A len cap 8!                          |
|        Da co thuong voi nguoi nay: 2/3 tran trong gio    |
|             [ Dau lai ]          [ Dong ]                |
+----------------------------------------------------------+
```

- Nhãn "x2" chỉ có khi đã mua vé, và số kinh nghiệm đã nhân đôi. Dòng lên cấp chỉ có khi bọ vừa lên cấp, kèm biểu tượng mũi tên lên.
- **[Đấu lại]:** gửi một lời mời mới cho đúng người đó, theo mọi luật mời bình thường (15 giây, báo khi hết lượt thưởng). Người kia đã rời hoặc đang bận thì nút tắt và ghi lý do.
- Ba tiêu đề: "Bạn thắng!", "Bạn thua", "Hoà". Đối thủ thoát thì thêm dòng "Đối thủ đã rời trận".
- **Server tắt giữa trận:** lần vào lại hiện "Trận trước đã bị huỷ, không ai mất gì".

## M14: Cửa hàng Robux

**Câu chuyện:** US5.1, US5.2, US5.5

```
+----------------------------------------------------------+
| Cua hang Robux                                     [X]   |
| Them cho        +6 ke, +50 cho tui      [R$ 199]         |
| x2 kinh nghiem  moi nguon kinh nghiem   Da mua           |
| Mat may man     30 phut                 [Xem ti le]      |
| Do dep          vot va do trang tri     [Xem 4 mon]      |
+----------------------------------------------------------+
```

- Giá lấy từ Roblox. Chưa lấy được giá thì nút tắt và ghi "Đang tải giá".
- Dòng Mật may mắn biến mất khi bị hạn chế hoặc không kiểm tra được.
- Sau khi bấm mua, hộp thanh toán của Roblox hiện lên; nút ghi "Đang xử lý" cho tới khi có kết quả.

## M15: Bảng tỉ lệ Mật may mắn

**Câu chuyện:** US5.3

```
+----------------------------------------------------------+
| Mat may man, 30 phut                               [X]   |
| Bac                  Ti le goc      Khi dung mat         |
| Thuong *             60%            52,17%               |
| Kha **               25%            21,74%               |
| Hiem ***             10%            17,39%               |
| Cuc hiem ****        4%             6,96%                |
| Huyen thoai *****    1%             1,74%                |
| Cong don thoi gian, chi tru khi ban o trong game         |
|              [ Huy ]            [ Mua R$ 49 ]            |
+----------------------------------------------------------+
```

- Đang dùng thì tiêu đề thêm "còn 24:10" và cột "Khi dùng mật" được tô nền.

## M16: Không tải được dữ liệu

**Câu chuyện:** US1.2

```
+----------------------------------------------------------+
|            Chua tai duoc du lieu cua ban                 |
|       Du lieu cu khong bi thay doi. Hay thu lai.         |
|                      [ Thu lai ]                         |
+----------------------------------------------------------+
```

- Che hết các nút bắt, đấu và mua. Thử lại 3 lần không được thì mời thoát và vào lại.

## M17: Mua đồ trang trí và vợt đẹp

**Câu chuyện:** US3.7, US5.5

```
+----------------------------------------------------------+
| Do trang tri va vot dep                            [X]   |
| [Trang tri]   [Vot dep]             Xu 1250              |
| Den long         300 xu             [Mua]                |
| Ghe go           500 xu             Da mua, dang dat     |
| Cay vang         R$ 99              [Mua R$ 99]          |
+----------------------------------------------------------+
```

- Mở từ M8 (tab Trang trí) hoặc M14 (dòng Đồ đẹp). Món giá xu và món giá Robux nằm chung danh sách, giá ghi rõ loại nào.
- Mỗi món mua một lần. Mua xong thì nút thành "Đã mua" kèm [Đặt] (đồ trang trí) hoặc [Dùng] (vợt đẹp).
- **Vợt đẹp:** chỉ đổi hình cây vợt đang dùng; có dòng "Hình gốc" để quay về. Dưới danh sách ghi "Vợt đẹp không làm vùng trúng rộng hơn".
- **Thiếu xu:** ghi số còn thiếu. **Đang chờ thanh toán:** nút ghi "Đang xử lý" tới khi Roblox trả kết quả.

## M18: Đặt đồ trang trí

**Câu chuyện:** US3.7, US5.5

```
+----------------------------------------------------------+
| Dat do trang tri             Da dat 2/8            [X]   |
| Cho 1: Ghe go     [Doi]   [Cat]                          |
| Cho 2: Den long   [Doi]   [Cat]                          |
| Cho 3: (trong)    [Dat]                                  |
| Cho 4 toi 8: cuon xuong                                  |
+----------------------------------------------------------+
```

- Mỗi nhà có 8 chỗ đặt cố định; chỗ đang chọn sáng lên trong nhà.
- [Đặt] và [Đổi] hiện danh sách món đã mua. Một món chỉ ở một chỗ; đặt sang chỗ khác thì dời đi.
- [Cất] chỉ bỏ món khỏi chỗ đó, không làm mất món.
- **Chưa có món nào:** "Chưa có đồ trang trí" và nút mở M17.
- Chỉ mở được ở nhà mình.

## Chữ trên màn hình

Các câu chính ở hai ngôn ngữ. Tên khoá dùng trong code.

| Khoá | Tiếng Việt | English |
|---|---|---|
| `hint.forest` | Đi theo mũi tên vào rừng | Follow the arrow into the forest |
| `hint.beetle` | Đi chậm lại để bọ không cảnh giác | Slow down so the beetle stays calm |
| `hint.home` | Đặt bọ lên kệ để nhận xu | Put a beetle on a shelf to earn coins |
| `hint.feed` | Cho ăn để bọ lên cấp và to ra | Feed your beetle to level it up |
| `hint.duel` | Húc thắng Kẹp, Kẹp thắng Thủ, Thủ thắng Húc | Ram beats Grab, Grab beats Guard, Guard beats Ram |
| `hint.shop` | Món ở đây không giúp thắng trận | Nothing here helps you win duels |
| `catch.swing` | Vung vợt | Swing |
| `catch.success` | Bắt được rồi! | Got it! |
| `catch.miss` | Trượt rồi! | Missed! |
| `catch.fledFast` | Bọ bay mất vì bạn đi quá nhanh | It flew away. You moved too fast |
| `catch.fledNear` | Bọ bay mất vì bạn lại quá gần | It flew away. You got too close |
| `catch.fledMiss` | Bọ bay mất vì bạn trượt nhiều lần | It flew away after too many misses |
| `level.up` | Lên cấp {level}! | Level {level}! |
| `bag.full` | Túi đầy. Về nhà để có chỗ | Bag full. Make room at home |
| `release.body` | Bạn nhận {coins} xu. Không lấy lại được. | You get {coins} coins. This can't be undone. |
| `duel.waiting` | Đang chờ đối thủ | Waiting for opponent |
| `duel.leave` | Bạn sẽ thua, không nhận thưởng, và trận này vẫn tính vào 3 trận mỗi giờ. | You will lose, get no rewards, and this duel still counts toward the 3 per hour. |
| `duel.leaveStay` | Đấu tiếp | Keep fighting |
| `duel.leaveGo` | Thoát trận | Leave duel |
| `invite.expired` | {name} không trả lời | {name} didn't answer |
| `invite.declined` | {name} đã từ chối | {name} declined |
| `invite.left` | {name} đã rời server | {name} left the server |
| `invite.busy` | {name} đang bận | {name} is busy |
| `duel.pickTimeout` | Huỷ trận vì có người chưa chọn bọ. Không ai thua. | Duel cancelled because a beetle wasn't picked. Nobody loses. |
| `shop.failed` | Thanh toán chưa xong. Chưa cộng gì. | Payment didn't go through. Nothing was added. |
| `duel.noReward` | Trận này không có thưởng (đã đủ 3 trận trong giờ) | No rewards for this duel (3 per hour reached) |
| `duel.equalLevel` | Hai bọ sẽ đấu ở cùng cấp, theo con thấp hơn | Both beetles fight at the lower level |
| `shop.cancelled` | Chưa mua gì | Nothing was purchased |
| `data.failed` | Chưa tải được dữ liệu của bạn | We couldn't load your data |

Tên chiêu tiếng Anh: Húc là Ram, Kẹp là Grab, Thủ là Guard, Hất là Toss.

## Assumptions & Open Questions

- [assumption] `hint.shop` nói món Robux không giúp thắng trận. Câu này đúng với luật cùng cấp; phải bỏ nếu sau này bán món ảnh hưởng trận đấu.
- [assumption] Trượt thì thanh cảnh giác tăng thêm chứ bọ không bay ngay. Thiết kế chưa nói rõ; mức tăng chốt trước phần việc 2.
- [assumption] Có 4 món đồ đẹp ở bản đầu; con số này chỉ là ví dụ và chưa chốt.
