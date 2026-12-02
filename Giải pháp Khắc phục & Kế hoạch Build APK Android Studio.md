# KẾ HOẠCH KHẮC PHỤC LỖI MVP, CHUYỂN SANG ANDROID STUDIO & BUILD RELEASE APK

> **Dự án:** ArenaHub (Flutter + Node.js + PostgreSQL 17 + Socket.IO)  
> **Cơ sở:** Đối chiếu trực tiếp mã nguồn nhánh `feat/arenahub-mvp` (commit `e7356a9`), báo cáo `REVIEW_MVP.md` và bộ tài liệu chuẩn `New docs/`.  
> **Mục tiêu:** Khắc phục triệt để các điểm lệch/rủi ro kỹ thuật, hoàn thiện kiểm thử trên **Android Studio** và xuất file **`app-release.apk`** ổn định để bảo vệ đồ án.

---

## PHẦN 1: GIẢI PHÁP & NGUỒN KHẮC PHỤC CÁC VẤN ĐỀ TRONG BẢN REVIEW

### 1.1. Xử lý 5 Vấn đề Nghiêm trọng Cao

| # | Vấn đề hiện tại trên `feat/arenahub-mvp` | Giải pháp kỹ thuật đã hiệu chỉnh theo code thật | File / Nguồn / Thư viện áp dụng |
| :-: | :--- | :--- | :--- |
| **1** | **Thiếu Live Match Simulator** (`db.js` đang lọc `NOT simulated`, `smoke.mjs` chặn `/simulate-event`) | • Giữ nguyên dữ liệu trận thật từ OpenLigaDB / Football-Data.<br>• Khi `DEMO_MODE=true`, chạy `backend/src/match-simulator.js` seed sẵn **2 trận `LIVE` giả lập** (1 Bóng đá + 1 Esports LoL) kèm đủ `stats` (`[{ label, home, away, unit }]`), `events`, `highlightVideoId` và tự động tick mỗi 15 giây.<br>• **Sửa bắt buộc trong `backend/src/db.js`:** đổi điều kiện `NOT simulated` thành `($demo OR NOT simulated)` ở `listMatches`, `getMatch`, `addMatchComment` để trận giả lập hiển thị được và nhận bình luận LIVE.<br>• Mở lại `POST /api/v1/matches/:id/simulate-event` (chỉ bật khi `DEMO_MODE=true`, chỉ cho trận `simulated = true`, có rate-limit) + gắn nút `⚡ Kích hoạt sự kiện mẫu` trên màn `MatchDetail`.<br>• Cập nhật lại `backend/scripts/smoke.mjs` kiểm thử cả luồng trận giả lập & `simulate-event`. | • `backend/src/match-simulator.js`<br>• `backend/src/db.js`, `backend/src/server.js`, `backend/scripts/smoke.mjs`<br>• Socket.IO Rooms: `https://socket.io/docs/v4/rooms/` |
| **2** | **Thiếu dữ liệu Esports ở Tab Highlights & Matches** (bảng `highlights` chưa có cột `category`) | • **Migration PostgreSQL (`schema.sql`):** Thêm `ALTER TABLE highlights ADD COLUMN IF NOT EXISTS category text NOT NULL DEFAULT 'Football' CHECK (category IN ('Football', 'Esports'));` (tương thích ngược với volume cũ).<br>• **Highlights Esports (`highlights.js`):** Thêm kênh YouTube RSS Esports (*LoL Esports*, *LCK Global*, *Onivia*) + seed sẵn video highlight LoL; cập nhật `GET /api/v1/highlights?category=&league=&page=` và thêm `GET /api/v1/highlights/:videoId` (trả kèm danh sách video liên quan).<br>• **Matches Esports:** Seed lịch `UPCOMING`, kết quả `FINISHED` và trận `LIVE` giả lập (LCK / Worlds) vào PostgreSQL khi `DEMO_MODE=true` (ổn định hơn phụ thuộc free tier API ngoài; có thể mở rộng thêm `PANDASCORE_TOKEN` về sau). | • `backend/src/schema.sql`, `backend/src/highlights.js`<br>• YouTube Public RSS (miễn phí, không cần API key): `https://www.youtube.com/feeds/videos.xml?channel_id=<CHANNEL_ID>` |
| **3** | **Ràng buộc Flutter SDK & Gói Video** (`sdk: ^3.14.0`, `flutter: >=3.50.0`; đang dùng `youtube_player: ^4.0.3`) | • **Lưu ý quan trọng:** Code hiện tại dùng cú pháp **Dart 3.7+** (`errorBuilder: (_, _, _)` trong `ui.dart`) và `DropdownButtonFormField(initialValue: ...)` (**Flutter 3.35+** trong `matches.dart`). **Không hạ xuống `sdk: >=3.5.0` / `flutter: >=3.24.0`** vì sẽ gây lỗi biên dịch!<br>• Kiểm tra `flutter --version` trên máy của cả nhóm: nếu cùng dùng bản stable hiện tại thì giữ nguyên constraint; nếu có thành viên dùng bản thấp hơn thì chỉ hạ tối đa xuống `sdk: '>=3.7.0 <4.0.0'` và sửa `initialValue:` thành `value:` (nếu dưới Flutter 3.35).<br>• **Giữ nguyên `youtube_player: ^4.0.3`** vì gói này đã là federated plugin hỗ trợ sẵn cả `youtube_player_android` lẫn `youtube_player_html` (Web). Chỉ chuyển sang `youtube_player_flutter` nếu test thực tế trên Android bị lỗi WebView/Fullscreen. | • `mobile_app/pubspec.yaml`<br>• `mobile_app/lib/core/presentation/ui.dart`<br>• `mobile_app/lib/features/matches/matches.dart` |
| **4** | **Kiến trúc Flutter đang viết phẳng** (mỗi feature 1 file 200–660 dòng, chưa có `test/`) | • Không đập đi viết lại từ đầu. **Refactor theo 4 feature folder độc lập** (`auth_profile`, `news`, `highlights`, `match_center`) trước khi chia nhánh:<br>&nbsp;&nbsp;- **Phương án A (Khuyên dùng nếu chấm rubric kiến trúc):** Tách rõ `data/` (models, datasources, repositories), `domain/` (entities, repositories, usecases), `presentation/` (providers, pages, widgets) + dùng `go_router` (`StatefulShellRoute.indexedStack`) và `get_it`.<br>&nbsp;&nbsp;- **Phương án B (Nếu gấp thời gian):** Tách gọn mỗi feature thành `models/`, `providers/`, `pages/`, `widgets/` + giữ `IndexedStack`, sau đó cập nhật lại `New docs/` cho trung thực 100%.<br>• **Bắt buộc tạo thư mục `mobile_app/test/`** (hiện chưa tồn tại nên `flutter test` sẽ lỗi) với bộ Unit/Widget Test cơ bản. | • `go_router`: `https://pub.dev/packages/go_router`<br>• `get_it`: `https://pub.dev/packages/get_it`<br>• `mobile_app/test/` |
| **5** | **Lệch Database & Docs cũ** (`New docs/` ghi MongoDB; file cũ còn Podcast & Cảm biến) | • **Chốt giữ PostgreSQL 17 + Docker Compose** (đã ổn định và có sẵn smoke test).<br>• Di chuyển toàn bộ tài liệu bản cũ (`docs/`, 3 file `.md` cũ ở thư mục gốc) vào `docs_archive/`.<br>• Cập nhật các sơ đồ/mô tả trong `New docs/` từ MongoDB $\rightarrow$ PostgreSQL, đồng bộ lại API & kiến trúc theo đúng phương án đã chốt ở mục 4. | • `New docs/*`<br>• `docs_archive/`<br>• `node-postgres` (`pg`): `https://node-postgres.com/` |

---

### 1.2. Khắc phục các Điểm lệch UI/UX & Trải nghiệm Mobile

1. **Đồng bộ Design System & 4 Tab:**
   - Đổi mặc định trong `ArenaStore` sang **Dark Theme (`#0F172A` / `#1E293B`) + Accent Emerald (`#10B981`)** cho Bóng đá/LIVE và **Indigo (`#6366F1` / `#818CF8`)** cho Esports; thêm tùy chọn `ThemeMode.system` (*Theo hệ thống*) và màn hình `SplashScreen`.
   - Sắp xếp lại đúng thứ tự 4 Tab theo đặc tả UI/UX: `Tin tức` $\rightarrow$ `Highlights` $\rightarrow$ `Trận đấu` $\rightarrow$ `Cá nhân`.
2. **Cải thiện Reader View & Offline UX:**
   - **Lấy ảnh thumbnail từ RSS VTV/Thanh Niên (`backend/src/sources.js`):** Trích xuất URL ảnh từ `item.enclosure?.url` hoặc thẻ `<img src="...">` trong `item.content` / `item.description` để điền `thumbnailUrl` (bỏ điều kiện `!publisher`; trên Android tải ảnh trực tiếp bình thường, còn `ArenaImage` đã có sẵn fallback nếu lỗi ảnh).
   - **Lưu cài đặt đọc vào Hive:** Lưu `readerFontSize` và `readerThemeMode` vào Hive box để không bị reset khi thoát bài báo.
   - **Thay Loading & Đệm ảnh Offline:** Thay `LinearProgressIndicator` bằng `shimmer` (`https://pub.dev/packages/shimmer`) và thay `Image.network` bằng `cached_network_image` (`https://pub.dev/packages/cached_network_image`).
3. **Liên kết 2 chiều Video Highlight & Quản lý Vòng đời (Lifecycle):**
   - Trong màn phát Video Highlight: thêm danh sách **"Video Highlight Liên quan"** bên dưới, bấm vào gọi `controller.loadVideoById(...)` để đổi video mượt mà không cần tạo lại trang.
   - Trong màn Chi tiết Trận đấu (`MatchDetail`): nếu trận có `highlightVideoId`, hiển thị nút **"🎬 Xem Video Highlight"** mở thẳng màn phát video tương ứng.
   - Trong `MatchDetail`: truyền JWT qua `auth: { token }` khi khởi tạo `socket_io_client`, và gắn `WidgetsBindingObserver` (`didChangeAppLifecycleState`) để tự động ngắt Socket / tạm dừng Video khi app vào `paused` và kết nối lại + join lại phòng khi `resumed`.

---

## PHẦN 2: KẾ HOẠCH CHUYỂN SANG LÀM & TEST TRÊN ANDROID STUDIO

### Bước 1: Thiết lập Môi trường Android Studio & Kiểm tra Công cụ
1. Cài đặt **Android Studio**, cài thêm 2 plugin: **Flutter** và **Dart** (cùng **Flutter SDK** phiên bản đã chốt với nhóm).
2. Trong *SDK Manager*, cài đủ:
   - **Android SDK Platform** (API 34 / 35).
   - **Android SDK Command-line Tools** và **Android Emulator**.
3. Tạo 1 máy ảo (**AVD**) chuẩn: **Pixel 7 (API 34 – Android 14)**.
4. Kiểm tra trong Terminal:
   ```powershell
   flutter doctor -v
   docker --version
   ```
   *(Nếu thiếu Android licenses, chạy `flutter doctor --android-licenses`. Nếu máy chưa cài Node.js cục bộ, vẫn có thể chạy test Backend trực tiếp bên trong container Docker qua `docker compose exec api ...`.)*

---

### Bước 2: Cấu hình Kết nối Backend từ Android Emulator & Điện thoại Thật

| Môi trường test | Địa chỉ `API_BASE_URL` cần truyền | Lưu ý quan trọng |
| :--- | :--- | :--- |
| **Android Emulator (AVD)** | *(Mặc định đã là `http://10.0.2.2:3000`)* | Chỉ cần chạy `docker compose up -d --wait`, không bắt buộc truyền `--dart-define`. |
| **Điện thoại Android qua cáp USB** | `http://127.0.0.1:3000` | Bật USB Debugging $\rightarrow$ chạy `adb reverse tcp:3000 tcp:3000` $\rightarrow$ chạy app. Ổn định nhất khi test local, không bị Firewall chặn. |
| **Điện thoại Android cùng Wi-Fi LAN** | `http://<IP-LAN-MAY-TINH>:3000` | Chạy `compose.yaml` với `API_BIND=0.0.0.0` trong `.env` và mở cổng `3000` trên Windows Firewall. |
| **Build APK Release nộp/demo cho thầy** | `https://<ten-app>.onrender.com` *(hoặc Railway)* | **Khuyên dùng khi nộp APK:** Deploy Backend + PostgreSQL lên Render/Railway để máy thầy cài APK mở được bằng 4G/Wi-Fi trường bất kỳ lúc nào. |

**Chạy ứng dụng trên Android Emulator từ Android Studio / Terminal:**
```powershell
cd mobile_app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

---

### Bước 3: Cấu hình Android Native bắt buộc trước khi Build (`mobile_app/android/`)

1. **Cập nhật `android/app/src/main/AndroidManifest.xml`:**
   - Thêm quyền kiểm tra trạng thái mạng:
     ```xml
     <uses-permission android:name="android.permission.INTERNET" />
     <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
     ```
   - **BẮT BUỘC thêm `<queries>` cho Android 11+ (API 30+)** để nút **"Đọc tại nguồn"** và **"Mở trên YouTube"** (`url_launcher`) không bị lỗi:
     ```xml
     <queries>
         <intent>
             <action android:name="android.intent.action.VIEW" />
             <data android:scheme="https" />
         </intent>
         <intent>
             <action android:name="android.intent.action.VIEW" />
             <data android:scheme="http" />
         </intent>
         <intent>
             <action android:name="android.intent.action.PROCESS_TEXT" />
             <data android:mimeType="text/plain" />
         </intent>
     </queries>
     ```
   - **Giữ sạch `usesCleartextTraffic`:** File `android/app/src/debug/AndroidManifest.xml` **đã bật sẵn** `android:usesCleartextTraffic="true"` cho bản Debug. Chỉ thêm vào `main/AndroidManifest.xml` nếu bản Release buộc phải gọi HTTP nội bộ (còn dùng HTTPS từ Render/Railway thì giữ nguyên như hiện tại cho an toàn).

2. **Kiểm tra `android/app/build.gradle.kts`:**
   - **Giữ nguyên `namespace` và `applicationId = "com.arenahub.arenahub"`** (đã đồng bộ với `MainActivity.kt`, không cần đổi sang `com.arenahub.app` để tránh lỗi package).
   - Đặt `minSdk = maxOf(flutter.minSdkVersion, 23)` để tương thích ổn định với `flutter_secure_storage` và WebView YouTube.
   - Giữ `signingConfig = signingConfigs.getByName("debug")` trong `buildTypes.release` để build và cài trực tiếp `app-release.apk` lên điện thoại demo mà không vướng quản lý keystore (nếu đưa lên Google Play mới cần tạo keystore riêng).
   - *(Tùy chọn)* Thêm `flutter_launcher_icons` thay icon mặc định bằng logo chữ **A** của ArenaHub.

---

## PHẦN 3: QUY TRÌNH KIỂM THỬ & BUILD RELEASE APK

### 3.1. QA Checklist Bắt buộc trước khi Build

1. **Kiểm thử Backend (chạy trực tiếp bằng Node hoặc bên trong container Docker):**
   ```powershell
   docker compose up --build -d --wait
   # Nếu máy có cài Node.js cục bộ:
   node --test backend/scripts/match-events.test.mjs
   node backend/scripts/smoke.mjs
   # Hoặc chạy trong container nếu máy chưa cài Node.js:
   docker compose exec api node --test scripts/match-events.test.mjs
   docker compose exec api node scripts/smoke.mjs
   ```
   *(Lưu ý: copy `scripts/` vào image hoặc mount volume trong `compose.yaml` nếu chạy test bên trong container.)*

2. **Kiểm thử tĩnh & Unit/Widget Test Flutter:**
   ```powershell
   cd mobile_app
   flutter analyze
   flutter test
   ```

3. **Kịch bản Test tay trên Android Emulator / Điện thoại thật (6 Luồng Demo):**
   - [ ] **Luồng 1 (Splash, Onboarding & Guest):** Mở app $\rightarrow$ chọn Bóng đá + Esports $\rightarrow$ vào thẳng màn hình chính (Dark Theme mặc định, 4 tab đúng thứ tự).
   - [ ] **Luồng 2 (News & Reader):** Lọc chuyên mục, tìm kiếm, mở bài RSS & bài mẫu (có ảnh thumbnail), đổi cỡ chữ `A-/A+`, đổi màu *Sepia/Dark*, bấm **Bookmark**, thoát ra mở lại xác nhận cỡ chữ/màu nền vẫn được giữ từ Hive.
   - [ ] **Luồng 3 (Offline Mode):** Bật **Chế độ máy bay** $\rightarrow$ mở lại app kiểm tra Banner Offline, danh sách tin/lịch đấu đệm từ Hive và đọc lại bài đã Bookmark.
   - [ ] **Luồng 4 (Article Comments & Auth):** Bấm viết bình luận khi là Khách $\rightarrow$ hiện Bottom Sheet Đăng nhập $\rightarrow$ đăng nhập/đăng ký thành công $\rightarrow$ gửi bình luận hiển thị ngay.
   - [ ] **Luồng 5 (Video Highlights & Cross-Link):** Mở Tab Highlights, lọc **Bóng đá / Esports**, phát video trực tiếp, phóng to **Fullscreen ngang**, bấm video liên quan bên dưới chuyển mượt, bấm **Mở trên YouTube** hoạt động trên Android 11+.
   - [ ] **Luồng 6 (Live Match Simulator & Realtime):** Mở trận `LIVE` (Bóng đá & Esports) trên **2 thiết bị cùng lúc** $\rightarrow$ bấm nút **"⚡ Kích hoạt sự kiện mẫu"** $\rightarrow$ xác nhận cả 2 máy cùng nháy sáng tỷ số, chèn Timeline mới, cập nhật thanh **Stats**, gửi **Bình luận trận đấu** realtime và bấm nút **"🎬 Xem Video Highlight"** mở đúng video.

---

### 3.2. Lệnh Build Release APK & Cài thử

1. **Dọn bản build cũ & cài gói:**
   ```powershell
   cd mobile_app
   flutter clean
   flutter pub get
   ```
2. **Build APK Release (chọn 1 trong 2):**
   - **Cách 1 – 1 file APK duy nhất cài được mọi máy Android (Khuyên dùng khi nộp cho thầy):**
     ```powershell
     flutter build apk --release --dart-define=API_BASE_URL=https://<backend-url-cua-nhom>
     ```
     *Đầu ra:* `mobile_app/build/app/outputs/flutter-apk/app-release.apk`
   - **Cách 2 – Tách theo kiến trúc CPU (nhẹ hơn ~40%, điện thoại hiện đại dùng `arm64-v8a`):**
     ```powershell
     flutter build apk --release --split-per-abi --dart-define=API_BASE_URL=https://<backend-url-cua-nhom>
     ```
3. **Cài trực tiếp lên điện thoại Android thật qua USB để kiểm chứng cuối:**
   ```powershell
   adb install -r mobile_app/build/app/outputs/flutter-apk/app-release.apk
   ```

---

## PHẦN 4: LỘ TRÌNH THỰC HIỆN (7 NGÀY TỪ `feat/arenahub-mvp` ĐẾN `app-release.apk`)

- **Ngày 1 (Chốt nền tảng, Docs & Android Native):** Tạo nhánh làm việc mới từ `feat/arenahub-mvp`, dọn tài liệu cũ vào `docs_archive/`, cập nhật `New docs/` sang PostgreSQL, chỉnh `AndroidManifest.xml` (`ACCESS_NETWORK_STATE` + `<queries>` cho `https`), `build.gradle.kts` (`minSdk >= 23`), chốt phiên bản Flutter SDK chung cho cả nhóm và chạy thử `docker compose up` + `flutter run` trên Android Emulator.
- **Ngày 2 (Refactor khung Flutter):** Tách cấu trúc thư mục theo 4 feature (`auth_profile`, `news`, `highlights`, `match_center`) theo phương án đã chốt ở mục 1.1.4 (tách Models/Providers/Pages + `go_router`/`get_it` nếu chọn PA A) và khởi tạo thư mục `mobile_app/test/`.
- **Ngày 3–4 (Bù tính năng cốt lõi Backend & Mobile):**
  - Backend: thêm cột `category` cho `highlights`, thêm nguồn YouTube Esports, xây `match-simulator.js` + sửa `db.js` hỗ trợ `DEMO_MODE` + mở lại `POST /matches/:id/simulate-event`, lấy thumbnail RSS VTV/Thanh Niên, cập nhật `smoke.mjs`.
  - Flutter: hoàn thiện nút `⚡ Kích hoạt sự kiện mẫu`, lọc Bóng đá/Esports ở Trận đấu & Highlights, danh sách Video liên quan và liên kết 2 chiều `MatchDetail <-> VideoHighlightPlayer`.
- **Ngày 5 (Đánh bóng UI/UX, Offline & Lifecycle):** Đồng bộ Dark-First (`#0F172A` + `#10B981`), thứ tự 4 tab, `SplashScreen`, `ThemeMode.system`, thay `Shimmer` + `cached_network_image`, lưu cài đặt Reader View vào Hive, truyền JWT qua Socket.IO handshake và gắn `WidgetsBindingObserver`.
- **Ngày 6 (Deploy Backend & Test thiết bị thật):** Deploy Backend + PostgreSQL lên Render/Railway để APK chạy độc lập qua Internet; viết hoàn thiện Unit/Widget Test trong `mobile_app/test/`; test trọn vẹn 6 luồng QA trên điện thoại Android thật.
- **Ngày 7 (Build Release APK & Tổng duyệt):** Chạy `flutter analyze`, `flutter test`, test Backend (`match-events.test.mjs` & `smoke.mjs`), build `app-release.apk`, cài kiểm chứng lên 2 máy Android khác nhau và tập duyệt kịch bản bảo vệ 15 phút.
