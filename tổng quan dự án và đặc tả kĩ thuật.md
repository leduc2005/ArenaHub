# TỔNG QUAN DỰ ÁN ARENAHUB & ĐẶC TẢ KỸ THUẬT (PROJECT SPECS)

## 1. Mục tiêu Sản phẩm (Product Vision)
**ArenaHub** là siêu ứng dụng giải trí Thể thao (Bóng đá châu Âu) và Esports (League of Legends) tích hợp 4 trải nghiệm giải trí cốt lõi vào một nền tảng duy nhất:
1. **News & Reader Mode (Giống News App):** Đọc tin tức thể thao/Esports, chế độ đọc tập trung tự động điều chỉnh màu nền theo ánh sáng môi trường (*Auto Eye-Care*), lưu bài đọc ngoại tuyến (*Offline Bookmark*).
2. **Video Highlights & Shorts (Giống YouTube):** Xem video bàn thắng bóng đá và highlight ván đấu Esports, hỗ trợ thu nhỏ video (*Floating In-App Mini-video/PiP*) và tự động phóng to toàn màn hình khi xoay ngang máy, lắc máy mở video ngẫu nhiên.
3. **Tactical Podcasts & Audio Briefing (Giống Spotify):** Nghe podcast bình luận chiến thuật và điểm tin âm thanh với thanh Mini-Player toàn cục cố định trên thanh điều hướng, phát nhạc dưới nền khi tắt màn hình (*Background Playback*) và tự động nhớ vị trí đang nghe dở.
4. **Live Match Center:** Theo dõi lịch thi đấu, bảng xếp hạng, cập nhật tỷ số trực tiếp thời gian thực (*Realtime Live Score* qua WebSocket), lắc thiết bị (*Shake to Refresh*) để làm mới tỷ số kèm phản hồi rung và tham gia phòng bình luận trận đấu trực tiếp.

---

## 2. Các Yêu cầu Kỹ thuật Bắt buộc (Core Engineering Requirements)
Hệ thống phải thỏa mãn đầy đủ 6 trụ cột kỹ thuật sau:
1. **Kiến trúc Đa tầng & Đa Module (Modular Clean Architecture):** Phân tách rõ 3 tầng độc lập `presentation`, `domain`, `data` cho từng module tính năng (`auth_profile`, `news`, `highlights`, `podcasts`, `match_center`). Tầng `domain` hoàn toàn độc lập với Flutter framework và thư viện ngoài.
2. **Thiết kế UI/UX Chuẩn Mực:**
   - **Dark Theme (Mặc định):** Nền `#0F172A` (Slate Dark), Card Surface `#1E293B`, Nổi `#334155`, Chữ chính `#F8FAFC`, Chữ phụ `#94A3B8`, Accent LIVE/Bóng đá `#10B981` (Emerald), Accent Esports `#6366F1` (nền) / `#818CF8` (chữ - đạt chuẩn tương phản WCAG AA).
   - **Light Theme:** Nền `#F8FAFC`, Card Surface `#FFFFFF`, Chữ chính `#0F172A`, Accent `#059669`.
   - Hiệu ứng tải dữ liệu Shimmer Skeleton theo khung xương nội dung, chuyển cảnh mượt mà (Hero Animations) và thanh `PersistentMiniPlayerBar` xuyên suốt ứng dụng mà không che khuất nội dung.
3. **Web Services & Realtime Backend:** Có Backend riêng đóng vai trò API Gateway gom dữ liệu từ các nguồn công cộng, cung cấp RESTful API, đồng bộ tỷ số/bình luận qua WebSocket (`Socket.io`) với xác thực JWT tại handshake và tích hợp sẵn **Live Match Simulator** để mô phỏng diễn biến tỷ số/thời gian cho trận đấu LIVE phục vụ kiểm thử và thuyết trình bảo vệ.
4. **Quản lý Vòng đời (Lifecycle) & Trạng thái (State Management):**
   - Phát âm thanh Podcast dưới nền (`Background Playback`) qua Android Foreground Service (`just_audio_background`) khi ứng dụng chuyển sang trạng thái `paused` hoặc tắt màn hình.
   - Quản lý gián đoạn qua `audio_session`: tự động tạm dừng khi có cuộc gọi đến (`interruptionEventStream`) hoặc rút tai nghe (`becomingNoisyEventStream`).
   - Chính sách Audio Focus nội bộ: khi phát video highlight, tự động tạm dừng podcast và ngược lại.
   - Tự động lưu tiến trình đang nghe/xem (`positionInSeconds`) vào cơ sở dữ liệu cục bộ mỗi $5\text{ giây}$, lưu ngay khi app chuyển trạng thái `inactive` và khôi phục khi mở lại ứng dụng.
5. **Hoạt động Ngoại tuyến (Offline-First Capability):** Sử dụng cơ sở dữ liệu cục bộ (`Hive`) theo chiến lược **Cache-then-Network (Stale-While-Revalidate)**: hiển thị tức thì dữ liệu đệm từ Hive (tin tức, bookmark, lịch thi đấu), tải ngầm từ API để cập nhật đè cache; tự động fallback giữ dữ liệu cache khi mất mạng hoặc khi server gặp lỗi/timeout.
6. **Tích hợp Cảm biến Thiết bị Di động (Mobile Sensors Integration):**
   - **Cảm biến ánh sáng (`Light Sensor`):** Bộ lọc trung bình trượt 5 mẫu kết hợp ngưỡng trễ Hysteresis: khi ánh sáng $< 30\text{ lux}$ ổn định $2\text{ giây}$, tự động chuyển màn hình đọc báo (`Reader View`) sang chế độ tối dịu mắt (*Dark Sepia Mode* `#1C1917` / `#D6C7A1`) kèm Toast thông báo; khi ánh sáng $> 50\text{ lux}$ tự động chuyển về chế độ thường. Thiết bị không có cảm biến (như iOS) sẽ có cơ chế suy giảm mềm (*graceful degradation*), cho phép chọn theme thủ công.
   - **Cảm biến gia tốc (`Accelerometer`):** Lắc thiết bị (*Shake Gesture*, gia tốc tổng hợp $a = \sqrt{x^2+y^2+z^2} > 15\text{ m/s}^2$, chống lặp debounce $1.5\text{ giây}$) tại màn hình *Match Center* để làm mới tỷ số trực tiếp kèm phản hồi rung (`HapticFeedback`), hoặc tại màn hình *Highlights* để mở ngẫu nhiên 1 video nổi bật.
   - **Cảm biến định hướng qua trọng lực (`Accelerometer Orientation`):** Đo vector trọng lực từ Accelerometer (`|x| > |y|` và $|x| > 7\text{ m/s}^2$ ổn định $300\text{ ms}$) để tự động chuyển trình phát Video Highlight sang chế độ toàn màn hình ngang (Fullscreen Landscape) kể cả khi hệ thống đang khóa xoay.

---

## 3. Bộ Công nghệ Cố định (Tech Stack)

### 3.1. Mobile Frontend (Flutter & Dart)
- **State Management:** `provider` (`ChangeNotifier`, `MultiProvider`, `Consumer`)
- **Dependency Injection:** `get_it` (Service Locator toàn cục quản lý singleton và factory)
- **Routing:** `go_router` (Sử dụng `StatefulShellRoute.indexedStack` để giữ trạng thái 4 tab chính và chồng lớp `PersistentMiniPlayerBar` phía trên)
- **Networking & Realtime:** `dio`, `socket_io_client`, `connectivity_plus`, `dartz` (`Either<Failure, T>`)
- **Local Storage (Offline DB):** `hive`, `hive_flutter`
- **Media Playback:**
  - Video: `youtube_player_flutter` (v10+, sử dụng API `YoutubePlayerController.fromVideoId()`, `controller.close()`, `controller.toggleFullScreen()`)
  - Audio: `just_audio`, `just_audio_background`, `audio_session`
- **Device Sensors:** `sensors_plus`, `light_sensor`
- **UI Helpers:** `cached_network_image`, `shimmer`, `flutter_html`

### 3.2. Backend Server & Database
- **Runtime & Framework:** Node.js + Express.js
- **Database:** MongoDB (Mongoose ODM)
- **Realtime Engine:** `socket.io` (Quản lý phòng `match:<id>`, xác thực JWT handshake, rate limit 1 tin/2s)
- **Authentication:** JWT (`jsonwebtoken`) + `bcryptjs`
- **Data Aggregator & Simulator:**
  - `node-cron`, `axios`, `rss-parser` (Tự động lấy dữ liệu định kỳ từ ScoreBat API, Football-Data API, YouTube Data API, iTunes Podcast API và RSS Feeds thể thao/Esports).
  - `match_simulator.service.js` (Mô phỏng tự động cập nhật phút và tỷ số cho trận đấu LIVE phục vụ kiểm thử và demo).

---

## 4. Cấu trúc Thư mục Dự án (Project Directory Structure)

```text
arenahub_project/
├── backend/                          # Node.js + Express + MongoDB + Socket.io
│   ├── src/
│   │   ├── config/                   # Cấu hình DB, biến môi trường
│   │   ├── models/                   # User, Article, VideoHighlight, PodcastEpisode, Match, Comment
│   │   ├── controllers/              # Xử lý logic cho RESTful API
│   │   ├── routes/                   # Định tuyến /api/v1/... (auth, news, videos, podcasts, matches, users)
│   │   ├── services/                 # Aggregator cronjob, Match simulator & chuẩn hóa JSON
│   │   ├── sockets/                  # Quản lý phòng Live Match & Realtime Chat
│   │   └── server.js                 # Điểm khởi chạy Express & Socket.io
│   └── package.json
│
└── mobile_app/                       # Flutter Clean Architecture
    ├── lib/
    │   ├── core/
    │   │   ├── constants/            # API URLs, App Colors, Typography
    │   │   ├── error/                # Failures & Exceptions
    │   │   ├── lifecycle/            # AppLifecycleObserver (Quản lý Foreground/Background)
    │   │   ├── network/              # Dio Client, Auth Interceptor, NetworkInfo
    │   │   ├── router/               # Cấu hình GoRouter & ShellRoute
    │   │   ├── sensors/              # SensorManagerService (Light, Shake, Orientation)
    │   │   └── storage/              # HiveInitializer & Local Cache Boxes
    │   ├── shared_player/            # Global Media Layer
    │   │   ├── providers/            # GlobalAudioProvider & MiniVideoProvider
    │   │   └── widgets/              # PersistentMiniPlayerBar & FloatingPiPVideo
    │   ├── features/
    │   │   ├── auth_profile/         # data/, domain/, presentation/
    │   │   ├── news/                 # data/, domain/, presentation/
    │   │   ├── highlights/           # data/, domain/, presentation/
    │   │   ├── podcasts/             # data/, domain/, presentation/
    │   │   └── match_center/         # data/, domain/, presentation/
    │   ├── injection_container.dart  # Đăng ký GetIt
    │   └── main.dart                 # Khởi tạo Hive, AudioBackground, MultiProvider
    └── pubspec.yaml
```

---

## 5. Thiết kế Cơ sở Dữ liệu & Hợp đồng API (Database & API Contracts)

### 5.1. Cấu trúc JSON Chuẩn của các Thực thể Chính (Data Models)

#### 1. `User` (Người dùng & Tùy chọn Cá nhân hóa)
```json
{
  "id": "usr_001",
  "email": "user@arenahub.com",
  "displayName": "Minh Đức",
  "avatarUrl": "https://example.com/avatars/user1.png",
  "favoriteSports": ["Football", "Esports"],
  "favoriteTeams": ["Real Madrid", "T1"],
  "createdAt": "2026-10-27T08:00:00Z"
}
```

#### 2. `Article` (Tin tức Thể thao & Esports)
```json
{
  "id": "art_001",
  "sourceId": "rss_t1_worlds_2026",
  "title": "T1 tiến vào Chung kết thế giới sau ván 5 nghẹt thở",
  "summary": "Faker tiếp tục tỏa sáng với con bài tủ giúp T1 giành chiến thắng 3-2.",
  "contentHtml": "<p>Nội dung chi tiết bài báo định dạng HTML...</p>",
  "thumbnailUrl": "https://example.com/images/t1-win.jpg",
  "category": "Esports",
  "tags": ["LoL", "T1", "Worlds"],
  "sourceName": "ArenaHub Editorial",
  "publishedAt": "2026-10-27T08:30:00Z",
  "readingTimeMinutes": 4
}
```

#### 3. `VideoHighlight` (Video Bàn thắng & Highlight Ván đấu)
```json
{
  "id": "vid_001",
  "title": "Highlights: Real Madrid vs Barcelona | Siêu kinh điển rực lửa",
  "youtubeVideoId": "dQw4w9WgXcQ",
  "thumbnailUrl": "https://img.youtube.com/vi/dQw4w9WgXcQ/maxresdefault.jpg",
  "durationSeconds": 620,
  "category": "Football",
  "isShort": false,
  "matchId": "mat_101",
  "publishedAt": "2026-10-27T06:00:00Z"
}
```

#### 4. `PodcastEpisode` (Tập Podcast & Điểm tin Âm thanh)
```json
{
  "id": "pod_001",
  "title": "Bản tin Sáng: Phân tích chiến thuật Pressing hiện đại & LCK Mùa Xuân",
  "podcastChannel": "ArenaHub Tactical Talk",
  "description": "Điểm lại các diễn biến chiến thuật đáng chú ý nhất tuần qua.",
  "audioUrl": "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3",
  "coverImageUrl": "https://example.com/images/podcast-cover.jpg",
  "durationSeconds": 1450,
  "category": "Football",
  "publishedAt": "2026-10-27T05:00:00Z"
}
```

#### 5. `Match` (Trận đấu & Tỷ số Trực tiếp)
```json
{
  "id": "mat_101",
  "sportType": "Football",
  "tournamentName": "UEFA Champions League",
  "status": "LIVE",
  "minuteOrGame": "78'",
  "startTime": "2026-10-27T14:00:00Z",
  "homeTeam": {
    "name": "Real Madrid",
    "logoUrl": "https://example.com/logos/rm.png",
    "score": 2
  },
  "awayTeam": {
    "name": "AC Milan",
    "logoUrl": "https://example.com/logos/milan.png",
    "score": 1
  },
  "stats": {
    "possession": [56, 44],
    "shotsOnTarget": [7, 4],
    "corners": [5, 3]
  },
  "highlightVideoId": "vid_001"
}
```

#### 6. `Comment` (Bình luận Trực tiếp theo Trận đấu)
```json
{
  "id": "cmt_001",
  "matchId": "mat_101",
  "userId": "usr_001",
  "userName": "Minh Đức",
  "content": "Vinicius xử lý quả bóng đẳng cấp thực sự!",
  "createdAt": "2026-10-27T14:35:10Z"
}
```

#### 7. `PlaybackAndSensorState` (Lưu trong Hive Local Box `app_state_box`)
```json
{
  "lastPodcastEpisodeId": "pod_001",
  "lastAudioPositionSeconds": 342,
  "lastVideoId": "vid_001",
  "lastVideoPositionSeconds": 120,
  "autoLightSensorReaderMode": true,
  "shakeToRefreshEnabled": true,
  "autoRotateVideoEnabled": true,
  "appThemeMode": "dark"
}
```

---

### 5.2. Danh sách RESTful API Endpoints & Socket Events

#### RESTful API Endpoints:
- **Authentication & User Profile:**
  - `POST /api/v1/auth/register` (Tạo tài khoản)
  - `POST /api/v1/auth/login` (Đăng nhập, trả về JWT)
  - `GET /api/v1/users/me` (Lấy thông tin cá nhân)
  - `PUT /api/v1/users/me/preferences` (Cập nhật đội/bộ môn yêu thích)
- **News Module:**
  - `GET /api/v1/news?category=All|Football|Esports&page=1&limit=10&search=`
  - `GET /api/v1/news/:id`
- **Highlights Module:**
  - `GET /api/v1/videos?category=All|Football|Esports&isShort=false`
  - `GET /api/v1/videos/:id`
- **Podcasts Module:**
  - `GET /api/v1/podcasts?category=All|Football|Esports`
  - `GET /api/v1/podcasts/:id`
- **Match Center Module:**
  - `GET /api/v1/matches?sportType=All|Football|Esports&status=LIVE|UPCOMING|FINISHED&date=`
  - `GET /api/v1/matches/:id`
  - `GET /api/v1/matches/:id/standings`
  - `GET /api/v1/matches/:id/comments?after=&limit=30`
  - `POST /api/v1/matches/:id/comments` (Gửi bình luận có xác thực JWT)

#### WebSocket Events (`Socket.io`):
- **Handshake Connection:** Gửi `auth: { token: "<JWT>" }`. Server xác thực và gắn danh tính người dùng vào socket instance.
- **Client gửi lên:**
  - `join_match_room`: `{ matchId: "mat_101" }` (Tham gia phòng xem trực tiếp)
  - `leave_match_room`: `{ matchId: "mat_101" }` (Rời phòng khi thoát màn hình)
  - `send_match_comment`: `{ matchId: "mat_101", content: "..." }` (Server tự lấy `userName` từ JWT, áp dụng rate-limit 1 tin/2s/user)
- **Server phát xuống:**
  - `match_score_updated`: Phát cho phòng `{ matchId, homeScore, awayScore, minuteOrGame, stats }`
  - `match_status_changed`: Phát khi trạng thái đổi (UPCOMING $\rightarrow$ LIVE $\rightarrow$ FINISHED)
  - `new_match_comment`: Phát bình luận mới cho toàn phòng `{ id, matchId, userName, content, createdAt }`
  - `viewer_count`: Phát số lượng người đang theo dõi trực tiếp trong phòng `{ matchId, count }`