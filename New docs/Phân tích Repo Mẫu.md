# BƯỚC 1.1 – PHÂN TÍCH REPO MẪU (PRE-DESIGN REPO AUDIT)

> Tài liệu này đã được chuẩn hóa để bám sát 100% phạm vi chức năng chính thức mà nhóm đã chốt cho dự án **ArenaHub**: **Đọc tin tức, Bình luận trong bài báo, Xem Video Highlight, Lịch & Kết quả tỷ số, và Live Match giả lập trận đấu**. Mỗi mục ghi rõ: **file đã đọc $\rightarrow$ pattern quan sát được $\rightarrow$ quyết định áp dụng cho ArenaHub**.

## 0. Tình trạng các Repository Tham khảo

| # | Phân hệ áp dụng | Repo dùng thực tế | State Management | Bản quyền |
| :-: | :--- | :--- | :--- | :--- |
| **1** | Khung Clean Architecture & Xử lý lỗi | `ResoCoder/flutter-tdd-clean-architecture-course` | Bloc (Chuyển sang Provider) | MIT |
| **2** | Giao diện Lịch đấu, Tỷ số & Provider DI | `tanweer919/FootballMojo` | **Provider + GetIt** | Open |
| **3** | Lưu trữ Đệm & Bài viết Đã lưu (Hive) | `santhosh-adiga/news_app` | Riverpod (Chuyển sang Provider) | Open |
| **4** | Giao diện Đọc báo, Tìm kiếm & Bookmark | `mrezkys/readky` | setState | MIT |
| **5** | Trình phát Video Highlight Nhúng | `sarbagyastha/youtube_player_flutter` (v10.0.1) | Controller | BSD |

> **Nhận xét tổng quan:** Không có một repository đơn lẻ nào sử dụng đúng tổ hợp công nghệ `provider + get_it + go_router + hive + dartz + youtube_player_flutter + socket_io_client` của ArenaHub. Do đó, nhóm tổng hợp các mẫu thiết kế (Design Patterns) tốt nhất từ 5 repo trên để xây dựng kiến trúc đồng nhất.

---

## 1. Khung Clean Architecture – `ResoCoder/flutter-tdd-clean-architecture-course`

**File đã đọc:** `lib/features/number_trivia/data/repositories/number_trivia_repository_impl.dart`, cấu trúc `lib/core/{error,network,usecases}`.

**Pattern quan sát được:**
- Cấu trúc chuẩn mực cho từng module tính năng: `features/<feature_name>/{data/{datasources,models,repositories}, domain/{entities,repositories,usecases}, presentation/{providers,pages,widgets}}`.
- Tách biệt 2 loại lỗi: `Exception` (tầng `data` ném ra khi gọi API hoặc đọc ổ cứng thất bại) và `Failure` (tầng `domain` trả về một cách an toàn qua kiểu `Either<Failure, T>` của thư viện `dartz`).
- Lớp cơ sở `UseCase<Type, Params>` đặt tại `core/usecases/usecase.dart` giúp mọi nghiệp vụ trong ứng dụng đều thống nhất hàm gọi `call(params)`.

**Quyết định áp dụng & cải tiến cho ArenaHub:**
- Giữ nguyên cấu trúc thư mục 3 tầng và cơ chế chuyển đổi `Exception` $\rightarrow$ `Failure` cho cả 4 module (`news`, `highlights`, `match_center`, `auth_profile`).
- Thay thế tầng `bloc/` bằng `providers/` (`ChangeNotifier`) theo đúng bộ công nghệ của nhóm.
- Cải tiến luồng đọc dữ liệu theo chiến lược **Cache-then-Network**: hiển thị nhanh dữ liệu đã lưu trong `Hive` trước, sau đó gọi API cập nhật dữ liệu mới để người dùng không phải chờ màn hình trắng.

---

## 2. Giao diện Lịch đấu, Kết quả Tỷ số & Provider – `tanweer919/FootballMojo`

**File đã đọc:** `lib/commons/ScoreCard.dart`, danh sách `Provider/*ViewModel.dart`, `services/GetItLocator.dart`.

**Pattern quan sát được:**
- Thiết kế `ScoreCard` chia làm 3 vùng trực quan:
  1. Dòng trên cùng: Tên giải đấu bên trái và trạng thái trận đấu bên phải (hiển thị phút thi đấu như `78'` kèm chấm nhấp nháy khi đang `LIVE`, hiển thị giờ bắt đầu khi `UPCOMING`, và chữ `FT` khi `FINISHED`).
  2. Phần thân: Logo + tên hai đội bóng đối xứng hai bên, chính giữa là cặp tỷ số cỡ chữ lớn.
  3. Sự kiện chạm: Chuyển sang màn hình chi tiết trận đấu (`MatchStat`) hiển thị diễn biến và các thanh chỉ số thống kê đối xứng.
- Mỗi màn hình có một lớp `ViewModel extends ChangeNotifier` được đăng ký thông qua `GetIt` – trùng khớp hoàn toàn với kiến trúc State Management của ArenaHub.

**Quyết định áp dụng & cải tiến cho ArenaHub:**
- Kế thừa bố cục 3 vùng của `ScoreCard` để xây dựng `MatchCard` hỗ trợ cả Bóng đá và Esports.
- Mở rộng màn hình chi tiết trận đấu với luồng **Socket.io (`LiveMatchProvider`)** nhận dữ liệu từ **Live Match Simulator** để tự động nhảy tỷ số, phút thi đấu, đẩy sự kiện trực tiếp (`Timeline Events`) và gắn nút mở nhanh **Video Highlight** của trận đấu (`highlightVideoId`).

---

## 3. Lưu trữ Cục bộ & Bài báo Đã lưu – `santhosh-adiga/news_app`

**File đã đọc:** `news_repository_impl.dart`, `news_local_data_source.dart`, `di/injection_container.dart`, `pubspec.yaml`.

**Pattern quan sát được:**
- Sử dụng cơ sở dữ liệu NoSQL cục bộ **Hive** (`newsBox` lưu danh sách bài báo theo khóa `cacheKey = category_page`).
- Tách riêng một Box độc lập (`bookmarkBox`) với khóa là `article.id` giúp thao tác lưu/bỏ lưu bài viết và kiểm tra trạng thái đã lưu đạt độ phức tạp $O(1)$.

**Quyết định áp dụng cho ArenaHub:**
- Tạo `news_cache_box`, `videos_cache_box` và `matches_cache_box` lưu đệm danh sách bài báo, danh sách video highlight và lịch thi đấu/kết quả tỷ số.
- Tạo `bookmarks_box` lưu toàn bộ bài báo mà người dùng đã đánh dấu yêu thích để xem lại nhanh trong mục *Cá nhân* ngay cả khi Offline.
- Sử dụng thư viện `get_it` chính thức với `registerLazySingleton` (cho Repositories, DataSources) và `registerFactory` (cho các Providers màn hình chi tiết).

---

## 4. Giao diện Tin tức & Trình đọc Báo – `mrezkys/readky`

**File đã đọc:** danh sách `view/screens`, `view/widgets`.

**Pattern quan sát được:**
- Bố cục trang chủ tin tức gồm: `featured_news_card` (carousel ảnh bìa lớn có lớp phủ gradient đen làm nổi bật tiêu đề trắng) kết hợp danh sách `news_tile` (ảnh vuông bo góc bên trái, tiêu đề + nguồn + thời gian bên phải) và `bookmarks_page`.
- Sử dụng hiệu ứng khung xương `Shimmer` trong lúc chờ tải dữ liệu.

**Quyết định áp dụng & mở rộng cho ArenaHub:**
- Áp dụng bố cục `HeroNewsBanner` + `CategoryChips` + danh sách `ArticleTile` cho màn hình `NewsFeedPage`.
- Mở rộng màn hình đọc chi tiết bài báo (`ArticleReaderPage`) với 2 phần cốt lõi:
  1. **Thanh công cụ đọc báo:** Tùy chỉnh cỡ chữ (`A-`/`A+`), đổi chế độ màu nền đọc (*Sáng / Sepia / Tối*) và nút lưu Bookmark.
  2. **Khu vực Bình luận trong bài báo (`ArticleCommentSection`):** Đặt ngay ở cuối bài viết, hiển thị danh sách bình luận của độc giả và ô nhập gửi bình luận mới.

---

## 5. Trình phát Video Highlight – `sarbagyastha/youtube_player_flutter` (v10.0.1)

**File đã đọc:** `packages/youtube_player_flutter/pubspec.yaml`, `example/lib/pages/player_page.dart`, `example/lib/widgets/custom_builder_demo.dart`.

**Phát hiện kỹ thuật quan trọng:**
- Phiên bản v10+ xây dựng trên nền `youtube_player_iframe ^6.0.2`, thay đổi các hàm khởi tạo và quản lý vòng đời so với phiên bản cũ:

| API cũ (v9 trở về trước) | API mới chuẩn (v10+) áp dụng trong ArenaHub |
| :--- | :--- |
| `YoutubePlayerController(initialVideoId:)` | `YoutubePlayerController.fromVideoId(videoId:, params: YoutubePlayerParams(...))` |
| `YoutubePlayerBuilder(player:, builder:)` | `YoutubePlayer(controller:)` + `YoutubeValueBuilder` |
| `controller.dispose()` | `controller.close()` |
| `controller.toggleFullScreenMode()` | `controller.toggleFullScreen()` |

**Quyết định áp dụng cho ArenaHub:**
- Khởi tạo `YoutubePlayerController.fromVideoId` tại màn hình `VideoHighlightPlayerPage`; khi người dùng chọn một video khác trong danh sách *Video Highlight Liên quan* bên dưới, gọi `controller.loadVideoById(videoId: ...)` để chuyển video mượt mà mà không cần khởi tạo lại WebView hay đóng mở lại trang.
- Giải phóng tài nguyên chuẩn xác bằng `controller.close()` trong hàm `dispose()`.

---

## 6. Bảng Ánh xạ Thư viện & Mẫu Thiết kế Tổng hợp cho ArenaHub

| Thành phần trong ArenaHub | Repo mẫu tham khảo | Pattern / Kỹ thuật áp dụng |
| :--- | :--- | :--- |
| **Dependency Injection & Xử lý lỗi** | `ResoCoder` + `FootballMojo` | `GetIt.instance`, `Either<Failure, T>`, chuyển đổi `Exception` $\rightarrow$ `Failure` |
| **Lưu trữ đệm & Bookmark** | `santhosh-adiga/news_app` | `Hive.box`, `NewsLocalDataSource`, lưu bài báo yêu thích đọc Offline |
| **Điều hướng & Giữ trạng thái 4 Tab** | Chuẩn `go_router` | `StatefulShellRoute.indexedStack` giữ nguyên vị trí cuộn của 4 tab (*Tin tức, Highlights, Trận đấu, Cá nhân*) |
| **Trình phát Video Highlight** | `youtube_player_flutter` v10 | `YoutubePlayerController.fromVideoId`, `loadVideoById`, `toggleFullScreen`, `close()` |
| **Giao diện Lịch, Tỷ số & Live Match** | `FootballMojo` | `MatchCard` 3 vùng, chấm `LIVE` nhấp nháy, Tab Diễn biến (`Timeline`) & Thống kê (`Stats`) |
| **Giao diện Tin tức, Reader & Bình luận** | `mrezkys/readky` | `HeroNewsBanner`, `ArticleTile`, `Shimmer` Skeleton, Reader View + Bình luận bài viết |
