# Rules: u6-polish

```yaml
rules:
  - id: BR1.1
    statement: Mỗi gợi ý hiện đúng một lần cho mỗi tài khoản
    category: constraint
    applies_to: PlayerProfile.seenHints
    trigger: Tình huống của gợi ý xảy ra
    logic: Chưa có hồ sơ thì chờ; khoá đã có trong seenHints hoặc đã hiện trong lần chơi này thì bỏ qua; hiện xong gửi hint.seen
    violation: Không có
    source: FR9.1
  - id: BR1.2
    statement: Server chỉ nhận sáu khoá gợi ý
    category: validation
    applies_to: hint.seen
    trigger: Nhận hint.seen
    logic: Sáu khoá nằm trong BeetleData.hintKeys; bộ kiểm yêu cầu của Gateway trả badRequest cho khoá ngoài danh sách; khoá đã có thì không đổi gì
    violation: badRequest
    source: NFR3
  - id: BR2.1
    statement: Mỗi bước đầu được ghi đúng một lần
    category: constraint
    applies_to: PlayerProfile.funnelSteps
    trigger: Hồ sơ sẵn sàng hoặc đổi; trận bắt đầu
    logic: Đọc funnelSteps trước, chỉ update khi bước chưa ghi; markStep trả về có phải lần đầu; chỉ lần đầu mới gửi LogCustomEvent; lỗi gửi ghi bằng Telemetry
    violation: Không có
    source: FR11.1, FR11.2
  - id: BR3.1
    statement: Mỗi kết quả và mỗi chiêu có tiếng riêng
    category: policy
    applies_to: Sounds
    trigger: Bắt trúng, trượt, bọ bay, lên cấp, thắng, thua, bốn chiêu
    logic: Đang tắt thì không phát; chữ trên màn hình vẫn hiện như cũ
    violation: Không có
    source: FR10.3
```
