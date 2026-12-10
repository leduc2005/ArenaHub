# ArenaHub – Ứng dụng Tin tức, Video Highlight, Lịch đấu, Tỷ số, BXH & Live Match Thể thao / Esports

> **Slogan:** *"Nhịp đập Thể thao & Esports – Tin nóng, Video Highlight, Tỷ số trực tiếp & Thảo luận trong một chạm"*

**ArenaHub** là ứng dụng di động Flutter + Backend Node.js/PostgreSQL 17 tổng hợp tin tức thể thao đa khu vực, bình luận bài báo, video highlight YouTube không chặn vùng Việt Nam, lịch thi đấu, tỷ số trực tiếp (Socket.IO), bảng xếp hạng, chi tiết CLB và nhắc lịch trận đấu cho người hâm mộ **Bóng đá (Việt Nam & Quốc tế)** và **Esports (LMHT, Valorant, Liên Quân Mobile)**.

---

## 🚀 Các Chức năng Chính

1. **Tin tức Thể thao & Esports 4 mảng (News & Reader View):**
   - Tổng hợp tự động từ **14 nguồn RSS thật** (Việt Nam & Quốc tế × Bóng đá & Esports: VTV, Thanh Niên, VnExpress, GameK, BBC Sport, ESPN, The Guardian, Dexerto LoL/Valorant, Esports.net).
   - Bộ lọc linh hoạt theo chuyên mục (*Tất cả / Đội yêu thích / Bóng đá / Esports*), game Esports (*LMHT / Valorant / Liên Quân*), khu vực (*Tất cả / Việt Nam / Quốc tế*) và tìm kiếm từ khóa.
   - **Reader View** hỗ trợ chỉnh cỡ chữ (`A−`/`A+`), đổi 3 chế độ màu nền (*Sáng / Sepia / Tối dịu mắt*), lưu **Bookmarks đọc Offline** (Hive) và bình luận trực tiếp dưới bài viết (JWT Auth; khách vẫn đọc toàn bộ tin & bình luận).
2. **Video Highlights YouTube (Bản quyền / Mở nhúng tại Việt Nam):**
   - Đồng bộ tự động từ **12 kênh YouTube**: 5 kênh Bóng đá tại Việt Nam (`Kplus Sports`, `TV360 Football News`, `FPT Bóng Đá`, `FPT Bóng Đá Việt`, `ON Sports`) và 7 kênh Esports (`VCS LMHT`, `LCK Global`, `LoL Esports`, `VCT Vietnam`, `VCT Pacific`, `VALORANT Champions Tour`, `Liên Quân Mobile eSports`).
   - Hỗ trợ lọc theo bộ môn, tựa game Esports, giải đấu; phát video trực tiếp trong app kèm gợi ý video liên quan và nút mở trên YouTube.
3. **Trung tâm Trận đấu, Tỷ số Realtime & Live Match (`Match Center`):**
   - Đồng bộ lịch thi đấu & kết quả thật cho **7 giải bóng đá lớn**: Premier League, Bundesliga, UEFA Champions League, LaLiga, Serie A, Ligue 1, AFC Champions League (từ **OpenLigaDB** + **ESPN Soccer**, không cần API key; hỗ trợ mở rộng thêm `Football-Data v4` và `PandaScore` cho Esports thật qua `.env`).
   - Thanh chọn ngày trực quan (lướt chip ngày nhanh, nút `<` / `>`, bộ chọn lịch tiếng Việt, tải sẵn ±30 ngày), lọc theo bộ môn, tựa game, trạng thái (**Đang diễn ra / Sắp diễn ra / Kết quả**) và giải đấu.
   - Tường thuật sự kiện trực tiếp (bàn thắng, thẻ phạt, mục tiêu Esports), thống kê so sánh hai đội, số người đang xem & phòng chat trận đấu realtime qua **Socket.IO**.
   - Hỗ trợ **Live Match Simulator** (`SIMULATOR_ENABLED=true` ở môi trường dev/demo local) với 4 trận LIVE mẫu (Bóng đá, LMHT, Valorant, Liên Quân) và nút *Kích hoạt sự kiện mẫu* để kiểm thử cập nhật tỷ số tức thời.
4. **Bảng xếp hạng (Standings) & Trang Chi tiết Đội bóng (`Team Detail`):**
   - Tra cứu bảng xếp hạng trực tiếp 7 giải bóng đá (thứ hạng, số trận, thắng/hòa/thua, hiệu số, điểm).
   - Chạm vào tên CLB để xem hồ sơ đội bóng, phong độ và danh sách các trận gần đây / sắp tới.
5. **Cá nhân hóa Đội yêu thích & Thông báo Nhắc trận:**
   - **Tìm kiếm & gợi ý đội yêu thích không giới hạn** (`GET /api/v1/teams?q=...`, hỗ trợ gõ không dấu từ toàn bộ CLB thật trong DB + danh mục V-League/Tuyển VN/LMHT/Valorant/Liên Quân, cho phép tự thêm bất kỳ tên đội nào) — tự động cá nhân hóa mục tin *Đội yêu thích*.
   - **Nhắc lịch trước trận 15 hoặc 30 phút** bằng Local Notifications trên Android (chạm thông báo mở thẳng trang trận đấu) và hỗ trợ **Push Notifications (Firebase Cloud Messaging)** khi cấu hình Firebase.
   - Chuyển đổi giao diện **Sáng / Tối** (mặc định Light Theme tông đỏ ArenaHub).

---

## 📦 Hướng dẫn Cài đặt

### Cách 1: Cài nhanh file `.apk` từ GitHub Releases (Dành cho Android)

1. Mở trang **[GitHub Releases](https://github.com/leduc2005/ArenaHub/releases)** và tải file **`ArenaHub-v1.0.0-release.apk`** (hoặc bản mới nhất).
2. **Cài trên điện thoại Android thật:**
   - Copy file `.apk` vào điện thoại, mở file và cho phép *"Cài đặt ứng dụng không rõ nguồn gốc"* nếu hệ thống hỏi.
   - Nếu chạy backend trên máy tính cùng cáp USB: bật *USB Debugging* và chạy `adb reverse tcp:3000 tcp:3000` (hoặc build APK với `--dart-define=API_BASE_URL=https://<domain-backend>` nếu dùng server Render).
3. **Cài trên Android Emulator (máy tính Windows):**
   ```powershell
   # 1. Khởi động Backend (Docker Desktop đang chạy)
   docker compose up --build -d --wait

   # 2. Cài APK vào máy ảo đang mở (Emulator tự trỏ tới http://10.0.2.2:3000)
   adb install -r ArenaHub-v1.0.0-release.apk
   adb shell am start -n com.arenahub.arenahub/.MainActivity
   ```

---

### Cách 2: Cài đặt & Chạy từ Mã nguồn (Local Development)

#### Yêu cầu môi trường
- **Docker Desktop** (khởi chạy PostgreSQL 17 + Backend API)
- **Node.js ≥ 22** (chạy script test local)
- **Flutter ≥ 3.50** (Dart ≥ 3.14), **JDK 21** (hoặc JDK 17), **Android SDK** (Platform 37 & Build-Tools 37)

#### Bước 1: Clone dự án và khởi động Backend + PostgreSQL 17
```powershell
git clone https://github.com/leduc2005/ArenaHub.git
cd ArenaHub

# (Tùy chọn) Tạo file .env nếu muốn cấu hình thêm API key / Firebase
Copy-Item .env.example .env

# Build và khởi động PostgreSQL 17 + API (cổng 3000)
docker compose up --build -d --wait

# Kiểm tra API đã sẵn sàng
Invoke-RestMethod http://localhost:3000/api/v1/health
```
- **pgAdmin / Database local:** host `127.0.0.1`, port `5433`, database `arenahub`, user `arena`, password mặc định `arenahub-local-dev` (lưu bền trong volume `arena_pg_data`).
- Để dừng và giải phóng RAM sau khi dùng xong: `docker compose down`.

#### Bước 2: Chạy ứng dụng Flutter
```powershell
Push-Location mobile_app
flutter pub get

# Chạy trên Android Emulator (mặc định tự nối tới http://10.0.2.2:3000)
flutter run -d emulator-5554
Pop-Location
```

- **Chạy trên điện thoại Android thật qua cáp USB:**
  ```powershell
  adb reverse tcp:3000 tcp:3000
  Push-Location mobile_app
  flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000
  Pop-Location
  ```
- **Chạy bản Web Preview tại `http://127.0.0.1:18080`:**
  ```powershell
  Push-Location mobile_app
  flutter build web --pwa-strategy=none --dart-define=API_BASE_URL=same-origin
  Pop-Location
  docker compose --profile preview up -d web-preview
  ```

#### Bước 3: Biến môi trường & Triển khai miễn phí (Tùy chọn)
Sao chép `.env.example` thành `.env` để tùy chỉnh:

| Biến môi trường | Mặc định (Local) | Ý nghĩa |
| --- | --- | --- |
| `DEMO_MODE` | `true` | Bật/tắt bài viết mẫu khi DB trống (`false` trên production) |
| `SIMULATOR_ENABLED` | `true` (Compose) / `false` (Render) | Bật/tắt 4 trận LIVE mô phỏng realtime để test/demo |
| `JWT_SECRET` | tự sinh ở dev | Khóa ký JWT (tối thiểu 32 ký tự trên production) |
| `FOOTBALL_DATA_TOKEN` | *(trống)* | API key miễn phí từ Football-Data.org v4 (tùy chọn) |
| `PANDASCORE_TOKEN` | *(trống)* | API key miễn phí từ PandaScore để đồng bộ lịch Esports thật (tùy chọn) |
| `FIREBASE_SERVICE_ACCOUNT_JSON` | *(trống)* | JSON Firebase Admin Service Account để bật Push Notification khi đóng app |

- **Triển khai Backend miễn phí trên Render:** dự án đã có sẵn file [`render.yaml`](render.yaml) (Docker plan Free, region Singapore, nhánh `main`). Chỉ cần kết nối repo trên Render và điền `DATABASE_URL` (PostgreSQL).
- **Bật Push Notification (FCM) khi app đóng:**
  1. Tạo Android app `com.arenahub.arenahub` trong Firebase, tải `google-services.json` đặt vào `mobile_app/android/app/` *(đã nằm trong `.gitignore`, không commit)*.
  2. Đặt JSON service account vào secret `FIREBASE_SERVICE_ACCOUNT_JSON` của backend.
  3. Build lại APK và khởi động lại backend. *(Nếu không cấu hình Firebase, app vẫn chạy bình thường và tính năng nhắc trận 15/30 phút trên máy vẫn hoạt động.)*

---

## 📱 Hướng dẫn Sử dụng Nhanh

1. **Khởi động & Chọn sở thích (Onboarding):**
   - Mở app lần đầu → chọn bộ môn quan tâm (**Bóng đá** / **Esports**).
   - Dùng ô tìm kiếm **Đội yêu thích** để tìm bất kỳ CLB bóng đá (vd: *Arsenal, Real Madrid, CAHN...*) hoặc đội Esports (*T1, Paper Rex, Saigon Phantom...*), hoặc bấm **`+ Thêm "..."`** để thêm tên đội tự do → nhấn **Bắt đầu khám phá**.
2. **Tab Tin tức (`Tin tức`):**
   - Lướt Hero Carousel tiêu điểm, lọc theo *Tất cả / Đội yêu thích / Bóng đá / Esports* (kèm chip con *LMHT / Valorant / Liên Quân*) và khu vực *Việt Nam / Quốc tế*.
   - Bấm biểu tượng kính lúp để tìm bài theo từ khóa.
   - Mở bài báo → dùng `A−` / `A+` chỉnh cỡ chữ, biểu tượng bảng màu đổi nền *Sáng / Sepia / Tối*, bấm **Bookmark** để đọc lại khi Offline, cuộn xuống dưới để xem & gửi bình luận.
3. **Tab Highlights (`Highlights`):**
   - Lọc theo *Tất cả / Bóng đá / Esports* (và từng game *LMHT / Valorant / Liên Quân*) hoặc theo giải đấu.
   - Chạm vào video để xem trực tiếp trong ứng dụng, chọn video liên quan bên dưới hoặc bấm *Mở trên YouTube*.
4. **Tab Trận đấu (`Trận đấu`):**
   - Bấm **Bảng xếp hạng & Đội bóng** ở đầu trang để xem BXH 7 giải và chạm vào từng CLB xem phong độ/lịch thi đấu.
   - Dùng thanh ngày ngang, nút `<` / `>` hoặc nút lịch giữa để xem lịch thi đấu và kết quả các ngày khác nhau; lọc theo *Đang diễn ra / Sắp diễn ra / Kết quả*.
   - Chạm vào một trận đấu để xem diễn biến phút-theo-phút, thống kê hai đội, số người đang xem realtime và tham gia tab **Bình luận**. *(Với trận mô phỏng LIVE khi bật simulator, có thể bấm **Kích hoạt sự kiện mẫu** để kiểm thử nhảy tỷ số tức thời.)*
5. **Tab Cá nhân (`Cá nhân`):**
   - Đăng ký / Đăng nhập tài khoản để bình luận và đồng bộ sở thích.
   - Vào **Theo dõi & thông báo** để bật nhắc lịch trước trận 15/30 phút và chọn loại thông báo muốn nhận.
   - Vào **Đội & Bộ môn yêu thích** để cập nhật danh sách đội bất cứ lúc nào, quản lý **Bài báo đã lưu Offline** (vuốt trái để bỏ lưu) và chuyển đổi **Giao diện Sáng / Tối**.

---

## 🛠️ Hướng dẫn Kiểm thử, Build APK & Release lên GitHub

### 1. Chạy kiểm thử tự động
```powershell
# Kiểm thử unit test Backend
node --test backend/scripts/match-events.test.mjs

# Kiểm thử tích hợp Backend (cần Docker đang chạy)
node backend/scripts/smoke.mjs

# Kiểm thử phân tích tĩnh & Unit/Widget Test Flutter
Push-Location mobile_app
flutter analyze --no-fatal-infos
flutter test
Pop-Location
```

### 2. Build file `.apk` thủ công trên máy
```powershell
Push-Location mobile_app

# Build APK Debug (test nội bộ trên Emulator)
flutter build apk --debug

# Build APK Release tối ưu dung lượng (mặc định nối http://10.0.2.2:3000)
flutter build apk --release

# Hoặc build APK Release trỏ tới Backend Production (HTTPS)
# flutter build apk --release --dart-define=API_BASE_URL=https://arenahub-api.onrender.com

Pop-Location
```
File đầu ra nằm tại: `mobile_app/build/app/outputs/flutter-apk/app-release.apk`.

### 3. Phát hành Release kèm file `.apk` tự động trên GitHub
Dự án đã tích hợp workflow [`.github/workflows/release-apk.yml`](.github/workflows/release-apk.yml). Khi đẩy một Git tag dạng `v*` lên GitHub, GitHub Actions sẽ tự động chạy `flutter test`, build `app-release.apk` và tạo **GitHub Release** đính kèm file `.apk` + mã kiểm tra `SHA256`:

```powershell
git tag -a v1.0.0 -m "Release ArenaHub v1.0.0"
git push origin v1.0.0
```
*(Ngoài ra có thể chạy thủ công trong tab **Actions → Build & Release Android APK → Run workflow** để truyền `api_base_url` tuỳ chọn.)*

---

## 🔌 Danh sách API Endpoints (`/api/v1`)

| Nhóm chức năng | Endpoint |
| --- | --- |
| Hệ thống | `GET /health` |
| Tài khoản & Sở thích | `POST /auth/register`, `POST /auth/login`, `GET /users/me`, `PUT /users/me/preferences` |
| Tìm kiếm đội bóng/Esports | `GET /teams?q=` |
| Tin tức & Bình luận | `GET /news?category=&region=&game=&search=&teams=&page=`, `GET /news/:id`, `GET/POST /news/:id/comments` |
| Video Highlights | `GET /highlights?category=&game=&league=&page=`, `GET /highlights/:videoId` |
| Lịch, Tỷ số & Simulator | `GET /matches?dateFrom=YYYY-MM-DD&dateTo=YYYY-MM-DD&sportType=&game=&status=&league=`, `GET /matches/:id`, `POST /matches/:id/simulate-event` |
| Bình luận trận đấu | `GET/POST /matches/:id/comments` |
| BXH & Hồ sơ CLB | `GET /competitions`, `GET /standings?league=`, `GET /teams/:id/profile?league=` |
| Thông báo đẩy (FCM) | `PUT /push-subscriptions`, `DELETE /push-subscriptions/:token` |

- REST dùng múi giờ **UTC+7** (`Asia/Ho_Chi_Minh`).
- **Socket.IO:** client gửi `join_match_room` / `leave_match_room` với `{ matchId }`, nhận các sự kiện `match_room_joined`, `match_live_updated`, `match_comment_added` và `viewer_count`.

---

## 🧱 Công nghệ Sử dụng (Tech Stack)

- **Mobile App (Flutter):** Modular Clean Architecture 3 tầng (`presentation`, `domain`, `data`) cho các module (`auth_profile`, `news`, `highlights`, `match_center`, `notifications`), `provider` (`ChangeNotifier`), `get_it`, `go_router` (`StatefulShellRoute.indexedStack` 4 Tab: *Tin tức – Highlights – Trận đấu – Cá nhân*), `dartz` (`Either<Failure, T>`), `dio`, `socket_io_client`, `youtube_player` v4, `hive` (đệm dữ liệu & Bookmarks Offline), `cached_network_image`, `shimmer`, `flutter_secure_storage`, `flutter_local_notifications`, `firebase_core`, `firebase_messaging`.
- **Backend (Node.js):** Express 5, PostgreSQL 17 (`pg`), Socket.IO, `rss-parser`, `sanitize-html`, `bcryptjs`, `jsonwebtoken`, `express-rate-limit`, `firebase-admin`, đồng bộ tự động OpenLigaDB + ESPN Soccer + YouTube RSS + 14 nguồn tin RSS + tùy chọn Football-Data v4 & PandaScore.

---

## 📚 Danh mục Tài liệu Dự án (`New docs/`)

- [1. Tài liệu Đặc tả Dự án & GitHub Wiki (Assignment 1)](New%20docs/Wiki_BTL1_Project_Documentation.md)
- [2. Phân tích Repository Mẫu](New%20docs/Ph%C3%A2n%20t%C3%ADch%20Repo%20M%E1%BA%ABu.md)
- [3. Thiết kế Kiến trúc Hệ thống ArenaHub](New%20docs/Thi%E1%BA%BFt%20k%E1%BA%BF%20Ki%E1%BA%BFn%20tr%C3%BAc%20H%E1%BB%87%20th%E1%BB%91ng%20ArenaHub.md)
- [4. Thiết kế UI/UX và Luồng Người dùng](New%20docs/Thi%E1%BA%BFt%20k%E1%BA%BF%20UIUX%20v%C3%A0%20Lu%E1%BB%93ng%20Ng%C6%B0%E1%BB%9Di%20d%C3%B9ng.md)
