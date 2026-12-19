# Build Instructions

Theo `code-generation-plan.md`, `code-summary.md` và `unit-test-instructions.md` của sáu phần việc.

## Cài đặt

```bash
rokit install
```

Rokit cài đúng phiên bản ghi trong `rokit.toml` (Rojo, Lune, StyLua, selene, luau). ProfileStore đã chép sẵn trong `src/server/vendor/`. Không cần biến môi trường hay khoá bí mật.

## Dựng

| Việc | Lệnh |
|---|---|
| Dựng thử từ code | `rojo build default.project.json -o <tệp.rbxl>` |
| Kiểm tra cây dự án | `rojo sourcemap default.project.json` |
| Chép code vào file bản đồ | `lune run tools/syncPlace` |

File chơi thật là `place/gamebatbo.rbxl` (có bản đồ và hình). Bản `rojo build` chỉ có code, không dùng để đăng.

## Kiểm tra trước khi đưa code vào `main`

```bash
lune run tests && lune run tools/coverage && stylua --check src tests tools && selene src tests tools && rojo sourcemap default.project.json
```

## Khi gặp lỗi

- `syncPlace` từ chối vì có file khoá: đóng Studio rồi chạy lại.
- Đang mở bản đồ cũ trong Studio: đóng mà không lưu, rồi mở lại.
