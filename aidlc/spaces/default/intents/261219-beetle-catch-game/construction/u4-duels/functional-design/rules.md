# Rules: u4-duels

Luật của phần việc U4, theo `requirements.md`, `stories.md`, `components.md`, `contract-summary.md` và `unit-of-work.md`. Mọi con số nằm trong BeetleData và chỉnh được sau khi chơi thử.

```yaml
rules:
  - id: BR1.1
    statement: Mỗi người chỉ có tối đa một lời mời đang mở, dù là mời đi hay được mời
    category: constraint
    applies_to: DuelInvite
    trigger: Nhận duel.invite
    logic: "Kiểm tra theo thứ tự: hồ sơ người gửi sẵn sàng; người nhận không phải chính mình và còn ở trong server với hồ sơ sẵn sàng; người gửi có ít nhất một con bọ; cả hai không có Activity và không có lời mời đang mở"
    violation: notReady, badRequest (mời chính mình), left, notFound (chưa có bọ), busy
    source: FR5.1, FR5.4
  - id: BR1.2
    statement: Lời mời đóng sau 15 giây
    category: policy
    applies_to: DuelInvite
    trigger: Giờ server tới expiresAt
    logic: Đóng ở cả hai bên với lý do expired
    violation: Không có
    source: FR5.2
  - id: BR1.3
    statement: Lời mời đóng thì cả hai bên biết đúng một lý do
    category: policy
    applies_to: DuelInvite
    trigger: Từ chối, huỷ, một bên rời server, hết hạn
    logic: "declined, duelCancelled, left hoặc expired; trả lời cho lời mời đã đóng nhận expired"
    violation: Không có
    source: FR5.2
  - id: BR1.4
    statement: Không làm phiền một người bằng lời mời liên tục
    category: policy
    applies_to: DuelInvite
    trigger: Nhận duel.invite
    logic: NẾU lời mời trước từ người này tới đúng người đó bị từ chối, hết hạn hoặc bị huỷ chưa tới 15 giây THÌ tooFast
    violation: tooFast
    source: NFR4
  - id: BR1.5
    statement: Chỉ người được mời mới trả lời được, chỉ người mời mới huỷ được
    category: authorization
    applies_to: DuelInvite
    trigger: Nhận duel.answer, duel.cancel
    logic: NẾU inviteId không có hoặc không thuộc người gửi ở đúng vai THÌ notFound
    violation: notFound, lời mời không đổi
    source: NFR3
  - id: BR1.6
    statement: Nhận lời thì cả hai cùng sang bước chọn bọ, hoặc không ai sang
    category: constraint
    applies_to: Duel
    trigger: Nhận duel.answer với accept là true
    logic: Người nhận phải có ít nhất một con bọ; startDuel đổi trạng thái của cả hai trong một lần
    violation: notFound (chưa có bọ, lời mời vẫn mở), busy (lời mời đóng, không ai vào trận)
    source: FR5.2, FR5.4
  - id: BR2.1
    statement: Chọn một con của chính mình trong 20 giây, chọn rồi không đổi
    category: validation
    applies_to: Duel
    trigger: Nhận duel.pick
    logic: "Bọ phải có trong hồ sơ người gửi, trong túi hoặc trên kệ; khoá con đó ngay khi chọn"
    violation: notFound (không phải bọ của mình hoặc sai trận), alreadyLocked, expired
    source: FR5.3, NFR3
  - id: BR2.2
    statement: Hết 20 giây mà có bên chưa chọn thì huỷ, không ai thua
    category: policy
    applies_to: Duel
    trigger: Giờ server tới hạn chọn; một bên rời trong lúc chọn
    logic: Kết thúc cancelled với lý do pickTimeout, youLeft hoặc opponentLeft; không ghi trận, không thưởng
    violation: Không có
    source: FR5.3
  - id: BR2.3
    statement: Hai bọ đấu ở cấp của con thấp hơn
    category: calculation
    applies_to: Fighter
    trigger: Cả hai đã chọn
    logic: "Hệ số là 1 + 0,05 x (cấp chung - 1). Sức đánh = chỉ số gốc x hệ số, làm tròn; máu = (tổng hai chỉ số gốc x hệ số, làm tròn) trừ sức đánh, để tổng không bị lệch vì làm tròn hai lần; không ghi gì vào hồ sơ"
    violation: Không có
    source: FR6.5
  - id: BR2.4
    statement: Bọ mạnh nhất hơn bọ yếu nhất tối đa 10% tổng chỉ số ở cùng cấp
    category: constraint
    applies_to: Species.stats
    trigger: Chạy kiểm thử
    logic: "Máu cộng sức đánh là 200, 205, 210, 215, 220 theo bậc; kiểm thử so cả 12 loài ở mọi cấp từ 1 tới 20 sau khi làm tròn"
    violation: Kiểm thử hỏng
    source: FR6.6
  - id: BR3.1
    statement: Mỗi lượt 8 giây, hết giờ chưa chọn thì tính là Thủ
    category: policy
    applies_to: Duel
    trigger: Bắt đầu lượt; giờ server tới hạn
    logic: Cả hai chốt thì lượt xong ngay; server nhận chiêu tới 0,25 giây sau hạn để bù độ trễ, rồi mới tính Thủ
    violation: Không có
    source: FR6.1
  - id: BR3.2
    statement: Chiêu đã chốt không đổi được và đối thủ không biết trước
    category: constraint
    applies_to: Duel
    trigger: Nhận duel.move
    logic: Chỉ báo cho đối thủ là đã chốt; DuelView của một người không bao giờ chứa chiêu đối thủ của lượt đang chạy; lượt đã tính xong thì khoá, chiêu tới trong 2 giây hiện kết quả bị từ chối
    violation: alreadyLocked, expired
    source: FR6.1
  - id: BR3.3
    statement: Chiêu chỉ tính cho đúng trận và đúng lượt
    category: validation
    applies_to: Duel
    trigger: Nhận duel.move
    logic: "Kiểm tra theo thứ tự: người gửi ở trong trận đó; trận đang đấu, turn là lượt hiện tại và lượt chưa tính; move là một trong 4 chiêu; chưa chốt; Hất thì đủ 3 sức"
    violation: notFound, expired, badRequest, alreadyLocked, notEnoughStamina
    source: FR6.1, FR6.3, NFR3
  - id: BR3.4
    statement: Sức cộng 1 ở đầu mỗi lượt, tối đa 5; Hất tốn 3
    category: calculation
    applies_to: Fighter.stamina
    trigger: Bắt đầu lượt, tính kết quả lượt
    logic: Bắt đầu từ 0, nên Hất dùng được sớm nhất ở lượt 3
    violation: Không có
    source: FR6.3, A1
  - id: BR3.5
    statement: Sát thương theo bảng 16 cặp chiêu
    category: calculation
    applies_to: Fighter.health
    trigger: Cả hai chiêu đã chốt
    logic: "D = sức đánh chia 5, làm tròn. Thắng lượt gây D và không mất máu; cùng Húc hoặc cùng Kẹp thì mỗi bên nhận nửa D của đối thủ; cùng Thủ thì không ai mất máu; Hất gặp Húc hoặc Kẹp gây 2D và nhận D; Hất gặp Thủ gây nửa D và không mất máu; cùng Hất thì mỗi bên nhận 2D. Nửa D làm tròn lên. Máu không xuống dưới 0"
    violation: Không có
    source: FR6.2, A7
  - id: BR3.6
    statement: Không có may rủi
    category: constraint
    applies_to: Duel
    trigger: Tính kết quả
    logic: Battle không nhận hàm ngẫu nhiên; cùng bọ và cùng chuỗi chiêu cho cùng kết quả
    violation: Kiểm thử hỏng
    source: FR6.8
  - id: BR4.1
    statement: Trận kết thúc khi có bên hết máu hoặc sau 15 lượt
    category: policy
    applies_to: Duel
    trigger: Xong một lượt
    logic: "Một bên hết máu thì bên kia thắng, cả hai cùng hết thì hoà. Sau lượt 15 so phần trăm máu bằng phép nhân chéo số nguyên; bằng nhau thì hoà"
    violation: Không có
    source: FR6.4, A2
  - id: BR4.2
    statement: Rời trận đang đấu là thua
    category: policy
    applies_to: Duel
    trigger: Nhận duel.leave; người chơi rời server
    logic: Trận đóng ngay, người ở lại thắng với lý do opponentLeft và nhận thưởng sau 2 giây (BR4.3); không ghi gì vào hồ sơ người rời
    violation: Không có
    source: FR6.7
  - id: BR4.3
    statement: Server tắt hoặc có lỗi thì trận bị huỷ, không ai được hay mất gì
    category: policy
    applies_to: Duel
    trigger: Server bắt đầu đóng; một bước của trận gặp lỗi
    logic: "game:BindToClose đặt cờ đang đóng và bỏ mọi trận. Vì không chắc cờ được đặt trước khi người đầu tiên bị ngắt, việc rời trận không ghi gì ngay: thưởng cho người ở lại chỉ được trao sau 2 giây, khi cờ vẫn chưa đặt và người đó còn ở trong server. Có lỗi thì báo cancelled với lý do serverError và ghi lỗi"
    violation: Không có
    source: A4, AC4.4.5
  - id: BR4.4
    statement: Mọi cách kết thúc đều nhả người chơi và bọ
    category: constraint
    applies_to: Activity
    trigger: Trận kết thúc
    logic: Có kết quả hoặc bị huỷ thì showResult, bọ được nhả ngay; đóng kết quả, sau 30 giây hoặc rời game thì hết bận
    violation: Không có
    source: FR5.4
  - id: BR5.1
    statement: Cả hai nhận thưởng, bên thắng nhiều hơn
    category: calculation
    applies_to: PlayerProfile
    trigger: Trận kết thúc với thắng, thua hoặc hoà
    logic: "Thắng 80 xu và 60 kinh nghiệm, hoà 50 và 40, thua 30 và 25, là số gốc; chỉ applyDuelReward gọi gainedXp, đúng một lần, rồi cộng vào con bọ đã đấu"
    violation: Không có
    source: FR7.1
  - id: BR5.2
    statement: Mỗi cặp có tối đa 3 trận có thưởng trong 60 phút gần nhất
    category: constraint
    applies_to: RewardedDuel
    trigger: Trận kết thúc; hiện danh sách mời; nhận lời mời
    logic: Lượt còn lại là số nhỏ hơn giữa hai hồ sơ, tính lại ngay lúc trao thưởng; hết lượt thì không thưởng và không ghi
    violation: Không có
    source: FR7.2, A5
  - id: BR5.3
    statement: Trận có thưởng được ghi vào hồ sơ mỗi người nhận thưởng đúng một lần
    category: constraint
    applies_to: RewardedDuel
    trigger: Trao thưởng
    logic: Cộng xu, cộng kinh nghiệm và ghi trận trong một lần sửa hồ sơ; duelId đã có thì không cộng; người rời trận không nhận và không bị ghi, trận vẫn tính cho cặp đó vì lượt còn lại lấy số nhỏ hơn của hai hồ sơ (BR5.2); dọn trận cũ hơn 60 phút
    violation: Không có
    source: FR7.2, A3
  - id: BR5.4
    statement: Không bao giờ cược bọ hay vật phẩm
    category: constraint
    applies_to: PlayerProfile
    trigger: Trận kết thúc
    logic: Phần trao thưởng chỉ đổi coins, beetles của con đã đấu (level, xp) và rewardedDuels
    violation: Kiểm thử hỏng
    source: FR7.3
  - id: BR6.1
    statement: Màn hình chỉ hiện điều server đã gửi
    category: policy
    applies_to: M9 tới M13
    trigger: Nhận thông báo của trận
    logic: Đồng hồ tính theo giờ đồng bộ; thông báo của lượt cũ bị bỏ qua; quá 5 giây sau hạn mà không có gì thì hỏi duel.state
    violation: Không có
    source: FR6.1
  - id: BR6.2
    statement: Trong trận và ở màn hình kết quả thì HUD bị ẩn
    category: policy
    applies_to: M1, M11, M12, M13
    trigger: Vào bước chọn bọ; đóng kết quả
    logic: Ẩn HUD, đóng các bảng đang mở; đóng M13 hoặc trận bị huỷ thì hiện lại
    violation: Không có
    source: FR8.10
  - id: BR6.3
    statement: Trong trận không thao tác được với bọ
    category: policy
    applies_to: M4, M7
    trigger: Từ lúc chọn bọ tới lúc đóng kết quả
    logic: Không mở được bảng nào khác, kể cả từ gợi ý ở cửa nhà; server vẫn trả busy nếu có yêu cầu lên con đang đấu (BR5.3 của U3)
    violation: busy
    source: FR4.2, FR4.4
```

| Nhóm | Nội dung |
|---|---|
| BR1 | Lời mời |
| BR2 | Chọn bọ, cùng cấp |
| BR3 | Lượt đấu |
| BR4 | Kết thúc trận |
| BR5 | Thưởng |
| BR6 | Màn hình |
