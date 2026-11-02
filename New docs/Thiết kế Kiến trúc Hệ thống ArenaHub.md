# BƯỚC 1.2 – THIẾT KẾ KIẾN TRÚC HỆ THỐNG ARENAHUB

> Tài liệu kiến trúc hệ thống đã được chuẩn hóa theo đúng phạm vi chức năng chính thức nhóm đã chốt: **Đọc tin tức (News & Reader View), Bình luận trong bài báo (Article Comments), Lịch & Kết quả tỷ số (Match Schedule & Score Results), và Live Match giả lập trận đấu (Realtime Live Match Simulator)**.

## Mục lục
1. Kiến trúc tổng thể (High-Level System Architecture)
2. Kiến trúc Backend phân tầng & Bộ giả lập Live Match
3. Flutter Modular Clean Architecture
4. Cấu trúc cây Widget & Điều hướng 3 Tab
5. Luồng dữ liệu Tin tức, Lịch đấu & Lưu đệm (Sequence)
6. Luồng Bình luận trong Bài báo & Xác thực JWT (Sequence)
7. Luồng Live Match Giả lập Thời gian thực (Sequence)
8. Máy trạng thái vòng đời ứng dụng (Lifecycle State Machine)
9. Mô hình dữ liệu (MongoDB + Hive)
10. Hợp đồng API $\leftrightarrow$ Màn hình (API Contract Map)
11. Chiến lược xử lý lỗi, Bảo mật & Kiểm thử
12. Bảng quyết định kiến trúc (ADR) & Câu hỏi bảo vệ dự kiến

---

## 1. Kiến trúc tổng thể (High-Level System Architecture)

```mermaid
flowchart LR
    subgraph Client["Mobile App - Flutter"]
        UI["Presentation Layer<br/>Pages + ChangeNotifier Providers"]
        DOM["Domain Layer<br/>UseCases + Entities"]
        DATA["Data Layer<br/>Repositories + Models"]
        HIVE[("Hive<br/>Local NoSQL DB")]
        UI --> DOM --> DATA
        DATA <--> HIVE
    end

    subgraph Server["Backend - Node.js & Express"]
        API["Express REST API<br/>/api/v1"]
        SOCK["Socket.io Server<br/>Live Match Gateway"]
        AGG["News & Match Aggregator<br/>node-cron"]
        SIM["Live Match Simulator<br/>Mô phỏng trận đấu trực tiếp"]
        DB[("MongoDB Atlas")]
        API <--> DB
        SOCK <--> DB
        AGG --> DB
        SIM --> DB
        SIM --> SOCK
    end

    subgraph Ext["External Public Sources"]
        RSS["RSS Feeds<br/>Báo Thể thao & Esports"]
        FD["Sports API / Seed Data<br/>Lịch đấu & Kết quả"]
    end

    DATA -- "HTTPS REST (Dio + JWT)" --> API
    DATA <-- "WebSocket (socket_io_client)" --> SOCK
    AGG -- "Định kỳ kéo tin tức & lịch đấu" --> RSS & FD
```

**Giải thích kiến trúc:**
- **Backend đóng vai trò API Gateway & Simulator:** Ứng dụng di động giao tiếp với Backend của nhóm qua RESTful API (cho đọc tin tức, bình luận trong bài báo, tra cứu lịch thi đấu & kết quả tỷ số) và WebSocket `Socket.io` (cho trận đấu trực tiếp giả lập).
- **Live Match Simulator chủ động:** Thay vì phụ thuộc vào việc thời điểm chấm bài có trận bóng đá thật đang diễn ra hay không, tiến trình `Live Match Simulator` trên Backend tự động mô phỏng diễn biến trận đấu theo từng phút (tăng thời gian, nhảy tỷ số, tạo sự kiện Bàn thắng / Thẻ vàng / Hạ gục Baron, cập nhật thống kê kiểm soát bóng) và đẩy trực tiếp xuống ứng dụng qua `Socket.io`.

---

## 2. Kiến trúc Backend phân tầng & Bộ giả lập Live Match

```mermaid
flowchart TB
    REQ(["HTTP Request từ Flutter"]) --> MW
    subgraph MW["Middleware Layer"]
        CORS["cors"] --> JSON["express.json"] --> AUTH["authGuard (Verify JWT)"] --> RL["rateLimiter"]
    end
    MW --> R["routes/<br/>auth, news, matches, users"]
    R --> C["controllers/<br/>Validate input, gọi service, trả JSON"]
    C --> S["services/<br/>AuthService, NewsService, CommentService, MatchService"]
    S --> M["models/ (Mongoose)<br/>User, Article, ArticleComment, Match"]
    M --> DB[("MongoDB")]

    subgraph BG["Background Services"]
        CRON["aggregator.service<br/>Cập nhật tin tức RSS & Lịch đấu"] --> M
        SIMU["match_simulator.service<br/>Chạy mỗi 15 giây hoặc kích hoạt thủ công"] --> M
    end

    subgraph RT["Realtime Layer (Socket.io)"]
        IO["Socket.io Server"] --> ROOM["Room: match:<matchId>"]
    end
    SIMU -- "emit match_live_updated" --> ROOM
```

**Tại sao thiết kế như vậy?**
- **Tách `ArticleComment` gắn với bài báo:** Đáp ứng trực tiếp chức năng bình luận dưới từng bài tin tức (`GET /api/v1/news/:id/comments` và `POST /api/v1/news/:id/comments`).
- **Room theo trận đấu (`match:<matchId>`):** Khi người dùng mở xem một trận đấu đang `LIVE`, ứng dụng tham gia vào đúng room của trận đó để nhận sự kiện nhảy tỷ số, phút thi đấu, thống kê và dòng sự kiện trực tiếp (`Timeline Events`) từ `match_simulator.service`.
- **Hỗ trợ API kích hoạt nhanh cho buổi Demo (`POST /api/v1/matches/:id/simulate-event`):** Ngoài việc tự động chạy định kỳ mỗi $15\text{ giây}$, Backend cung cấp sẵn endpoint để khi thuyết trình nhóm có thể kích hoạt ngay lập tức một bàn thắng hoặc sự kiện mới để biểu diễn tính năng nhảy tỷ số thời gian thực trước giảng viên.

---

## 3. Flutter Modular Clean Architecture

```mermaid
flowchart TB
    subgraph P["PRESENTATION LAYER (Phụ thuộc Flutter)"]
        PG["Pages & Widgets"] --> PV["Providers (ChangeNotifier)<br/>NewsProvider, ArticleDetailProvider,<br/>MatchProvider, LiveMatchProvider, AuthProvider"]
    end
    subgraph D["DOMAIN LAYER (Dart thuần)"]
        UC["UseCases<br/>GetNews, GetArticleDetail, PostArticleComment,<br/>GetMatches, WatchLiveMatch..."] --> E["Entities<br/>Article, ArticleComment, Match, MatchEvent, User"]
        UC --> RI["Repository Interfaces<br/>NewsRepository, MatchRepository, AuthRepository"]
    end
    subgraph DA["DATA LAYER (Hạ tầng dữ liệu)"]
        RIMPL["Repository Implementations"] --> RDS["Remote DataSources<br/>Dio REST + Socket.io Client"]
        RIMPL --> LDS["Local DataSources<br/>Hive Boxes"]
        RIMPL --> NI["NetworkInfo<br/>connectivity_plus"]
        MOD["Models (fromJson / toJson / HiveAdapter)"] -. "extends" .-> E
    end
    PV --> UC
    RIMPL -. "implements" .-> RI
    DI["injection_container.dart (GetIt)"] -. "Inject dependencies" .-> PV & UC & RIMPL
```

**Phân chia 3 Module tính năng độc lập trong `lib/features/`:**
1. `features/news/`: Quản lý bảng tin, tìm kiếm bài viết, trình đọc bài báo (`Reader View`), lưu bài viết yêu thích (`Bookmark`) và **Bình luận trong bài báo**.
2. `features/match_center/`: Quản lý lịch thi đấu theo ngày (`UPCOMING`), kết quả tỷ số (`FINISHED`), danh sách trận đang diễn ra (`LIVE`) và **Màn hình Live Match giả lập thời gian thực**.
3. `features/auth_profile/`: Quản lý Onboarding, Đăng nhập/Đăng ký JWT, chế độ Khách (Guest), danh sách bài báo đã lưu và cài đặt giao diện.

---

## 4. Cấu trúc cây Widget & Điều hướng 3 Tab

Vì ứng dụng tập trung vào **Tin tức & Bình luận**, **Lịch/Tỷ số & Live Match**, và **Cá nhân**, thanh điều hướng đáy (`NavigationBar`) gồm **3 Tab chính** gọn gàng, trực quan:

```mermaid
flowchart TB
    MA["MaterialApp.router<br/>Dark Theme / Light Theme"] --> GR["GoRouter"]
    GR --> SPL["/splash (Khởi tạo & Kiểm tra phiên)"]
    GR --> ONB["/onboarding · /login · /register"]
    GR --> SHELL["StatefulShellRoute.indexedStack"]
    GR --> FULL["Full-screen Routes<br/>/article/:id (Đọc báo & Bình luận)<br/>/match/:id (Chi tiết trận & Live Simulator)"]
    
    SHELL --> MS["MainScaffold"]
    MS --> IDX["IndexedStack - Giữ trạng thái 3 nhánh"]
    MS --> NAV["NavigationBar (3 Tabs)"]
    
    IDX --> T1["Tab 1: /news<br/>Bảng tin Thể thao & Esports"]
    IDX --> T2["Tab 2: /matches<br/>Lịch thi đấu, Kết quả Tỷ số & Live Match"]
    IDX --> T3["Tab 3: /profile<br/>Hồ sơ & Bài báo đã lưu"]
```

---

## 5. Luồng dữ liệu Tin tức, Lịch đấu & Lưu đệm (Cache-then-Network)

```mermaid
sequenceDiagram
    autonumber
    actor U as Người dùng
    participant P as NewsProvider / MatchProvider
    participant R as RepositoryImpl
    participant L as Hive Local Box
    participant N as NetworkInfo
    participant API as Backend REST API

    U->>P: Mở màn hình Tin tức hoặc Lịch & Tỷ số
    P->>R: Yêu cầu dữ liệu
    R->>L: Đọc dữ liệu đệm từ Hive (news_cache_box / matches_cache_box)
    L-->>R: Trả về danh sách đã lưu (nếu có)
    R-->>P: Phát dữ liệu cache lên UI ngay lập tức
    P-->>U: Hiển thị nội dung tức thì
    
    R->>N: Kiểm tra isConnected?
    alt Có kết nối Internet
        R->>API: Gọi GET /api/v1/news hoặc /api/v1/matches
        alt Server phản hồi 200 OK
            API-->>R: Trả về JSON mới nhất
            R->>L: Ghi đè bản mới vào Hive
            R-->>P: Right(Dữ liệu mới)
            P-->>U: Cập nhật giao diện mượt mà
        else Server lỗi hoặc Timeout
            R-->>P: Giữ nguyên dữ liệu cache + Left(ServerFailure)
            P-->>U: Hiện thông báo Snackbar "Không thể làm mới dữ liệu"
        end
    else Mất kết nối Internet
        R-->>P: Giữ nguyên dữ liệu cache + Left(OfflineFailure)
        P-->>U: Hiện Banner "Đang xem dữ liệu đã lưu"
    end
```

---

## 6. Luồng Bình luận trong Bài báo & Xác thực JWT

```mermaid
sequenceDiagram
    autonumber
    actor U as Người dùng
    participant UI as ArticleReaderPage
    participant P as ArticleDetailProvider
    participant A as AuthProvider
    participant API as Backend /api/v1/news/:id/comments
    participant DB as MongoDB

    U->>UI: Mở bài báo & cuộn xuống cuối bài
    UI->>P: loadArticleAndComments(articleId)
    P->>API: GET /api/v1/news/:id/comments
    API->>DB: Truy vấn danh sách bình luận theo articleId (mới nhất lên đầu)
    DB-->>API: Danh sách ArticleComment
    API-->>P: 200 OK (JSON)
    P-->>UI: Hiển thị danh sách bình luận dưới bài báo

    U->>UI: Chạm vào ô "Viết bình luận của bạn..."
    UI->>A: Kiểm tra trạng thái isLoggedIn?
    alt Chưa đăng nhập (Guest Mode)
        UI-->>U: Mở Bottom Sheet Đăng nhập / Đăng ký
        U->>A: Nhập Email & Mật khẩu -> POST /api/v1/auth/login
        A-->>UI: Đăng nhập thành công (Lưu JWT vào Hive)
    end
    U->>UI: Nhập nội dung bình luận & bấm Gửi
    UI->>P: postComment(articleId, content)
    P->>API: POST /api/v1/news/:id/comments (Header: Bearer <JWT>)
    API->>API: Xác thực JWT, lấy userName từ token, kiểm tra độ dài <= 300 ký tự
    API->>DB: Lưu bản ghi ArticleComment mới
    DB-->>API: Bản ghi vừa tạo
    API-->>P: 201 Created
    P-->>UI: Chèn bình luận mới lên đầu danh sách & tăng bộ đếm commentCount
```

---

## 7. Luồng Live Match Giả lập Thời gian thực (Live Match Simulator)

```mermaid
sequenceDiagram
    autonumber
    actor U as Người dùng
    participant UI as MatchDetailPage
    participant P as LiveMatchProvider
    participant S as Socket.io Server
    participant SIM as LiveMatchSimulator (Backend)
    participant DB as MongoDB

    U->>UI: Chạm vào trận đấu đang LIVE
    UI->>P: openMatch(matchId)
    P->>S: connect() & emit("join_match_room", { matchId })
    S-->>P: emit("viewer_count", { count })

    loop Chu kỳ giả lập mỗi 15 giây (hoặc khi gọi lệnh kích hoạt)
        SIM->>SIM: Tăng phút thi đấu (ví dụ: 77' -> 78')<br/>Sinh sự kiện có trọng số (Bàn thắng, Thẻ vàng, Thay người, Phạt góc / Baron, Rồng)
        SIM->>DB: Cập nhật score, minuteOrGame, stats & đẩy sự kiện vào mảng timelineEvents
        SIM->>S: io.to("match:<matchId>").emit("match_live_updated", updatedMatchData)
        S-->>P: Nhận sự kiện "match_live_updated"
        P-->>UI: notifyListeners() -> Nháy sáng tỷ số mới (600ms),<br/>thêm dòng sự kiện mới vào Tab Diễn biến & cập nhật thanh Thống kê
    end

    U->>UI: Bấm thoát khỏi màn hình chi tiết trận đấu
    UI->>P: dispose() -> emit("leave_match_room", { matchId })
```

---

## 8. Máy trạng thái Vòng đời Ứng dụng (Lifecycle State Machine)

```mermaid
stateDiagram-v2
    [*] --> resumed: Khởi động ứng dụng / Khôi phục cấu hình từ Hive
    resumed --> inactive: Kéo thanh thông báo / Có cuộc gọi đến
    inactive --> resumed: Quay lại màn hình đang mở
    inactive --> paused: Ẩn ứng dụng xuống nền / Khóa màn hình
    paused --> resumed: Mở lại ứng dụng từ nền
    paused --> detached: Hệ điều hành đóng ứng dụng

    note right of resumed
        - Tự động kết nối lại Socket.io & join lại phòng trận đấu LIVE (nếu đang mở màn chi tiết trận)
        - Đồng bộ dữ liệu mới từ API
    end note
    note right of paused
        - Lưu ngay trạng thái phiên & bài đọc dở vào Hive
        - Ngắt kết nối Socket.io tạm thời để tiết kiệm pin và băng thông
    end note
```

---

## 9. Mô hình Dữ liệu (MongoDB & Hive)

```mermaid
erDiagram
    USER ||--o{ ARTICLE_COMMENT : "viết bình luận"
    ARTICLE ||--o{ ARTICLE_COMMENT : "chứa bình luận"

    USER {
        ObjectId _id PK
        string email UK
        string passwordHash
        string displayName
        string avatarUrl
        array favoriteSports
        array favoriteTeams
        date createdAt
    }

    ARTICLE {
        string id PK
        string sourceId UK
        string title
        string summary
        string contentHtml
        string thumbnailUrl
        string category
        array tags
        string sourceName
        date publishedAt
        int readingTimeMinutes
        int commentCount
    }

    ARTICLE_COMMENT {
        ObjectId _id PK
        string articleId FK
        ObjectId userId FK
        string userName
        string userAvatar
        string content
        date createdAt
    }

    MATCH {
        string id PK
        string sportType
        string tournamentName
        string status
        string minuteOrGame
        date startTime
        object homeTeam
        object awayTeam
        object stats
        array timelineEvents
    }
```

**Cấu trúc một phần tử trong mảng `timelineEvents` của `MATCH` (Phục vụ Live Match Simulator):**
```json
{
  "id": "evt_01",
  "minute": "78'",
  "type": "GOAL",
  "team": "HOME",
  "playerName": "Vinicius Jr.",
  "description": "Ghi bàn nâng tỷ số lên 2-1 từ pha phản công nhanh!"
}
```

### 9.1. Mô hình Dữ liệu Cục bộ trên Thiết bị (Hive Local Boxes)

```mermaid
erDiagram
    NEWS_CACHE_BOX ||--o{ ARTICLE : "key = category_page"
    BOOKMARKS_BOX ||--o{ ARTICLE : "key = articleId (lưu đầy đủ contentHtml)"
    MATCHES_CACHE_BOX ||--o{ MATCH : "key = date_status"
    APP_STATE_BOX ||--|| APP_SETTINGS_AND_SESSION : "key = state"

    APP_SETTINGS_AND_SESSION {
        string jwtToken
        string userId
        string displayName
        array favoriteSports
        array favoriteTeams
        bool onboardingDone
        string appThemeMode
        string readerThemeMode
        int readerFontSize
    }
```

---

## 10. Hợp đồng API $\leftrightarrow$ Màn hình (API Contract Map)

| Màn hình (Figma) | Endpoint REST / Sự kiện Socket.io | Hive Box tương ứng | Ghi chú nghiệp vụ |
| :--- | :--- | :--- | :--- |
| **00 Splash** | `GET /api/v1/users/me` | `app_state_box` | Kiểm tra JWT và trạng thái đã qua Onboarding |
| **01 Onboarding / Auth** | `POST /api/v1/auth/login`<br>`POST /api/v1/auth/register`<br>`PUT /api/v1/users/me/preferences` | `app_state_box` | Hỗ trợ vào thẳng app ở chế độ Khách (Guest) |
| **02 News Feed (Tab 1)** | `GET /api/v1/news?category=&page=&search=` | `news_cache_box` | Đọc tin tức, lọc chuyên mục, tìm kiếm bài báo |
| **03 Article Reader & Comments** | `GET /api/v1/news/:id`<br>`GET /api/v1/news/:id/comments`<br>`POST /api/v1/news/:id/comments` | `bookmarks_box` | Đọc bài báo, chỉnh cỡ chữ/màu nền, đọc & gửi bình luận dưới bài viết |
| **04 Match Center (Tab 2)** | `GET /api/v1/matches?sportType=&status=&date=` | `matches_cache_box` | Xem lịch thi đấu (`UPCOMING`), kết quả tỷ số (`FINISHED`) và trận đang đá (`LIVE`) |
| **05 Live Match Detail** | `GET /api/v1/matches/:id`<br>`POST /api/v1/matches/:id/simulate-event`<br>Socket: `join_match_room`, `match_live_updated` | — | Tự động nhảy phút, tỷ số, dòng sự kiện (`Timeline Events`) và thanh thống kê (`Stats`) qua Socket.io |
| **06 Profile & Bookmarks (Tab 3)** | `GET /api/v1/users/me` | `bookmarks_box`, `app_state_box` | Quản lý tài khoản, danh sách bài báo đã lưu và cài đặt giao diện |

---

## 11. Chiến lược Xử lý Lỗi, Bảo mật & Kiểm thử

### 11.1. Chiến lược Xử lý Lỗi (Failure $\rightarrow$ UI State Mapping)

```mermaid
flowchart LR
    EX["Exception ở tầng Data<br/>DioException / HiveError / SocketException"] --> MAP["RepositoryImpl<br/>Bắt & chuyển đổi sang Either<Failure, T>"]
    MAP --> F1["OfflineFailure"]
    MAP --> F2["ServerFailure (5xx, Timeout)"]
    MAP --> F3["AuthFailure (401 Unauthorized)"]
    MAP --> F4["CacheFailure (Chưa có dữ liệu đệm)"]
    MAP --> F5["ValidationFailure (400 Bad Request)"]
    
    F1 --> U1["Hiện Banner 'Đang xem dữ liệu đã lưu'<br/>+ Giữ nguyên dữ liệu từ Hive"]
    F2 --> U2["Hiện Snackbar 'Không thể làm mới dữ liệu'<br/>+ Nút Thử lại (giữ danh sách cũ)"]
    F3 --> U3["Xóa token hết hạn -> Chuyển về Chế độ Khách<br/>+ Mở Bottom Sheet Đăng nhập khi gửi bình luận"]
    F4 --> U4["Hiện Empty State + Nút Tải lại"]
    F5 --> U5["Hiện dòng chữ báo lỗi màu đỏ dưới ô nhập liệu"]
```

---

### 11.2. Các Biện pháp Bảo mật (Security Measures)

| Rủi ro bảo mật | Giải pháp kỹ thuật trong ArenaHub |
| :--- | :--- |
| **Lộ mật khẩu người dùng** | Băm mật khẩu một chiều bằng `bcryptjs` (salt rounds = 10) trước khi lưu vào MongoDB; tuyệt đối không trả trường `passwordHash` trong JSON response. |
| **Giả mạo danh tính khi bình luận bài báo** | Endpoint `POST /api/v1/news/:id/comments` bắt buộc đi qua middleware `authGuard` kiểm tra chữ ký JWT; server tự trích xuất `userId` và `userName` từ payload của token thay vì tin tưởng dữ liệu do client gửi lên. |
| **Spam bình luận & Brute-force đăng nhập** | Tích hợp `express-rate-limit` giới hạn tần suất gửi bình luận (tối đa 5 bình luận/phút/user) và giới hạn số lần thử đăng nhập. |
| **Tấn công XSS qua nội dung HTML bài báo & bình luận** | Backend lọc sạch thẻ `<script>`, `<iframe>` độc hại trong `contentHtml` từ RSS và giới hạn bình luận $\le 300\text{ ký tự}$ (chỉ lưu văn bản thuần). |
| **Lộ khóa API bên thứ ba** | Toàn bộ khóa kết nối MongoDB Atlas, JWT Secret và API bên ngoài được lưu trong biến môi trường `.env` trên Backend (đã đưa vào `.gitignore`), tuyệt đối không nhúng cứng vào mã nguồn Flutter. |

---

### 11.3. Chiến lược Kiểm thử (Testing Strategy)

| Tầng kiến trúc | Loại kiểm thử | Công cụ sử dụng | Kịch bản kiểm thử tiêu biểu |
| :--- | :--- | :--- | :--- |
| **Domain Layer** | Unit Test | `flutter_test`, `mocktail`, `dartz` | Kiểm thử `GetNewsUseCase`, `PostArticleCommentUseCase`, `GetMatchesUseCase` trả về đúng `Right(Data)` hoặc `Left(Failure)`. |
| **Data Layer** | Unit Test | `flutter_test`, `mocktail` | Giả lập `NetworkInfo.isConnected == false` để xác minh `NewsRepositoryImpl` tự động trả dữ liệu đệm từ `Hive` (`news_local_ds`). |
| **Presentation Layer** | Widget Test | `flutter_test` | Kiểm thử hiển thị danh sách bài báo, danh sách bình luận và hiệu ứng cập nhật tỷ số trên `MatchCard`. |
| **Backend API** | Integration Test | `jest`, `supertest` | Kiểm thử `POST /api/v1/news/:id/comments` trả về `401` khi không có JWT và `201` khi có JWT hợp lệ; kiểm thử `LiveMatchSimulator` phát sự kiện Socket.io. |

---

## 12. Bảng Quyết định Kiến trúc (ADR) & Câu hỏi Bảo vệ Dự kiến

### 12.1. Bảng Quyết định Kiến trúc (Architecture Decision Records - ADR)

| Mã ADR | Quyết định kỹ thuật | Phương án thay thế đã cân nhắc | Lý do lựa chọn cho ArenaHub |
| :-: | :--- | :--- | :--- |
| **ADR-01** | **Modular Clean Architecture 3 tầng** (`presentation`, `domain`, `data`) chia theo 3 module tính năng | MVC truyền thống hoặc chia thư mục theo loại file | Đảm bảo tính độc lập giữa giao diện và nghiệp vụ, dễ viết Unit Test và giúp các thành viên trong nhóm code song song 3 module (`news`, `match_center`, `auth_profile`) không bị xung đột Git. |
| **ADR-02** | Kết hợp **`provider` (`ChangeNotifier`) + `get_it`** | BLoC, Riverpod, GetX | Đúng trọng tâm công nghệ học phần; `Provider` phụ trách cập nhật UI theo trạng thái, còn `GetIt` đóng vai trò Service Locator quản lý vòng đời các Singleton (`Repositories`, `DataSources`) ngoài cây Widget. |
| **ADR-03** | Điều hướng bằng **`go_router` (`StatefulShellRoute.indexedStack`)** | `Navigator 1.0` hoặc `ShellRoute` thường | Giữ nguyên trạng thái và vị trí cuộn của cả 3 Tab chính (*Tin tức, Trận đấu, Cá nhân*) khi người dùng chuyển qua lại giữa các tab. |
| **ADR-04** | Cơ sở dữ liệu cục bộ **Hive** với chiến lược **Cache-then-Network** | `sqflite` (SQLite) hoặc `SharedPreferences` | Hive viết thuần Dart, tốc độ đọc/ghi đối tượng JSON/Model cực nhanh mà không cần câu lệnh SQL phức tạp; chiến lược Cache-then-Network giúp màn hình hiển thị tức thì và lưu bài viết Bookmark đọc lại mọi lúc. |
| **ADR-05** | **RESTful API** cho Tin tức/Bình luận bài báo + **Socket.io** cho Live Match | Dùng REST Polling định kỳ cho mọi chức năng | Bình luận dưới bài báo không đòi hỏi đẩy từng mili-giây nên dùng REST (`GET/POST`) giúp đơn giản hóa kiến trúc và dễ phân trang; trong khi tỷ số và diễn biến trận đấu `LIVE` cần máy chủ chủ động đẩy xuống tức thì qua `Socket.io` (theo room `match:<id>`). |
| **ADR-06** | Xây dựng **Live Match Simulator** trên Backend | Chỉ lấy dữ liệu trận đấu trực tiếp từ API bên ngoài | Các trận bóng đá châu Âu hoặc giải LoL thường chỉ diễn ra vào tối muộn cuối tuần. Bộ giả lập `LiveMatchSimulator` đảm bảo ứng dụng **luôn có trận đấu đang LIVE** nhảy phút, nhảy tỷ số và cập nhật diễn biến thực tế bất cứ lúc nào giảng viên kiểm tra. |

---

### 12.2. Bộ Câu hỏi & Gợi ý Trả lời Phản biện Bảo vệ Đồ án

**Câu 1: Tại sao nhóm vừa sử dụng `Provider` lại vừa sử dụng `GetIt`? Hai thư viện này có bị trùng lặp chức năng không?**
> **Trả lời:** Hai thư viện đảm nhận hai vai trò hoàn toàn khác nhau và bổ trợ cho nhau trong Clean Architecture:
> - **`GetIt` (Service Locator / Dependency Injection):** Chịu trách nhiệm khởi tạo và cung cấp các đối tượng ở tầng `Domain` (`UseCases`) và tầng `Data` (`Repositories`, `DataSources`, `Dio`, `Hive`) mà không cần phụ thuộc vào `BuildContext` của giao diện.
> - **`Provider` (`ChangeNotifier`):** Chịu trách nhiệm gắn kết trạng thái vào cây Widget (`Presentation Layer`) và thông báo cho giao diện vẽ lại (`notifyListeners()`) khi dữ liệu thay đổi. Câu lệnh `ChangeNotifierProvider(create: (_) => sl<NewsProvider>())` chính là cầu nối chuẩn mực giữa hai thư viện.

**Câu 2: Tại sao bình luận trong bài báo nhóm dùng RESTful API (`GET/POST`), còn phần Live Match lại dùng WebSocket (`Socket.io`)?**
> **Trả lời:** Đây là quyết định tối ưu tài nguyên dựa trên đặc thù nghiệp vụ:
> - Với **Bình luận dưới bài báo**, hành vi của độc giả giống như trên báo điện tử (*VnExpress*): đọc bài xong mới kéo xuống xem bình luận và gửi ý kiến của mình. Việc sử dụng `GET /api/v1/news/:id/comments` và `POST /api/v1/news/:id/comments` vừa nhẹ nhàng, chuẩn xác, dễ kiểm soát xác thực JWT, vừa không làm tốn kết nối socket ngầm khi người dùng đang đọc bài.
> - Ngược lại, với **Live Match**, người xem mở màn hình chi tiết trận đấu để chờ đợi từng bàn thắng, thẻ phạt và sự thay đổi tỷ số theo từng giây mà không muốn phải bấm nút tải lại. Do đó `Socket.io` kết hợp cơ chế chia phòng (`match:<matchId>`) là lựa chọn bắt buộc để server chủ động đẩy (`push`) dữ liệu thời gian thực xuống đúng những thiết bị đang xem trận đó.

**Câu 3: Bộ giả lập trận đấu trực tiếp (`Live Match Simulator`) hoạt động như thế nào để trông giống thật nhất khi demo?**
> **Trả lời:** Trên Backend Node.js, dịch vụ `match_simulator.service.js` quản lý các trận đấu có trạng thái `LIVE`. Cứ mỗi $15\text{ giây}$ (hoặc ngay khi nhóm bấm nút *"⚡ Kích hoạt sự kiện mẫu"* khi thuyết trình), Simulator sẽ:
> 1. Tăng phút thi đấu (ví dụ từ `77'` lên `78'`).
> 2. Sinh sự kiện theo xác suất có trọng số (ví dụ: dịch chuyển tỷ lệ kiểm soát bóng, thêm cú sút trúng đích, thẻ vàng, hoặc ghi bàn thắng mới kèm tên cầu thủ như *Vinicius Jr.*).
> 3. Cập nhật vào MongoDB và lập tức phát sự kiện `match_live_updated` vào phòng Socket `match:<id>`. Trên ứng dụng Flutter, tỷ số mới sẽ tự động nháy sáng màu xanh ngọc lục bảo trong $600\text{ ms}$ và dòng sự kiện mới xuất hiện ngay đầu Tab *Diễn biến*.

**Câu 4: Khi người dùng ở chế độ Khách (chưa đăng nhập) thì có thể sử dụng những chức năng nào?**
> **Trả lời:** Để tối ưu trải nghiệm người dùng mới, chế độ Khách (Guest Mode) được phép sử dụng toàn bộ các chức năng tra cứu và đọc: đọc tin tức, tìm kiếm, lưu bài viết vào bộ nhớ máy, đọc bình luận dưới bài báo, xem lịch thi đấu, kết quả tỷ số và xem tường thuật Live Match giả lập. Hệ thống chỉ yêu cầu đăng nhập (mở Bottom Sheet Login) khi người dùng thực hiện hành động ghi gắn với danh tính là **Gửi bình luận mới dưới bài báo**.
