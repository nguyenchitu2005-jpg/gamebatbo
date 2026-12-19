# Unit Dependencies

Phần nào cần phần nào, rút ra từ `components.md` và `unit-of-work.md`.

```yaml
units:
  - name: u1-foundation
    kind: service
    depends_on: []
  - name: u2-forest
    kind: service
    depends_on: [u1-foundation]
  - name: u3-homes
    kind: service
    depends_on: [u1-foundation, u2-forest]
  - name: u4-duels
    kind: service
    depends_on: [u1-foundation, u2-forest, u3-homes]
  - name: u5-shop
    kind: service
    depends_on: [u1-foundation, u2-forest, u3-homes, u4-duels]
  - name: u6-polish
    kind: ui
    depends_on: [u1-foundation, u2-forest, u3-homes, u4-duels, u5-shop]
```

## Vì sao có từng liên kết

| Phần | Cần | Lý do |
|---|---|---|
| U2 | U1 | Lưu bọ vào hồ sơ, nhận yêu cầu qua Gateway, dùng nút và bảng chung |
| U3 | U1 | Sửa hồ sơ, bảng nổi, khung hỏi lại |
| U3 | U2 | Phải có bọ, danh mục loài và túi thì mới trưng bày, cho ăn và thả được |
| U4 | U1 | Gateway, hồ sơ, giao diện chung |
| U4 | U2 | Cần bọ và danh mục loài |
| U4 | U3 | Dùng Progression để cộng kinh nghiệm, chọn bọ trên kệ, và khoá bọ đang đấu |
| U5 | U1 | Lưu hoá đơn và chờ lưu xong |
| U5 | U2 | Bảng tỉ lệ và tác dụng của mật nằm ở Spawn |
| U5 | U3 | Thêm kệ, x2 khi cho ăn, và danh sách đồ đẹp |
| U5 | U4 | x2 từ trận đấu, và phải từ chối bán khi đang đấu |
| U6 | U1 tới U5 | Gợi ý, âm thanh, mô hình và đo tốc độ chạm tới mọi màn hình |

## Điểm nối giữa các phần

| Điểm nối | Kiểu | Phần tạo ra | Phần dùng |
|---|---|---|---|
| Hồ sơ người chơi và các thao tác sửa | Dữ liệu dùng chung, chỉ sửa qua PlayerData | U1 | U2, U3, U4, U5, U6 |
| Danh sách loại yêu cầu và thông báo | Sự kiện giữa hai phía | U1 | U2, U3, U4, U5 |
| Danh mục loài, bậc, vợt, món | Dữ liệu chỉ đọc | U2 | U3, U4, U5, U6 |
| Bảng tỉ lệ | Hàm thuần | U2 | U5 |
| Cấp, xu, thưởng | Hàm thuần | U3 | U4, U5 |
| Trạng thái đang đấu | Hỏi qua PlayerData | U3 | U4, U5 |
| Bảng nổi, nút, thanh, nhãn bậc | Thành phần giao diện | U1, U2 | U3, U4, U5, U6 |
| Bản đồ `.rbxl` | File không gộp được | U1 | U2, U3, U6 |

## Khả năng làm song song

Không có hai phần nào độc lập với nhau: mỗi phần đều cần mọi phần trước nó. Chỉ có một thứ tự làm hợp lệ. Điều này là chủ ý, vì một người làm và file bản đồ không gộp được.

## Lát cắt chạy xuyên suốt

U1 là phần đầu tiên và chạy được một mình: nút thử đi từ máy người chơi qua Network và Gateway, tới luật trong `src/shared`, vào hồ sơ, xuống nơi lưu thật, rồi hiện lại trên màn hình sau khi thoát ra vào lại. Nó không cần bọ, rừng hay nhà.

Bằng chứng gồm hai phần: `lune run tests` chạy qua, và chủ dự án tự xác nhận thoát ra vào lại vẫn còn dữ liệu.

**Giới hạn:** Lune không chạy qua Network, Gateway hay nơi lưu thật, nên lệnh kiểm thử chỉ chứng minh phần luật. Việc chạy xuyên suốt dựa hoàn toàn vào lần thử trong game. Delivery Planning chốt cách xác minh cụ thể cho U1.

## Assumptions & Open Questions

None.
