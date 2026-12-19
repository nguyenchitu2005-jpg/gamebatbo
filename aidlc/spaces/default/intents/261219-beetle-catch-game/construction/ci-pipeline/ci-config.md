# CI Config

Theo `code-summary.md` của sáu phần, `build-and-test-summary.md` và `test-results.md`.

## Pipeline

File: `.github/workflows/ci.yml`. Chạy khi đẩy lên `main` và khi có yêu cầu gộp, trên máy Ubuntu, tối đa 10 phút, chỉ có quyền đọc kho.

| Bước | Làm gì |
|---|---|
| Lấy code | `actions/checkout@v4` |
| Cài công cụ | Rokit 1.2.0, rồi đúng phiên bản trong `rokit.toml` |
| Kiểm thử | `lune run tests` |
| Độ phủ | `lune run tools/coverage` |
| Định dạng, lỗi, cây dự án | `stylua --check`, `selene`, `rojo sourcemap` |

## Không làm

- Không đăng game và không giữ khoá bí mật nào: đăng bằng tay từ Studio theo `team.md`.
- Không lưu bản dựng: `rojo build` từ `src/` không có bản đồ.

## Trạng thái

**Chưa chạy lần nào.** Chưa có kho GitHub. Cần chủ dự án tạo kho riêng tư rồi đẩy `main` lên; lần chạy đầu mới cho biết file này đúng.
