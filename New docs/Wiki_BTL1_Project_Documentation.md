# ARENAHUB – TÀI LIỆU ĐẶC TẢ DỰ ÁN & GITHUB WIKI (ASSIGNMENT 1)

> Tài liệu này tổng hợp đầy đủ **Tổng quan Dự án, Nghiên cứu Thị trường, Đặc tả User Stories, Tính năng MVP & Ma trận Impact-Effort, Luồng Hoạt động (User Flows), Kiến trúc Hệ thống (System Architecture) và Công nghệ Sử dụng (Tech Stack)** của dự án **ArenaHub**.

---

## Mục lục
1. [Project Overview (Tổng quan Dự án)](#1-project-overview-tổng-quan-dự-án)
2. [Market Research (Nghiên cứu Thị trường)](#2-market-research-nghiên-cứu-thị-trường)
3. [User Stories (Đặc tả Câu chuyện Người dùng)](#3-user-stories-đặc-tả-câu-chuyện-người-dùng)
4. [MVP Features & Impact-Effort Matrix (Tính năng MVP & Ma trận Ưu tiên)](#4-mvp-features--impact-effort-matrix-tính-năng-mvp--ma-trận-ưu-tiên)
5. [User Flows (Luồng Hoạt động & Tương tác Người dùng)](#5-user-flows-luồng-hoạt-động--tương-tác-người-dùng)
6. [System Architecture (Kiến trúc Hệ thống)](#6-system-architecture-kiến-trúc-hệ-thống)
7. [Technology Stack (Công nghệ Sử dụng)](#7-technology-stack-công-nghệ-sử-dụng)

---

## 1. Project Overview (Tổng quan Dự án)

### 1.1. Định danh Dự án (Project Identity)
* **Tên dự án (Project Name):** **ArenaHub**
* **Khẩu hiệu (Slogan):**
  * **Tiếng Việt:** *"Nhịp đập Thể thao & Esports – Tin nóng, Tỷ số trực tiếp & Thảo luận trong một chạm"*
  * **Tiếng Anh:** *"The Pulse of Sports & Esports – News, Live Scores & Community in One Touch"*
* **Lĩnh vực ứng dụng:** Tin tức Thể thao & Esports, Tra cứu Lịch thi đấu – Kết quả Tỷ số và Tường thuật Trận đấu Trực tiếp.
* **Nền tảng phát triển:** Ứng dụng di động đa nền tảng (**Flutter** cho Android/iOS) kết hợp hệ thống Backend (**Node.js, Express, MongoDB, Socket.io**).

### 1.2. Bối cảnh & Vấn đề Thực tiễn (Problem Statement)
Hiện nay, cộng đồng người hâm mộ **Bóng đá châu Âu** (Champions League, Ngoại hạng Anh) và **Thể thao điện tử – Esports** (League of Legends: LCK, Worlds) tại Việt Nam đang gặp phải 3 bất cập lớn khi theo dõi thông tin hàng ngày:
1. **Sự phân mảnh giữa các ứng dụng:** Người dùng vừa quan tâm Bóng đá vừa theo dõi Esports phải cài đặt từ 2 đến 3 ứng dụng riêng biệt (như *FotMob* cho bóng đá, *Strafe* cho Esports, và báo điện tử để đọc tin phân tích).
2. **Thiếu không gian đọc báo chuyên sâu và thảo luận trên ứng dụng tỷ số:** Các ứng dụng chuyên về tỷ số trực tiếp chỉ hiển thị liên kết tin tức sơ sài, không hỗ trợ chế độ đọc bài tối ưu (*Reader View*) và không có mục **Bình luận dưới bài báo** để độc giả trao đổi góc nhìn.
3. **Thiếu tính năng theo dõi trận đấu trực tiếp trên các ứng dụng đọc báo:** Ngược lại, các trang báo thể thao truyền thống có mục bình luận sôi nổi nhưng lại thiếu trung tâm lịch thi đấu, kết quả tỷ số theo ngày và khả năng cập nhật diễn biến trận đấu trực tiếp theo thời gian thực (*Realtime Live Match*).

### 1.3. Mục tiêu & Giải pháp của ArenaHub (Project Goals & Solution)
**ArenaHub** được xây dựng nhằm hợp nhất trọn vẹn nhu cầu thông tin và tương tác vào một nền tảng di động duy nhất thông qua **5 chức năng cốt lõi**:
* **Đọc tin tức chuyên sâu (News & Reader View):** Tổng hợp tin tức Bóng đá và Esports, hỗ trợ tìm kiếm, lưu bài viết yêu thích (*Bookmarks*) và tùy chỉnh giao diện đọc báo (cỡ chữ, màu nền Sáng/Sepia/Tối).
* **Bình luận trong bài báo (Article Comments):** Cho phép độc giả xem và đăng bình luận thảo luận trực tiếp ngay bên dưới mỗi bài báo.
* **Lịch thi đấu (Match Schedule):** Tra cứu lịch các trận đấu sắp diễn ra (`UPCOMING`) theo ngày, bộ môn và giải đấu.
* **Kết quả tỷ số (Match Score Results):** Cập nhật kết quả tỷ số chung cuộc (`FINISHED`) và tỷ số đang diễn ra (`LIVE`) một cách trực quan, gọn gàng.
* **Live Match giả lập trận đấu (Realtime Live Match Simulator):** Tích hợp bộ mô phỏng trận đấu trực tiếp trên Backend kết hợp WebSocket (`Socket.io`) để đẩy diễn biến từng phút, nhảy tỷ số, sự kiện trận đấu và bảng thống kê xuống ứng dụng theo thời gian thực.

### 1.4. Đối tượng Người dùng Mục tiêu (Target Audience)
* **Nhóm 1 – Người hâm mộ thế hệ trẻ (Sinh viên, Nhân viên văn phòng 18–30 tuổi):** Theo dõi song song cả Bóng đá châu Âu lẫn giải đấu LMHT (LCK, Worlds), cần một ứng dụng duy nhất tích hợp cả hai bộ môn.
* **Nhóm 2 – Độc giả yêu thích đọc bài phân tích và thảo luận cộng đồng:** Thường xuyên đọc tin tức chuyên sâu trước/sau trận đấu, muốn tùy chỉnh chế độ đọc dịu mắt vào ban đêm và tham gia bình luận dưới bài viết.
* **Nhóm 3 – Người dùng bận rộn cần nắm bắt nhanh tỷ số & diễn biến trực tiếp:** Không có thời gian xem trọn vẹn 90 phút trận đấu nhưng muốn tra cứu nhanh lịch đấu, kết quả tỷ số hoặc mở màn hình *Live Match* để theo dõi dòng sự kiện trực tiếp từng phút.

---

## 2. Market Research (Nghiên cứu Thị trường)

### 2.1. Phân tích 5 Sản phẩm Tương tự trên Thị trường
Nhóm đã tiến hành khảo sát và đánh giá 5 sản phẩm phổ biến nhất trên thị trường hiện nay:

| # | Tên sản phẩm | Phân khúc chính | Điểm mạnh (Strengths) | Điểm yếu / Hạn chế (Weaknesses) |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **FotMob** | Lịch đấu, Tỷ số & Diễn biến Bóng đá | • Giao diện thẻ trận đấu (*Match Card*) trực quan, cập nhật tỷ số và dòng sự kiện trực tiếp (*Live Ticker*) rất nhanh.<br>• Phân loại lịch thi đấu và kết quả theo ngày rõ ràng. | • Hoàn toàn không hỗ trợ mảng Esports.<br>• Các bài tin tức chỉ là liên kết nhúng sơ sài, thiếu trình đọc báo chuyên sâu (*Reader View*) và không có mục bình luận thảo luận dưới bài viết. |
| **2** | **OneFootball** | Tin tức & Tỷ số Bóng đá | • Kho tin tức bóng đá phong phú, thiết kế hiện đại, cá nhân hóa tốt theo câu lạc bộ yêu thích. | • Không có nội dung và lịch thi đấu Esports.<br>• Không có hệ thống bình luận cộng đồng dưới từng bài báo để độc giả trao đổi góc nhìn. |
| **3** | **Strafe Esports** | Lịch đấu & Kết quả Esports | • Chuyên biệt cho Esports (LoL, Valorant, CS2), hiển thị lịch thi đấu và kết quả từng ván đấu chi tiết. | • Tách biệt hoàn toàn với bóng đá truyền thống (người hâm mộ theo dõi cả hai phải cài đặt 2 ứng dụng).<br>• Mảng tin tức phân tích (*Editorial News*) và bình luận bài viết rất hạn chế. |
| **4** | **Sofascore** | Thống kê Đa môn Thể thao & Esports | • Dữ liệu lịch thi đấu và kết quả đồ sộ, có cả mục Bóng đá và Esports. | • Giao diện quá dày đặc chỉ số nâng cao, gây rối mắt khi người dùng chỉ muốn xem nhanh lịch đấu, tỷ số và diễn biến chính.<br>• Không phải ứng dụng đọc báo, thiếu không gian bình luận dưới bài viết. |
| **5** | **VnExpress (Chuyên mục Thể thao)** | Báo điện tử & Bình luận độc giả | • Bài viết tiếng Việt chất lượng, trình đọc báo rõ ràng, hệ thống **Bình luận trong bài báo** rất sôi nổi. | • Không có hệ thống **Match Center & Live Match** chuyên biệt (không có lịch đấu/kết quả lọc theo ngày và không có bộ tường thuật nhảy tỷ số, phút thi đấu tự động theo thời gian thực qua WebSocket). |

### 2.2. Tổng hợp Insights & Cơ hội cho ArenaHub (Gaps & Opportunities)
Từ kết quả khảo sát trên, nhóm xác định **4 khoảng trống thị trường (Market Gaps)** mà **ArenaHub** trực tiếp giải quyết:
1. **Hợp nhất Bóng đá & Esports trong một trải nghiệm đồng nhất:** Xóa bỏ rào cản phải chuyển đổi qua lại giữa *FotMob* và *Strafe* bằng hệ thống phân loại chuyên mục trực quan (*Tất cả / Bóng đá / Esports*).
2. **Gắn kết liền mạch giữa "Đọc báo" và "Bình luận độc giả":** Kết hợp trình đọc báo **Reader View** chất lượng cao với khu vực **Bình luận ngay dưới bài viết**, tạo không gian thảo luận sôi nổi như các báo điện tử lớn.
3. **Tra cứu Lịch thi đấu & Kết quả tỷ số tinh gọn:** Thiết kế **Match Center** tập trung vào 3 trạng thái cốt lõi (*Đang diễn ra `LIVE` – Sắp diễn ra `UPCOMING` – Kết quả `FINISHED`*) theo từng ngày, giúp người dùng nắm bắt thông tin trong dưới 2 giây.
4. **Chủ động tái hiện trận đấu trực tiếp với Live Match Simulator:** Giải quyết bài toán phụ thuộc vào lịch thi đấu thực tế bằng tiến trình mô phỏng trận đấu thời gian thực qua `Socket.io`, đảm bảo ứng dụng luôn có trận đấu `LIVE` sống động để trải nghiệm và kiểm thử.

---

## 3. User Stories (Đặc tả Câu chuyện Người dùng)

### 3.1. Phân loại Vai trò Người dùng (User Roles)
* **Khách (Guest User):** Người dùng truy cập ứng dụng ngay mà không cần đăng nhập; được phép chọn bộ môn yêu thích, đọc toàn bộ tin tức, tùy chỉnh Reader View, lưu bài viết cục bộ, xem bình luận, tra cứu lịch thi đấu, kết quả tỷ số và theo dõi Live Match.
* **Thành viên Đã đăng nhập (Authenticated Member):** Người dùng đã đăng ký/đăng nhập tài khoản (xác thực qua JWT); có toàn bộ quyền của Khách và được phép **đăng bình luận dưới bài báo**, đồng bộ thông tin hồ sơ cá nhân.

### 3.2. Danh sách User Stories & Tiêu chí Chấp nhận (Acceptance Criteria)

| Mã US | Vai trò | Nội dung User Story (Là một... Tôi muốn... Để...) | Tiêu chí Chấp nhận (Acceptance Criteria) |
| :-: | :--- | :--- | :--- |
| **US-01** | Khách / Thành viên | **Là một** người hâm mộ, **tôi muốn** duyệt danh sách tin tức và lọc theo chuyên mục (*Tất cả / Bóng đá / Esports*) hoặc tìm kiếm từ khóa, **để** nhanh chóng tìm thấy bài viết về giải đấu và đội tuyển mình quan tâm. | • Hiển thị Hero Carousel tin nổi bật và danh sách bài báo.<br>• Bấm chip lọc hoặc nhập từ khóa trả về đúng danh sách bài viết tương ứng.<br>• Hiển thị dữ liệu đệm từ `Hive` tức thì khi mở ứng dụng. |
| **US-02** | Khách / Thành viên | **Là một** độc giả, **tôi muốn** tùy chỉnh cỡ chữ (`A-`/`A+`) và chế độ màu nền (*Sáng / Sepia / Tối*) trong màn hình đọc báo, **để** đọc các bài phân tích dài một cách thoải mái, không bị mỏi mắt. | • Nút `A-`/`A+` thay đổi kích thước font chữ nội dung bài báo ngay lập tức.<br>• Chuyển đổi mượt mà giữa 3 bảng màu đọc *Light*, *Sepia* và *Dark Sepia*. |
| **US-03** | Khách / Thành viên | **Là một** độc giả, **tôi muốn** đánh dấu lưu bài viết yêu thích (*Bookmark*), **để** có thể mở lại đọc bất cứ lúc nào ngay cả khi mất kết nối mạng. | • Bấm icon Bookmark trên thanh công cụ Reader View lưu toàn bộ bài báo vào `bookmarks_box` (Hive).<br>• Bài viết đã lưu xuất hiện trong Tab *Cá nhân* và đọc được khi Offline. |
| **US-04** | Khách / Thành viên | **Là một** độc giả, **tôi muốn** đọc danh sách bình luận của cộng đồng ở cuối mỗi bài báo, **để** tham khảo thêm nhiều góc nhìn về sự kiện thể thao đó. | • Cuộn xuống cuối bài báo tự động tải danh sách bình luận (`GET /api/v1/news/:id/comments`).<br>• Hiển thị tên người gửi, ảnh đại diện, thời gian đăng và nội dung. |
| **US-05** | Thành viên | **Là một** thành viên đã đăng nhập, **tôi muốn** gửi bình luận của mình dưới bài báo, **để** trực tiếp tham gia thảo luận cùng cộng đồng độc giả. | • Nếu là Khách chạm vào ô bình luận: bật Bottom Sheet nhắc Đăng nhập.<br>• Nếu đã đăng nhập: cho phép gửi bình luận ($\le 300$ ký tự) qua `POST /api/v1/news/:id/comments` và hiển thị ngay lên đầu danh sách. |
| **US-06** | Khách / Thành viên | **Là một** người hâm mộ, **tôi muốn** xem lịch thi đấu các trận sắp diễn ra (`UPCOMING`) theo ngày (*Hôm qua / Hôm nay / Ngày mai*) và giải đấu, **để** biết chính xác giờ thi đấu của đội bóng/đội Esports yêu thích. | • Thanh chọn ngày và bộ lọc giải đấu hoạt động chính xác.<br>• Các trận `UPCOMING` hiển thị rõ tên hai đội, logo, giải đấu và giờ bắt đầu (ví dụ: `21:00`). |
| **US-07** | Khách / Thành viên | **Là một** người hâm mộ, **tôi muốn** tra cứu kết quả tỷ số của các trận đã kết thúc (`FINISHED`) và các trận đang diễn ra (`LIVE`), **để** nắm bắt ngay kết quả thắng thua mà không cần xem toàn bộ trận đấu. | • Trận `FINISHED` hiển thị nhãn `FT`, tỷ số chung cuộc và làm đậm đội thắng.<br>• Trận `LIVE` hiển thị huy hiệu `LIVE` màu xanh ngọc lục bảo kèm phút thi đấu và tỷ số hiện tại. |
| **US-08** | Khách / Thành viên | **Là một** người xem, **tôi muốn** mở màn hình chi tiết trận đấu đang `LIVE` để xem tỷ số, dòng sự kiện (*Timeline Events*) và bảng thống kê (*Stats*) tự động cập nhật theo thời gian thực, **để** cảm nhận nhịp độ trận đấu sống động từng phút. | • Tự động tham gia phòng `Socket.io` (`match:<id>`) khi mở màn hình.<br>• Khi `Live Match Simulator` phát sự kiện mới, bảng tỷ số nháy sáng, sự kiện mới (Bàn thắng, Thẻ phạt, Baron) chèn lên đầu Tab Diễn biến và thanh Thống kê tự co giãn mà không cần tải lại trang. |

---

## 4. MVP Features & Impact-Effort Matrix (Tính năng MVP & Ma trận Ưu tiên)

### 4.1. Danh sách 5 Nhóm Tính năng MVP (Minimum Viable Product)

#### 4.1.1. MVP-01: Đọc Tin tức Thể thao & Esports (News Feed, Search & Reader View)
* Hiển thị tin tức tiêu điểm (*Hero Carousel*) và danh sách bài báo phân loại theo *Tất cả / Bóng đá / Esports*, hỗ trợ tìm kiếm bài viết theo từ khóa.
* Trình đọc bài báo **Reader View** hỗ trợ tùy chỉnh cỡ chữ (`A-` / `A+`), chuyển đổi chế độ màu đọc (*Sáng / Sepia / Tối*) và lưu bài viết yêu thích (**Bookmarks**).

#### 4.1.2. MVP-02: Bình luận trong Bài báo (Article Comments)
* Hiển thị danh sách bình luận của cộng đồng ngay bên dưới nội dung mỗi bài báo kèm số lượng bình luận.
* Cho phép người dùng đã đăng nhập gửi bình luận mới (tối đa 300 ký tự); người dùng ở chế độ Khách (*Guest Mode*) có thể đọc toàn bộ bình luận và được mở khung đăng nhập nhanh khi bấm gửi bình luận.

#### 4.1.3. MVP-03: Lịch thi đấu & Kết quả Tỷ số (Match Schedule & Score Results)
* Tra cứu lịch thi đấu và kết quả theo ngày (*Hôm qua / Hôm nay / Ngày mai*), lọc theo bộ môn (*Bóng đá / Esports*) và giải đấu.
* Phân tách rõ 3 trạng thái trận đấu: **Sắp diễn ra (`UPCOMING` – hiển thị lịch & giờ thi đấu)**, **Đã kết thúc (`FINISHED` – hiển thị kết quả tỷ số chung cuộc `FT`)**, và **Đang diễn ra (`LIVE`)**.

#### 4.1.4. MVP-04: Live Match Giả lập Trận đấu Trực tiếp (Realtime Live Match Simulator)
* Tiến trình `Live Match Simulator` trên Backend Node.js kết hợp **Socket.io** tự động mô phỏng diễn biến trận đấu trực tiếp theo thời gian thực: tăng phút thi đấu, nhảy tỷ số, cập nhật thanh thống kê trận đấu (*Kiểm soát bóng, Sút trúng đích, Phạt góc / Kills, Gold, Towers*) và đẩy dòng sự kiện trực tiếp (*Timeline Events: Bàn thắng, Thẻ vàng, Thay người, Hạ gục Baron/Rồng*) xuống ứng dụng.
* Cung cấp nút kích hoạt sự kiện mẫu (*"⚡ Kích hoạt sự kiện mẫu"*) ngay trên giao diện để chủ động kiểm thử và biểu diễn trực tiếp khi báo cáo.

#### 4.1.5. MVP-05: Xác thực Người dùng, Chế độ Khách & Cá nhân hóa (Auth, Guest Mode & Profile)
* Màn hình Onboarding chọn nhanh bộ môn và đội tuyển yêu thích, hỗ trợ vào thẳng ứng dụng bằng chế độ Khách (*Guest Mode*).
* Đăng ký / Đăng nhập bằng JWT và quản lý danh sách bài báo đã lưu (*Saved Bookmarks*) trong trang Cá nhân.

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

> **Chú thích các nhóm điểm trên Ma trận Impact-Effort:**
> * **Góc phần tư II – Quick Wins (Tác động cao, Nỗ lực vừa/thấp):** `MVP-01 News Feed and Reader` (Đọc tin tức & Reader View), `MVP-02 Article Comments` (Bình luận trong bài báo), `MVP-03 Match Schedule and Scores` (Lịch thi đấu & Kết quả tỷ số), `MVP-05 Auth and Guest Mode` (Xác thực, Chế độ Khách & Cá nhân hóa).
> * **Góc phần tư I – Major Projects (Tác động cao, Nỗ lực cao):** `MVP-04 Live Match Simulator` (Giả lập trận đấu trực tiếp qua Socket.io), `Local Cache and Bookmarks (Hive)` (Lưu đệm tin tức, lịch đấu & bài báo đã lưu).
> * **Góc phần tư III – Fill-ins (Tác động vừa/thấp, Nỗ lực thấp):** `Dark and Sepia Reader Themes` (Tùy chỉnh màu nền đọc báo), `Social Article Sharing` (Chia sẻ bài viết).
> * **Góc phần tư IV – Drop from MVP (Nỗ lực quá cao, Ngoài phạm vi cốt lõi):** `Player Career Deep Database` (CSDL sự nghiệp cầu thủ chuyên sâu), `Fantasy Sports Mini-Game` (Trò chơi quản lý đội hình ảo).

### 4.3. Giải thích Lý do Lựa chọn & Ưu tiên cho Bản Phát hành Đầu tiên

| Phân nhóm trên Ma trận | Các tính năng thuộc nhóm | Lý do quyết định cho phiên bản MVP |
| :--- | :--- | :--- |
| **1. Quick Wins**<br>*(Tác động cao – Nỗ lực vừa/thấp)* | • **MVP-01:** Đọc tin tức & Tìm kiếm<br>• **MVP-02:** Bình luận trong bài báo<br>• **MVP-03:** Lịch thi đấu & Kết quả tỷ số<br>• **MVP-05:** Auth, Guest Mode & Cá nhân hóa | Đây là các chức năng nền tảng đáp ứng trực tiếp nhu cầu hàng ngày của người hâm mộ: đọc tin mới, bình luận dưới bài viết và tra cứu lịch đấu/kết quả tỷ số. Cấu trúc RESTful API chuẩn mực giúp nhóm triển khai nhanh và mang lại giá trị sử dụng tức thì. |
| **2. Major Projects**<br>*(Tác động cao – Nỗ lực cao)* | • **MVP-04:** Live Match Simulator (`Socket.io`)<br>• **Lưu đệm & Bookmark (`Hive`)** | Đây là điểm nhấn công nghệ tạo ra sự khác biệt cho **ArenaHub**: đồng bộ tỷ số và dòng sự kiện trực tiếp theo thời gian thực qua WebSocket mà không phụ thuộc vào lịch bóng đá thật ngoài đời, kết hợp lưu trữ cục bộ bằng `Hive` giúp tải trang tức thì. |
| **3. Fill-ins**<br>*(Tác động thấp – Nỗ lực thấp)* | • Tùy chỉnh cỡ chữ, màu nền đọc báo (*Sáng / Sepia / Tối*)<br>• Chia sẻ bài báo | Gia tăng sự tiện lợi và thoải mái cho trải nghiệm đọc báo với chi phí lập trình thấp. |
| **4. Loại bỏ khỏi MVP**<br>*(Tác động thấp – Nỗ lực quá cao)* | • Tra cứu lịch sử sự nghiệp cầu thủ chuyên sâu<br>• Mini-game dự đoán / Fantasy Sports | Đòi hỏi nguồn dữ liệu khổng lồ và logic tính điểm phức tạp không nằm trong mục tiêu cốt lõi. Việc loại bỏ giúp nhóm tập trung 100% nguồn lực hoàn thiện thật tốt 5 tính năng MVP đã chốt. |

---

## 5. User Flows (Luồng Hoạt động & Tương tác Người dùng)

### 5.1. Luồng 1: Đọc Tin tức & Bình luận trong Bài báo (News Reader & Article Comments)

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

**Trình tự hoạt động từng bước (Step-by-Step):**
1. **Bước 1 – Duyệt và lọc bản tin:** Người dùng mở Tab *Tin tức*, xem các tin tiêu điểm trên thanh trượt Hero Carousel hoặc lọc nhanh bài viết theo chuyên mục *Bóng đá*, *Esports* hay tìm kiếm theo từ khóa.
2. **Bước 2 – Đọc bài báo & Lưu bài viết:** Khi chạm vào một bài viết, màn hình *Article Reader* mở ra với bố cục tối giản, cho phép người dùng tăng/giảm cỡ chữ (`A-`/`A+`), chọn màu nền đọc (*Sáng / Sepia / Tối*) và bấm nút *Bookmark* để lưu bài viết vào bộ nhớ máy.
3. **Bước 3 – Xem bình luận dưới bài báo:** Cuộn xuống cuối bài viết, hệ thống tự động tải và hiển thị danh sách các bình luận của độc giả kèm tên, ảnh đại diện và thời gian đăng.
4. **Bước 4 – Gửi bình luận mới:** Người dùng chạm vào ô nhập bình luận. Nếu đang dùng ở chế độ Khách (Guest), ứng dụng hiển thị Bottom Sheet yêu cầu Đăng nhập/Đăng ký; sau khi xác thực thành công, người dùng nhập bình luận và bấm *Gửi*, bình luận mới lập tức xuất hiện ở đầu danh sách.

---

### 5.2. Luồng 2: Tra cứu Lịch thi đấu & Kết quả Tỷ số (Match Schedule & Score Results)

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

**Trình tự hoạt động từng bước (Step-by-Step):**
1. **Bước 1 – Chọn ngày thi đấu:** Người dùng chuyển sang Tab *Trận đấu (Match Center)* và chọn ngày muốn tra cứu trên thanh chọn ngày (*Hôm qua* để xem kết quả cũ, *Hôm nay* cho các trận trong ngày, hoặc *Ngày mai* để xem lịch sắp đá).
2. **Bước 2 – Lọc theo trạng thái & giải đấu:** Người dùng bấm chọn phân đoạn *Sắp diễn ra* (xem lịch), *Kết thúc* (xem kết quả tỷ số `FT`), hoặc *Đang diễn ra (`LIVE`)*, đồng thời có thể lọc riêng theo *Bóng đá* (Champions League, Ngoại hạng Anh) hoặc *Esports* (LCK, Worlds).
3. **Bước 3 – Làm mới và xem chi tiết:** Người dùng có thể kéo danh sách xuống (*Pull-to-Refresh*) để làm mới dữ liệu từ Backend hoặc chạm vào thẻ trận đấu (`MatchCard`) để mở màn hình thông số chi tiết của trận đấu đó.

---

### 5.3. Luồng 3: Tường thuật Trận đấu Trực tiếp Giả lập (Realtime Live Match Simulator)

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

**Trình tự hoạt động từng bước (Step-by-Step):**
1. **Bước 1 – Mở phòng trực tiếp của trận đấu:** Khi người dùng chạm vào một trận đấu đang `LIVE` (ví dụ: *Real Madrid vs AC Milan* hoặc *T1 vs Gen.G*), màn hình *Live Match Detail* mở ra và ứng dụng tự động tham gia vào phòng WebSocket (`match:<matchId>`) tương ứng.
2. **Bước 2 – Mô phỏng diễn biến tự động hoặc kích hoạt khi Demo:** Tiến trình `Live Match Simulator` trên Backend định kỳ mỗi $15\text{ giây}$ (hoặc ngay lập tức khi người dùng bấm nút *"⚡ Kích hoạt sự kiện mẫu"* trên màn hình) sẽ tăng phút thi đấu và sinh ra diễn biến mới (Bàn thắng, Thẻ vàng, Thay người, hoặc Hạ gục Baron/Rồng trong Esports).
3. **Bước 3 – Đồng bộ giao diện tức thì không cần tải lại trang:** Ngay khi nhận gói tin `match_live_updated` qua `Socket.io`, bảng tỷ số ở đầu màn hình tự động nháy sáng nổi bật trong $600\text{ ms}$, sự kiện mới được đẩy vào đầu danh sách **Tab Diễn biến (`Timeline Events`)** và các thanh chỉ số ở **Tab Thống kê (`Stats`)** tự động co giãn theo tỷ lệ mới.
4. **Bước 4 – Rời phòng trực tiếp:** Khi người dùng bấm nút quay lại danh sách trận đấu, ứng dụng tự động gửi sự kiện `leave_match_room` để ngắt nhận dữ liệu của trận đó, tối ưu băng thông và hiệu năng.

---

## 6. System Architecture (Kiến trúc Hệ thống)

### 6.1. Kiến trúc Tổng thể Client – Server (High-Level System Architecture)

Hệ thống **ArenaHub** được thiết kế theo mô hình **Client – Server kết hợp truyền thông Thời gian thực (Hybrid RESTful & WebSocket Architecture)**:

```mermaid
flowchart LR
    subgraph Client["Mobile App (Flutter Clean Architecture)"]
        UI["Presentation Layer<br/>Pages + ChangeNotifier Providers"]
        DOM["Domain Layer<br/>UseCases + Entities"]
        DATA["Data Layer<br/>Repositories + Models"]
        HIVE[("Hive Local DB<br/>Cache & Bookmarks")]
        UI --> DOM --> DATA
        DATA <--> HIVE
    end

    subgraph Server["Backend Server (Node.js & Express)"]
        API["RESTful API Gateway<br/>/api/v1/auth, /news, /matches"]
        SOCK["Socket.io Server<br/>Room: match:<id>"]
        SIM["Live Match Simulator<br/>Mô phỏng diễn biến trực tiếp"]
        AGG["RSS & Match Aggregator<br/>node-cron"]
        DB[("MongoDB Atlas<br/>User, Article, Comment, Match")]
        API <--> DB
        SOCK <--> DB
        SIM --> DB
        SIM --> SOCK
        AGG --> DB
    end

    DATA -- "HTTPS REST (Dio + JWT)" --> API
    DATA <-- "WebSocket (socket_io_client)" --> SOCK
```

### 6.2. Kiến trúc Phía Mobile App – Flutter Modular Clean Architecture
Ứng dụng Flutter tuân thủ nghiêm ngặt kiến trúc **Modular Clean Architecture**, chia làm **3 tầng độc lập** cho từng module chức năng:
1. **Presentation Layer (`pages/`, `widgets/`, `providers/`):** Chịu trách nhiệm hiển thị giao diện và quản lý trạng thái bằng `ChangeNotifier` (`Provider`). Hệ thống điều hướng sử dụng `GoRouter` (`StatefulShellRoute.indexedStack`) giữ trạng thái mượt mà cho **3 Tab chính**:
   * **Tab 1 (`/news`):** Tin tức, Tìm kiếm, Reader View & Bình luận trong bài báo.
   * **Tab 2 (`/matches`):** Lịch thi đấu, Kết quả tỷ số & Live Match Simulator.
   * **Tab 3 (`/profile`):** Thông tin tài khoản, Chế độ Khách & Bài báo đã lưu (Bookmarks).
2. **Domain Layer (`entities/`, `repositories/`, `usecases/`):** Chứa các thực thể nghiệp vụ (`Article`, `ArticleComment`, `Match`, `MatchEvent`, `User`) và các `UseCase` thuần ngôn ngữ Dart, hoàn toàn độc lập với thư viện bên ngoài.
3. **Data Layer (`models/`, `datasources/`, `repositories/`):** Triển khai giao tiếp mạng qua `Dio` (REST API), `socket_io_client` (Realtime) và lưu trữ cục bộ qua `Hive` theo chiến lược **Cache-then-Network** (hiển thị dữ liệu đệm tức thì trước khi đồng bộ ngầm từ mạng).

### 6.3. Kiến trúc Phía Backend & Bộ giả lập Live Match Simulator
Backend Node.js/Express được phân tầng rõ ràng (`routes` $\rightarrow$ `controllers` $\rightarrow$ `services` $\rightarrow$ `models` Mongoose) cùng 2 thành phần xử lý chuyên biệt:
* **Quản lý Bình luận Bài báo (`CommentService`):** Lưu trữ và truy vấn bình luận gắn với từng `articleId` (`ArticleComment`), kết hợp middleware `authGuard` kiểm tra JWT và giới hạn tần suất gửi (`rateLimiter`).
* **Bộ giả lập Trận đấu Trực tiếp (`LiveMatchSimulator` + `Socket.io`):** Tiến trình chạy nền cập nhật phút thi đấu, tỷ số, chỉ số thống kê và sinh sự kiện mới cho các trận đang `LIVE`, sau đó phát gói tin `match_live_updated` vào đúng phòng `match:<matchId>` để mọi thiết bị đang mở trận đấu đó nhận được tức thì.

---

## 7. Technology Stack (Công nghệ Sử dụng)

### 7.1. Công nghệ Phía Mobile Frontend (Flutter & Dart)

| Nhóm chức năng | Thư viện / Công nghệ | Vai trò cụ thể trong dự án ArenaHub |
| :--- | :--- | :--- |
| **Framework & Ngôn ngữ** | **Flutter SDK 3.x & Dart 3.x** | Xây dựng giao diện đa nền tảng hiệu năng cao (60fps) với hệ thống Material 3 tùy biến. |
| **Quản lý Trạng thái** | `provider` (`ChangeNotifier`) | Quản lý trạng thái cho Bảng tin (`NewsProvider`), Bình luận (`ArticleDetailProvider`), Lịch & Tỷ số (`MatchProvider`), và Live Match (`LiveMatchProvider`). |
| **Dependency Injection** | `get_it` | Service Locator khởi tạo và tiêm phụ thuộc giữa các tầng `Data – Domain – Presentation`. |
| **Điều hướng (Routing)** | `go_router` | Quản lý điều hướng 3 Tab chính bằng `StatefulShellRoute.indexedStack` và các màn hình chi tiết (`/article/:id`, `/match/:id`). |
| **Giao tiếp Mạng & Realtime** | `dio`, `socket_io_client` | Gọi RESTful API kèm `AuthInterceptor` tự động đính kèm JWT; kết nối phòng WebSocket nhận diễn biến trận đấu trực tiếp. |
| **Lưu trữ Cục bộ (Offline DB)** | `hive`, `hive_flutter` | Lưu đệm danh sách tin tức, lịch thi đấu, lưu bài viết yêu thích (`bookmarks_box`) và phiên đăng nhập JWT. |
| **Xử lý Lỗi Hàm (FP)** | `dartz` (`Either<Failure, T>`) | Chuẩn hóa kết quả trả về từ Repository, tách biệt rõ luồng thành công và luồng lỗi (`ServerFailure`, `OfflineFailure`). |
| **Hiển thị Nội dung & UI** | `flutter_html`, `cached_network_image`, `shimmer` | Kết xuất nội dung bài báo HTML trong Reader View, đệm ảnh bìa/logo đội bóng và tạo hiệu ứng tải khung xương Shimmer. |

### 7.2. Công nghệ Phía Backend Server & Cơ sở Dữ liệu

| Nhóm chức năng | Thư viện / Công nghệ | Vai trò cụ thể trong dự án ArenaHub |
| :--- | :--- | :--- |
| **Runtime & Web Framework** | **Node.js & Express.js** | Xây dựng hệ thống RESTful API (`/api/v1/auth`, `/api/v1/news`, `/api/v1/matches`). |
| **Cơ sở Dữ liệu Chính** | **MongoDB Atlas & Mongoose** | Lưu trữ 4 Collection cốt lõi: `users`, `articles`, `article_comments` và `matches` (kèm mảng `timelineEvents` và `stats`). |
| **Truyền thông Thời gian thực** | `socket.io` | Quản lý kết nối WebSocket theo từng phòng trận đấu (`match:<matchId>`) và phát sự kiện `match_live_updated`. |
| **Bảo mật & Xác thực** | `jsonwebtoken` (JWT), `bcryptjs` | Mã hóa mật khẩu người dùng, cấp phát và xác thực JWT Token khi người dùng đăng nhập và gửi bình luận bài báo. |
| **Thu thập & Giả lập Dữ liệu** | `node-cron`, `rss-parser`, `LiveMatchSimulator` | Tự động đồng bộ tin tức từ RSS Feeds thể thao/Esports và vận hành bộ giả lập trận đấu trực tiếp theo thời gian thực. |

### 7.3. Công cụ Thiết kế, Quản lý Mã nguồn & Kiểm thử
* **Thiết kế UI/UX & Prototype:** **Figma** (xây dựng Design System, Component Library và Interactive Prototype 6 màn hình chính).
* **Quản lý Mã nguồn & Tài liệu:** **Git, GitHub Organization & GitHub Wiki**.
* **Kiểm thử API & WebSocket:** **Postman** (kiểm thử các RESTful Endpoints và luồng sự kiện `Socket.io`).
