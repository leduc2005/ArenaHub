# Báo cáo Review Nhánh `feat/arenahub-mvp` & Kế hoạch Triển khai Tiếp theo

> **Nhánh đã review:** `feat/arenahub-mvp` (commit mới nhất: `e7356a9`)  
> **Đối chiếu với tài liệu chuẩn:** `New docs/` (`Wiki_BTL1_Project_Documentation.md`, `Thiết kế Kiến trúc Hệ thống ArenaHub.md`, `Thiết kế UIUX và Luồng Người dùng.md`)  
> **Trạng thái hiện tại:** Đã hoàn thiện khoảng **65–70% khối lượng MVP chạy thật end-to-end**.

---

## 0. Lưu ý quan trọng trước khi chia việc

1. **Làm rõ nền tảng hiện có (Không phải web app tách biệt):**
   - Mã nguồn trong `mobile_app/` là **ứng dụng Flutter chạy được cả Android lẫn Web** (đã có sẵn `mobile_app/android/`, `AndroidManifest.xml`, và tự động ánh xạ `10.0.2.2:3000` cho Android Emulator).
   - Phần chạy trên trình duyệt (`localhost:18080`) chỉ là container Nginx `web-preview` trong `compose.yaml` dùng để xem trước bản build Flutter Web.
2. **Dọn dẹp tài liệu cũ để tránh hiểu nhầm:**
   - Thư mục gốc (`tổng quan dự án và đặc tả kĩ thuật.md`, `lộ trình triển khai.md`, `tài liệu nguồn tham khảo.md`) và thư mục `docs/` vẫn còn mô tả bản thiết kế cũ (có **Podcast** và **3 Cảm biến**).
   - Bộ tài liệu chốt phạm vi chính thức nằm trong `New docs/` (4 module: `news`, `highlights`, `match_center`, `auth_profile`). Nhóm trưởng nên chuyển các file cũ vào `docs_archive/` trước khi cả nhóm cùng kéo code về làm.

---

## 1. Tổng hợp những gì đã hoàn thành trên `feat/arenahub-mvp`

### 1.1. Hạ tầng Docker & Kiểm thử
- **Docker Compose (`compose.yaml` & `preview.nginx.conf`):**
  - PostgreSQL 17 (port `5433` kết nối từ pgAdmin, volume `arena_pg_data`).
  - Backend Node.js API (port `3000`, có healthcheck `/api/v1/health`).
  - Dịch vụ `web-preview` dùng Nginx (port `18080`, reverse proxy `/api/` và `/socket.io/`).
- **Kiểm thử tự động:**
  - `backend/scripts/match-events.test.mjs`: Unit test kiểm tra logic gộp và chống trùng sự kiện tỷ số/bàn thắng.
  - `backend/scripts/smoke.mjs`: Integration smoke test kiểm tra PostgreSQL, Auth JWT, News, Comments, Highlights, Matches và Socket.IO.

### 1.2. Backend (`backend/src/`) – Node.js, Express 5, PostgreSQL 17, Socket.IO
- **Cơ sở dữ liệu (`schema.sql`, `db.js`):**
  - 6 bảng chính: `users`, `articles`, `article_comments`, `matches`, `match_comments`, `highlights`. Tự động chạy schema migration khi server khởi động.
- **Xác thực & Hồ sơ (`server.js`):**
  - Đủ 4 endpoint: `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `GET /api/v1/users/me`, `PUT /api/v1/users/me/preferences`.
  - Băm mật khẩu bằng `bcryptjs` (kiểm tra giới hạn 72 bytes), cấp JWT HS256 (hạn 7 ngày), rate-limit 15 lần/phút, trả mã `409` khi trùng email.
- **Tin tức & Bình luận bài báo (`sources.js`, `demo.js`):**
  - Tự động đồng bộ RSS thật mỗi 15 phút từ **Báo điện tử VTV** và **Báo Thanh Niên** (chuyên mục Bóng đá VN & Esports), lọc sạch HTML qua `sanitize-html`, kèm 6 bài mẫu khi `DEMO_MODE=true`.
  - Đủ API: `GET /api/v1/news` (lọc `category`, `search`, `teams`, phân trang + đếm `commentCount`), `GET /api/v1/news/:id`, `GET/POST /api/v1/news/:id/comments` (yêu cầu JWT, tối đa 300 ký tự, rate-limit 5 bình luận/phút/user).
- **Video Highlights (`highlights.js`):**
  - Tự động đồng bộ YouTube RSS mỗi 5 phút từ 4 kênh chính thức (**Premier League, Sky Sports Premier League, LALIGA, Sky Sport Bundesliga**) + 2 video seed sẵn.
  - API: `GET /api/v1/highlights?league=&page=` trả danh sách video, `thumbnailUrl` và danh sách giải đấu.
- **Trận đấu, Sự kiện & Bình luận trực tiếp (`open-league.js`, `sources.js`, `match-events.js`):**
  - Đồng bộ lịch đấu và tỷ số **thật** miễn phí từ **OpenLigaDB** (Premier League, Bundesliga) và hỗ trợ nâng cấp bằng **Football-Data.org v4** khi cấu hình `FOOTBALL_DATA_TOKEN`.
  - Xử lý hợp nhất và chống trùng sự kiện (`mergeMatchDetails`, `matchTimeline`): tự ghi nhận `SCORE_UPDATE`, `START`, `PAUSE`, `RESUME`, `END` và gộp cùng bàn thắng/thẻ phạt/thay người từ nguồn.
  - Socket.IO quản lý phòng `match:<id>`: hỗ trợ `join_match_room`, `leave_match_room`, phát `match_live_updated` và `match_comment_added`.
  - Bình luận trong trận đấu (`GET/POST /api/v1/matches/:id/comments`): cho phép gửi khi trận ở trạng thái `LIVE` và đẩy realtime cho người trong phòng.

### 1.3. Ứng dụng Flutter (`mobile_app/lib/`)
- **Core & Lưu trữ (`main.dart`, `core/data/arena_api.dart`, `core/presentation/ui.dart`):**
  - Khung 4 tab dùng `IndexedStack`, quản lý trạng thái chung bằng `Provider` (`ArenaStore`), gọi API bằng `Dio`, lưu cache tối đa 100 request + Bookmarks + Preferences trong `Hive`, lưu JWT bằng `flutter_secure_storage`.
  - Hỗ trợ Dark/Light Theme, hiển thị logo SVG (`flutter_svg`), chuẩn hóa UI component dùng chung (`Panel`, `Chips`, `CategoryLabel`, `ArenaImage`, `EmptyPanel`).
- **Tài khoản & Cá nhân hóa (`features/account/account.dart`):**
  - Màn hình Onboarding chọn bộ môn và đội yêu thích, vào thẳng bằng chế độ Khách (Guest Mode).
  - Bottom Sheet Đăng nhập / Đăng ký; trang Cá nhân quản lý đội yêu thích, danh sách bài báo đã lưu (vuốt để xóa) và công tắc chuyển giao diện Tối/Sáng.
- **Tin tức & Reader View (`features/news/news.dart`):**
  - Hero Carousel 3 bài tiêu điểm, chip lọc (`Tất cả`, `Bóng đá`, `Esports`, `Đội yêu thích`), màn Tìm kiếm (debounce 300ms), tải thêm trang (`Xem thêm tin`) và kéo xuống làm mới.
  - Màn Reader View có tăng/giảm cỡ chữ (`A-`/`A+`), đổi 3 màu nền đọc (`Sáng`, `Sepia`, `Tối`), nút Bookmark Offline, nút mở bài gốc (`url_launcher`), xem và gửi bình luận dưới bài viết.
- **Highlights (`features/highlights/highlights.dart`):**
  - Danh sách thẻ video 16:9 có lọc theo giải đấu, phân trang và cache Hive.
  - Màn chi tiết phát video trực tiếp bằng `youtube_player: ^4.0.3` kèm nút **Mở trên YouTube**.
- **Match Center & Live Detail (`features/matches/matches.dart`, `features/matches/discussion.dart`):**
  - Thanh chọn ngày (`Hôm qua`, `Hôm nay`, `Ngày mai`), lọc trạng thái (`Tất cả`, `Đang diễn ra`, `Lịch sắp đá`, `Kết quả`), lọc theo giải đấu, tự động làm mới mỗi 45 giây.
  - `ScoreCard` có hiệu ứng nháy viền sáng 600ms khi đổi tỷ số.
  - Màn chi tiết có 3 tab: **Diễn biến trực tiếp**, **Thống kê** (thanh so sánh đối xứng) và **Bình luận** realtime qua Socket.IO (đã xử lý chống trùng gói tin từ Socket và phản hồi POST).

---

## 2. Các điểm LỆCH so với Thiết kế (`New docs/`) & Rủi ro cần xử lý

### 2.1. Mức độ Nghiêm trọng Cao (Cần chốt sớm)

| # | Hạng mục | Thiết kế trong `New docs/` | Code hiện tại trên `feat/arenahub-mvp` | Rủi ro khi bảo vệ / làm nhóm |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **Live Match Simulator** | Có tiến trình mô phỏng tự động + `POST /matches/:id/simulate-event` + nút `⚡ Kích hoạt sự kiện mẫu` | Đã bỏ hoàn toàn; chỉ dùng trận thật từ OpenLigaDB / Football-Data (`simulate-event` trả `404`) | Nếu giờ chấm bài không có trận bóng đá thật nào đang `LIVE`, nhóm sẽ **không demo được** nhảy tỷ số realtime, Timeline trực tiếp và Bình luận trận đấu (chỉ cho gửi khi `LIVE`). |
| **2** | **Kiến trúc Flutter** | Modular Clean Architecture 3 tầng (`data / domain / presentation`) + `get_it` + `go_router` + `dartz` (`Either<Failure, T>`) | Viết dạng phẳng (mỗi feature 1 file 200–660 dòng), không có `domain/`, dùng `Map<String, dynamic>` trực tiếp, gọi API trong `StatefulWidget`, dùng `Navigator.push` | Dễ bị trừ điểm nếu rubric chấm Clean Architecture / Unit Test UseCase, và dễ conflict Git nếu 4 người cùng sửa chung file. |
| **3** | **Cơ sở dữ liệu** | MongoDB Atlas + Mongoose | PostgreSQL 17 + `pg` (đã cập nhật ghi chú trong `README.md`) | Tài liệu trong `New docs/` vẫn ghi MongoDB; cần cập nhật lại docs nếu chốt dùng PostgreSQL. |
| **4** | **Dữ liệu Esports** | Hợp nhất Bóng đá & Esports ở cả Tin tức, Highlights và Trận đấu | Tin tức có Esports; nhưng **Trận đấu** và **Highlights** hiện tại 100% là Bóng đá | Thiếu nửa còn lại của đề tài ở 2 tab quan trọng. |
| **5** | **Phiên bản Flutter & Gói Video** | Flutter 3.x + `youtube_player_flutter` v10+ | `pubspec.yaml` yêu cầu `sdk: ^3.14.0`, `flutter: '>=3.50.0'`; dùng gói `youtube_player: ^4.0.3` | Thành viên dùng Flutter bản thấp hơn không chạy được `flutter pub get`; cần kiểm tra hoạt động của `youtube_player` trên Android thật. |

### 2.2. Các điểm lệch UI/UX & chi tiết kỹ thuật còn thiếu

- **Bảng màu & Theme mặc định:**
  - Thiết kế chốt mặc định **Dark-First (`#0F172A`) + Accent Emerald (`#10B981`)**.
  - Code đang đặt mặc định **Light Theme + Accent đỏ (`#DB2637`)** (`arena_api.dart`, `ui.dart`).
- **Thứ tự 4 Tab:**
  - Thiết kế: `Tin tức – Highlights – Trận đấu – Cá nhân`.
  - Code hiện tại: `Tin tức – Trận đấu – Highlights – Cá nhân`.
- **Tab Thống kê (`Stats`) gần như luôn trống:**
  - UI `_Stat` đã vẽ đẹp trong `matches.dart`, nhưng OpenLigaDB và Football-Data gói miễn phí không trả `stats`.
- **Màn Video Highlights còn thiếu:**
  - Chưa có bộ lọc **Bóng đá / Esports**, chưa có danh sách **"Video Highlight Liên quan"** chuyển video bằng `loadVideoById()`, chưa có nút **"🎬 Xem Video Highlight"** liên kết trực tiếp từ màn Chi tiết Trận đấu.
- **Reader View với bài báo RSS thật:**
  - `sources.js` đang để `contentHtml: ''` và bỏ qua `thumbnailUrl` với nguồn VTV/Thanh Niên, nên bấm vào bài thật chỉ hiện 1 đoạn tóm tắt ngắn + nút đọc tại nguồn.
  - Cỡ chữ (`size`) và màu nền đọc (`tone`) trong `news.dart` chưa lưu vào Hive (thoát ra vào lại bị reset về mặc định).
- **Trải nghiệm Mobile & Vòng đời (Lifecycle):**
  - Chưa dùng `Shimmer` skeleton (đang dùng `LinearProgressIndicator`) và chưa dùng `cached_network_image` (ảnh không đệm offline).
  - Kết nối `Socket.IO` trong `matches.dart` chưa truyền `auth: { token }` và chưa có `WidgetsBindingObserver` tự ngắt/kết nối lại socket khi app chuyển sang `paused`/`resumed`.
  - Chưa có màn hình `SplashScreen` và chưa có tùy chọn giao diện **"Theo hệ thống"** (`ThemeMode.system`).

---

## 3. Quyết định cần Nhóm trưởng chốt & Kế hoạch chia việc

> **Khuyến nghị chung:** **Giữ lại và phát triển tiếp từ nhánh `feat/arenahub-mvp`** (không làm lại từ đầu), vì nền Backend Docker + PostgreSQL + Flutter đã chạy thật ổn định.

### 3.1. 3 Quyết định cần chốt ngay trong buổi họp nhóm
1. **Chốt Database & Đồng bộ Tài liệu:** Giữ nguyên **PostgreSQL 17 + Docker Compose** (dễ chạy local, không phụ thuộc mạng vào Atlas) và cập nhật lại `New docs/` từ MongoDB $\rightarrow$ PostgreSQL.
2. **Chốt mức độ Refactor Flutter:**
   - *Phương án A (Khuyên dùng nếu có chấm điểm kiến trúc):* Tách mã nguồn Flutter hiện tại sang cấu trúc **Modular Clean Architecture** (`data / domain / presentation` + `get_it` + `go_router`) trước khi chia nhánh tính năng.
   - *Phương án B (Nếu gấp thời gian):* Giữ cấu trúc gọn hiện tại nhưng tách rõ **Models + Providers** ra khỏi Widget, bổ sung `go_router` và cập nhật lại mục Kiến trúc trong `New docs/` cho trung thực 100% với code.
3. **Bắt buộc khôi phục `Live Match Simulator` cho chế độ Demo (`DEMO_MODE=true`):**
   - Vẫn giữ nguyên dữ liệu trận thật từ OpenLigaDB/Football-Data, **nhưng bổ sung thêm 2 trận `LIVE` giả lập** (1 Bóng đá châu Âu + 1 Esports LoL có đủ `stats`, `events`, `highlightVideoId`) cùng endpoint `POST /api/v1/matches/:id/simulate-event` và nút **"⚡ Kích hoạt sự kiện mẫu"** để đảm bảo buổi bảo vệ luôn demo mượt ở bất kỳ khung giờ nào.

### 3.2. Phân công công việc đề xuất (Nhóm 4 người)

| Thành viên | Phụ trách chính | Danh sách công việc cụ thể (Checklist) |
| :--- | :--- | :--- |
| **TV 1 (Nhóm trưởng)** | **Core Architecture, Auth/Profile, Android & Docs** | - [ ] Chốt lại phiên bản Flutter SDK trong `pubspec.yaml` phù hợp cả nhóm.<br>- [ ] Refactor khung thư mục Flutter (Clean Architecture / `go_router` / `get_it` nếu chốt PA A) & dọn tài liệu cũ vào `docs_archive/`.<br>- [ ] Đồng bộ Design Tokens (Dark-First `#0F172A`, Emerald `#10B981`, thứ tự 4 tab, Splash Screen, `ThemeMode.system`).<br>- [ ] Thêm `WidgetsBindingObserver` quản lý vòng đời App/Socket.<br>- [ ] Cập nhật `New docs/` khớp code thật (PostgreSQL, API thực tế) & test build APK Android thật. |
| **TV 2** | **Module `news` & Bình luận bài báo** | - [ ] Lưu `readerFontSize` và `readerThemeMode` vào Hive để không bị reset khi thoát bài.<br>- [ ] Bổ sung lấy `thumbnailUrl` (nếu có trong RSS `enclosure`/`description`) và cải thiện hiển thị bài RSS trong Reader View.<br>- [ ] Thay `LinearProgressIndicator` bằng hiệu ứng `Shimmer` skeleton và đổi `Image.network` sang `cached_network_image`.<br>- [ ] Viết Unit Test / Widget Test cho luồng News, Bookmarks Offline và Article Comments. |
| **TV 3** | **Module `highlights` (Video Player)** | - [ ] Thêm nguồn YouTube RSS hoặc dữ liệu seed cho **Video Highlight Esports (LoL: LCK, Worlds)**.<br>- [ ] Thêm bộ lọc chuyên mục (`Tất cả / Bóng đá / Esports`) song song với lọc giải đấu.<br>- [ ] Bổ sung danh sách **"Video Highlight Liên quan"** trong màn phát video (chuyển video mượt không tạo lại trang).<br>- [ ] Liên kết 2 chiều: gắn `highlightVideoId` cho trận đấu và thêm nút **"🎬 Xem Video Highlight"** tại màn Chi tiết Trận đấu.<br>- [ ] Kiểm thử phát video + phóng to toàn màn hình ngang (*Fullscreen Landscape*) trên máy Android thật. |
| **TV 4** | **Module `match_center` & Live Match Simulator** | - [ ] Khôi phục `LiveMatchSimulator` trên Backend khi `DEMO_MODE=true`: tạo sẵn trận `LIVE` Bóng đá & Esports có đủ `stats`, `events`, `highlightVideoId`.<br>- [ ] Khôi phục `POST /api/v1/matches/:id/simulate-event` và nút **"⚡ Kích hoạt sự kiện mẫu"** trên màn hình `MatchDetail`.<br>- [ ] Bổ sung bộ lọc bộ môn (`Tất cả / Bóng đá / Esports`) trên `MatchPage` và hiển thị dữ liệu thật cho Tab **Thống kê (`Stats`)**.<br>- [ ] Truyền JWT qua `auth: { token }` khi kết nối `Socket.IO` từ Flutter.<br>- [ ] Kiểm thử realtime nhảy tỷ số + bình luận trận đấu đồng thời trên 2 thiết bị / cửa sổ. |

### 3.3. Lộ trình chốt trước khi nộp bài
- **Giai đoạn 1 (2–3 ngày đầu):** Nhóm trưởng dọn docs, chốt SDK `pubspec.yaml`, thống nhất cấu trúc code và kiểm tra mọi thành viên đều chạy được `docker compose up` + `flutter run` trên Android Emulator.
- **Giai đoạn 2 (Tuần 1):** Song song hoàn thiện 4 checklist ở bảng trên (ưu tiên cao nhất là **Live Match Simulator + Esports + Cross-link Highlight**).
- **Giai đoạn 3 (Tuần 2):** Merge toàn bộ vào nhánh tích hợp, chạy test Offline (tắt mạng kiểm tra Hive Cache & Bookmarks), chạy `flutter analyze`, `flutter test`, `node backend/scripts/smoke.mjs`, build file `.apk` release và chạy thử kịch bản demo bảo vệ.
