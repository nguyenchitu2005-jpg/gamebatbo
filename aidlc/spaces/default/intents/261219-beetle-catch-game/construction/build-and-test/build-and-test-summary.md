# Build and Test Summary

Theo `code-generation-plan.md`, `unit-test-instructions.md` và `code-summary.md` của sáu phần việc.

## Tình trạng

| Việc | Trạng thái |
|---|---|
| Dựng | Qua |
| Kiểm thử luật (Lune) | 213 đạt, 0 hỏng |
| Độ phủ `src/shared` | 100%, mức tối thiểu 80% |
| Định dạng và tìm lỗi | Qua |
| Thử trong Studio | Chưa chạy |

Loại kiểm thử đã có hướng dẫn: kiểm thử đơn vị (từng phần) và kiểm thử tích hợp (`integration-test-instructions.md`). Chiến lược là Standard nên không lập hướng dẫn riêng về hiệu năng và bảo mật; bảo mật được thử bằng kiểm thử yêu cầu và kịch bản gian lận.

## Target Verification Matrix

| Target ID | Source | Expected | Actual | Evidence | Owning Stage | Verdict |
|---|---|---|---|---|---|---|
| T1 | Testing Contract, `team.md` | Ít nhất 80% số dòng `src/shared` | 100% | `lune run tools/coverage` | build-and-test | Met |
| T2 | `team.md` Testing Posture | Luật chơi có kiểm thử Lune chạy qua | 213 đạt, 0 hỏng | `lune run tests` | build-and-test | Met |
| T3 | `team.md` Way of Working | Định dạng và kiểm tra lỗi qua | Sạch | `stylua`, `selene` | build-and-test | Met |
| T4 | Testing Contract | Chạy kiểm thử trong CI trước khi gộp | CI chưa lập | CI Pipeline, bước sau trong kế hoạch | ci-pipeline | N/A |
| T5 | Testing Contract (ordering) | Server và màn hình được thử trong Studio theo danh sách | Chưa chạy | Không có Studio kết nối | build-and-test | Unverified |

## Mức sẵn sàng

- Sẵn để dựng: có.
- Sẵn để thử trong Studio: có.
- Sẵn để phát hành: **chưa**.

## Việc còn lại

- Thử trong Studio theo danh sách; chủ dự án chơi thử phần bắt và đấu rồi nói "đạt".
- Tạo game thử riêng tư và kho GitHub riêng tư.
- 12 mô hình bọ, đo trên điện thoại, xem chữ hai ngôn ngữ.
- Tạo món Robux và mua thử.
- Câu gợi ý ở rừng nhắc mũi tên nhưng lúc hiện không có mũi tên.
