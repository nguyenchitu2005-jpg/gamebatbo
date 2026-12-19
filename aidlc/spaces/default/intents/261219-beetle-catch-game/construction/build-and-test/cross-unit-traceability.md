# Cross-Unit Traceability

Kết quả của `aidlc engine sensor-traceability --stage build-and-test`, theo `code-summary.md` của sáu phần. "Đã có" nghĩa là đã có code, chưa phải đã thử trên Roblox. `code-generation-plan.md` và `unit-test-instructions.md` của từng phần ghi cách dựng và thử.

## Kết luận

**Chưa đạt:** còn 20 mã chưa được phủ, đều là việc đã để lại có chủ đích ở phần 6.

## Đã phủ

| Nhóm | Phần xây | Nơi chính |
|---|---|---|
| FR1, AC1.x, NFR7 tới NFR9 | u1-foundation | `PlayerData`, `ProfileRules`, `tests` |
| FR2, AC2.x, NFR5 | u2-forest | `Spawn`, `Forest`, `CatchUI` |
| FR3, FR4, AC3.x | u3-homes | `Homes`, `ProfileRules`, `Progression` |
| FR5 tới FR7, AC4.x | u4-duels | `Battle`, `Duels`, `DuelUI` |
| FR8, AC5.x | u5-shop | `Shop`, `ShopUI` |
| FR9.1, FR10.3, AC6.1, AC6.4, AC6.6.2, AC6.6.3 | u6-polish | `Hints`, `Sounds`, `PlayerData` |
| AC6.2.1, AC6.2.2 | u1-foundation | `Strings` |
| NFR3, NFR4, NFR6, AC7.x | u1, u2, u4, u5 | `Requests`, `Forest`, `Duels`, `Shop` |

## Chưa phủ

| Mã | Lý do | Ai làm tiếp |
|---|---|---|
| FR10.1, FR10.2, AC6.3.1 tới AC6.3.3 | Chơi thử rồi mới làm 12 mô hình | Chủ dự án, rồi u6 |
| NFR1, NFR2, AC6.5.1, AC6.5.2, AC6.7.1 | Cần đo trên điện thoại | Chủ dự án |
| NFR10, AC6.8.1 tới AC6.8.4 | Cần xem trên Studio và điện thoại; phím 1 tới 4 đã có code | Thử trong Studio |
| FR9.2, AC6.2.3 | Xem chữ hai ngôn ngữ trên màn hình | Thử trong Studio |
| FR11.1, FR11.2, AC6.6.1 | Roblox tự tính tỉ lệ quay lại khi có người chơi | Sau phát hành |

Các phần 1 tới 5 có ghi một số tiêu chí là "chuyển cho u6-polish" (mô hình bọ); u6 chưa xây, nên vẫn tính là chưa phủ.
