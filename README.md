# ArenaHub – Ứng dụng Tin tức, Video Highlight, Lịch đấu, Tỷ số & Live Match Thể thao / Esports

> **Slogan:** *"Nhịp đập Thể thao & Esports – Tin nóng, Video Highlight, Tỷ số trực tiếp & Thảo luận trong một chạm"*

**ArenaHub** là ứng dụng di động tổng hợp tin tức chuyên sâu, bình luận bài báo, video highlight, lịch thi đấu, kết quả tỷ số và tường thuật trận đấu trực tiếp dành cho người hâm mộ **Bóng đá châu Âu** và **Thể thao điện tử (League of Legends Esports)**.

---

## 🚀 Các Chức năng Chính của Ứng dụng

1. **Đọc Tin tức Thể thao & Esports (News & Reader View):**
   - Bảng tin tiêu điểm (Hero Carousel), lọc bài viết theo chuyên mục (*Tất cả / Bóng đá / Esports*) và tìm kiếm bài báo theo từ khóa.
   - Chế độ đọc bài báo **Reader View** tối giản, hỗ trợ tùy chỉnh cỡ chữ (`A-`/`A+`), chuyển đổi màu nền đọc (*Sáng / Sepia / Tối*) và lưu bài viết yêu thích (**Bookmarks** đọc được cả khi Offline).
2. **Bình luận trong Bài báo (Article Comments):**
   - Xem danh sách bình luận thảo luận của độc giả ngay bên dưới nội dung mỗi bài viết.
   - Gửi bình luận mới dưới bài báo (yêu cầu đăng nhập JWT; hỗ trợ chế độ Khách *Guest Mode* đọc toàn bộ tin tức và bình luận).
3. **Lịch thi đấu & Kết quả Tỷ số (Match Schedule & Score Results):**
   - Tra cứu lịch thi đấu bóng đá và kết quả theo ngày (*Hôm qua / Hôm nay / Ngày mai*), lọc theo trạng thái và giải đấu.
   - Phân tách rõ 3 trạng thái: **Lịch sắp đá (`UPCOMING`)**, **Kết quả tỷ số (`FINISHED`)** và **Đang diễn ra (`LIVE`)**.
4. **Diễn biến trực tiếp từ trận đấu thật:**
   - Backend lưu tỷ số và sự kiện nhận được từ nhà cung cấp rồi gửi bản cập nhật qua Socket.IO. Màn trận hiển thị bàn thắng, thời điểm kết thúc và các sự kiện chi tiết mà nguồn hỗ trợ.
5. **Highlights YouTube và bình luận trận đấu:**
   - Xem video từ các kênh Premier League, Sky Sports Premier League, LALIGA và Sky Sport Bundesliga. Có bộ lọc theo giải và nút mở video gốc trên YouTube.
   - Khách đọc bình luận theo từng trận. Người đã đăng nhập có thể gửi trong giờ thi đấu. Bình luận được lưu vào PostgreSQL và đẩy qua Socket.IO cho người cùng mở trận.

---

## Chạy ArenaHub

Khởi động API và PostgreSQL 17 từ thư mục gốc. API tự chạy schema SQL và nạp các bài viết mẫu khi bật chế độ demo.

```powershell
docker compose up --build -d --wait
Invoke-RestMethod http://localhost:3000/api/v1/health
```

PostgreSQL lưu dữ liệu trong volume `arena_pg_data`. Để chạy lại app sau khi dừng, dùng `docker compose up -d --wait`. API mặc định lắng nghe trên máy này ở cổng 3000. Trong pgAdmin, kết nối tới `127.0.0.1:5433`, database `arenahub`, user `arena` và mật khẩu `POSTGRES_PASSWORD` đã dùng khi khởi tạo volume. Giá trị mặc định cho môi trường local là `arenahub-local-dev`.

Chạy app bằng Flutter 3.50 trở lên. Để xem bản web tại [localhost:18080](http://127.0.0.1:18080), build Flutter rồi chạy dịch vụ xem trước. Dịch vụ này chuyển tiếp REST và Socket.IO đến API Docker.

```powershell
Push-Location mobile_app
flutter pub get
flutter build web --pwa-strategy=none --dart-define=API_BASE_URL=same-origin
Pop-Location
docker compose --profile preview up -d web-preview
```

Để chạy trên Android Emulator, dùng `flutter run -d <android-device-id>` từ `mobile_app`. Máy giả lập mặc định kết nối qua `10.0.2.2:3000`. Để thử trên điện thoại qua USB, bật USB debugging, chạy `adb reverse tcp:3000 tcp:3000`, rồi chạy `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000`. Bản debug hỗ trợ HTTP nội bộ. Khi dùng máy chủ HTTPS, truyền URL của máy chủ qua cùng tham số.

### Dữ liệu và API

Mục **Tin tức** cập nhật mỗi 15 phút từ [RSS Báo điện tử VTV](https://vtv.vn/rss.htm) và [RSS Báo Thanh Niên](https://thanhnien.vn/rss.html). Esports lấy chuyên mục **Thể thao điện tử** của VTV và các tin thi đấu nhận diện được từ chuyên mục **Game** của Thanh Niên. Chuyên mục Bóng đá lấy hai feed **Bóng đá Việt Nam**. ArenaHub hiển thị tiêu đề, đoạn giới thiệu từ RSS, tên báo và liên kết bài gốc. Đặt `VN_NEWS_ENABLED=false` để dừng đồng bộ các nguồn mặc định. Các feed cấu hình thêm bằng `FOOTBALL_RSS_URL` và `ESPORTS_RSS_URL` vẫn hoạt động.

Mục **Trận đấu** hiện lịch, tỷ số và bàn thắng Premier League, Bundesliga do [OpenLigaDB](https://api.openligadb.de/index.html) cung cấp mà không cần khóa. Dữ liệu cộng đồng có thể trễ. Nhãn **Theo giờ dự kiến** chỉ cho biết cửa sổ thi đấu ước tính. Tỷ số và sự kiện dựa trên dữ liệu nguồn. Nguồn [OpenLigaDB · ODbL 1.0](https://www.openligadb.de/en/license) được ghi trên màn hình.

Sao chép `.env.example` thành `.env` để bật thêm nguồn. `FOOTBALL_DATA_TOKEN` bật [Football-Data v4](https://docs.football-data.org/general/v4/match.html), đồng bộ mỗi phút cho các giải thuộc gói tài khoản, gồm LaLiga nếu được cấp quyền. API yêu cầu nguồn trả các chi tiết bàn thắng, thẻ phạt và thay người. Dữ liệu nào xuất hiện phụ thuộc vào quyền của gói. [Gói miễn phí có tỷ số trễ](https://www.football-data.org/pricing). Khi Football-Data đã trả trận của một giải theo ngày, danh sách ưu tiên nguồn đó. Đặt `OPENLIGA_ENABLED=false` để ngừng truy vấn OpenLigaDB. `FOOTBALL_RSS_URL` và `ESPORTS_RSS_URL` bật đồng bộ tiêu đề, tóm tắt và liên kết nguồn.

**Highlights** đồng bộ từ [feed YouTube](https://developers.google.com/youtube/data/guides/push_notifications) của các kênh đã cấu hình khoảng mỗi năm phút. Video phát qua trình phát YouTube. Nút **Mở trên YouTube** dùng video gốc nếu kênh giới hạn nhúng.

Mở **Trận đấu → Hôm nay → Đang diễn ra → Diễn biến trực tiếp** để theo dõi một trận. Chọn **Kết quả** để đọc các sự kiện đã lưu của trận kết thúc. Nếu nguồn chỉ báo tỷ số thay đổi, dòng **Cập nhật tỷ số** dùng thời điểm hệ thống nhận được cập nhật. Vào **Bình luận** để thảo luận sau khi đăng nhập. Đặt `DEMO_MODE=false` để ẩn bài viết mẫu và cấu hình `JWT_SECRET` tối thiểu 32 ký tự. Dùng mật khẩu PostgreSQL riêng cho môi trường triển khai. Đặt mật khẩu trước lần khởi tạo volume đầu tiên.

| Luồng | Endpoint dưới `/api/v1` |
| --- | --- |
| Tài khoản | `POST /auth/register`, `POST /auth/login`, `GET /users/me`, `PUT /users/me/preferences` |
| Tin và bình luận | `GET /news?category=&search=&teams=&page=`, `GET /news/:id`, `GET/POST /news/:id/comments` |
| Highlights | `GET /highlights?category=&league=&page=`, `GET /highlights/:videoId` |
| Lịch, tỷ số & Simulator | `GET /matches?date=YYYY-MM-DD&sportType=&status=&league=`, `GET /matches/:id`, `POST /matches/:id/simulate-event` (`DEMO_MODE=true`) |
| Bình luận trận | `GET/POST /matches/:id/comments` |

REST dùng ngày theo UTC+7. Socket.IO dùng `join_match_room` với `{matchId}`, `match_live_updated` cho trạng thái trận và `match_comment_added` cho bình luận trong phòng. [Tài liệu Socket.IO rooms](https://socket.io/docs/v4/rooms/).

Sau khi khởi động Compose ở chế độ demo và có lịch trận đồng bộ, chạy `node backend/scripts/smoke.mjs` từ thư mục gốc để kiểm tra REST và WebSocket. Lệnh này tạo một tài khoản và một bình luận thử dưới bài viết mẫu. Chạy `node --test backend/scripts/match-events.test.mjs` để kiểm tra cách lưu và chống trùng các cập nhật tỷ số.

### Theo dõi và thông báo

Ứng dụng lưu đội/giải đang theo dõi và các lựa chọn thông báo ngay trên máy. Nhắc trước trận 15 hoặc 30 phút dùng lịch thông báo Android; chạm vào thông báo mở thẳng trang trận đấu. Backend hỗ trợ Firebase Cloud Messaging cho lúc bắt đầu, bàn thắng, kết thúc, highlight và tin nóng, có chống gửi trùng theo trạng thái/tỷ số.

Để bật push trên bản triển khai:

1. Tạo Android app `com.arenahub.arenahub` trong Firebase, tải `google-services.json` vào `mobile_app/android/app/` (không commit file này).
2. Tạo service account Firebase Admin và đặt toàn bộ JSON vào secret `FIREBASE_SERVICE_ACCOUNT_JSON` của backend.
3. Build lại APK và khởi động lại backend. Nếu chưa có hai cấu hình trên, app và backend vẫn chạy; chỉ push khi app đóng bị tắt, còn nhắc trước trận trên máy vẫn hoạt động.

## 🛠️ Công nghệ Sử dụng (Tech Stack)

- **Mobile App (Flutter):** Modular Clean Architecture 3 tầng (`presentation`, `domain`, `data`) cho 4 module (`auth_profile`, `news`, `highlights`, `match_center`), `provider` (`ChangeNotifier`), `get_it`, `go_router` (`StatefulShellRoute.indexedStack` 4 Tab: *Tin tức – Highlights – Trận đấu – Cá nhân*), `dartz` (`Either<Failure, T>`), `dio`, `socket_io_client`, `youtube_player` v4 (Android/iOS/Web), `hive` (5 Box đệm & Bookmarks Offline), `cached_network_image`, `shimmer`, `flutter_secure_storage`.
- **Backend (Node.js):** Express 5, PostgreSQL 17 (`pg`), Socket.IO (phòng `match:<id>`, `LiveMatchSimulator` + `POST /api/v1/matches/:id/simulate-event` khi `DEMO_MODE=true`), đồng bộ RSS tin tức VTV/Thanh Niên, YouTube RSS Highlights (Bóng đá + Esports LoL), OpenLigaDB / Football-Data v4 và xác thực JWT + `bcryptjs`.

---

## 📚 Danh mục Tài liệu Dự án (`New docs/`)

- [1. Tài liệu Đặc tả Dự án & GitHub Wiki (Assignment 1)](New%20docs/Wiki_BTL1_Project_Documentation.md): Tổng quan dự án (Project Overview), Nghiên cứu thị trường 5 đối thủ (Market Research), Yêu cầu Chức năng (FR) & Phi chức năng (NFR), Danh sách User Stories, Tính năng MVP & Ma trận Impact-Effort, 4 Sơ đồ User Flow, Kiến trúc hệ thống và Tech Stack.
- [2. Phân tích Repository Mẫu](New%20docs/Ph%C3%A2n%20t%C3%ADch%20Repo%20M%E1%BA%ABu.md): Báo cáo đối chiếu mã nguồn từ 5 repository tham khảo cho Clean Architecture, Lịch & Tỷ số, Lưu đệm Hive, Giao diện đọc báo và Trình phát Video Highlight (`youtube_player_flutter` v10).
- [3. Thiết kế Kiến trúc Hệ thống ArenaHub](New%20docs/Thi%E1%BA%BFt%20k%E1%BA%BF%20Ki%E1%BA%BFn%20tr%C3%BAc%20H%E1%BB%87%20th%E1%BB%91ng%20ArenaHub.md): Sơ đồ kiến trúc tổng thể, Backend & Live Match Simulator, Flutter Clean Architecture 4 Tab, Sequence Diagrams, ER Diagram, Chiến lược xử lý lỗi/bảo mật/kiểm thử, Bảng quyết định kiến trúc (ADR) và Câu hỏi bảo vệ.
- [4. Thiết kế UI/UX và Luồng Người dùng](New%20docs/Thi%E1%BA%BFt%20k%E1%BA%BF%20UIUX%20v%C3%A0%20Lu%E1%BB%93ng%20Ng%C6%B0%E1%BB%9Di%20d%C3%B9ng.md): Hệ thống Design Tokens, Kiến trúc thông tin 4 Tab, Đặc tả chi tiết 7 nhóm màn hình Figma, Thư viện Component và Bảng nối Prototype.
