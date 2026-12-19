# Quality Gates

Theo `build-and-test-summary.md`, `test-results.md` và `code-summary.md` của từng phần.

## Cổng tự động

| Cổng | Điều kiện đạt |
|---|---|
| Kiểm thử | 0 bài hỏng |
| Độ phủ | Ít nhất 80% số dòng `src/shared` |
| Định dạng | `stylua --check` sạch |
| Tìm lỗi | `selene` 0 lỗi |
| Cây dự án | `rojo sourcemap` mã thoát 0 |

Kho dùng đẩy thẳng lên `main` nên CI báo sau khi đẩy. Trước khi đẩy vẫn chạy bộ lệnh này trên máy.

## Cổng bằng tay trước khi phát hành

1. Thử trong Studio theo `integration-test-instructions.md` (còn nợ).
2. Chủ dự án chơi thử phần bắt và đấu, nói "đạt".
3. Trận hai người, mua thử đủ món, yêu cầu gian lận bị từ chối, bảng tỉ lệ hiện đúng.
4. Đo trên điện thoại.
5. Tập khôi phục bản cũ một lần trên game thử.
