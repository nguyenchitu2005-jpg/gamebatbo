# Intent Backlog

Backlog sơ bộ (proto-Units) cho bản phát hành đầu tiên, dựa trên `scope-document.md` và các phần việc trong `docs/y-tuong-game.md`. Mỗi mục sẽ được chia nhỏ hơn thành Unit chính thức ở giai đoạn Units Generation sau này.

## Luồng giá trị (Value Stream)

```
Bắt bọ (Acquire) -> Nuôi & trưng bày (Nurture) -> Đấu bọ (Compete) -> Mua Robux (Monetize) -> Giữ chân & hoàn thiện (Retain)
```

<!-- Text fallback: Luồng giá trị đi từ trái sang phải qua 5 bước: Bắt bọ, Nuôi & trưng bày, Đấu bọ, Mua Robux, Giữ chân & hoàn thiện. -->

## Backlog ưu tiên (MoSCoW)

| # | Hạng mục | MoSCoW | Phụ thuộc | Mốc hoàn thành |
|---|---|---|---|---|
| 1 | Khung dự án & lưu dữ liệu (ProfileStore) | Must | Không | Vào game, thoát ra, vào lại vẫn còn dữ liệu |
| 2 | Rừng & bắt bọ (hình tạm) | Must | #1 | Bắt được bọ bằng hình tạm; chơi thử lần một |
| 3 | Nhà, trưng bày, cho ăn | Must | #1, #2 | Người khác thấy được bộ sưu tập |
| 4 | Đấu bọ (hình tạm) | Must | #1, #2, #3 | Hai người đấu trọn một trận; chơi thử lần hai |
| 5 | Cửa hàng Robux (4 sản phẩm) | Must | #1–#4 | Mua thử trong Studio đủ 4 món, không cộng trùng |
| 6a | 12 mô hình bọ hoàn thiện (thay hình tạm), âm thanh | Must | #2, #4 | 12 mô hình đã được người dùng duyệt từng con; có âm thanh |
| 6b | Hướng dẫn người chơi mới | Must | #2–#5 | Người chơi mới hiểu được vòng chơi mà không cần hỏi |
| 6c | Đo số người ở lại (retention) | Must | #1–#5 | Chỉ số được ghi lại và theo dõi được xu hướng, chưa cần đạt ngưỡng cụ thể |
| 6d | Chạy tốt trên điện thoại | Must | #1–#6a | Vòng chơi chính mượt trên thiết bị di động |
| 7 | Đấu với máy (PvE) | Should (ngay sau bản này) | #4 | Ngoài phạm vi bản đầu, nhưng ưu tiên cao nhất cho bản tiếp theo vì server mới ra mắt dễ vắng người |
| 8 | Trao đổi bọ giữa người chơi | Won't (this time) | — | Ngoài phạm vi bản đầu |
| 9 | Lai giống bọ | Won't (this time) | — | Ngoài phạm vi bản đầu |
| 10 | Xếp hạng theo mùa | Won't (this time) | — | Ngoài phạm vi bản đầu |
| 11 | Nhiều khu rừng | Won't (this time) | — | Ngoài phạm vi bản đầu |

## Ghi chú

- Mục #2 và #4 là hai mốc chơi thử bắt buộc dùng hình tạm có chủ đích; mục #6a mới thay hình tạm bằng mô hình thật — thứ tự này giữ nguyên rủi ro thẩm mỹ (mục #6a) tách khỏi rủi ro "có vui không" (mục #2, #4), đúng như tài liệu thiết kế đã chủ ý sắp xếp.
- Mục #7 (PvE) được xếp "Should" thay vì "Won't" dù nằm ngoài phạm vi bản đầu, vì câu trả lời Q6 ở giai đoạn Intent Capture và chính `docs/y-tuong-game.md` đều nêu đây là việc ưu tiên làm ngay sau bản này — backlog này giữ nó hiển thị để không bị quên khi lập kế hoạch bản tiếp theo.

## Assumptions & Open Questions

None.
