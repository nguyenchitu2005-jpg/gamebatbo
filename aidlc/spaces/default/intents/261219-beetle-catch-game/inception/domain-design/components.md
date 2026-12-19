# Components

Các thành phần code của game, theo `requirements.md`, `stories.md`, `team-practices.md` và cấu trúc đã chốt trong `docs/y-tuong-game.md`. Lý do của từng quyết định lớn nằm ở `decisions.md`.

Khối dưới đây là bản gốc; các bảng và sơ đồ phía sau được rút ra từ nó.

```yaml
components:
  - name: BeetleData
    summary: Mọi con số và danh mục của game, nằm chung một chỗ
    behaviour: >
      Chỉ chứa dữ liệu, không có luật. Gồm 12 loài, 5 bậc với tỉ lệ gốc và hệ số khi dùng mật,
      vợt, thức ăn, đồ trang trí, và các con số cân bằng. Đổi một con số ở đây thì mọi nơi đổi theo.
      Mã của mọi mục không bao giờ đổi sau khi đã phát hành, vì hồ sơ người chơi lưu các mã đó.
    responsibilities:
      - Danh mục loài, bậc, vợt, thức ăn, đồ trang trí
      - Con số cân bằng
    depends_on: []
    dependents:
      - component: Spawn
        interaction: Đọc tỉ lệ bậc, độ rộng vùng trúng và tốc độ cảnh giác
      - component: Battle
        interaction: Đọc chỉ số loài và sát thương
      - component: Progression
        interaction: Đọc mốc kinh nghiệm, mức xu và mức thưởng
      - component: ProfileRules
        interaction: Đọc giá, sức chứa và kiểm tra mã có tồn tại
      - component: HomeUI
        interaction: Hiện danh mục, giá và tác dụng
    entities:
      - name: Species
        identifier: speciesId
        attributes: [speciesId, nameKey, tierId, stats, modelName]
      - name: RarityTier
        identifier: tierId
        attributes: [tierId, nameKey, stars, baseWeight, luckMultiplier, hitZoneWidth]
      - name: Racket
        identifier: racketId
        attributes: [racketId, nameKey, coinPrice, hitZoneBonus]
      - name: Food
        identifier: foodId
        attributes: [foodId, nameKey, coinPrice, xp]
      - name: Cosmetic
        identifier: cosmeticId
        attributes: [cosmeticId, nameKey, kind, coinPrice, productKey]

  - name: Spawn
    summary: Luật xuất hiện và luật bắt bọ
    behaviour: >
      Logic thuần. Quay bậc và loài từ nguồn ngẫu nhiên được truyền vào, nên kiểm thử cố định được hạt giống.
      Trả về bảng tỉ lệ gốc và tỉ lệ khi dùng mật từ chính dữ liệu dùng để quay. Tính mức cảnh giác theo
      tốc độ và khoảng cách, vị trí vạch theo thời gian, độ rộng vùng trúng theo bậc và vợt, và kết luận trúng hay trượt.
    responsibilities:
      - Quay bậc và loài
      - Bảng tỉ lệ để công bố
      - Mức cảnh giác, vạch canh giờ, kết quả trúng hoặc trượt
    depends_on:
      - component: BeetleData
        interaction: Đọc tỉ lệ bậc, độ rộng vùng trúng và tốc độ cảnh giác
        style: sync
    dependents:
      - component: Forest
        interaction: Quay bọ mới và chấm kết quả vung vợt
      - component: CatchUI
        interaction: Vẽ vạch và vùng trúng bằng cùng công thức với server
      - component: ShopUI
        interaction: Lấy bảng tỉ lệ để hiện trước khi mua và khi đang dùng
    entities: []

  - name: Battle
    summary: Luật và vòng đời một trận đấu
    behaviour: >
      Logic thuần, không có may rủi, nhận thời gian từ ngoài. Đưa hai bọ về cấp của con thấp hơn, tính kết quả 16 cặp chiêu,
      cộng và trừ sức, kết thúc khi hết máu hoặc sau 15 lượt, và kết luận thắng, thua hay hoà.
      Giữ các mốc thời gian của trận, gồm chọn bọ 20 giây, lượt 8 giây, hết giờ tính Thủ, chốt chiêu và rời trận.
    responsibilities:
      - Chỉ số sau khi đưa về cùng cấp
      - Kết quả từng lượt và cả trận
      - Các bước của trận và điều kiện chuyển bước
    depends_on:
      - component: BeetleData
        interaction: Đọc chỉ số loài và sát thương
        style: sync
    dependents:
      - component: Duels
        interaction: Chuyển bước của trận và tính kết quả từng lượt
    entities: []

  - name: Progression
    summary: Luật lên cấp, xu và thưởng
    behaviour: >
      Logic thuần. Tính cấp từ kinh nghiệm, xu của kệ theo thời gian ở trong game, thưởng trận đấu,
      giới hạn 3 trận có thưởng trong 60 phút gần nhất cho mỗi cặp, hệ số x2, và thời gian mật còn lại.
    responsibilities:
      - Cấp và kinh nghiệm
      - Xu từ kệ và thưởng trận đấu
      - Giới hạn thưởng theo cặp
      - Cộng dồn và trừ thời gian mật
    depends_on:
      - component: BeetleData
        interaction: Đọc mốc kinh nghiệm, mức xu và mức thưởng
        style: sync
    dependents:
      - component: ProfileRules
        interaction: Tính cấp mới, xu từ kệ, thưởng và thời gian mật khi sửa hồ sơ
      - component: Duels
        interaction: Tính thưởng và biết cặp này còn lượt thưởng hay không
      - component: HomeUI
        interaction: Hiện trước cấp sau khi cho ăn
    entities: []

  - name: ProfileRules
    summary: Hình dạng hồ sơ người chơi và mọi luật sửa hồ sơ
    behaviour: >
      Logic thuần, nhận một hồ sơ và một thao tác, trả về thành công hoặc lý do từ chối. Giữ các điều luôn đúng:
      xu không âm; mỗi bọ ở đúng một nơi; túi và kệ không vượt sức chứa; một hoá đơn chỉ cộng một lần;
      món mua một lần không mua lại; một đồ trang trí chỉ ở một chỗ. Nâng hồ sơ cũ lên bản mới bằng cách chỉ thêm trường.
      Gặp schemaVersion lớn hơn bản đang chạy thì vẫn mở, không hạ số phiên bản và không xoá trường lạ khi lưu.
      Giữ 100 hoá đơn gần nhất và chỉ giữ trận có thưởng trong 60 phút gần nhất.
    responsibilities:
      - Hồ sơ mặc định và nâng cấp hồ sơ cũ
      - Thêm, dời, cho ăn, thả bọ
      - Cộng trừ xu, mua bằng xu, đặt đồ trang trí
      - Một nhịp thời gian, gồm trừ mật và cộng xu từ kệ
      - Áp dụng hoá đơn, vé và thời gian mật
      - Ghi trận có thưởng, gợi ý đã xem và các bước đầu
      - Dọn hoá đơn và trận có thưởng đã cũ
    depends_on:
      - component: BeetleData
        interaction: Đọc giá, sức chứa và kiểm tra mã có tồn tại
        style: sync
      - component: Progression
        interaction: Tính cấp mới, xu từ kệ, thưởng và thời gian mật khi sửa hồ sơ
        style: sync
    dependents:
      - component: PlayerData
        interaction: Áp dụng mọi thay đổi lên hồ sơ
    entities:
      - name: PlayerProfile
        identifier: userId
        attributes: [userId, schemaVersion, coins, coinRemainder, beetles, nextBeetleNumber, ownedRackets, activeRacket, ownedCosmetics, activeRacketSkin, decorSlots, ownedPasses, luckSecondsLeft, receipts, rewardedDuels, seenHints, funnelSteps]
        references:
          - entity: Beetle
            owned_by: ProfileRules
            relationship: mỗi PlayerProfile chứa các Beetle của mình
          - entity: ReceiptRecord
            owned_by: ProfileRules
            relationship: mỗi PlayerProfile chứa các hoá đơn đã xử lý của mình
          - entity: RewardedDuel
            owned_by: ProfileRules
            relationship: mỗi PlayerProfile chứa các trận đã nhận thưởng gần đây
          - entity: Cosmetic
            owned_by: BeetleData
            relationship: decorSlots ghi cosmeticId theo số chỗ đặt
      - name: Beetle
        identifier: beetleId
        attributes: [beetleId, speciesId, level, xp, shelf]
        references:
          - entity: Species
            owned_by: BeetleData
            relationship: mỗi Beetle thuộc đúng một Species
      - name: ReceiptRecord
        identifier: purchaseId
        attributes: [purchaseId, productKey, grantedAt]
      - name: RewardedDuel
        identifier: duelId
        attributes: [duelId, opponentUserId, rewardedAt]

  - name: PlayerData
    summary: Cửa duy nhất tới hồ sơ người chơi trên server
    behaviour: >
      Tải và khoá hồ sơ khi vào game, lưu định kỳ và khi rời game. Chưa tải được thì từ chối mọi thao tác và không ghi đè.
      Mọi thay đổi đi qua ProfileRules rồi được gửi cho máy của chính người chơi đó. Chạy một nhịp chung cho mỗi hồ sơ
      đang mở để trừ thời gian mật và cộng xu từ kệ. Giữ trạng thái "đang đấu" của từng người, nên bọ đang đấu
      không cho ăn, thả hay dời được, và cửa hàng biết khi nào phải từ chối. Trạng thái này được nhả khi người chơi
      đóng kết quả, sau 30 giây kể từ lúc trận kết thúc, hoặc khi rời game. Có thao tác "đổi rồi chờ lưu xong" dành cho hoá đơn.
    responsibilities:
      - Tải, khoá, lưu và nhả hồ sơ
      - Áp dụng thay đổi và báo cho người chơi
      - Nhịp thời gian của mật và xu từ kệ
      - Trạng thái đang đấu và bọ bị khoá
      - Báo các bước đầu và lỗi lưu, tải
    depends_on:
      - component: ProfileRules
        interaction: Áp dụng mọi thay đổi lên hồ sơ
        style: sync
      - component: Gateway
        interaction: Gửi hồ sơ mới cho người chơi và nhận báo đã xem gợi ý
        style: event
      - component: Telemetry
        interaction: Ghi lỗi lưu, lỗi tải và các bước đầu
        style: event
    dependents:
      - component: Forest
        interaction: Hỏi chỗ trống, vợt và mật; thêm bọ vừa bắt
      - component: Homes
        interaction: Dời, cho ăn, thả bọ; mua bằng xu
      - component: Duels
        interaction: Đọc bọ, đặt và nhả trạng thái đang đấu, cộng thưởng và ghi trận có thưởng
      - component: Shop
        interaction: Hỏi món đã có và trạng thái đang đấu; áp dụng hoá đơn và vé
    external_dependencies:
      - name: ProfileStore
        kind: other
        purpose: Khoá phiên và lưu hồ sơ; là thư viện chép vào dự án
      - name: Roblox DataStoreService
        kind: database
        purpose: Nơi lưu thật phía sau ProfileStore
    entities:
      - name: PlayerActivity
        identifier: userId
        attributes: [userId, state, duelId, beetleId, since]
        references:
          - entity: Beetle
            owned_by: ProfileRules
            relationship: mỗi PlayerActivity khoá tối đa một Beetle trong lúc đấu

  - name: Network
    summary: Quy ước liên lạc dùng chung cho hai phía
    behaviour: >
      Giữ danh sách mọi loại yêu cầu và thông báo cùng kiểu dữ liệu của chúng. Phần dành cho máy người chơi
      gửi yêu cầu, nhận trả lời và nghe thông báo. Không chứa code chỉ có trên server, nên chạy được ở cả hai phía.
    responsibilities:
      - Danh sách loại yêu cầu, thông báo và kiểu dữ liệu
      - Gửi yêu cầu và nghe thông báo ở máy người chơi
    depends_on: []
    dependents:
      - component: Gateway
        interaction: Đọc danh sách loại yêu cầu và kiểu dữ liệu
      - component: Interface
        interaction: Nhận hồ sơ mới, báo đã xem gợi ý
      - component: CatchUI
        interaction: Gửi ý định vung vợt, nhận bọ của mình
      - component: HomeUI
        interaction: Gửi thao tác ở nhà và túi
      - component: DuelUI
        interaction: Gửi lời mời và chiêu, nhận trạng thái trận
      - component: ShopUI
        interaction: Gửi yêu cầu mua, nhận kết quả
    external_dependencies:
      - name: Roblox RemoteEvent và RemoteFunction
        kind: other
        purpose: Đường truyền giữa máy người chơi và server
    entities: []

  - name: Gateway
    summary: Cổng duy nhất trên server cho mọi yêu cầu từ máy người chơi
    behaviour: >
      Mỗi phần xử lý đăng ký loại yêu cầu mình nhận cùng mức gửi tối đa. Yêu cầu lạ, sai kiểu hoặc vượt mức
      bị bỏ qua trước khi tới phần xử lý. Người gửi luôn do Roblox xác định, không lấy từ nội dung yêu cầu.
      Mọi yêu cầu được trả lời bằng thành công hoặc một mã lý do.
    responsibilities:
      - Kiểm tra kiểu và tốc độ gửi
      - Trả lời yêu cầu và gửi thông báo tới một hoặc nhiều người chơi
    depends_on:
      - component: Network
        interaction: Đọc danh sách loại yêu cầu và kiểu dữ liệu
        style: sync
      - component: Telemetry
        interaction: Đếm yêu cầu bị từ chối bất thường
        style: event
    dependents:
      - component: PlayerData
        interaction: Gửi hồ sơ mới cho người chơi và nhận báo đã xem gợi ý
      - component: Forest
        interaction: Nhận ý định vung vợt, gửi bọ và mức cảnh giác
      - component: Homes
        interaction: Nhận thao tác ở nhà, gửi thay đổi của kệ cho mọi người
      - component: Duels
        interaction: Nhận lời mời, chọn bọ, chọn chiêu; gửi trạng thái trận
      - component: Shop
        interaction: Nhận yêu cầu mua, gửi tình trạng và kết quả
    external_dependencies:
      - name: Roblox RemoteEvent và RemoteFunction
        kind: other
        purpose: Đường truyền giữa máy người chơi và server
    entities: []

  - name: Forest
    summary: Bọ hoang riêng của từng người và việc bắt bọ
    behaviour: >
      Mỗi người chơi có danh sách bọ hoang riêng, chỉ server giữ và chỉ gửi cho chủ của nó.
      Server tự đo vị trí và tốc độ nhân vật để tính cảnh giác, tự ghi lúc vạch bắt đầu chạy và tự chấm kết quả.
      Từ chối khi ở quá xa, túi đầy hoặc bọ không phải của người gửi. Hỏi mật còn hay hết mỗi lần quay bọ mới.
    responsibilities:
      - Sinh và dọn bọ hoang cho từng người
      - Theo dõi cảnh giác, cho bọ bay mất kèm lý do
      - Chấm vung vợt và giao bọ bắt được
    depends_on:
      - component: Spawn
        interaction: Quay bọ mới và chấm kết quả vung vợt
        style: sync
      - component: PlayerData
        interaction: Hỏi chỗ trống, vợt và mật; thêm bọ vừa bắt
        style: sync
      - component: Gateway
        interaction: Nhận ý định vung vợt, gửi bọ và mức cảnh giác
        style: event
    dependents: []
    entities:
      - name: WildBeetle
        identifier: wildId
        attributes: [wildId, ownerUserId, speciesId, position, alertLevel, barStartedAt, missCount]
        references:
          - entity: Species
            owned_by: BeetleData
            relationship: mỗi WildBeetle thuộc đúng một Species

  - name: Homes
    summary: Nhà, kệ, nuôi bọ và tiêu xu
    behaviour: >
      Cấp một trong 12 nhà khi vào và trả lại khi rời. Chỉ chủ nhà sửa được kệ và đồ trang trí; mọi người đều xem được.
      Nhận các thao tác cho ăn, thả, mua vợt và đồ trang trí bằng xu, rồi giao cho PlayerData quyết định.
      Xu từ kệ do PlayerData cộng theo nhịp chung, không phải ở đây.
    responsibilities:
      - Cấp và trả nhà
      - Dựng bọ trên kệ và đồ trang trí cho mọi người thấy
      - Thao tác nuôi bọ và mua bằng xu
    depends_on:
      - component: PlayerData
        interaction: Dời, cho ăn, thả bọ; mua bằng xu
        style: sync
      - component: Gateway
        interaction: Nhận thao tác ở nhà, gửi thay đổi của kệ cho mọi người
        style: event
    dependents: []
    entities:
      - name: HomeSlot
        identifier: homeNumber
        attributes: [homeNumber, ownerUserId]
        references:
          - entity: PlayerProfile
            owned_by: ProfileRules
            relationship: mỗi HomeSlot có tối đa một PlayerProfile làm chủ

  - name: Duels
    summary: Lời mời và trận đấu đang diễn ra
    behaviour: >
      Mỗi người tối đa một lời mời đi và một trận. Lời mời hết hạn sau 15 giây, chọn bọ trong 20 giây, mỗi lượt 8 giây
      theo giờ server. Chiêu đã chốt không đổi được và không gửi cho đối thủ trước khi lượt kết thúc.
      Thoát trận là thua và không có thưởng. Các mốc thời gian và bước của trận do Battle quyết định; ở đây chỉ nối với người chơi.
      Trạng thái trận chỉ nằm trong bộ nhớ, nên server tắt thì trận bị huỷ và hồ sơ không đổi.
      Mọi cách kết thúc, kể cả khi có lỗi, đều nhả trạng thái đang đấu của cả hai.
    responsibilities:
      - Lời mời và hết hạn lời mời
      - Đưa thời gian và lựa chọn của người chơi vào Battle
      - Đặt và nhả trạng thái đang đấu
      - Trao thưởng cho từng bên đúng một lần
    depends_on:
      - component: Battle
        interaction: Chuyển bước của trận và tính kết quả từng lượt
        style: sync
      - component: Progression
        interaction: Tính thưởng và biết cặp này còn lượt thưởng hay không
        style: sync
      - component: PlayerData
        interaction: Đọc bọ, đặt và nhả trạng thái đang đấu, cộng thưởng và ghi trận có thưởng
        style: sync
      - component: Gateway
        interaction: Nhận lời mời, chọn bọ, chọn chiêu; gửi trạng thái trận
        style: event
    dependents: []
    entities:
      - name: DuelInvite
        identifier: inviteId
        attributes: [inviteId, fromUserId, toUserId, expiresAt]
      - name: Duel
        identifier: duelId
        attributes: [duelId, userIds, beetleIds, turn, turnEndsAt, health, stamina, lockedMoves, outcome]
        references:
          - entity: Beetle
            owned_by: ProfileRules
            relationship: mỗi Duel dùng hai Beetle, mỗi bên một con

  - name: Shop
    summary: Bán bốn món Robux
    behaviour: >
      Chọn mã sản phẩm theo game đang chạy. Chỉ mở hộp thanh toán khi người chơi không ở trạng thái đang đấu, chưa có
      món mua một lần đó và không có giao dịch chưa xong của cùng món; với mật thì phải kiểm tra được là không bị hạn chế. Hoá đơn được áp dụng vào hồ sơ và lưu xong rồi mới xác nhận với Roblox;
      chưa lưu được thì không xác nhận để Roblox gửi lại. Vé vĩnh viễn được hỏi lại Roblox mỗi lần vào game.
    responsibilities:
      - Bảng sản phẩm của từng game
      - Kiểm tra hạn chế vật phẩm ngẫu nhiên
      - Mở thanh toán, xử lý hoá đơn và vé
    depends_on:
      - component: PlayerData
        interaction: Hỏi món đã có và trạng thái đang đấu; áp dụng hoá đơn và vé
        style: sync
      - component: Gateway
        interaction: Nhận yêu cầu mua, gửi tình trạng và kết quả
        style: event
      - component: Telemetry
        interaction: Ghi lỗi xử lý hoá đơn
        style: event
    dependents: []
    external_dependencies:
      - name: Roblox MarketplaceService
        kind: third-party-api
        purpose: Giá, hộp thanh toán, hoá đơn và vé vĩnh viễn
      - name: Roblox PolicyService
        kind: third-party-api
        purpose: Biết người chơi có bị hạn chế vật phẩm ngẫu nhiên trả phí hay không
    entities:
      - name: RobuxProduct
        identifier: productKey
        attributes: [productKey, kind, testGameId, publicGameId, grant]

  - name: Telemetry
    summary: Ghi lỗi và các bước đầu của người chơi
    behaviour: >
      Ghi lỗi kèm loại lỗi và nơi xảy ra, không kèm tên hay nội dung riêng của người chơi.
      Ghi lỗi thất bại thì bỏ qua, không bao giờ làm hỏng việc đang chạy.
    responsibilities:
      - Nhật ký lỗi lưu, tải, hoá đơn
      - Các bước đầu của người chơi mới
    depends_on: []
    dependents:
      - component: PlayerData
        interaction: Ghi lỗi lưu, lỗi tải và các bước đầu
      - component: Gateway
        interaction: Đếm yêu cầu bị từ chối bất thường
      - component: Shop
        interaction: Ghi lỗi xử lý hoá đơn
    external_dependencies:
      - name: Roblox AnalyticsService
        kind: third-party-api
        purpose: Biểu đồ các bước đầu; tỉ lệ quay lại do Roblox tự đo
    entities: []

  - name: Strings
    summary: Mọi câu chữ ở tiếng Việt và tiếng Anh
    behaviour: >
      Logic thuần. Chọn tiếng Việt khi tài khoản dùng tiếng Việt, còn lại dùng tiếng Anh.
      Thay chỗ trống trong câu bằng giá trị. Kiểm thử báo hỏng khi một khoá thiếu một trong hai bản.
    responsibilities:
      - Bảng câu chữ
      - Chọn ngôn ngữ và điền giá trị
    depends_on: []
    dependents:
      - component: Interface
        interaction: Lấy mọi chữ để hiện
    entities:
      - name: TextEntry
        identifier: key
        attributes: [key, vi, en]

  - name: Interface
    summary: Nền chung của giao diện
    behaviour: >
      Giữ bản sao hồ sơ chỉ để hiện. Quản lý một bảng mỗi lúc và việc quay lại bảng trước, khung hỏi lại, nút, thanh,
      nhãn bậc, gợi ý một lần và âm thanh. Ẩn HUD trong trận. Không tự đổi số liệu trước khi server xác nhận.
    responsibilities:
      - HUD, bảng nổi, khung hỏi lại
      - Nút, thanh, ô bọ, nhãn bậc, bảng màu
      - Gợi ý người mới và âm thanh
    depends_on:
      - component: Strings
        interaction: Lấy mọi chữ để hiện
        style: sync
      - component: Network
        interaction: Nhận hồ sơ mới, báo đã xem gợi ý
        style: event
    dependents:
      - component: CatchUI
        interaction: Dùng thanh, nút, nhãn bậc và gợi ý
      - component: HomeUI
        interaction: Dùng bảng nổi, ô bọ và khung hỏi lại
      - component: DuelUI
        interaction: Dùng bảng nổi, thanh và khung hỏi lại
      - component: ShopUI
        interaction: Dùng bảng nổi và nút
    entities: []

  - name: CatchUI
    summary: Màn hình bắt bọ
    behaviour: >
      Dựng bọ hoang của riêng mình trên máy người chơi, hiện cảnh giác, vạch canh giờ và kết quả.
      Chỉ gửi "tôi vung vợt vào con này"; kết quả hiện theo trả lời của server.
    responsibilities:
      - Màn hình M2 và M3
    depends_on:
      - component: Interface
        interaction: Dùng thanh, nút, nhãn bậc và gợi ý
        style: sync
      - component: Network
        interaction: Gửi ý định vung vợt, nhận bọ của mình
        style: event
      - component: Spawn
        interaction: Vẽ vạch và vùng trúng bằng cùng công thức với server
        style: sync
    dependents: []
    entities: []

  - name: HomeUI
    summary: Túi, nhà, cho ăn và cửa hàng xu
    behaviour: >
      Hiện túi, kệ, cho ăn, thả, vợt và đồ trang trí. Tính trước kết quả cho ăn để hiện, còn kết quả thật theo server.
      Ở nhà người khác thì chỉ xem.
    responsibilities:
      - Màn hình M4 tới M8, M17 và M18
    depends_on:
      - component: Interface
        interaction: Dùng bảng nổi, ô bọ và khung hỏi lại
        style: sync
      - component: Network
        interaction: Gửi thao tác ở nhà và túi
        style: async
      - component: Progression
        interaction: Hiện trước cấp sau khi cho ăn
        style: sync
      - component: BeetleData
        interaction: Hiện danh mục, giá và tác dụng
        style: sync
    dependents: []
    entities: []

  - name: DuelUI
    summary: Mời đấu, chọn bọ, trận đấu và kết quả
    behaviour: >
      Hiện trạng thái do server gửi. Đồng hồ tính theo giờ server. Bấm chiêu là gửi và khoá nút.
    responsibilities:
      - Màn hình M9 tới M13
    depends_on:
      - component: Interface
        interaction: Dùng bảng nổi, thanh và khung hỏi lại
        style: sync
      - component: Network
        interaction: Gửi lời mời và chiêu, nhận trạng thái trận
        style: event
    dependents: []
    entities: []

  - name: ShopUI
    summary: Cửa hàng Robux và bảng tỉ lệ
    behaviour: >
      Hiện giá lấy từ Roblox. Muốn mua mật thì phải đi qua bảng tỉ lệ; server không giữ dấu đã xem, vì người dùng máy
      đã sửa chỉ tự bỏ qua bảng của chính mình. Không hiện mật khi server báo bị hạn chế
      hoặc chưa kiểm tra được. Nút giữ "Đang xử lý" tới khi có kết quả.
    responsibilities:
      - Màn hình M14 và M15
    depends_on:
      - component: Interface
        interaction: Dùng bảng nổi và nút
        style: sync
      - component: Network
        interaction: Gửi yêu cầu mua, nhận kết quả
        style: async
      - component: Spawn
        interaction: Lấy bảng tỉ lệ để hiện trước khi mua và khi đang dùng
        style: sync
    dependents: []
    entities: []
```

## Component Diagram

```mermaid
graph TD
  CatchUI -->|giao diện chung| Interface
  HomeUI -->|giao diện chung| Interface
  DuelUI -->|giao diện chung| Interface
  ShopUI -->|giao diện chung| Interface
  Interface -->|chữ| Strings
  Interface -->|hồ sơ, gợi ý| Network
  CatchUI -->|vung vợt| Network
  HomeUI -->|thao tác nhà| Network
  DuelUI -->|mời, chiêu| Network
  ShopUI -->|mua| Network
  CatchUI -->|vẽ vạch| Spawn
  ShopUI -->|bảng tỉ lệ| Spawn
  HomeUI -->|xem trước cấp| Progression
  HomeUI -->|danh mục, giá| BeetleData
  Forest -->|nhận, gửi| Gateway
  Homes -->|nhận, gửi| Gateway
  Duels -->|nhận, gửi| Gateway
  Shop -->|nhận, gửi| Gateway
  PlayerData -->|gửi hồ sơ| Gateway
  Gateway -->|loại yêu cầu, kiểu| Network
  Forest -->|quay, chấm| Spawn
  Forest -->|thêm bọ| PlayerData
  Homes -->|nuôi, tiêu xu| PlayerData
  Duels -->|bước và kết quả trận| Battle
  Duels -->|thưởng| Progression
  Duels -->|trạng thái đấu, thưởng| PlayerData
  Shop -->|hoá đơn, vé| PlayerData
  Shop -->|lỗi hoá đơn| Telemetry
  PlayerData -->|sửa hồ sơ| ProfileRules
  PlayerData -->|lỗi, bước đầu| Telemetry
  Gateway -->|yêu cầu lạ| Telemetry
  ProfileRules -->|giá, sức chứa| BeetleData
  ProfileRules -->|cấp, xu, mật| Progression
  Spawn -->|tỉ lệ| BeetleData
  Battle -->|chỉ số| BeetleData
  Progression -->|mốc, mức| BeetleData
```

<!-- Text fallback: Bốn màn hình (CatchUI, HomeUI, DuelUI, ShopUI) dùng Interface và gửi yêu cầu qua Network. Trên server, Gateway kiểm tra yêu cầu rồi giao cho Forest, Homes, Duels và Shop; bốn phần này sửa hồ sơ qua PlayerData. PlayerData áp dụng luật ở ProfileRules. Luật thuần nằm ở Spawn, Battle, Progression và ProfileRules, đều đọc BeetleData. -->

## Component Summary

| Component | Nơi đặt | Purpose | Depends On | Dependents | Entities Owned |
|---|---|---|---|---|---|
| BeetleData | `src/shared` | Con số và danh mục | Không | Spawn, Battle, Progression, ProfileRules, HomeUI | Species, RarityTier, Racket, Food, Cosmetic |
| Spawn | `src/shared` | Luật xuất hiện và bắt | BeetleData | Forest, CatchUI, ShopUI | Không |
| Battle | `src/shared` | Luật và các bước của trận | BeetleData | Duels | Không |
| Progression | `src/shared` | Cấp, xu, thưởng | BeetleData | ProfileRules, Duels, HomeUI | Không |
| ProfileRules | `src/shared` | Luật sửa hồ sơ | BeetleData, Progression | PlayerData | PlayerProfile, Beetle, ReceiptRecord, RewardedDuel |
| Strings | `src/shared` | Chữ hai ngôn ngữ | Không | Interface | TextEntry |
| Network | `src/shared` | Quy ước liên lạc hai phía | Không | Gateway, Interface, CatchUI, HomeUI, DuelUI, ShopUI | Không |
| Gateway | `src/server` | Cổng chặn yêu cầu sai | Network, Telemetry | PlayerData, Forest, Homes, Duels, Shop | Không |
| PlayerData | `src/server` | Cửa tới hồ sơ, nhịp thời gian | ProfileRules, Gateway, Telemetry | Forest, Homes, Duels, Shop | PlayerActivity |
| Forest | `src/server` | Bọ hoang và bắt bọ | Spawn, PlayerData, Gateway | Không | WildBeetle |
| Homes | `src/server` | Nhà, nuôi, tiêu xu | PlayerData, Gateway | Không | HomeSlot |
| Duels | `src/server` | Lời mời và trận | Battle, Progression, PlayerData, Gateway | Không | DuelInvite, Duel |
| Shop | `src/server` | Bán Robux | PlayerData, Gateway, Telemetry | Không | RobuxProduct |
| Telemetry | `src/server` | Lỗi và bước đầu | Không | PlayerData, Gateway, Shop | Không |
| Interface | `src/client` | Nền giao diện | Strings, Network | CatchUI, HomeUI, DuelUI, ShopUI | Không |
| CatchUI | `src/client` | Màn hình bắt bọ | Interface, Network, Spawn | Không | Không |
| HomeUI | `src/client` | Túi, nhà, cửa hàng xu | Interface, Network, Progression, BeetleData | Không | Không |
| DuelUI | `src/client` | Màn hình đấu | Interface, Network | Không | Không |
| ShopUI | `src/client` | Cửa hàng Robux | Interface, Network, Spawn | Không | Không |

Mỗi phía còn có một file `Main` để khởi động các thành phần theo thứ tự. File này không có luật nên không tính là thành phần.

## Entity Ownership

| Entity | Owning Component | Identifier | Attributes | References |
|---|---|---|---|---|
| Species | BeetleData | speciesId | speciesId, nameKey, tierId, stats, modelName | Không |
| RarityTier | BeetleData | tierId | tierId, nameKey, stars, baseWeight, luckMultiplier, hitZoneWidth | Không |
| Racket | BeetleData | racketId | racketId, nameKey, coinPrice, hitZoneBonus | Không |
| Food | BeetleData | foodId | foodId, nameKey, coinPrice, xp | Không |
| Cosmetic | BeetleData | cosmeticId | cosmeticId, nameKey, kind, coinPrice, productKey | Không |
| PlayerProfile | ProfileRules | userId | userId, schemaVersion, coins, coinRemainder, beetles, nextBeetleNumber, ownedRackets, activeRacket, ownedCosmetics, activeRacketSkin, decorSlots, ownedPasses, luckSecondsLeft, receipts, rewardedDuels, seenHints, funnelSteps | Beetle, ReceiptRecord, RewardedDuel, Cosmetic |
| Beetle | ProfileRules | beetleId | beetleId, speciesId, level, xp, shelf | Species |
| ReceiptRecord | ProfileRules | purchaseId | purchaseId, productKey, grantedAt | Không |
| RewardedDuel | ProfileRules | duelId | duelId, opponentUserId, rewardedAt | Không |
| PlayerActivity | PlayerData | userId | userId, state, duelId, beetleId, since | Beetle |
| WildBeetle | Forest | wildId | wildId, ownerUserId, speciesId, position, alertLevel, barStartedAt, missCount | Species |
| HomeSlot | Homes | homeNumber | homeNumber, ownerUserId | PlayerProfile |
| DuelInvite | Duels | inviteId | inviteId, fromUserId, toUserId, expiresAt | Không |
| Duel | Duels | duelId | duelId, userIds, beetleIds, turn, turnEndsAt, health, stamina, lockedMoves, outcome | Beetle |
| RobuxProduct | Shop | productKey | productKey, kind, testGameId, publicGameId, grant | Không |
| TextEntry | Strings | key | key, vi, en | Không |

Chỉ PlayerProfile, Beetle, ReceiptRecord và RewardedDuel được lưu lại. `userId` là khoá ở nơi lưu. `shelf` của mỗi Beetle là số kệ, trống nghĩa là đang ở trong túi; `decorSlots` ghi `cosmeticId` theo số chỗ. WildBeetle, HomeSlot, PlayerActivity, DuelInvite và Duel chỉ có trong bộ nhớ của server. Các mục còn lại nằm trong code.

## External Dependencies

| Component | Dependency | Kind | Purpose |
|---|---|---|---|
| PlayerData | ProfileStore | other | Khoá phiên và lưu hồ sơ |
| PlayerData | Roblox DataStoreService | database | Nơi lưu thật phía sau ProfileStore |
| Network, Gateway | Roblox RemoteEvent và RemoteFunction | other | Đường truyền hai phía |
| Shop | Roblox MarketplaceService | third-party-api | Giá, thanh toán, hoá đơn, vé |
| Shop | Roblox PolicyService | third-party-api | Hạn chế vật phẩm ngẫu nhiên |
| Telemetry | Roblox AnalyticsService | third-party-api | Biểu đồ các bước đầu |

## Rationale

| Component | Vì sao tách riêng |
|---|---|
| BeetleData | Đổi nhiều nhất, sau mỗi lần chơi thử; luật thì gần như không đổi |
| Spawn, Battle, Progression | Ba nhóm luật độc lập, kiểm thử được ngoài Studio |
| ProfileRules | Luật về xu, bọ và hoá đơn phải kiểm thử được, còn việc lưu thì không chạy ngoài Studio |
| PlayerData | Giữ kết nối với nơi lưu và khoá phiên; một cửa duy nhất |
| Network | Hai phía phải hiểu cùng một quy ước; máy người chơi không đọc được code trên server |
| Gateway | Một chỗ duy nhất chặn yêu cầu sai và dồn dập, chỉ có trên server |
| Forest, Homes, Duels | Vòng đời khác nhau: từng con bọ, từng lượt vào game, từng trận |
| Shop | Liên quan tiền thật, cần đọc và kiểm tra riêng |
| Telemetry | Lỗi khi ghi nhật ký không được ảnh hưởng game |
| Strings | Thêm chữ không phải sửa màn hình |
| Interface | Một kiểu nút, thanh và nhãn bậc cho mọi màn hình |
| CatchUI, HomeUI, DuelUI, ShopUI | Mỗi màn hình đi cùng một phần việc và được duyệt riêng |

### Các cách chia đã cân nhắc

- **Cách A, giữ cấu trúc đã chốt và thêm 6 thành phần** (ProfileRules, Network, Gateway, Telemetry, Strings, Interface):
  - Được: ít thay đổi, luật về tiền kiểm thử được, mỗi phần việc chạm ít file.
  - Mất: Homes và HomeUI là hai phần lớn nhất.
  - Dễ đổi lại: cao, vì Homes tách ra được sau này mà không đổi dữ liệu.
- **Cách B, tách thêm phần nuôi bọ và phần mua bằng xu:**
  - Được: từng phần nhỏ hơn.
  - Mất: thêm bốn file cho hai phía, trong khi luật đã nằm ở ProfileRules.
  - Dễ đổi lại: cao.
- **Chọn:** cách A, vì người làm chỉ có một và hai phần bị gộp luôn được làm, duyệt cùng nhau.

**Alternatives Rejected:** cách B; và cách giữ nguyên 15 file rồi nhét việc mới vào, vì khi đó luật hoá đơn và xu không có kiểm thử Lune, trái với NFR9.

## Assumptions & Open Questions

- [assumption] Tên các dịch vụ Roblox ở trên lấy từ thiết kế và hiểu biết chung; cách dùng chi tiết kiểm tra ở bước thiết kế từng phần việc.
- [assumption] Giữ 100 hoá đơn gần nhất là đủ để không cộng trùng; kiểm tra lại khi thiết kế phần cửa hàng.
- [assumption] ProfileStore có thao tác lưu ngay và báo lúc lưu xong. Phần việc 1 phải thử điều này, cả khi người chơi rời server giữa chừng; không đạt thì xem lại ADR-007 trước khi làm cửa hàng.
- [assumption] Vé vĩnh viễn được lưu trong hồ sơ để dùng tạm khi chưa hỏi được Roblox.
