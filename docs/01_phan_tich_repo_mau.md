# BƯỚC 1.1 – PHÂN TÍCH REPO MẪU (PRE-DESIGN REPO AUDIT)

> Toàn bộ repo đã được clone vào `D:\MOBILE_APP_COURSE\reference_repos\` (shallow clone). Mỗi mục ghi: **file đã đọc → pattern quan sát được → quyết định áp dụng cho ArenaHub**.

## 0. Tình trạng repo

| # | Repo trong tài liệu gốc | Trạng thái | Repo dùng thực tế | State mgmt | License |
| :-: | :--- | :--- | :--- | :--- | :--- |
| 1 | `mahmoud-esmail/football_app_clean_architecture` | ❌ Không tồn tại | `ResoCoder/flutter-tdd-clean-architecture-course` | Bloc | — |
| 2 | `imtheguna/flutter_sports_app` | ❌ Không tồn tại | `tanweer919/FootballMojo` | **Provider + GetIt** | — |
| 3 | `santhosh-adiga/news_app` | ✅ | (giữ nguyên) | Riverpod | — |
| 4 | `FlutterWay/News-App-UI-Flutter` | ❌ Không tồn tại | `mrezkys/readky` | setState | MIT |
| 5 | `mu-fazil-vk/FluxTube` | ✅ | (giữ nguyên) | Bloc + GetIt + go_router | GPL-3 |
| 6 | `sarbagyastha/youtube_player_flutter` | ✅ (v10.0.1) | (giữ nguyên) | — | BSD |
| 7 | `stonega/tsacdop` | ✅ | (giữ nguyên) | **Provider (ChangeNotifier)** | GPL-3 |
| 8 | `gokadzev/musify` + `ryanheise/just_audio` | ✅ | (giữ nguyên) | go_router StatefulShell | GPL-3 / MIT |

> **Nhận xét:** Không repo nào dùng *đúng* tổ hợp `provider + get_it + go_router + hive + dartz`. Đây là lý do ArenaHub phải **tổng hợp** pattern từ nhiều nguồn chứ không "fork" một repo.

---

## 1. Khung Clean Architecture – `ResoCoder/flutter-tdd-clean-architecture-course`

**File đã đọc:** `lib/features/number_trivia/data/repositories/number_trivia_repository_impl.dart`, cấu trúc `lib/core/{error,network,usecases}`.

**Pattern quan sát:**
- Cấu trúc chuẩn: `features/<f>/{data/{datasources,models,repositories}, domain/{entities,repositories,usecases}, presentation/{bloc,pages,widgets}}`.
- Tách 2 loại lỗi: `Exception` (tầng data ném ra) và `Failure` (tầng domain trả về qua `Either<Failure, T>` của `dartz`).
- `UseCase<Type, Params>` trừu tượng tại `core/usecases/usecase.dart` → mọi use case có chung chữ ký `call(params)`.
- Repository chọn nguồn: `if (await networkInfo.isConnected) remote → cache; else local`.

**Áp dụng / cải tiến cho ArenaHub:**
- ✅ Giữ nguyên cấu trúc thư mục & cơ chế `Exception → Failure`.
- ✅ Thay `bloc/` bằng `providers/` (`ChangeNotifier`) theo tech stack.
- ⚠️ **Điểm yếu:** khi *có mạng nhưng server lỗi* → trả `ServerFailure` dù có cache. ArenaHub sửa: `catch (ServerException) → thử local trước khi trả lỗi`.

## 2. UI Bóng đá + Provider – `tanweer919/FootballMojo`

**File đã đọc:** `lib/commons/ScoreCard.dart`, danh sách `Provider/*ViewModel.dart`, `services/GetItLocator.dart`.

**Pattern quan sát:**
- `ScoreCard`: dòng trên = *giải đấu – thời gian* + trạng thái bên phải (`78'` khi LIVE, `FT`/giờ khi chưa đá); thân = 2 đội (logo + tên) và tỷ số giữa; chạm → màn `MatchStat`.
- Hiệu ứng nhấp nháy bằng `AnimationController` lặp `forward/reverse` cho trận LIVE.
- Mỗi màn có một `ViewModel extends ChangeNotifier`, đăng ký qua GetIt – **giống hệt mô hình ArenaHub cần**.

**Áp dụng:** Bố cục `MatchCard` ArenaHub kế thừa cấu trúc 3 vùng này; chấm LIVE dùng `AnimatedOpacity` lặp (nhẹ hơn rebuild cả card bằng `setState` mỗi frame như repo mẫu).

## 3. Offline-First – `santhosh-adiga/news_app`

**File đã đọc:** `news_repository_impl.dart`, `news_local_data_source.dart`, `di/injection_container.dart`, `pubspec.yaml`.

**Pattern quan sát:**
- Hai lớp cache: **bộ nhớ RAM** (`Map<String, List<News>>`, TTL 10 phút) và **Hive** (`newsBox` lưu `List<NewsModel>` theo `cacheKey = category_query`).
- Bookmark lưu riêng `bookmarkBox` với key = `news.id` → thêm/xóa O(1).
- Model dùng `@HiveType` + `hive_generator` sinh adapter.
- ⚠️ `injection_container.dart` tự viết class `GetIt` giả (Map<Type, dynamic>) – không phải package `get_it`.

**Áp dụng:**
- ✅ Cache key theo `category_page`; TTL RAM 5 phút; Hive giữ trang 1 mỗi category.
- ✅ Box riêng cho bookmark, lưu **toàn bộ `contentHtml`** để đọc offline.
- ✅ Dùng package `get_it` thật với `registerLazySingleton` / `registerFactory`.

## 4. UI News – `mrezkys/readky` (MIT)

**File đã đọc:** danh sách `view/screens`, `view/widgets`.

**Pattern quan sát:** `featured_news_card` (banner lớn ảnh nền + gradient đen + tiêu đề), `news_tile` (thumbnail vuông trái + tiêu đề/nguồn/thời gian phải), `breaking_news_card`, `bookmarks_page`, `video_news_card`, `custom_bottom_navigation_bar`.

**Áp dụng:** Màn `02_News_Feed` = `HeroNewsBanner` (PageView auto-scroll) + `CategoryChips` + list `ArticleTile`. Màn `08_Profile` dùng mẫu `bookmarks_page`.

## 5. Mini-video toàn cục – `mu-fazil-vk/FluxTube` (GPL-3, chỉ tham khảo)

**File đã đọc:** `presentation/watch/widgets/global_pip_overlay.dart`, `core/player/global_player_controller.dart` (dòng 1–120).

**Pattern quan sát (cốt lõi):**
1. `GlobalPlayerController` là **singleton `ChangeNotifier`** → player **không bị dispose** khi chuyển trang.
2. `GlobalPipOverlay` bọc toàn bộ app: `Stack[ widget.child (router), PipVideoWidget(key: GlobalKey) ]`.
3. Dùng `GlobalKey` để widget PiP **giữ nguyên State** khi rebuild → không mất vị trí phát.
4. Khi thoát PiP → `SystemChrome.setPreferredOrientations([portraitUp])` để trả lại hướng dọc.

**Áp dụng:** `MiniVideoProvider` (singleton qua GetIt) + `FloatingPiPVideo` đặt trong `MaterialApp.router(builder: ...)`. Vì `youtube_player_flutter` dùng **WebView**, việc reparent sẽ tải lại iframe → **chỉ thay đổi kích thước/vị trí bằng `AnimatedPositioned`**, không di chuyển widget giữa các cây.

## 6. YouTube Player – `sarbagyastha/youtube_player_flutter` v10.0.1

**File đã đọc:** `packages/youtube_player_flutter/pubspec.yaml`, `example/lib/pages/player_page.dart`, `example/lib/widgets/custom_builder_demo.dart`.

**Phát hiện quan trọng:** v10 (commit 31/05/2026) đã **viết lại hoàn toàn** trên `youtube_player_iframe ^6.0.2`, yêu cầu **Dart ≥ 3.10, Flutter ≥ 3.38**.

| API cũ (tài liệu gốc, v9) | API mới (v10) |
| :--- | :--- |
| `YoutubePlayerController(initialVideoId:)` | `YoutubePlayerController.fromVideoId(videoId:, params: YoutubePlayerParams(...))` |
| `YoutubePlayerBuilder(player:, builder:)` | `YoutubePlayer(controller:)` + `YoutubeValueBuilder` |
| `controller.dispose()` | `controller.close()` |
| `controller.toggleFullScreenMode()` | `controller.toggleFullScreen()` + `value.fullScreenOption.enabled` |

**Áp dụng:** Vòng đời: `initState → fromVideoId(autoPlay:false)`; đổi video bằng `loadVideoById` (không tạo controller mới); `dispose → close()`.

## 7. Podcast state – `stonega/tsacdop` (GPL-3, chỉ tham khảo)

**File đã đọc:** `lib/state/audio_state.dart` (1568 dòng – quét cấu trúc).

**Pattern quan sát:** Một `AudioPlayerNotifier extends ChangeNotifier` duy nhất quản lý: `_currentPosition`, `_lastPosition`, `_currentSpeed` (lưu `KeyValueStorage(speedKey)`), `SleepTimerMode { endOfEpisode, timer, undefined }`, `_stopTimer: Timer`, `playFromLastPosition()`.

**Áp dụng:** `GlobalAudioProvider` gom đúng các trách nhiệm này; `SleepTimerMode` giữ 2 chế độ (*hết tập* / *sau N phút*); tốc độ lưu trong `app_state_box`.

## 8. MiniPlayer + Background – `gokadzev/musify` & `ryanheise/just_audio`

**File đã đọc:** `musify/lib/screens/bottom_navigation_page.dart`; `just_audio/just_audio/lib/just_audio.dart` (dòng 355–405); `just_audio_background/example/{main.dart, AndroidManifest.xml, Info.plist}`.

**Pattern quan sát:**
- **Musify Shell:** `Scaffold(body: Stack[ MediaQuery(padding.bottom + miniPlayerHeight, child: StatefulNavigationShell), MiniPlayer ], bottomNavigationBar: NavigationBar)` → MiniPlayer nổi trên nav bar và **nội dung tự chừa chỗ** nhờ ghi đè `MediaQuery.padding`. Bấm lại tab đang chọn → `goBranch(i, initialLocation: true)` về đầu tab.
- **just_audio xử lý gián đoạn sẵn:** `becomingNoisyEventStream → pause()` (rút tai nghe); `interruptionEventStream` (cuộc gọi) → pause, tự phát lại khi kết thúc nếu là `pause` type; `duck` → giảm âm lượng.
- **Cấu hình nền:** quyền `WAKE_LOCK`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`; `activity = com.ryanheise.audioservice.AudioServiceActivity`; `service AudioService foregroundServiceType="mediaPlayback"`; `receiver MediaButtonReceiver`; iOS `UIBackgroundModes = audio`. Mỗi `AudioSource` gắn `tag: MediaItem(...)` để hiện trên lock screen.

**Áp dụng:** Sao chép đúng cấu hình manifest (cấu hình không có bản quyền); Shell ArenaHub dùng kỹ thuật `MediaQuery padding` của Musify.

---

## 9. Bảng ánh xạ cuối cùng (thay thế bảng trong tài liệu gốc)

| Thành phần ArenaHub | Repo nguồn | Pattern áp dụng |
| :--- | :--- | :--- |
| DI & xử lý lỗi | ResoCoder + FootballMojo | `GetIt.instance`, `Either<Failure,T>`, `Exception→Failure` |
| Offline cache | news_app (+ cải tiến) | Hive box theo cacheKey, RAM TTL, fallback khi lỗi bất kỳ |
| Shell + MiniPlayer | musify | `StatefulNavigationShell` + `Stack` + `MediaQuery.padding` |
| Audio toàn cục | tsacdop + just_audio | `ChangeNotifier` singleton, SleepTimer, `AudioSession.speech()` |
| Mini-video | FluxTube | Singleton controller + overlay toàn cục + `GlobalKey` |
| YouTube | youtube_player_flutter v10 | `fromVideoId`, `toggleFullScreen`, `close()` |
| Match UI | FootballMojo | `ScoreCard` 3 vùng, chấm LIVE nhấp nháy |
| News UI | readky | Featured banner, news tile, bookmarks page |
