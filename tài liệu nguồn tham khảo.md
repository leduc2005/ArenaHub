# TÀI LIỆU KHO MÃ NGUỒN MỞ THAM KHẢO (REFERENCE REPOSITORIES)
**Dự án:** ArenaHub – Sports & Esports Entertainment Super-App (News, Video Highlights, Podcasts, Live Match Center)

Tài liệu này định hướng cho AI Agent các kho mã nguồn mở (Open-source GitHub Repositories) chuẩn mực đã được clone về thư mục `reference_repos/` và kiểm chứng mã nguồn thực tế để tham khảo cấu trúc thư mục, mẫu thiết kế (Design Patterns), giao diện UI/UX và cách xử lý vòng đời đa phương tiện trước khi thiết kế hệ thống và viết code.

---

## 1. Nguyên tắc Tham khảo Trước khi Chốt Thiết kế (Repo-First Design Principle)
Trước khi chốt thiết kế **System Architecture** và **UI/UX (Figma & User Flow)** ở Giai đoạn 1, bắt buộc phải đối chiếu với các repository dưới đây nhằm đảm bảo:
1. **Tính khả thi của UI Component:** Mọi thành phần giao diện trên Figma (Mini-Player, Video Player Floating/Fullscreen, Match Card, Shimmer Skeleton, Reader View) đều tương thích 100% với các thư viện Flutter thực tế.
2. **Tính đồng nhất về Kiến trúc:** Cấu trúc Clean Architecture 3 tầng (`data`, `domain`, `presentation`), cơ chế Dependency Injection (`get_it`), State Management (`provider`), và cơ chế lưu trữ Offline (`hive`) tuân theo chuẩn công nghiệp đã được kiểm chứng.

---

## 2. Danh sách Repositories Tham khảo Thực tế theo Phân hệ Kỹ thuật

### 2.1. Khung Kiến trúc Hệ thống & Phân hệ Match Center (Core & Sports Module)
1. **Repository 1: `ResoCoder/flutter-tdd-clean-architecture-course`**
   - **URL:** `https://github.com/ResoCoder/flutter-tdd-clean-architecture-course`
   - **Mục đích tham khảo:**
     - Cấu trúc thư mục chuẩn mực **Clean Architecture** phân chia rõ 3 tầng: `data/`, `domain/`, `presentation/`.
     - Cơ chế xử lý lỗi tách biệt giữa `Exception` (tầng data) và `Failure` (tầng domain) kết hợp `dartz` (`Either<Failure, Type>`).
     - Thiết kế tầng `core/error/`, `core/network/` và chuẩn hóa cơ chế Dependency Injection với `get_it`.
     - Phân tách tường minh giữa `RemoteDataSource` (giao tiếp API) và `LocalDataSource` (bộ nhớ đệm).

2. **Repository 2: `tanweer919/FootballMojo`**
   - **URL:** `https://github.com/tanweer919/FootballMojo`
   - **Mục đích tham khảo UI/UX & State Management:**
     - Thiết kế giao diện bóng đá và thẻ tỷ số trực tiếp **`ScoreCard`** chuẩn 3 vùng: thông tin giải đấu/thời gian ở trên, logo hai đội kèm tỷ số nổi bật ở giữa, trạng thái trực tiếp ở bên phải.
     - Hiệu ứng nhấp nháy cho trạng thái trận đấu LIVE.
     - Mô hình kiến trúc kết hợp **`provider` (`ChangeNotifier`)** cho từng màn hình và định vị qua **`get_it`** – tương thích hoàn toàn với tech stack của ArenaHub.

---

### 2.2. Phân hệ Tin tức & Lưu trữ Ngoại tuyến (News & Offline-First Module)
3. **Repository 3: `santhosh-adiga/news_app`**
   - **URL:** `https://github.com/santhosh-adiga/news_app`
   - **Mục đích tham khảo:**
     - Cơ chế **Offline-First Caching** sử dụng `hive` và `hive_flutter`: Tự động lưu các bài báo mới tải vào Hive Box theo danh mục (`cacheKey = category_page`) và tự động chuyển sang đọc từ Hive khi mất mạng (`connectivity_plus`) hoặc server gặp sự cố.
     - Tách riêng `bookmarks_box` để lưu trữ ngoại tuyến toàn bộ nội dung HTML (`contentHtml`) của các bài viết đã đánh dấu.

4. **Repository 4: `mrezkys/readky`**
   - **URL:** `https://github.com/mrezkys/readky` (Bản quyền MIT)
   - **Mục đích tham khảo UI/UX:**
     - Thiết kế giao diện đọc báo hiện đại: thẻ bài viết tiêu điểm kích thước lớn (Hero News Banner), thẻ danh sách tin tức chuẩn (`NewsTile`), và màn hình quản lý bài viết đã lưu (`BookmarksPage`).
     - Tích hợp hiệu ứng khung xương tải dữ liệu (`Shimmer Skeleton Loading`).

---

### 2.3. Phân hệ Video Highlights & Cửa sổ nổi (Video Streaming Module)
5. **Repository 5: `mu-fazil-vk/FluxTube`**
   - **URL:** `https://github.com/mu-fazil-vk/FluxTube`
   - **Mục đích tham khảo:**
     - Bố cục màn hình phát video kèm thông tin trận đấu, nút thu nhỏ và danh sách video liên quan bên dưới.
     - Cơ chế thu nhỏ trình phát video (**Floating In-App Mini-video**) bằng một singleton player duy nhất đặt ở lớp `GlobalOverlay` trên router, đảm bảo WebView video không bị hủy hoặc tải lại khi chuyển tab trong app.

6. **Repository 6: `sarbagyastha/youtube_player_flutter` (Thư mục `/example`)**
   - **URL:** `https://github.com/sarbagyastha/youtube_player_flutter/tree/master/packages/youtube_player_flutter/example`
   - **Mục đích tham khảo:**
     - Sử dụng phiên bản v10+ với API chuẩn: `YoutubePlayerController.fromVideoId()`, `controller.toggleFullScreen()`, `controller.close()`.
     - Quản lý vòng đời phát video và xử lý tự động xoay ngang toàn màn hình (Fullscreen Landscape) kết hợp dữ liệu cảm biến gia tốc/trọng lực.

---

### 2.4. Phân hệ Audio Podcast & Phát nhạc Chạy nền (Podcast & Background Audio Module)
7. **Repository 7: `stonega/tsacdop`**
   - **URL:** `https://github.com/stonega/tsacdop`
   - **Mục đích tham khảo:**
     - Quản lý trạng thái trình phát Podcast toàn cục bằng **`provider` (`ChangeNotifier`)**.
     - Tính năng điều chỉnh tốc độ đọc ($0.5\times - 2.0\times$), hẹn giờ tắt (Sleep Timer), và tự động lưu mốc thời gian đang nghe dở vào bộ nhớ máy để khôi phục khi mở lại app.

8. **Repository 8: `gokadzev/musify` & `ryanheise/just_audio`**
   - **URL Musify:** `https://github.com/gokadzev/musify`
   - **URL Just Audio:** `https://github.com/ryanheise/just_audio/tree/minor/just_audio_background/example`
   - **Mục đích tham khảo:**
     - Thiết kế thanh **`PersistentMiniPlayerBar`** nằm cố định ngay phía trên `BottomNavigationBar` xuyên suốt mọi màn hình, áp dụng kỹ thuật bọc `MediaQuery(padding.bottom)` để danh sách bên dưới không bị che lấp nội dung.
     - Cấu hình Android Foreground Service trong `AndroidManifest.xml`, `Info.plist` và `just_audio_background` để duy trì phát âm thanh khi khóa màn hình kèm bộ điều khiển Media Notification.
     - Tích hợp `audio_session` để tự động xử lý ngắt quãng âm thanh: tạm dừng khi có cuộc gọi đến (`interruptionEventStream`) hoặc khi rút tai nghe (`becomingNoisyEventStream`).

---

## 3. Bảng Ánh xạ Thư viện & Mẫu Thiết kế Đã Trích xuất

| Thành phần trong ArenaHub | Repo mẫu đã trích xuất | Pattern / Widget cốt lõi áp dụng |
| :--- | :--- | :--- |
| **Dependency Injection & Error Handling** | `flutter-tdd-clean-architecture-course` | `GetIt.instance`, `Either<Failure, T>`, `Exception -> Failure` |
| **Offline Caching & Local DB** | `santhosh-adiga/news_app` | `Hive.box`, `NewsLocalDataSource`, chiến lược Cache-then-Network |
| **Global Audio Mini-Player** | `gokadzev/musify` + `tsacdop` | `GlobalAudioProvider` (`ChangeNotifier`) + `Stack` trong `MainScaffold` + `MediaQuery.padding` |
| **Video Player & Fullscreen Lifecycle** | `FluxTube` + `youtube_player_flutter` (v10) | Singleton player overlay, `YoutubePlayerController.fromVideoId()`, Orientation listener |
| **Sports Live Score & Match UI** | `FootballMojo` | `MatchCard` 3 vùng, chấm LIVE nhấp nháy, Provider ViewModel |
| **News UI & Skeleton Loading** | `mrezkys/readky` | `HeroNewsBanner`, `NewsTile`, `BookmarksPage`, Shimmer Skeleton |
| **Audio Interruptions & Focus** | `just_audio` | `audio_session`: tạm dừng khi gọi đến/rút tai nghe, ưu tiên phát âm thanh giữa video & podcast |