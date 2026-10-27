# LỘ TRÌNH THIẾT KẾ & TRIỂN KHAI DỰ ÁN (IMPLEMENTATION ROADMAP)

Quy trình phát triển **ArenaHub** được chia thành **2 Giai đoạn tách biệt**:
- **Giai đoạn 1:** Phân tích Repo mẫu $\rightarrow$ Thiết kế Kiến trúc Hệ thống (System Architecture Design) $\rightarrow$ Thiết kế Luồng người dùng & Giao diện UI/UX (Figma & User Flow).
- **Giai đoạn 2:** Hiện thực hóa toàn bộ Backend và Ứng dụng Flutter dựa trên bản thiết kế đã khóa ở Giai đoạn 1.

---

## GIAI ĐOẠN 1: THIẾT KẾ KIẾN TRÚC HỆ THỐNG & UI/UX (DESIGN PHASE)

### Bước 1.1: Phân tích Repo Mẫu Trước khi Thiết kế (Pre-Design Repo Audit)
Trước khi vẽ sơ đồ kiến trúc hay thiết kế màn hình Figma, AI Agent đối chiếu trực tiếp mã nguồn các repo đã clone trong thư mục `reference_repos/` (theo định hướng file `tài liệu nguồn tham khảo.md`) để chốt các quy chuẩn kỹ thuật:
1. **Chuẩn hóa Layout Shell:** Sử dụng cấu trúc `Scaffold` kết hợp `StatefulShellRoute.indexedStack` 4 tabs, phía trên `NavigationBar` luôn chừa vùng hiển thị động cho `PersistentMiniPlayerBar` kèm padding `MediaQuery` để nội dung không bị che khuất (tham khảo `gokadzev/musify`).
2. **Chuẩn hóa Component Dữ liệu:** Thẻ trận đấu (`MatchCard` từ `FootballMojo`), thẻ bài báo (`ArticleCard` / `NewsTile` từ `readky`), trình phát video (`youtube_player_flutter` v10+ kết hợp singleton overlay từ `FluxTube`), và trình đọc HTML (`ReaderView`) phải chứa đúng các trường dữ liệu đã định nghĩa trong `tổng quan dự án và đặc tả kĩ thuật.md`.
3. **Chuẩn hóa Xử lý Âm thanh & Lỗi:** Tham khảo `tsacdop` cho quản lý trạng thái podcast bằng `ChangeNotifier`, `just_audio` kết hợp `audio_session` cho phát ngầm và xử lý gián đoạn (cuộc gọi / rút tai nghe), `flutter-tdd-clean-architecture-course` cho cấu trúc xử lý lỗi `Either<Failure, T>`.

---

### Bước 1.2: Thiết kế Kiến trúc Phần mềm (System Architecture Design)
AI Agent sinh các tài liệu và sơ đồ kiến trúc chi tiết (bằng cú pháp **Mermaid.js**) lưu tại `docs/02_thiet_ke_kien_truc_he_thong.md`, bao gồm:
1. **High-Level System Architecture Diagram:** Luồng giao tiếp giữa Mobile App (Flutter), Backend Server (Node.js/Express + Socket.io), MongoDB Database và 5 nguồn dữ liệu ngoài (ScoreBat, Football-Data, YouTube, iTunes, RSS).
2. **Backend Layered Architecture Diagram:** Phân tách Middleware (CORS, JWT Auth, Rate Limiter) $\rightarrow$ Routes $\rightarrow$ Controllers $\rightarrow$ Services $\rightarrow$ Mongoose Models; tích hợp tiến trình nền Aggregator Cronjob và **Live Match Simulator**.
3. **Flutter Modular Clean Architecture Diagram:** Sự phân tách giữa 3 tầng độc lập cho 5 module:
   - `Presentation Layer`: Pages, Widgets, `ChangeNotifier` Providers.
   - `Domain Layer`: Entities, Abstract Repositories, UseCases (thuần Dart, không import Flutter).
   - `Data Layer`: Models (JSON & Hive Adapters), Repository Implementations, Remote DataSource (`Dio` / `Socket`), Local DataSource (`Hive`), `NetworkInfo`.
4. **Widget Tree & Global Media Overlay Diagram:** Bố cục lồng ghép giữa `MaterialApp.builder` (chứa `FloatingPiPVideo`), `GoRouter`, và `MainScaffold` (chứa `PersistentMiniPlayerBar` và `IndexedStack` 4 tabs).
5. **Offline-First Data Flow Sequence:** Luồng dữ liệu Cache-then-Network (Stale-While-Revalidate), hiển thị tức thì từ Hive và tự động fallback khi lỗi mạng/server.
6. **Realtime Score & Chat Sequence:** Kết nối Socket.io với JWT handshake, room theo trận đấu `match:<id>`, đồng bộ tỷ số từ Simulator và gửi bình luận realtime có rate-limit.
7. **Lifecycle & Sensor State Machine Diagram:**
   - Chuyển đổi trạng thái ứng dụng (`resumed` $\leftrightarrow$ `inactive` $\leftrightarrow$ `paused` $\leftrightarrow$ `detached`) và tác động lên Audio Player, Video Player, Cảm biến, Socket và Hive Auto-Save (lưu mỗi 5s và lưu ngay khi `inactive`).
   - Sơ đồ Pipeline xử lý dữ liệu từ 3 cảm biến: `LightSensor` qua bộ lọc Hysteresis ($<30\text{ lux}$ bật tối, $>50\text{ lux}$ về thường, trễ 2s); `Accelerometer` qua bộ tính gia tốc tổng hợp $>15\text{ m/s}^2$ có debounce 1.5s; và vector gia tốc trọng lực $|x| > |y|$ ổn định 300ms tự động kích hoạt xoay ngang Fullscreen.
8. **Entity-Relationship Data Diagram & ADR Table:** Mô hình thực thể dữ liệu (MongoDB + Hive) và bảng quyết định kiến trúc kèm bộ câu hỏi phản biện bảo vệ.

---

### Bước 1.3: Thiết kế Luồng Người dùng (User Flow) & Đặc tả Màn hình Figma (UI/UX Design)
Thiết kế hệ thống giao diện lưu tại `docs/03_thiet_ke_ui_ux.md` theo phong cách **Dark Sports & Esports Modern UI** (kèm bảng màu Light Theme đạt chuẩn tương phản WCAG AA):
- **Bảng màu:** Nền `#0F172A` (Slate Dark), Surface `#1E293B`, Nổi `#334155`, Chữ `#F8FAFC` / `#94A3B8`, Accent LIVE/Bóng đá `#10B981` (Emerald), Accent Esports `#6366F1` (nền) / `#818CF8` (chữ).
- **Typography:** *Be Vietnam Pro* cho giao diện, chữ số *tabular* cho bảng tỷ số, *Lora* (serif) cho nội dung bài báo.

#### Sơ đồ 5 Luồng Người dùng Chính (Core User Flows):
1. **Luồng Khởi động & Cá nhân hóa:** Splash Screen (kiểm tra mạng & khôi phục trạng thái nghe dở từ Hive) $\rightarrow$ Chọn bộ môn Thể thao / Esports & đội yêu thích $\rightarrow$ Đăng nhập / Khách $\rightarrow$ Màn hình chính (Home Shell).
2. **Luồng Đọc báo & Cảm biến Ánh sáng (Tab 1 - News):** Danh sách bài báo (lọc theo *Tất cả / Bóng đá / Esports*, hiển thị tức thì từ Hive) $\rightarrow$ Chạm bài báo mở **Reader View** (Hero animation) $\rightarrow$ Cảm biến ánh sáng đo độ sáng phòng ($< 30\text{ lux}$ ổn định 2s) tự động đổi nền sang *Dark Sepia Mode* (`#1C1917` / `#D6C7A1`) kèm Toast thông báo $\rightarrow$ Bấm lưu Bookmark để đọc ngoại tuyến.
3. **Luồng Xem Video & Cảm biến Định hướng (Tab 2 - Highlights):** Danh sách Video Bàn thắng & Highlight LoL $\rightarrow$ Mở xem video $\rightarrow$ Xoay ngang máy (vector trọng lực $|x| > |y|$) tự động kích hoạt Fullscreen Landscape $\rightarrow$ Bấm nút thu nhỏ để đưa video về góc màn hình (*Floating In-App Mini-video*) trong khi lướt tab khác $\rightarrow$ Lắc máy mở 1 video ngẫu nhiên.
4. **Luồng Nghe Podcast & Chạy Nền (Tab 3 - Podcasts):** Danh sách tập Podcast chiến thuật $\rightarrow$ Bấm Play $\rightarrow$ Kích hoạt **Persistent Mini-Player** ở đáy màn hình $\rightarrow$ Chạm mở Full Player (chỉnh tốc độ $0.5\times - 2.0\times$, hẹn giờ ngủ) $\rightarrow$ Tắt màn hình điện thoại, âm thanh vẫn phát kèm điều khiển trên Lock Screen $\rightarrow$ Tự động lưu vị trí giây vào Hive mỗi 5s.
5. **Luồng Tỷ số Trực tiếp & Cảm biến Gia tốc (Tab 4 - Match Center):** Xem danh sách trận đấu (`LIVE`, `UPCOMING`, `FINISHED`) $\rightarrow$ Lắc nhẹ điện thoại (*Shake-to-Refresh*, $a > 15\text{ m/s}^2$) để cập nhật tỷ số mới nhất kèm phản hồi rung $\rightarrow$ Chạm vào trận đấu xem Thống kê (Stats), Video của trận và tham gia **Realtime Chat** qua `Socket.io`.

#### Danh sách 8 Màn hình Chuẩn & File Prompt AI:
1. `01_Onboarding_And_Login_Screen` (Đăng nhập, đăng ký & chọn đội bóng/đội tuyển yêu thích)
2. `02_News_Feed_Screen` (Tab 1: Carousel tin nóng, bộ lọc chuyên mục, danh sách bài báo, trạng thái Offline Banner và Shimmer Skeleton)
3. `03_Article_Reader_Screen` (Màn hình đọc chi tiết bài báo, thanh công cụ font chữ/màu nền, chỉ báo cảm biến ánh sáng *Auto Eye-Care*)
4. `04_Video_Highlights_Screen` (Tab 2: Danh sách video highlight, trình phát YouTube, chế độ Shorts, floating mini-video và fullscreen ngang)
5. `05_Podcast_Hub_And_Full_Player_Screen` (Tab 3: Danh sách kênh/tập Podcast + Màn hình Full Audio Player có chỉnh tốc độ & hẹn giờ tắt)
6. `06_Match_Center_Live_Screen` (Tab 4: Thẻ tỷ số trực tiếp nhóm theo giải, dải chọn ngày, bộ lọc trạng thái, chỉ báo *Shake to Refresh*)
7. `07_Match_Detail_And_Realtime_Chat_Screen` (Chi tiết trận đấu: Header tỷ số trực tiếp, Tab Thống kê, Video của trận và Khung bình luận realtime)
8. `08_Profile_Bookmarks_And_Sensors_Settings_Screen` (Hồ sơ người dùng, danh sách bài viết lưu Offline và công tắc bật/tắt 3 tính năng cảm biến thông minh)

*Toàn bộ prompt cho từng màn hình trên Google Stitch và Google AI Studio đã được soạn sẵn tại `docs/04_prompt_thiet_ke_ui_ai.md`.*

---

## GIAI ĐOẠN 2: HIỆN THỰC HÓA ỨNG DỤNG TỪ BẢN THIẾT KẾ (IMPLEMENTATION PHASE)

Sau khi hoàn tất tài liệu thiết kế và giao diện ở Giai đoạn 1, tiến hành triển khai 6 bước lập trình:

### Bước 2.1: Xây dựng Backend Node.js + Express + MongoDB + Socket.io
1. Khởi tạo thư mục `backend/`, cài đặt `express`, `mongoose`, `socket.io`, `cors`, `dotenv`, `jsonwebtoken`, `bcryptjs`, `axios`, `rss-parser`, `node-cron`.
2. Tạo 6 Mongoose Models (`User`, `Article`, `VideoHighlight`, `PodcastEpisode`, `Match`, `Comment`) khớp 100% với cấu trúc JSON trong file `tổng quan dự án và đặc tả kĩ thuật.md`.
3. Viết script **Data Seeder & Cron Aggregator** (`src/services/aggregator.service.js`):
   - Tự động lấy dữ liệu thật từ RSS thể thao, ScoreBat API, iTunes Podcast API và tạo sẵn bộ dữ liệu mẫu phong phú (cả Bóng đá và LoL Esports) ngay khi khởi chạy server.
4. Xây dựng **Live Match Simulator Service** (`src/services/match_simulator.service.js`):
   - Tự động mô phỏng tăng phút thi đấu và thay đổi tỷ số cho trận `LIVE` mỗi 20 giây để phục vụ kiểm thử và thuyết trình demo tính năng realtime.
5. Xây dựng đầy đủ các RESTful API routes (`/api/v1/auth`, `/api/v1/users`, `/api/v1/news`, `/api/v1/videos`, `/api/v1/podcasts`, `/api/v1/matches`) và cấu hình `Socket.io` xác thực JWT handshake, quản lý phòng `match:<id>`, rate limit 1 tin/2s, phát sự kiện cập nhật tỷ số và bình luận thời gian thực.

---

### Bước 2.2: Khởi tạo Khung Dự án Flutter Core & Offline Storage
1. Khởi tạo project Flutter trong `mobile_app/`, cấu hình `pubspec.yaml` với toàn bộ dependencies (`provider`, `get_it`, `go_router`, `dio`, `socket_io_client`, `hive`, `hive_flutter`, `just_audio`, `just_audio_background`, `audio_session`, `youtube_player_flutter`, `sensors_plus`, `light_sensor`).
2. Cấu hình phân quyền trong `AndroidManifest.xml` (`INTERNET`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `WAKE_LOCK`, `AudioServiceActivity`) và `Info.plist` (`UIBackgroundModes: audio`).
3. Xây dựng tầng `lib/core/`:
   - `storage/hive_service.dart`: Khởi tạo các Hive Box (`news_cache_box`, `bookmarks_box`, `matches_cache_box`, `app_state_box`) theo chiến lược Cache-then-Network.
   - `network/dio_client.dart` & `network_info.dart`: Quản lý HTTP client và tự động kiểm tra kết nối mạng qua `connectivity_plus`.
   - `router/app_router.dart`: Cấu hình `GoRouter` với `StatefulShellRoute.indexedStack` cho 4 tabs chính và khung `MainScaffold` chứa `PersistentMiniPlayerBar`.

---

### Bước 2.3: Hiện thực Global Media Player & Quản lý Vòng đời (Lifecycle)
1. Xây dựng `GlobalAudioProvider` (`lib/shared_player/providers/global_audio_provider.dart`):
   - Tích hợp `just_audio`, `just_audio_background` và cấu hình `audio_session` (speech/music mode) tự động tạm dừng khi có cuộc gọi hoặc rút tai nghe.
   - Cài đặt bộ đếm định kỳ lưu `lastAudioPositionSeconds` vào `app_state_box` mỗi $5\text{ giây}$.
   - Khôi phục trạng thái phát khi mở lại ứng dụng: hiển thị thanh `PersistentMiniPlayerBar` với vị trí đã lưu.
2. Xây dựng `MiniVideoProvider` và `AppLifecycleObserver`:
   - Quản lý controller video YouTube duy nhất, hỗ trợ chế độ thu nhỏ cửa sổ nổi `FloatingPiPVideo` hiển thị trên toàn ứng dụng.
   - Quản lý Audio Focus: tự động dừng podcast khi mở video và ngược lại.
   - Lắng nghe `WidgetsBindingObserver.didChangeAppLifecycleState`: khi app chuyển sang `inactive` hoặc `paused`, tự động lưu trạng thái tức thì và quản lý tài nguyên của Video Controller.

---

### Bước 2.4: Hiện thực Dịch vụ Cảm biến Thiết bị (Mobile Sensors Service)
Xây dựng `SensorManagerService` & `SensorSettingsProvider` (`lib/core/sensors/`):
1. **Light Sensor (`light_sensor`):** Lắng nghe cường độ ánh sáng (`lux`), áp dụng bộ lọc trung bình trượt và ngưỡng Hysteresis: nếu `lux < 30` duy trì 2s, chuyển `ReaderThemeMode` sang `sepiaDark` kèm Toast thông báo; nếu `lux > 50`, chuyển về chế độ thường. Hỗ trợ graceful degradation khi không có cảm biến.
2. **Accelerometer Shake Detector (`sensors_plus`):** Lắng nghe `accelerometerEventStream()`, tính gia tốc tổng hợp $a = \sqrt{x^2 + y^2 + z^2} > 15\text{ m/s}^2$ (debounce 1.5s), kích hoạt hàm callback làm mới tỷ số kèm phản hồi rung `HapticFeedback` tại `MatchCenterPage` hoặc mở video ngẫu nhiên tại `HighlightsPage`.
3. **Orientation Gravity Detector:** Đo vector trọng lực từ Accelerometer (`|x| > |y|` và $|x| > 7\text{ m/s}^2$ ổn định 300ms) để tự động chuyển trình phát video sang Fullscreen Landscape khi xoay ngang máy.

---

### Bước 2.5: Hiện thực 5 Module Tính năng theo Chuẩn Clean Architecture
Triển khai lần lượt 3 tầng (`domain` $\rightarrow$ `data` $\rightarrow$ `presentation`) cho từng module:
1. **Module 1 – `features/news/`:** Danh sách tin tức có Shimmer skeleton, lọc theo danh mục, đọc tức thì từ `news_cache_box` khi Offline, màn hình `ArticleReaderPage` tích hợp cảm biến ánh sáng và lưu Bookmark.
2. **Module 2 – `features/highlights/`:** Danh sách video highlight bàn thắng & LoL, phát video bằng `youtube_player_flutter` v10+, chế độ thu nhỏ `FloatingPiPVideo`, chuyển fullscreen khi xoay máy và lắc máy mở video ngẫu nhiên.
3. **Module 3 – `features/podcasts/`:** Danh sách kênh và tập Podcast, tích hợp với `GlobalAudioProvider`, màn hình Full Audio Player có chỉnh tốc độ phát ($0.5\times - 2.0\times$) và hẹn giờ tắt (Sleep Timer).
4. **Module 4 – `features/match_center/`:** Lịch thi đấu và tỷ số trực tiếp, kết nối `socket_io_client` nhận cập nhật tỷ số thời gian thực và chat trực tiếp theo phòng trận đấu, tích hợp lắc máy làm mới dữ liệu.
5. **Module 5 – `features/auth_profile/`:** Đăng ký, đăng nhập JWT, quản lý bài viết lưu offline, tùy chọn đội yêu thích và công tắc bật/tắt 3 cảm biến.

---

### Bước 2.6: Kiểm thử Tích hợp (Testing), Tối ưu Hiệu năng & Đóng gói APK
1. Viết Unit Tests cho các UseCase chính với `dartz` và mock dependencies.
2. Kiểm thử kịch bản Offline: bật chế độ máy bay kiểm tra hiển thị từ Hive cache và banner ngoại tuyến.
3. Kiểm thử hoạt động của Live Match Simulator qua Socket.io.
4. Kiểm thử 3 cảm biến (ánh sáng, lắc, xoay) và chế độ phát Podcast chạy nền khi tắt màn hình trên thiết bị thật.
5. Chạy lệnh kiểm tra lỗi tĩnh `flutter analyze` và đóng gói bản cài đặt hoàn chỉnh (`flutter build apk --release`).