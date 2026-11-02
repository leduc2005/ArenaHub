# ARENAHUB – GITHUB ORGANIZATION WIKI (ASSIGNMENT 1)

> Tài liệu này được biên soạn theo đúng cấu trúc yêu cầu của **Assignment 1: Mobile App Project Set-Up** để đưa trực tiếp lên **GitHub Wiki** của nhóm.

---

## 1. Project Overview (Tổng quan Dự án)

* **Project Name (Tên dự án):** **ArenaHub**
* **Slogan:** *"Nhịp đập Thể thao & Esports – Tin nóng, Tỷ số trực tiếp & Thảo luận trong một chạm"* (*"The Pulse of Sports & Esports – News, Live Scores & Community in One Touch"*)
* **Project Statement (Mục đích & Mục tiêu dự án):**
  **ArenaHub** là ứng dụng di động tổng hợp **tin tức chuyên sâu, bình luận bài báo, lịch thi đấu, kết quả tỷ số và tường thuật trận đấu trực tiếp giả lập (Live Match Simulator)** dành cho người hâm mộ **Bóng đá châu Âu** và **Thể thao điện tử (League of Legends Esports)**. 
  
  Dự án hướng tới mục tiêu giải quyết sự phân mảnh thông tin khi người dùng phải cài đặt nhiều ứng dụng riêng lẻ để vừa đọc báo thể thao, vừa thảo luận dưới bài viết, vừa theo dõi lịch đấu, kết quả tỷ số và diễn biến trận đấu theo thời gian thực. Về mặt kỹ thuật, **ArenaHub** được xây dựng theo chuẩn **Modular Clean Architecture** trên nền tảng Flutter kết hợp Backend Node.js/Express, cơ sở dữ liệu MongoDB, lưu trữ đệm cục bộ bằng `Hive` và giao tiếp thời gian thực qua `Socket.io`.

---

## 2. Market Research (Nghiên cứu Thị trường)

### 2.1. Phân tích 5 Sản phẩm Tương tự trên Thị trường

Nhóm đã tiến hành khảo sát 5 ứng dụng phổ biến nhất trong lĩnh vực tin tức, lịch thi đấu và tỷ số Thể thao / Esports hiện nay:

| # | Tên sản phẩm | Phân khúc chính | Điểm mạnh (Strengths) | Điểm yếu / Hạn chế (Weaknesses) |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **FotMob** | Lịch đấu, Tỷ số & Diễn biến Bóng đá | • Giao diện thẻ trận đấu (Match Card) trực quan, cập nhật tỷ số và dòng sự kiện trực tiếp (Live Ticker) rất nhanh.<br>• Phân loại lịch thi đấu và kết quả theo ngày rõ ràng. | • Hoàn toàn không hỗ trợ mảng Esports.<br>• Các bài tin tức chỉ là liên kết nhúng sơ sài, thiếu trình đọc báo chuyên sâu (Reader View) và không có mục bình luận thảo luận dưới bài viết. |
| **2** | **OneFootball** | Tin tức & Tỷ số Bóng đá | • Kho tin tức bóng đá phong phú, thiết kế hiện đại, cá nhân hóa tốt theo câu lạc bộ yêu thích. | • Không có nội dung và lịch thi đấu Esports.<br>• Không có hệ thống bình luận cộng đồng dưới từng bài báo để độc giả trao đổi góc nhìn. |
| **3** | **Strafe Esports** | Lịch đấu & Kết quả Esports | • Chuyên biệt cho Esports (LoL, Valorant, CS2), hiển thị lịch thi đấu và kết quả từng ván đấu chi tiết. | • Tách biệt hoàn toàn với bóng đá truyền thống (người hâm mộ theo dõi cả hai phải cài đặt 2 ứng dụng).<br>• Mảng tin tức phân tích (Editorial News) và bình luận bài viết rất hạn chế. |
| **4** | **Sofascore** | Thống kê Đa môn Thể thao & Esports | • Dữ liệu lịch thi đấu và kết quả đồ sộ, có cả mục Bóng đá và Esports. | • Giao diện quá dày đặc chỉ số nâng cao, gây rối mắt khi người dùng chỉ muốn xem nhanh lịch đấu, tỷ số và diễn biến chính.<br>• Không phải ứng dụng đọc báo, thiếu không gian bình luận dưới bài viết. |
| **5** | **VnExpress (Chuyên mục Thể thao)** | Báo điện tử & Bình luận độc giả | • Bài viết tiếng Việt chất lượng, trình đọc báo rõ ràng, hệ thống **Bình luận trong bài báo** rất sôi nổi. | • Không có hệ thống **Match Center & Live Match** chuyên biệt (không có lịch đấu/kết quả lọc theo ngày và không có bộ tường thuật nhảy tỷ số, phút thi đấu tự động theo thời gian thực qua WebSocket). |

### 2.2. Tổng hợp Insights & Cơ hội cho ArenaHub (Gaps & Opportunities)

Từ kết quả khảo sát trên, nhóm rút ra **4 khoảng trống (Gaps)** trên thị trường mà **ArenaHub** trực tiếp giải quyết:
1. **Sự chia cắt giữa Bóng đá và Esports:** Lượng lớn khán giả trẻ tại Việt Nam theo dõi song song cả Bóng đá châu Âu (Champions League, Ngoại hạng Anh) và Esports (LCK, Worlds), nhưng hiện phải chuyển đổi qua lại giữa *FotMob* và *Strafe*. **ArenaHub** hợp nhất cả hai vào một ứng dụng duy nhất với bộ lọc trực quan.
2. **Thiếu sự gắn kết giữa "Đọc tin tức" và "Bình luận trong bài báo":** Các ứng dụng tỷ số như *FotMob*, *Sofascore* thiếu trải nghiệm đọc báo chuyên sâu và không có khu vực bình luận dưới bài viết như *VnExpress*. **ArenaHub** tích hợp trình đọc **Reader View** (tùy chỉnh cỡ chữ, màu nền) đi kèm hệ thống **Bình luận độc giả ngay dưới mỗi bài báo**.
3. **Nhu cầu tra cứu nhanh Lịch thi đấu & Kết quả tỷ số gọn gàng:** Người dùng cần một giao diện **Match Center** tinh gọn, phân tách rõ 3 trạng thái (*Đang diễn ra `LIVE` – Sắp diễn ra `UPCOMING` – Kết quả `FINISHED`*) theo từng ngày mà không bị quá tải bởi hàng trăm bảng số liệu phức tạp.
4. **Trải nghiệm Live Match thời gian thực chủ động:** Thông qua kiến trúc WebSocket (`Socket.io`) kết hợp bộ giả lập **Live Match Simulator** trên Backend, **ArenaHub** tái hiện sống động diễn biến trận đấu từng phút (nhảy tỷ số, bàn thắng, thẻ phạt, mục tiêu lớn trong LoL và thống kê trực tiếp) ngay trên màn hình chi tiết trận đấu.

---

## 3. Business Model Canvas (Khung Mô hình Kinh doanh)

> *(Phần này nhóm tự cập nhật sơ đồ/bảng Business Model Canvas theo kế hoạch phân công của nhóm).*

---

## 4. MVP Features & Impact-Effort Matrix (Tính năng MVP & Ma trận Ưu tiên)

### 4.1. Danh sách Tính năng MVP (Minimum Viable Product)

Bám sát mục tiêu cốt lõi của dự án, nhóm chốt **5 nhóm tính năng MVP** cho phiên bản phát hành đầu tiên:

1. **MVP-01: Đọc Tin tức Thể thao & Esports (News Feed, Search & Reader View):**
   - Hiển thị tin tức tiêu điểm (Hero Carousel) và danh sách bài báo phân loại theo *Tất cả / Bóng đá / Esports*, tìm kiếm bài viết theo từ khóa.
   - Trình đọc bài báo **Reader View** hỗ trợ tùy chỉnh cỡ chữ (`A-` / `A+`), chuyển đổi chế độ màu đọc (*Sáng / Sepia / Tối*) và lưu bài viết yêu thích (**Bookmarks**).
2. **MVP-02: Bình luận trong Bài báo (Article Comments):**
   - Hiển thị danh sách bình luận của cộng đồng ngay bên dưới nội dung mỗi bài báo.
   - Cho phép người dùng đã đăng nhập gửi bình luận mới (tối đa 300 ký tự); người dùng ở chế độ Khách (Guest) có thể đọc toàn bộ bình luận và được nhắc đăng nhập khi bấm gửi bình luận.
3. **MVP-03: Lịch thi đấu & Kết quả Tỷ số (Match Schedule & Score Results):**
   - Tra cứu lịch thi đấu và kết quả theo ngày (*Hôm qua / Hôm nay / Ngày mai*), lọc theo bộ môn (*Bóng đá / Esports*), giải đấu và trạng thái trận đấu: Sắp diễn ra (`UPCOMING` – hiển thị giờ thi đấu), Đã kết thúc (`FINISHED` – hiển thị kết quả tỷ số chung cuộc `FT`), và Đang diễn ra (`LIVE`).
4. **MVP-04: Live Match Giả lập Trận đấu Trực tiếp (Realtime Live Match Simulator):**
   - Tiến trình `Live Match Simulator` trên Backend Node.js kết hợp **Socket.io** tự động mô phỏng diễn biến trận đấu trực tiếp theo thời gian thực: tăng phút thi đấu, nhảy tỷ số, cập nhật thanh thống kê trận đấu (*Kiểm soát bóng, Sút trúng đích, Phạt góc / Kills, Gold, Towers*) và đẩy dòng sự kiện trực tiếp (*Timeline Events: Bàn thắng, Thẻ vàng, Thay người, Hạ gục Baron/Rồng*) xuống ứng dụng mà không cần tải lại trang.
   - Hỗ trợ nút kích hoạt sự kiện mẫu để phục vụ kiểm thử và demo trực tiếp.
5. **MVP-05: Xác thực Người dùng, Chế độ Khách & Cá nhân hóa (Auth, Guest Mode & Profile):**
   - Chọn bộ môn và đội tuyển yêu thích khi mở ứng dụng lần đầu (Onboarding), hỗ trợ vào nhanh bằng chế độ Khách (Guest Mode), Đăng ký/Đăng nhập bằng JWT và quản lý danh sách bài báo đã lưu trong trang Cá nhân.

---

### 4.2. Ma trận Tác động – Nỗ lực (Impact-Effort Matrix)

```mermaid
quadrantChart
    title ArenaHub Impact-Effort Matrix
    x-axis "Low Effort" --> "High Effort"
    y-axis "Low Impact" --> "High Impact"
    quadrant-1 "Major Projects (MVP Core)"
    quadrant-2 "Quick Wins (MVP Priority)"
    quadrant-3 "Fill-ins (Nice to Have)"
    quadrant-4 "Drop from MVP (Out of Scope)"
    "MVP-01 News Feed and Reader": [0.30, 0.90]
    "MVP-02 Article Comments": [0.35, 0.82]
    "MVP-03 Match Schedule and Scores": [0.38, 0.88]
    "MVP-05 Auth and Guest Mode": [0.28, 0.74]
    "MVP-04 Live Match Simulator": [0.74, 0.92]
    "Local Cache and Bookmarks (Hive)": [0.60, 0.78]
    "Dark and Sepia Reader Themes": [0.25, 0.42]
    "Social Article Sharing": [0.20, 0.35]
    "Player Career Deep Database": [0.85, 0.38]
    "Fantasy Sports Mini-Game": [0.90, 0.30]
```

> **Chú thích các điểm trên sơ đồ Ma trận Impact-Effort:**
> - **Góc phần tư II – Quick Wins (Tác động cao, Nỗ lực vừa/thấp):** `MVP-01 News Feed and Reader` (Đọc tin tức & Reader View), `MVP-02 Article Comments` (Bình luận trong bài báo), `MVP-03 Match Schedule and Scores` (Lịch thi đấu & Kết quả tỷ số), `MVP-05 Auth and Guest Mode` (Xác thực, Chế độ Khách & Cá nhân hóa).
> - **Góc phần tư I – Major Projects (Tác động cao, Nỗ lực cao):** `MVP-04 Live Match Simulator` (Giả lập trận đấu trực tiếp qua Socket.io), `Local Cache and Bookmarks (Hive)` (Lưu đệm tin tức, lịch đấu & bài báo đã lưu).
> - **Góc phần tư III – Fill-ins (Tác động vừa/thấp, Nỗ lực thấp):** `Dark and Sepia Reader Themes` (Tùy chỉnh màu nền đọc báo), `Social Article Sharing` (Chia sẻ bài viết).
> - **Góc phần tư IV – Drop from MVP (Nỗ lực quá cao, Ngoài phạm vi cốt lõi):** `Player Career Deep Database` (Cơ sở dữ liệu sự nghiệp cầu thủ), `Fantasy Sports Mini-Game` (Trò chơi quản lý đội hình ảo).

#### Giải thích Lý do Lựa chọn & Ưu tiên cho Bản Phát hành Đầu tiên (First Release Justification):

| Phân nhóm trên Ma trận | Các tính năng thuộc nhóm | Lý do quyết định cho phiên bản MVP |
| :--- | :--- | :--- |
| **1. Quick Wins**<br>*(Tác động cao – Nỗ lực vừa/thấp)* | • **MVP-01:** Đọc tin tức & Tìm kiếm<br>• **MVP-02:** Bình luận trong bài báo<br>• **MVP-03:** Lịch thi đấu & Kết quả tỷ số<br>• **MVP-05:** Auth, Guest Mode & Cá nhân hóa | Đây là các chức năng nền tảng đáp ứng trực tiếp nhu cầu hàng ngày của người hâm mộ: đọc tin mới, bình luận dưới bài viết và tra cứu lịch đấu/kết quả tỷ số. Cấu trúc RESTful API chuẩn mực giúp nhóm triển khai nhanh và mang lại giá trị sử dụng tức thì. |
| **2. Major Projects**<br>*(Tác động cao – Nỗ lực cao)* | • **MVP-04:** Live Match Simulator (`Socket.io`)<br>• **Lưu đệm & Bookmark (`Hive`)** | Đây là điểm nhấn công nghệ tạo ra sự khác biệt cho **ArenaHub**: đồng bộ tỷ số và dòng sự kiện trực tiếp theo thời gian thực qua WebSocket mà không phụ thuộc vào lịch bóng đá thật ngoài đời, kết hợp lưu trữ cục bộ bằng `Hive` giúp tải trang tức thì. |
| **3. Fill-ins**<br>*(Tác động thấp – Nỗ lực thấp)* | • Tùy chỉnh cỡ chữ, màu nền đọc báo (*Sáng / Sepia / Tối*)<br>• Chia sẻ bài báo | Gia tăng sự tiện lợi và thoải mái cho trải nghiệm đọc báo với chi phí lập trình thấp. |
| **4. Loại bỏ khỏi MVP**<br>*(Tác động thấp – Nỗ lực quá cao)* | • Tra cứu lịch sử sự nghiệp cầu thủ chuyên sâu<br>• Mini-game dự đoán / Fantasy Sports | Đòi hỏi nguồn dữ liệu khổng lồ và logic tính điểm phức tạp không nằm trong mục tiêu cốt lõi. Việc loại bỏ giúp nhóm tập trung 100% nguồn lực hoàn thiện thật tốt 5 tính năng MVP đã chốt. |

---

## 5. User Flows (Sơ đồ Luồng Người dùng cho các Tính năng MVP Cốt lõi)

Dưới đây là sơ đồ luồng tương tác từng bước (Step-by-step User Flow Diagrams) cho các tính năng MVP trọng tâm của **ArenaHub**:

### 5.1. User Flow 1: Đọc Tin tức & Bình luận trong Bài báo (News Reader & Article Comments)

```mermaid
flowchart TD
    Start(["Người dùng mở ứng dụng ArenaHub"]) --> TabNews["Truy cập Tab 1: Tin tức (News Feed)"]
    TabNews --> LoadNews["Hiển thị danh sách tin tức (Cache Hive + GET /api/v1/news)"]
    LoadNews --> Filter["Lọc theo chuyên mục (Tất cả / Bóng đá / Esports) hoặc Tìm kiếm từ khóa"]
    Filter --> SelectArticle["Chạm vào một bài báo bất kỳ"]
    
    SelectArticle --> OpenReader["Mở màn hình Đọc Bài báo (Article Reader View)"]
    OpenReader --> Customize["Đọc nội dung bài viết<br/>(Tùy chỉnh cỡ chữ A-/A+, đổi màu nền Sáng/Sepia/Tối hoặc bấm Bookmark lưu bài)"]
    
    Customize --> ScrollComments["Cuộn xuống cuối bài báo -> Xem mục Bình luận Độc giả (GET /api/v1/news/:id/comments)"]
    ScrollComments --> WriteTap["Chạm vào ô 'Viết bình luận của bạn...'"]
    WriteTap --> CheckAuth{"Đã đăng nhập (có JWT)?"}
    
    CheckAuth -- "Chưa (Chế độ Khách)" --> OpenLogin["Mở Bottom Sheet Đăng nhập / Đăng ký"]
    OpenLogin --> LoginSuccess["Xác thực thành công -> Lưu JWT vào Hive"]
    LoginSuccess --> SubmitComment["Nhập nội dung bình luận (<= 300 ký tự) & Bấm Gửi"]
    CheckAuth -- "Đã đăng nhập" --> SubmitComment
    SubmitComment --> PostAPI["Gửi POST /api/v1/news/:id/comments -> Hiển thị bình luận mới lên đầu danh sách"]
```

**Mô tả từng bước tương tác (Step-by-Step Interaction):**
1. **Bước 1 – Duyệt và lọc bản tin:** Người dùng mở Tab *Tin tức*, xem các tin tiêu điểm trên thanh trượt Hero Carousel hoặc lọc nhanh bài viết theo chuyên mục *Bóng đá*, *Esports* hay tìm kiếm theo từ khóa.
2. **Bước 2 – Đọc bài báo & Lưu bài viết:** Khi chạm vào một bài viết, màn hình *Article Reader* mở ra với bố cục tối giản, cho phép người dùng tăng/giảm cỡ chữ (`A-`/`A+`), chọn màu nền đọc (*Sáng / Sepia / Tối*) và bấm nút *Bookmark* để lưu bài viết vào bộ nhớ máy.
3. **Bước 3 – Xem bình luận dưới bài báo:** Cuộn xuống cuối bài viết, hệ thống tự động tải và hiển thị danh sách các bình luận của độc giả kèm tên, ảnh đại diện và thời gian đăng.
4. **Bước 4 – Gửi bình luận mới:** Người dùng chạm vào ô nhập bình luận. Nếu đang dùng ở chế độ Khách (Guest), ứng dụng hiển thị Bottom Sheet yêu cầu Đăng nhập/Đăng ký; sau khi xác thực thành công, người dùng nhập bình luận và bấm *Gửi*, bình luận mới lập tức xuất hiện ở đầu danh sách.

---

### 5.2. User Flow 2: Tra cứu Lịch thi đấu & Kết quả Tỷ số (Match Schedule & Score Results)

```mermaid
flowchart TD
    Start(["Người dùng chuyển sang Tab 2: Trận đấu (Match Center)"]) --> SelectDate["Chọn mốc thời gian trên thanh lịch ngang<br/>(Hôm qua / Hôm nay / Ngày mai)"]
    SelectDate --> SelectStatus["Chọn bộ lọc trạng thái trận đấu"]
    
    SelectStatus -- "Sắp diễn ra (UPCOMING)" --> ViewSchedule["Xem Lịch thi đấu: Hiển thị hai đội, giải đấu & giờ bắt đầu (ví dụ: 21:00)"]
    SelectStatus -- "Đã kết thúc (FINISHED)" --> ViewResults["Xem Kết quả tỷ số: Hiển thị tỷ số chung cuộc (FT) & làm đậm đội thắng"]
    SelectStatus -- "Đang diễn ra (LIVE)" --> ViewLive["Xem danh sách trận đang đá: Huy hiệu LIVE nhấp nháy, phút thi đấu & tỷ số hiện tại"]
    
    ViewSchedule & ViewResults & ViewLive --> FilterSport["Lọc thêm theo bộ môn (Tất cả / Bóng đá / Esports) hoặc Giải đấu"]
    FilterSport --> PullRefresh["Kéo xuống (Pull-to-Refresh) để cập nhật lịch và kết quả mới nhất"]
    PullRefresh --> TapMatch["Chạm vào một trận đấu bất kỳ để xem thông tin chi tiết & thống kê"]
```

**Mô tả từng bước tương tác (Step-by-Step Interaction):**
1. **Bước 1 – Chọn ngày thi đấu:** Người dùng chuyển sang Tab *Trận đấu (Match Center)* và chọn ngày muốn tra cứu trên thanh chọn ngày (*Hôm qua* để xem kết quả cũ, *Hôm nay* cho các trận trong ngày, hoặc *Ngày mai* để xem lịch sắp đá).
2. **Bước 2 – Lọc theo trạng thái & giải đấu:** Người dùng bấm chọn phân đoạn *Sắp diễn ra* (xem lịch), *Kết thúc* (xem kết quả tỷ số `FT`), hoặc *Đang diễn ra (`LIVE`)*, đồng thời có thể lọc riêng theo *Bóng đá* (Champions League, Ngoại hạng Anh) hoặc *Esports* (LCK, Worlds).
3. **Bước 3 – Làm mới và xem chi tiết:** Người dùng có thể kéo danh sách xuống (*Pull-to-Refresh*) để làm mới dữ liệu từ Backend hoặc chạm vào thẻ trận đấu (`MatchCard`) để mở màn hình thông số chi tiết của trận đấu đó.

---

### 5.3. User Flow 3: Tường thuật Trận đấu Trực tiếp Giả lập (Realtime Live Match Simulator)

```mermaid
flowchart TD
    Start(["Tại Tab Trận đấu -> Chạm vào một trận đang có trạng thái LIVE"]) --> OpenDetail["Mở màn hình Chi tiết Trận đấu (Live Match Detail)"]
    OpenDetail --> LoadInitial["Tải dữ liệu ban đầu GET /api/v1/matches/:id<br/>(Hiển thị Bảng tỷ số, Tab Diễn biến Timeline & Tab Thống kê)"]
    LoadInitial --> JoinSocket["Kết nối Socket.io -> Gửi sự kiện join_match_room { matchId }"]
    
    JoinSocket --> TriggerChoice{"Nguồn phát sinh diễn biến trận đấu"}
    TriggerChoice -- "Tự động mỗi 15 giây" --> SimLoop["Backend Live Match Simulator tự động tăng phút thi đấu<br/>& sinh sự kiện ngẫu nhiên có trọng số"]
    TriggerChoice -- "Bấm nút 'Kích hoạt sự kiện mẫu' (Khi Demo)" --> ManualSim["Gọi POST /api/v1/matches/:id/simulate-event<br/>để tạo ngay Bàn thắng / Sự kiện mới"]
    
    SimLoop & ManualSim --> EmitSocket["Server cập nhật MongoDB & phát sự kiện<br/>match_live_updated xuống phòng match:<matchId>"]
    EmitSocket --> UpdateUI["Ứng dụng nhận sự kiện thời gian thực:<br/>1. Nháy sáng bảng tỷ số mới (600ms)<br/>2. Chèn sự kiện mới (Bàn thắng/Thẻ phạt/Baron) lên đầu Tab Diễn biến<br/>3. Cập nhật thanh tỷ lệ trên Tab Thống kê"]
    UpdateUI --> LeaveScreen["Người dùng bấm Back thoát màn hình -> Gửi leave_match_room"]
```

**Mô tả từng bước tương tác (Step-by-Step Interaction):**
1. **Bước 1 – Mở phòng trực tiếp của trận đấu:** Khi người dùng chạm vào một trận đấu đang `LIVE` (ví dụ: *Real Madrid vs AC Milan* hoặc *T1 vs Gen.G*), màn hình *Live Match Detail* mở ra và ứng dụng tự động tham gia vào phòng WebSocket (`match:<matchId>`) tương ứng.
2. **Bước 2 – Mô phỏng diễn biến tự động hoặc kích hoạt khi Demo:** Tiến trình `Live Match Simulator` trên Backend định kỳ mỗi $15\text{ giây}$ (hoặc ngay lập tức khi người dùng bấm nút *"⚡ Kích hoạt sự kiện mẫu"* trên màn hình) sẽ tăng phút thi đấu và sinh ra diễn biến mới (Bàn thắng, Thẻ vàng, Thay người, hoặc Hạ gục Baron/Rồng trong Esports).
3. **Bước 3 – Đồng bộ giao diện tức thì không cần tải lại trang:** Ngay khi nhận gói tin `match_live_updated` qua `Socket.io`, bảng tỷ số ở đầu màn hình tự động nháy sáng nổi bật trong $600\text{ ms}$, sự kiện mới được đẩy vào đầu danh sách **Tab Diễn biến (`Timeline Events`)** và các thanh chỉ số ở **Tab Thống kê (`Stats`)** tự động co giãn theo tỷ lệ mới.
4. **Bước 4 – Rời phòng trực tiếp:** Khi người dùng bấm nút quay lại danh sách trận đấu, ứng dụng tự động gửi sự kiện `leave_match_room` để ngắt nhận dữ liệu của trận đó, tối ưu băng thông và hiệu năng.
