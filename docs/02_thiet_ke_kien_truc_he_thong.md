# BƯỚC 1.2 – THIẾT KẾ KIẾN TRÚC HỆ THỐNG ARENAHUB

> Mỗi sơ đồ gồm 3 phần: **(1) Sơ đồ** → **(2) Giải thích đọc sơ đồ** → **(3) Tại sao thiết kế như vậy** (kèm phương án đã cân nhắc và lý do loại). Cuối tài liệu có **bộ câu hỏi thầy có thể hỏi** và gợi ý trả lời.
>
> Xem sơ đồ: mở file bằng VS Code + extension *Markdown Preview Mermaid Support*, hoặc dán từng khối vào https://mermaid.live để xuất PNG đưa vào slide.

## Mục lục
1. Kiến trúc tổng thể (High-Level System Architecture)
2. Kiến trúc Backend phân tầng
3. Flutter Modular Clean Architecture
4. Cấu trúc cây Widget: Shell + Media toàn cục
5. Luồng dữ liệu Offline-First (Sequence)
6. Luồng tỷ số trực tiếp & chat Realtime (Sequence)
7. Máy trạng thái vòng đời ứng dụng (Lifecycle State Machine)
8. Pipeline xử lý 3 cảm biến
9. Mô hình dữ liệu (MongoDB + Hive)
10. Sơ đồ triển khai (Deployment)
11. Bảng quyết định kiến trúc (ADR)
12. Câu hỏi bảo vệ dự kiến

---

## 1. Kiến trúc tổng thể

```mermaid
flowchart LR
    subgraph Client["📱 Mobile App - Flutter"]
        UI["Presentation<br/>Pages + Providers"]
        DOM["Domain<br/>UseCases + Entities"]
        DATA["Data<br/>Repositories"]
        HIVE[("Hive<br/>Local DB")]
        SENS["Sensor Service<br/>Light / Accel"]
        MEDIA["Global Media Layer<br/>just_audio + YouTube iframe"]
        UI --> DOM --> DATA
        DATA <--> HIVE
        SENS --> UI
        MEDIA --> UI
    end

    subgraph Server["🖥️ Backend - Node.js"]
        API["Express REST API<br/>/api/v1"]
        SOCK["Socket.io<br/>Realtime Gateway"]
        AGG["Aggregator Cronjob<br/>node-cron"]
        SIM["Live Match Simulator"]
        DB[("MongoDB")]
        API <--> DB
        SOCK <--> DB
        AGG --> DB
        SIM --> DB
        SIM --> SOCK
    end

    subgraph Ext["🌐 External Public Sources"]
        RSS["RSS Feeds<br/>Thể thao / Esports"]
        SB["ScoreBat API"]
        FD["Football-Data API"]
        YT["YouTube Data API"]
        IT["iTunes Podcast API"]
    end

    DATA -- "HTTPS REST (Dio + JWT)" --> API
    DATA <-- "WebSocket (socket_io_client)" --> SOCK
    MEDIA -- "Stream video" --> YTP["YouTube CDN"]
    MEDIA -- "Stream MP3" --> PODCDN["Podcast CDN"]
    AGG -- "Định kỳ kéo dữ liệu" --> RSS & SB & FD & YT & IT
```

**Đọc sơ đồ:** Hệ thống có 3 khối. App **không bao giờ gọi trực tiếp** API bên ngoài; mọi dữ liệu metadata đi qua Backend. Riêng nội dung media nặng (video/MP3) được **stream thẳng từ CDN gốc** về app.

**Tại sao?**
| Quyết định | Lý do | Phương án bị loại |
| :--- | :--- | :--- |
| Backend làm **API Gateway / Aggregator** | 5 nguồn có 5 định dạng khác nhau (XML RSS, JSON khác cấu trúc) → backend **chuẩn hóa** về 5 model thống nhất; app chỉ cần biết 1 hợp đồng API | App gọi thẳng 5 API: lộ API key trong APK, mỗi nguồn đổi format là phải phát hành lại app, tốn pin/băng thông |
| Ẩn API key ở server | APK có thể dịch ngược → key YouTube/Football-Data bị đánh cắp, hết quota | Lưu key trong app |
| Cronjob kéo dữ liệu định kỳ thay vì gọi khi user request | Quota miễn phí rất thấp (Football-Data 10 req/phút, YouTube 10.000 unit/ngày). 1.000 user × mỗi lần mở app = vượt quota. Cron kéo 1 lần, phục vụ N user | Proxy theo thời gian thực |
| Media stream thẳng từ CDN | Server sinh viên không đủ băng thông để trung chuyển video; YouTube bắt buộc phát qua player chính thức (điều khoản) | Tải video về server rồi phát lại |
| REST cho dữ liệu "kéo", WebSocket cho dữ liệu "đẩy" | Tin tức/video thay đổi theo phút → REST + cache là đủ. Tỷ số/chat thay đổi theo giây → cần server **chủ động đẩy** | Polling REST mỗi 3 s: 20 req/phút/user, trễ trung bình 1.5 s, tốn pin |
| **Live Match Simulator** | Ngày bảo vệ có thể không có trận nào đang đá → demo realtime thất bại. Simulator đảm bảo luôn có trận LIVE để trình diễn | Phụ thuộc lịch thật |

---

## 2. Kiến trúc Backend phân tầng

```mermaid
flowchart TB
    REQ(["HTTP Request"]) --> MW
    subgraph MW["Middleware"]
        CORS["cors"] --> JSON["express.json"] --> AUTH["authGuard<br/>verify JWT"] --> RL["rateLimiter"]
    end
    MW --> R["routes/<br/>auth, news, videos,<br/>podcasts, matches, users"]
    R --> C["controllers/<br/>validate input, gọi service,<br/>định dạng response"]
    C --> S["services/<br/>business logic"]
    S --> M["models/ - Mongoose<br/>User, Article, VideoHighlight,<br/>PodcastEpisode, Match, Comment"]
    M --> DB[("MongoDB")]

    subgraph BG["Tiến trình nền"]
        CRON["aggregator.service<br/>node-cron mỗi 15-30 phút"] --> NORM["normalizer<br/>map về schema chuẩn"] --> M
        SIMU["match_simulator.service<br/>mỗi 20 giây"] --> M
    end

    subgraph RT["sockets/"]
        IO["Socket.io Server<br/>auth handshake JWT"] --> ROOM["Room: match:ID"]
    end
    SIMU -- "emit match_score_updated" --> ROOM
    C -- "POST comment → emit new_match_comment" --> ROOM
```

**Đọc sơ đồ:** Request đi qua chuỗi middleware → route → controller → service → model. Hai tiến trình nền (Aggregator, Simulator) ghi vào cùng DB; Simulator và Controller bình luận phát sự kiện vào **room theo trận**.

**Tại sao?**
- **Tách controller / service:** controller chỉ lo HTTP (đọc `req`, trả `res`), service chứa nghiệp vụ → service **tái sử dụng được** cho cả REST lẫn Socket (ví dụ `commentService.create()` được gọi từ `POST /comments` và từ sự kiện `send_match_comment`).
- **Room theo trận (`match:<id>`):** chỉ client đang xem trận đó nhận sự kiện → giảm băng thông từ O(tất cả user) xuống O(người xem trận).
- **Normalizer riêng:** khi một nguồn đổi format, chỉ sửa 1 hàm map, không đụng controller/app.
- **MongoDB thay vì SQL:** dữ liệu từ nhiều nguồn có cấu trúc lỏng (stats khác nhau giữa bóng đá và LoL: bóng đá có `possession`, LoL có `kills`, `gold`) → document linh hoạt hơn bảng cố định.
- **Upsert theo `sourceId`:** cron chạy lặp lại không tạo bản ghi trùng (idempotent).

---

## 3. Flutter Modular Clean Architecture

```mermaid
flowchart TB
    subgraph P["PRESENTATION - phụ thuộc Flutter"]
        PG["Pages / Widgets"] --> PV["Providers - ChangeNotifier<br/>NewsProvider, MatchProvider..."]
    end
    subgraph D["DOMAIN - Dart thuần, không import Flutter"]
        UC["UseCases<br/>GetNews, ToggleBookmark,<br/>WatchLiveScore..."] --> E["Entities<br/>Article, Match..."]
        UC --> RI["Repository Interfaces<br/>abstract class NewsRepository"]
    end
    subgraph DA["DATA - chi tiết hạ tầng"]
        RIMPL["Repository Impl"] --> RDS["Remote DataSource<br/>Dio / Socket"]
        RIMPL --> LDS["Local DataSource<br/>Hive"]
        RIMPL --> NI["NetworkInfo<br/>connectivity_plus"]
        MOD["Models<br/>fromJson / toJson / HiveAdapter"] -. "extends" .-> E
    end
    PV --> UC
    RIMPL -. "implements" .-> RI
    DI["injection_container.dart<br/>get_it"] -. "tiêm phụ thuộc" .-> PV & UC & RIMPL
```

**Cấu trúc thư mục mỗi module (ví dụ `features/news/`):**
```text
news/
├── domain/      entities/article.dart · repositories/news_repository.dart · usecases/get_news.dart, toggle_bookmark.dart
├── data/        models/article_model.dart · datasources/news_remote_ds.dart, news_local_ds.dart · repositories/news_repository_impl.dart
└── presentation/ providers/news_provider.dart, reader_theme_provider.dart · pages/news_feed_page.dart, article_reader_page.dart · widgets/
```

**Quy tắc phụ thuộc (Dependency Rule):** mũi tên chỉ hướng **vào trong**. `Domain` không biết `Data` hay `Flutter` tồn tại. `Data` **implements** interface do `Domain` định nghĩa → đây là nguyên lý **Dependency Inversion (chữ D trong SOLID)**.

**Tại sao?**
| Câu hỏi | Trả lời |
| :--- | :--- |
| Tại sao 3 tầng? | Mỗi tầng có **một lý do để thay đổi** (Single Responsibility): đổi giao diện → chỉ sửa Presentation; đổi từ Hive sang SQLite → chỉ sửa Data; đổi luật nghiệp vụ → chỉ sửa Domain |
| Tại sao Domain không import Flutter? | Unit test chạy bằng `dart test` thuần, nhanh, không cần emulator. Mock repository để test use case |
| Tại sao chia module theo **tính năng** chứ không theo loại file? | 5 module độc lập (`news`, `highlights`, `podcasts`, `match_center`, `auth_profile`) → mỗi thành viên nhóm làm một module không xung đột Git; xóa/thêm tính năng = xóa/thêm 1 thư mục |
| Tại sao `Either<Failure, T>` (dartz)? | Buộc tầng trên **phải xử lý** cả nhánh lỗi lúc biên dịch (`fold(onFailure, onSuccess)`), thay vì quên `try/catch` → crash |
| Tại sao `provider` thay vì Bloc/Riverpod? | Theo tech stack môn học; `ChangeNotifier` là API có sẵn của Flutter, ít boilerplate, đủ cho quy mô này. FootballMojo và tsacdop chứng minh Provider đáp ứng tốt app media |
| Tại sao `get_it`? | `provider` chỉ truy cập được trong cây widget (cần `BuildContext`). Các service như `GlobalAudioProvider`, `SensorManagerService` cần được gọi từ **ngoài cây widget** (callback lifecycle, timer) → GetIt là Service Locator toàn cục. Provider dùng để **rebuild UI**, GetIt dùng để **khởi tạo & cung cấp instance** |
| `registerLazySingleton` vs `registerFactory`? | Repository, DataSource, Dio → **LazySingleton** (một instance, tạo khi cần). Provider của màn hình chi tiết → **Factory** (mỗi lần mở màn tạo mới, tránh rò trạng thái giữa 2 trận đấu khác nhau) |

---

## 4. Cấu trúc cây Widget: Shell + Media toàn cục

```mermaid
flowchart TB
    MA["MaterialApp.router<br/>theme / darkTheme"] --> B["builder: GlobalMediaOverlay"]
    B --> ST["Stack"]
    ST --> GR["GoRouter"]
    ST --> PIP["FloatingPiPVideo<br/>AnimatedPositioned<br/>1 instance YouTube duy nhất"]
    GR --> SPL["/splash"]
    GR --> ONB["/onboarding · /login"]
    GR --> SHELL["StatefulShellRoute.indexedStack"]
    GR --> FULL["Route toàn màn hình<br/>/article/:id · /match/:id · /player"]
    SHELL --> MS["MainScaffold"]
    MS --> MSST["Stack"]
    MSST --> IDX["IndexedStack - 4 nhánh<br/>giữ trạng thái"]
    MSST --> MINI["PersistentMiniPlayerBar<br/>hiện khi có podcast"]
    MS --> NAV["NavigationBar 4 tab"]
    IDX --> T1["Tab 1 /news"]
    IDX --> T2["Tab 2 /highlights"]
    IDX --> T3["Tab 3 /podcasts"]
    IDX --> T4["Tab 4 /matches"]
```

**Tại sao?**
- **`StatefulShellRoute.indexedStack`:** mỗi tab có `Navigator` riêng và được giữ trong `IndexedStack` → chuyển tab **không mất vị trí cuộn, không tải lại dữ liệu** (giống YouTube/Spotify). `ShellRoute` thường sẽ dựng lại tab mỗi lần chuyển.
- **MiniPlayer đặt trong `MainScaffold` (nằm trên NavigationBar):** theo pattern Musify — nằm trong *vùng ngón cái* (thumb zone), luôn thấy ở mọi tab. Ghi đè `MediaQuery.padding.bottom += 64` để danh sách bên dưới **không bị che** mục cuối.
- **Mini-video đặt ở `MaterialApp.builder` (cao hơn router):** video phải sống sót qua *mọi* điều hướng, kể cả khi mở route toàn màn hình (đọc báo). Nếu đặt trong Shell, mở `/article/:id` sẽ che mất video. Đặt cao nhất + chỉ có **1 instance** để WebView YouTube không bị tạo lại (pattern FluxTube `GlobalPipOverlay`).
- **Route chi tiết nằm ngoài Shell:** màn đọc báo/chi tiết trận cần toàn màn hình, không có bottom bar → tập trung nội dung.

---

## 5. Luồng dữ liệu Offline-First

```mermaid
sequenceDiagram
    autonumber
    actor U as Người dùng
    participant P as NewsProvider
    participant UC as GetNews UseCase
    participant R as NewsRepositoryImpl
    participant L as Hive news_cache_box
    participant N as NetworkInfo
    participant API as Backend REST

    U->>P: Mở tab News
    P->>UC: call(category, page)
    UC->>R: getNews()
    R->>L: đọc cache theo key category_page
    L-->>R: danh sách cũ (nếu có)
    R-->>P: emit dữ liệu cache ngay
    P-->>U: Hiển thị tức thì (không shimmer)
    R->>N: isConnected?
    alt Có mạng
        R->>API: GET /api/v1/news
        alt Thành công
            API-->>R: JSON mới
            R->>L: ghi đè cache
            R-->>P: Right(dữ liệu mới)
            P-->>U: Cập nhật danh sách
        else Server lỗi / timeout
            R-->>P: Giữ cache + Left(ServerFailure)
            P-->>U: Snackbar "Không thể làm mới"
        end
    else Mất mạng
        R-->>P: Left(OfflineFailure) + dữ liệu cache
        P-->>U: Banner "Đang xem ngoại tuyến"
    end
```

**Tại sao chiến lược "Cache-then-Network" (Stale-While-Revalidate)?**
- **Hiệu năng cảm nhận:** người dùng thấy nội dung **ngay lập tức** từ Hive (đọc đĩa ~ms) thay vì chờ mạng (~300–1000 ms).
- **Cải tiến so với repo mẫu:** `news_app` và `ResoCoder` chỉ đọc cache khi *mất mạng*; nếu *có Wi-Fi nhưng server sập* → màn hình lỗi. ArenaHub luôn ưu tiên giữ dữ liệu cũ.
- **Tại sao Hive?** NoSQL key-value thuần Dart, không cần native bridge như SQLite → đọc/ghi nhanh, lưu trực tiếp object qua `TypeAdapter`. Dữ liệu của ArenaHub là dạng "danh sách tài liệu" không cần JOIN → không cần SQL.
- **Phân chia Hive Box:**

| Box | Nội dung | Chính sách |
| :--- | :--- | :--- |
| `news_cache_box` | Trang 1 mỗi category | Ghi đè mỗi lần tải; tối đa 50 bài |
| `bookmarks_box` | Bài đã lưu (có `contentHtml` đầy đủ) | Chỉ xóa khi người dùng bỏ lưu |
| `matches_cache_box` | Lịch & kết quả gần nhất | Ghi đè; hiển thị kèm "Cập nhật lúc HH:mm" |
| `app_state_box` | `PlaybackAndSensorState` + theme + token | Ghi mỗi 5 s / khi đổi cài đặt |

---

## 6. Luồng tỷ số trực tiếp & chat Realtime

```mermaid
sequenceDiagram
    autonumber
    participant A as App - MatchDetailProvider
    participant S as Socket.io Server
    participant SIM as Match Simulator
    participant DB as MongoDB

    A->>S: connect với auth.token = JWT
    S->>S: verify JWT, gắn socket.user
    A->>S: join_match_room { matchId }
    S-->>A: viewer_count { count }
    loop Mỗi 20 giây
        SIM->>DB: cập nhật minute / score trận LIVE
        SIM->>S: io.to(match:ID).emit
        S-->>A: match_score_updated { matchId, home, away, minute }
        A->>A: notifyListeners → hiệu ứng nháy tỷ số
    end
    A->>S: send_match_comment { matchId, content }
    S->>S: rate limit 1 tin / 2 giây, lọc nội dung
    S->>DB: lưu Comment với userName lấy từ JWT
    S-->>A: new_match_comment (phát cho cả room)
    Note over A,S: Mất mạng → socket tự reconnect →<br/>App gửi lại join_match_room + GET comments bù
    A->>S: leave_match_room khi rời màn hình
```

**Tại sao?**
- **Socket.io thay vì WebSocket thuần:** có sẵn *auto-reconnect*, *room*, *fallback long-polling* khi mạng chặn WebSocket, và client Dart chính thức.
- **JWT ở handshake:** xác thực **một lần** khi kết nối; server tự lấy `userName` từ token → **không thể mạo danh** (spec gốc để client tự gửi `userName` là lỗ hổng).
- **`leave_match_room`:** tránh nhận sự kiện của trận đã rời → tiết kiệm pin và tránh cập nhật nhầm UI.
- **Bù dữ liệu sau reconnect:** sự kiện phát trong lúc mất kết nối sẽ mất → gọi lại `GET /matches/:id/comments?after=<lastTs>`.
- **Lắc để làm mới (Shake)** gọi `GET /matches?status=LIVE` — kênh dự phòng khi socket gặp sự cố, đồng thời là điểm trình diễn cảm biến.

---

## 7. Máy trạng thái vòng đời ứng dụng

```mermaid
stateDiagram-v2
    [*] --> resumed: Mở app / Splash khôi phục Hive
    resumed --> inactive: Kéo thanh thông báo / Cuộc gọi đến
    inactive --> resumed: Quay lại
    inactive --> hidden: Chuyển app khác
    hidden --> paused: App vào nền hoàn toàn
    paused --> hidden: Mở lại
    hidden --> inactive
    paused --> detached: Hệ điều hành hủy app
    detached --> [*]

    note right of resumed
        Audio: tiếp tục nếu đang phát
        Video: cho phép phát
        Sensors: BẬT lắng nghe
        Socket: kết nối lại + join room
    end note
    note right of inactive
        Lưu ngay vị trí audio/video vào Hive
        Video YouTube: pause
        Audio: giữ nguyên - audio_session xử lý cuộc gọi
    end note
    note right of paused
        Audio: TIẾP TỤC PHÁT NỀN - foreground service
        Video: pause + giải phóng
        Sensors: HỦY subscription - tiết kiệm pin
        Socket: ngắt kết nối
        Timer 5s: dừng nếu không có audio
    end note
```

**Bảng tác động chi tiết (`AppLifecycleObserver` – `WidgetsBindingObserver.didChangeAppLifecycleState`):**

| Trạng thái | Audio Podcast | Video YouTube | Hive Auto-save | Cảm biến | Socket |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `resumed` | Phát tiếp nếu đang phát | Cho phép | Timer 5 s chạy | **Subscribe** | Connect + rejoin |
| `inactive` | Không đổi | **Pause** | **Lưu ngay 1 lần** | Giữ | Giữ |
| `hidden` / `paused` | **Phát nền** (foreground service + notification) | Pause, lưu vị trí | Chạy nếu audio phát | **Unsubscribe** | Disconnect |
| `detached` | Dừng | Close | Lưu lần cuối | Hủy | Hủy |

**Tại sao?**
- **Lưu mỗi 5 s + lưu ngay khi `inactive`:** nếu chỉ lưu khi `paused`, app bị kill đột ngột (hết pin, OS thu hồi RAM) sẽ mất vị trí. Chu kỳ 5 s giới hạn mất mát tối đa **5 giây**, trong khi chi phí ghi Hive (vài byte) không đáng kể. `inactive` là tín hiệu sớm nhất trước khi app có thể bị hủy.
- **Video pause khi vào nền, audio thì không:** YouTube iframe không hỗ trợ phát nền (và điều khoản YouTube không cho phép). Podcast là nội dung "nghe" → phát nền là giá trị cốt lõi.
- **Hủy cảm biến khi vào nền:** cảm biến gia tốc lấy mẫu ~50–100 Hz → tốn pin nếu chạy nền; người dùng không thể lắc/đọc khi app không hiển thị.
- **Cuộc gọi / rút tai nghe:** không tự viết, giao cho `audio_session` (đã kiểm chứng trong mã `just_audio.dart` dòng 370–405) → đúng chuẩn Audio Focus của Android/iOS.

---

## 8. Pipeline xử lý 3 cảm biến

```mermaid
flowchart LR
    subgraph SRC["Nguồn dữ liệu thô"]
        LS["light_sensor<br/>lux - chỉ Android"]
        AC["sensors_plus<br/>accelerometerEventStream<br/>x, y, z m/s²"]
    end

    subgraph SMS["SensorManagerService - core/sensors"]
        LF["Bộ lọc ánh sáng<br/>trung bình trượt 5 mẫu<br/>+ Hysteresis 30/50 lux<br/>+ ổn định 2 giây"]
        SD["ShakeDetector<br/>a = √(x²+y²+z²)<br/>a > 15 m/s²<br/>debounce 1.5 giây"]
        OD["OrientationDetector<br/>|x| > |y| và |x| > 7<br/>ổn định 300 ms"]
    end

    subgraph CONS["Bên tiêu thụ"]
        RTP["ReaderThemeProvider<br/>→ sepiaDark + Toast"]
        MCP["MatchCenter: refresh<br/>+ HapticFeedback"]
        HLP["Highlights: mở<br/>video ngẫu nhiên"]
        VFC["VideoFullscreenController<br/>→ landscape + fullscreen"]
    end

    SET{{"SensorSettingsProvider<br/>3 công tắc - Hive"}}
    LS --> LF --> RTP
    AC --> SD
    AC --> OD --> VFC
    SD -- "trang hiện tại = Match" --> MCP
    SD -- "trang hiện tại = Highlights" --> HLP
    SET -. "bật / tắt" .-> LF & SD & OD
```

**Tại sao?**
| Thiết kế | Lý do |
| :--- | :--- |
| **Một `SensorManagerService` duy nhất** | Mỗi cảm biến chỉ có 1 subscription dù nhiều màn hình cần → tránh lấy mẫu trùng lặp, dễ bật/tắt theo lifecycle |
| **Chỉ subscribe khi màn hình cần** | Light chỉ bật ở `ArticleReaderPage`; Shake chỉ bật ở `MatchCenter`/`Highlights`; Orientation chỉ bật khi đang xem video → tiết kiệm pin |
| **Ngưỡng 15 m/s²** | Đứng yên, gia tốc kế đo được ≈ 9.8 m/s² (trọng lực). Đi bộ ≈ 10–13. Lắc mạnh có chủ đích > 15 (≈ 1.5g) → loại bỏ báo động giả khi cầm máy đi lại |
| **Debounce 1.5 s** | Một cú lắc tạo nhiều đỉnh liên tiếp → không debounce sẽ gọi API 5–10 lần |
| **Trung bình trượt + Hysteresis cho ánh sáng** | Lux dao động liên tục (bóng người, đèn nhấp nháy 50 Hz). Một ngưỡng duy nhất 30 lux sẽ làm theme **nhấp nháy** quanh ngưỡng. Hai ngưỡng (vào tối < 30, ra sáng > 50) + ổn định 2 s → chuyển mượt |
| **Orientation dùng Accelerometer, không dùng Gyroscope** | Gyroscope đo **tốc độ quay** (rad/s): khi máy đã nằm ngang yên, gyro ≈ 0 → không biết máy đang ngang. Accelerometer cho **vector trọng lực**: máy dọc → trọng lực dồn trục y; máy ngang → dồn trục x. Hoạt động **cả khi người dùng khóa xoay màn hình hệ thống** |
| **Graceful degradation iOS** | iOS không cung cấp API cảm biến ánh sáng công khai → ẩn công tắc "Tự động", cho chọn thủ công |
| **Haptic khi shake thành công** | Phản hồi đa giác quan: người dùng biết thao tác đã được nhận mà không cần nhìn màn hình |

---

## 9. Mô hình dữ liệu

```mermaid
erDiagram
    USER ||--o{ COMMENT : "viết"
    MATCH ||--o{ COMMENT : "có"
    MATCH |o--o| VIDEO_HIGHLIGHT : "highlightVideoId"
    USER {
        ObjectId _id
        string email UK
        string passwordHash
        string displayName
        string avatarUrl
        array favoriteTeams
        array favoriteSports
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
    }
    VIDEO_HIGHLIGHT {
        string id PK
        string youtubeVideoId UK
        string title
        string thumbnailUrl
        int durationSeconds
        string category
        bool isShort
        string matchId FK
        date publishedAt
    }
    PODCAST_EPISODE {
        string id PK
        string title
        string podcastChannel
        string description
        string audioUrl
        string coverImageUrl
        int durationSeconds
        string category
        date publishedAt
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
        string highlightVideoId FK
    }
    COMMENT {
        ObjectId _id
        string matchId FK
        ObjectId userId FK
        string userName
        string content
        date createdAt
    }
```

**Tại sao?**
- **`homeTeam`/`awayTeam`/`stats` nhúng (embedded) trong `Match`:** luôn đọc cùng trận, không bao giờ truy vấn riêng → nhúng giúp 1 lần đọc thay vì JOIN/populate.
- **`Comment` là collection riêng (reference):** số bình luận không giới hạn; nhúng vào `Match` sẽ vượt giới hạn 16 MB/document của MongoDB và mỗi lần cập nhật tỷ số phải ghi lại cả mảng bình luận.
- **Index:** `Article {category, publishedAt:-1}` (lọc + sắp xếp feed), `Match {status, startTime}`, `Comment {matchId, createdAt}`, `sourceId` unique (chống trùng khi cron chạy lại).
- **Hive lưu entity đã chuẩn hóa giống JSON API** → cùng một `fromJson` dùng cho cả dữ liệu mạng lẫn cache.

---

## 10. Sơ đồ triển khai

```mermaid
flowchart LR
    subgraph Dev["Máy phát triển / Demo"]
        EMU["Android Emulator<br/>hoặc điện thoại thật"]
        NODE["Node.js server<br/>:3000"]
    end
    subgraph Cloud["Cloud - miễn phí"]
        ATLAS[("MongoDB Atlas M0")]
        RENDER["Render / Railway<br/>Node.js - tùy chọn"]
    end
    EMU -- "http://10.0.2.2:3000 (emulator)<br/>http://IP-LAN:3000 (máy thật)" --> NODE
    NODE --> ATLAS
    EMU -. "bản release" .-> RENDER --> ATLAS
```

**Tại sao?** MongoDB Atlas M0 miễn phí, không cần cài Mongo cục bộ, dữ liệu dùng chung cho cả nhóm. `10.0.2.2` là địa chỉ đặc biệt để emulator Android trỏ về `localhost` của máy tính. Base URL đặt trong `core/constants/api_constants.dart` theo `--dart-define` để đổi môi trường không cần sửa mã.

---

## 11. Bảng quyết định kiến trúc (ADR tóm tắt)

| # | Quyết định | Phương án thay thế | Lý do chọn |
| :-: | :--- | :--- | :--- |
| ADR-01 | Clean Architecture 3 tầng, chia theo feature | MVC, chia theo layer | Testable, tách biệt, làm việc nhóm song song |
| ADR-02 | `provider` + `get_it` | Bloc, Riverpod, GetX | Theo yêu cầu môn; Provider cho UI, GetIt cho service ngoài cây widget |
| ADR-03 | `go_router` `StatefulShellRoute.indexedStack` | Navigator 1.0, `ShellRoute` | Giữ trạng thái 4 tab, hỗ trợ deep link `/match/:id` |
| ADR-04 | Hive cho offline | SQLite/sqflite, SharedPreferences | Nhanh, thuần Dart, lưu object; SharedPreferences chỉ hợp key-value nhỏ |
| ADR-05 | Cache-then-Network | Network-first | Hiển thị tức thì, chịu lỗi server |
| ADR-06 | Socket.io room theo trận | Polling, Firebase | Đẩy tức thì, kiểm soát backend, không phụ thuộc dịch vụ trả phí |
| ADR-07 | Media layer toàn cục, 1 instance | Player trong từng trang | Phát liên tục khi chuyển tab, không tải lại WebView |
| ADR-08 | `audio_session` cho gián đoạn | Tự lắng nghe broadcast | Chuẩn hệ điều hành, đã tích hợp sẵn trong just_audio |
| ADR-09 | Orientation từ Accelerometer | Gyroscope | Đúng vật lý; hoạt động khi khóa xoay |
| ADR-10 | Backend aggregator + cron | App gọi thẳng API | Bảo mật key, tiết kiệm quota, chuẩn hóa dữ liệu |
| ADR-11 | Live Match Simulator | Chỉ dữ liệu thật | Đảm bảo demo realtime bất kể lịch thi đấu |

---

## 12. Câu hỏi bảo vệ dự kiến & gợi ý trả lời

**Q1. Clean Architecture có làm phức tạp quá mức cho app sinh viên không?**
→ Có thêm file, nhưng đổi lại: (1) test use case không cần emulator; (2) 5 module làm song song không đụng nhau; (3) chứng minh: đổi nguồn dữ liệu Hive→SQLite chỉ sửa 1 file `*_local_ds.dart`. Với app 5 tính năng + offline + realtime, độ phức tạp này là hợp lý.

**Q2. Tại sao vừa dùng Provider vừa dùng GetIt, không thừa à?**
→ Hai vai trò khác nhau. GetIt = *nơi tạo và giữ instance* (DI container), truy cập được từ bất cứ đâu (timer, lifecycle callback). Provider = *cơ chế thông báo UI rebuild* khi state đổi. `ChangeNotifierProvider(create: (_) => sl<NewsProvider>())` kết nối hai thứ.

**Q3. Nếu người dùng tắt mạng giữa chừng khi đang chat?**
→ `connectivity_plus` báo mất mạng → hiện banner offline, ô nhập chat bị vô hiệu. Socket.io tự reconnect với backoff; khi có mạng lại → `join_match_room` + tải bù bình luận bị lỡ.

**Q4. Làm sao đảm bảo podcast vẫn phát khi tắt màn hình?**
→ `just_audio_background` khởi chạy **Android Foreground Service** loại `mediaPlayback` kèm notification bắt buộc (OS không được kill service này); iOS bật `UIBackgroundModes: audio`. Mỗi bài gắn `MediaItem` để hiện điều khiển trên lock screen.

**Q5. Lưu vị trí mỗi 5 giây có tốn tài nguyên không?**
→ Mỗi lần ghi là vài chục byte vào Hive (ghi append), ~12 lần/phút → không đáng kể. Đánh đổi: mất tối đa 5 s tiến trình khi app bị kill đột ngột. Ngoài ra còn lưu ngay khi `inactive`, `pause`, đổi bài.

**Q6. Tại sao ngưỡng lắc là 15 m/s² mà không phải 12 hay 20?**
→ Gia tốc tổng khi đứng yên ≈ 9.8 (trọng lực), đi bộ 10–13, chạy ≈ 14. 15 (≈ 1.5g) cao hơn hoạt động thường nhưng vẫn dễ đạt khi lắc chủ đích. Có thể tinh chỉnh khi test thiết bị thật.

**Q7. Nếu thiết bị không có cảm biến ánh sáng?**
→ `SensorManagerService` kiểm tra khả dụng lúc khởi động; không có → ẩn công tắc tự động, hiện chọn theme đọc thủ công (Sáng / Sepia / Tối). Ứng dụng không bao giờ phụ thuộc cứng vào cảm biến.

**Q8. Tại sao không dùng Firebase cho realtime?**
→ Môn học yêu cầu tự xây Web Service; Firebase che mất phần backend. Tự xây Socket.io cho phép kiểm soát xác thực, rate limit, simulator và thể hiện kiến thức mạng.

**Q9. Làm sao tránh 2 nguồn âm thanh phát cùng lúc?**
→ Chính sách Audio Focus nội bộ: `MiniVideoProvider.play()` gọi `GlobalAudioProvider.pause()` và ngược lại. Ở mức OS, `audio_session` xử lý các app khác.

**Q10. Dữ liệu bên ngoài lỗi hoặc hết quota thì sao?**
→ Aggregator bắt lỗi từng nguồn độc lập (một nguồn lỗi không ảnh hưởng nguồn khác), giữ dữ liệu cũ trong MongoDB; seed data đảm bảo luôn có nội dung tối thiểu.
