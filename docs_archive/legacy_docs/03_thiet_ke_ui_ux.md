# BƯỚC 1.3 – THIẾT KẾ UI/UX & LUỒNG NGƯỜI DÙNG ARENAHUB

> Tài liệu này là **"bản thiết kế bằng chữ"** làm chuẩn cho: (1) prompt AI sinh giao diện, (2) chỉnh sửa & nối prototype trên Figma, (3) lập trình Flutter ở Giai đoạn 2, (4) **giải thích lý do thiết kế khi thuyết trình**. Mỗi quyết định đều có mục **"Vì sao"**.

---

## 1. Nguyên tắc thiết kế (Design Principles)

| # | Nguyên tắc | Ý nghĩa | Thể hiện cụ thể |
| :-: | :--- | :--- | :--- |
| P1 | **Content-first, Dark-first** | Nội dung (ảnh trận đấu, video) là nhân vật chính; UI lùi về sau | Nền tối xanh than, card không viền đậm, ảnh tràn lề |
| P2 | **Glanceable** (nhìn lướt là hiểu) | Fan thể thao muốn biết tỷ số trong < 2 giây | Tỷ số cỡ chữ lớn nhất màn hình, badge LIVE màu nổi duy nhất |
| P3 | **Media không bị gián đoạn** | Nghe/xem liên tục khi khám phá app | MiniPlayer + Mini-video luôn hiện ở mọi tab |
| P4 | **Trạng thái minh bạch** | Người dùng luôn biết app đang làm gì | Shimmer khi tải, banner offline, chỉ báo cảm biến đang hoạt động |
| P5 | **Cảm biến có thể khám phá & kiểm soát** | Tính năng ẩn (lắc, xoay) phải được gợi ý và tắt được | Gợi ý "Lắc để làm mới", icon 👁 Auto Eye-Care, 3 công tắc ở Profile |

---

## 2. Design Tokens

> ⚠️ **Đang cân nhắc đổi bảng màu** – xem đề xuất tại [`06_de_xuat_bang_mau.md`](06_de_xuat_bang_mau.md). Khi chốt phương án, chỉ cần thay giá trị HEX trong mục 2.1/2.2; **tên token giữ nguyên** nên Figma Variables và `AppColors` trong Flutter không phải đổi tên.

### 2.1. Bảng màu – Dark Theme (mặc định)

| Token | HEX | Dùng cho | Vì sao |
| :--- | :--- | :--- | :--- |
| `bg/base` | `#0F172A` | Nền app | Xanh than (Slate 900) thay vì đen tuyệt đối `#000`: giảm hiện tượng "smearing" trên OLED khi cuộn, mắt ít mỏi hơn do giảm tương phản gắt |
| `bg/surface` | `#1E293B` | Card, bottom bar, sheet | Chênh độ sáng với nền đủ tạo chiều sâu **không cần đổ bóng** (bóng gần như vô hình trên nền tối) |
| `bg/elevated` | `#334155` | Chip chưa chọn, input, divider | Cấp độ nổi thứ 3 |
| `text/primary` | `#F8FAFC` | Tiêu đề, tỷ số | Tương phản ~17:1 với nền |
| `text/secondary` | `#94A3B8` | Meta: nguồn, thời gian | ~7:1 – vẫn đạt AA nhưng lùi về sau để tạo phân cấp |
| `accent/live` | `#10B981` | Badge LIVE, tỷ số đang diễn ra, nút Play, trạng thái chọn | Emerald = **sân cỏ, "online", tích cực**. Không dùng đỏ cho LIVE vì đỏ đã dành cho **lỗi** → tránh nhập nhằng ngữ nghĩa. Tương phản ~7:1 |
| `accent/esports` | `#6366F1` (nền) / `#818CF8` (chữ) | Mọi thứ thuộc Esports/LoL | Indigo/tím = màu "công nghệ, game". Phân biệt 2 thế giới bằng màu → nhận diện tức thì. `#6366F1` chỉ đạt 3.7:1 trên nền tối nên chữ dùng `#818CF8` (~5.8:1) |
| `accent/football` | `#10B981` | Tag Football | Dùng chung emerald với "sân cỏ" |
| `status/error` | `#F43F5E` | Lỗi, xóa | Đỏ hồng – tách khỏi xanh LIVE |
| `status/warning` | `#F59E0B` | Banner offline | Hổ phách = "chú ý nhưng không nguy hiểm" |

### 2.2. Bảng màu – Light Theme
| Token | HEX | Ghi chú |
| :--- | :--- | :--- |
| `bg/base` | `#F8FAFC` | |
| `bg/surface` | `#FFFFFF` | Card có bóng nhẹ `0 1 3 rgba(15,23,42,.08)` |
| `text/primary` | `#0F172A` | |
| `text/secondary` | `#475569` | |
| `accent/live` | `#059669` (nền) / `#047857` (chữ) | Emerald đậm hơn để đạt AA trên nền trắng |
| `accent/esports` | `#4F46E5` | ~6.3:1 trên trắng |

### 2.3. Bảng màu Reader View (đọc báo)
| Chế độ | Nền | Chữ | Kích hoạt |
| :--- | :--- | :--- | :--- |
| Light | `#FFFFFF` | `#1E293B` | Thủ công / > 50 lux |
| Sepia | `#F4ECD8` | `#5B4636` | Thủ công |
| **Dark Sepia** | `#1C1917` | `#D6C7A1` | **Tự động khi < 30 lux** |

**Vì sao Dark Sepia chứ không phải đen-trắng?** Trong phòng tối, chữ trắng tinh trên nền đen gây hiện tượng *halation* (chữ "nhòe sáng") với người loạn thị. Tông nâu ấm giảm ánh sáng xanh, tương phản vừa phải (~9:1) – phù hợp đọc dài.

### 2.4. Typography
| Vai trò | Font | Cỡ / Độ đậm | Vì sao |
| :--- | :--- | :--- | :--- |
| UI chung | **Be Vietnam Pro** | 12–28 / 400–700 | Thiết kế riêng cho **dấu tiếng Việt** (dấu không đè lên nhau như nhiều font Latin), hình học hiện đại, hợp thể thao |
| Tỷ số | Be Vietnam Pro, *tabular figures* | 32–40 / 800 | Chữ số đều độ rộng → tỷ số "1–0" đổi thành "2–0" **không làm xô lệch bố cục** |
| Nội dung bài báo | **Lora** (serif) | 17–20 / 400, line-height 1.6 | Serif dẫn mắt theo dòng khi đọc dài; hỗ trợ đầy đủ tiếng Việt. UI dùng sans, nội dung dùng serif → phân tách "giao diện" và "nội dung" |

**Thang chữ:** `display 28/700` · `title 20/700` · `subtitle 16/600` · `body 14/400` · `caption 12/500` · `score 36/800`.

### 2.5. Spacing, bo góc, chuyển động
- **Lưới 8pt:** khoảng cách 4 · 8 · 12 · 16 · 24 · 32. Lề màn hình 16. *Vì sao:* nhất quán, khớp mật độ điểm ảnh Android/iOS, dễ chia đôi.
- **Bo góc:** card 16, chip/nút 999 (viên thuốc), ảnh thumbnail 12, mini-player 16. *Vì sao:* góc tròn lớn = thân thiện, hiện đại (Material 3).
- **Chuyển động:** 200 ms (micro: nhấn, đổi chip) · 300 ms (mở sheet, mini-player mở rộng) · easing `easeOutCubic`. Hero animation cho ảnh bài báo/thumbnail video → giữ ngữ cảnh "vật thể này đang phóng to", người dùng không bị lạc.
- **Vùng chạm tối thiểu 48×48 dp** (chuẩn Material/WCAG). Icon có thể vẽ 24 dp, nút tròn hiển thị 36–40 dp, nhưng **khung bấm (hit area) phải 48×48** – trong Figma: bọc icon bằng frame 48×48 trong suốt và gắn prototype vào frame đó.
- **Safe area:** status bar 44–47 dp (trên), home indicator 34 dp (dưới). App bar bắt đầu từ y = 47; NavigationBar cao 80 dp (Material 3) đã gồm vùng home indicator.
- **Icon:** dùng một bộ duy nhất **Material Symbols Rounded** (có sẵn trong Flutter `Icons.*_rounded`). Không dùng emoji làm icon chức năng vì emoji hiển thị khác nhau giữa Android/iOS và không đổi màu theo theme.

---

## 3. Kiến trúc thông tin (Information Architecture)

```mermaid
flowchart TB
    SPLASH["00 Splash"] --> ONB["01 Onboarding"]
    ONB --> LOGIN["01b Login / 01c Register<br/>bottom sheet"]
    ONB --> HOME{{"Home Shell - 4 tab"}}
    LOGIN --> HOME
    HOME --> T1["Tab 1: Tin tức"]
    HOME --> T2["Tab 2: Highlights"]
    HOME --> T3["Tab 3: Podcast"]
    HOME --> T4["Tab 4: Trận đấu"]
    T1 --> S2["02 News Feed"] --> S3["03 Article Reader"]
    S2 --> S2S["02s Tìm kiếm"] --> S3
    T2 --> S4["04 Video Highlights + Shorts"]
    T3 --> S5a["05a Podcast Hub"] --> S5b["05b Full Player"]
    T4 --> S6["06 Match Center"] --> S7["07 Match Detail<br/>Thống kê · Video · BXH · Chat"]
    HOME -. "Avatar góc phải App Bar" .-> S8["08 Profile, Bookmarks, Sensors"]
    S7 -. "Tab Video của trận" .-> S4
    S7 -. "Khách bấm bình luận" .-> LOGIN
    S8 -. "Mở bookmark" .-> S3
    S8 -. "Khách bấm Đăng nhập" .-> LOGIN
```

**Vì sao 4 tab và Profile nằm ở avatar?**
- 4 tab = **4 trải nghiệm cốt lõi** trong tầm nhìn sản phẩm. Material khuyến nghị 3–5 tab; 4 tab chia đều chiều ngang, mỗi tab ~97 dp rộng – dễ chạm.
- Profile tần suất dùng thấp → đưa lên avatar góc phải (quy ước của YouTube, Spotify) để nhường chỗ cho nội dung.
- Mỗi tab giữ trạng thái độc lập (IndexedStack) – quay lại tab vẫn ở đúng vị trí cuộn.

---

## 4. Luồng người dùng chính (Core User Flows)

### Flow 1 – Khởi động & cá nhân hóa
```mermaid
flowchart LR
    A(["Mở app"]) --> B["Splash<br/>kiểm tra mạng<br/>đọc app_state_box"]
    B --> C{"Lần đầu?"}
    C -- "Có" --> D["Onboarding: chọn<br/>Bóng đá / Esports<br/>+ đội yêu thích"]
    D --> E{"Đăng nhập?"}
    E -- "Đăng nhập / Đăng ký" --> F["Home"]
    E -- "Tiếp tục với tư cách khách" --> F
    C -- "Không" --> G{"Có podcast<br/>nghe dở?"}
    G -- "Có" --> H["Home + MiniPlayer<br/>'Nghe tiếp từ 05:42'"]
    G -- "Không" --> F
```
**Vì sao cho phép "khách"?** Bắt đăng nhập ngay làm mất 20–40% người dùng mới. Chỉ yêu cầu đăng nhập khi thực sự cần danh tính: **gửi bình luận chat**.

### Flow 2 – Đọc báo & cảm biến ánh sáng
```mermaid
flowchart LR
    A["News Feed"] --> B["Chọn chip<br/>Tất cả / Bóng đá / Esports"]
    B --> C["Chạm bài báo<br/>Hero animation"]
    C --> D["Reader View"]
    D --> E{"Ánh sáng < 30 lux<br/>ổn định 2s?"}
    E -- "Có" --> F["Chuyển Dark Sepia<br/>+ Toast 'Đã bật chế độ dịu mắt'"]
    E -- "Không" --> G["Giữ theme hiện tại"]
    D --> H["Bấm Bookmark"] --> I["Lưu Hive<br/>đọc được khi offline"]
```

### Flow 3 – Xem video & xoay máy
```mermaid
flowchart LR
    A["Highlights"] --> B["Chạm video"]
    B --> C["Player mở rộng<br/>phía trên danh sách liên quan"]
    C --> D{"Xoay ngang?"}
    D -- "Có" --> E["Fullscreen landscape"]
    E -- "Xoay dọc" --> C
    C -- "Vuốt xuống / nút thu nhỏ" --> F["Floating mini-video<br/>góc phải dưới"]
    F --> G["Chuyển sang tab khác<br/>video vẫn phát"]
    F -- "Chạm" --> C
    A -- "Lắc máy" --> H["Mở 1 video ngẫu nhiên"]
```

### Flow 4 – Podcast & phát nền
```mermaid
flowchart LR
    A["Podcast Hub"] --> B["Bấm Play một tập"]
    B --> C["MiniPlayer xuất hiện<br/>trên thanh tab"]
    C --> D["Chạm MiniPlayer"] --> E["Full Player<br/>tốc độ, hẹn giờ"]
    C --> F["Tắt màn hình"] --> G["Vẫn phát + điều khiển<br/>trên lock screen"]
    C --> H["Mỗi 5s lưu vị trí vào Hive"]
```

### Flow 5 – Tỷ số trực tiếp & chat
```mermaid
flowchart LR
    A["Match Center"] --> B["Lọc: LIVE / Sắp diễn ra / Kết thúc"]
    A --> C["Lắc máy"] --> D["Refresh + rung nhẹ"]
    A --> E["Chạm trận"] --> F["Match Detail"]
    F --> G["Tab Thống kê"]
    F --> H["Tab Video"]
    F --> I["Tab Chat"]
    I --> J{"Đã đăng nhập?"}
    J -- "Chưa" --> K["Bottom sheet đăng nhập"]
    J -- "Rồi" --> L["Gửi bình luận realtime"]
```

---

## 5. Thư viện Component (tạo thành Figma Components)

| Component | Variants | Dùng ở màn |
| :--- | :--- | :--- |
| `AppBar/Main` | title · có avatar · có search | 02, 04, 05, 06 |
| `NavBar/Bottom` | active = news / video / podcast / match | Shell |
| `MiniPlayer` | playing / paused / loading | Shell (mọi tab) |
| `Chip/Category` | selected / unselected × football / esports / all | 02, 04, 06 |
| `Card/HeroNews` | default | 02 |
| `Tile/Article` | default · bookmarked · offline-cached | 02, 08 |
| `Card/Video` | landscape · short (9:16) | 04, 07 |
| `Card/Match` | LIVE · UPCOMING · FINISHED × football / esports | 06 |
| `Badge/Live` | pulse | 06, 07 |
| `Tile/PodcastEpisode` | default · playing · resumed (có thanh tiến trình) | 05 |
| `Banner/Offline` | default | 02, 06 |
| `Toast/Sensor` | eye-care · shake-refresh | 03, 06 |
| `Skeleton/*` | article · video · match | 02, 04, 06 |
| `Bubble/Chat` | mine / others | 07 |
| `Toggle/Setting` | on / off / unavailable | 08 |

**Vì sao làm Component + Variant?** Một chỗ sửa → cập nhật toàn bộ màn hình; ánh xạ 1-1 sang Widget Flutter ở Giai đoạn 2 (ví dụ `Card/Match` ↔ `MatchCard(status:, sportType:)`).

---

## 6. Đặc tả 8 màn hình

> Khung thiết kế: **iPhone 14/15 – 390 × 844** (tương đương Android 360–412 dp). Mỗi màn liệt kê bố cục **từ trên xuống**, trạng thái, tương tác, trường dữ liệu và lý do.

### 01 · Onboarding & Login
**Mục tiêu:** Cá nhân hóa trong < 30 giây, không ép đăng nhập.
**Bố cục:** (1) Logo ArenaHub + slogan "Bóng đá & Esports – Một chạm" trên nền gradient `#0F172A → #1E1B4B` · (2) Bước 1: 2 thẻ lớn chọn **Bóng đá** (emerald) / **Esports** (indigo), chọn được cả hai · (3) Bước 2: lưới logo đội (Real Madrid, Barcelona, Man City, Arsenal, T1, Gen.G, G2, Fnatic) – chạm để chọn, có viền accent · (4) Nút chính "Bắt đầu" + liên kết "Đăng nhập / Đăng ký" + "Tiếp tục với tư cách khách".
**Form đăng nhập (bottom sheet `01b`):** handle kéo · tiêu đề "Đăng nhập ArenaHub" · Email · Mật khẩu (icon hiện/ẩn) · nút chính "Đăng nhập" · liên kết "Chưa có tài khoản? Đăng ký". **`01c` Đăng ký:** Tên hiển thị, Email, Mật khẩu, Xác nhận mật khẩu, nút "Tạo tài khoản".
**Trạng thái:** nút "Bắt đầu" *disabled* khi chưa chọn bộ môn nào · đang gửi (nút loading) · lỗi sai mật khẩu (viền + text đỏ dưới ô, `ValidationFailure`).
**Dữ liệu:** `User.favoriteSports`, `User.favoriteTeams`.
**Vì sao:** Chọn bộ môn trước để toàn app lọc nội dung phù hợp ngay lần đầu (*first-run value*). Màu emerald/indigo xuất hiện ngay từ đây → "dạy" người dùng hệ màu của app.

### 02 · News Feed (Tab 1)
**Bố cục:** (1) App bar: "Tin tức" + icon tìm kiếm + avatar · (2) `Banner/Offline` (chỉ khi mất mạng) · (3) **Hero carousel** 3 tin nóng: ảnh 16:9 tràn lề, gradient đen dưới, tag category, tiêu đề 2 dòng, chấm phân trang · (4) Chip ngang: Tất cả / Bóng đá / Esports · (5) Danh sách `Tile/Article`: thumbnail 84×84 bo 12 bên trái; bên phải tag màu + tiêu đề 2 dòng + "4 phút đọc · 2 giờ trước" + icon bookmark · (6) MiniPlayer (nếu có) · (7) NavBar.
**Trạng thái:** Loading = skeleton shimmer (1 hero + 5 tile) · Rỗng = minh họa + "Chưa có tin" · Offline = banner hổ phách "Bạn đang offline – hiển thị tin đã lưu" · Lỗi = snackbar + nút thử lại.
**Tương tác:** kéo xuống làm mới; cuộn vô hạn (tải trang sau khi còn 3 bài); chạm → 03 với Hero animation ảnh.
**Dữ liệu:** `Article.{thumbnailUrl,title,category,sourceName,readingTimeMinutes,publishedAt}`.
**Vì sao:** Hero carousel = điểm vào cảm xúc (ảnh lớn); list dạng tile = mật độ thông tin cao để quét nhanh. Shimmer giữ đúng hình dạng nội dung → giảm thời gian chờ *cảm nhận* so với spinner. "4 phút đọc" giúp người dùng quyết định đọc ngay hay lưu.

### 02s · Tìm kiếm tin tức
**Bố cục:** (1) Ô tìm kiếm full-width có nút back + nút xóa ✕, bàn phím mở sẵn · (2) Khi chưa gõ: **Tìm kiếm gần đây** (chip có ✕) + **Chủ đề nổi bật** (T1, Real Madrid, Worlds 2026, UCL…) · (3) Khi gõ: danh sách `Tile/Article` kết quả, từ khóa được tô đậm · (4) Không có kết quả: minh họa + "Không tìm thấy bài viết cho ‘xyz’".
**Dữ liệu:** `GET /news?search=` (debounce 400 ms).
**Vì sao:** Spec API đã có tham số `search` và App bar đã có icon kính lúp → bắt buộc phải có màn đích, tránh "nút chết". Gợi ý chủ đề giảm công gõ tiếng Việt có dấu trên điện thoại.

### 03 · Article Reader
**Bố cục:** (1) App bar trong suốt: back, **chỉ báo "👁 Auto Eye-Care"** (sáng khi cảm biến hoạt động), bookmark, chia sẻ · (2) Ảnh bìa 16:9 (Hero) · (3) Tag + tiêu đề `Lora 24/700` + meta · (4) Nội dung HTML `Lora 18`, line-height 1.6, lề 20 · (5) **Thanh công cụ đọc** (nổi đáy, ẩn khi cuộn xuống): `A-` `A+`, 3 chấm màu Light/Sepia/Dark Sepia, công tắc "Tự động theo ánh sáng".
**Trạng thái:** Toast "Đã tự động bật chế độ dịu mắt theo ánh sáng phòng" khi chuyển; bài đọc từ cache có nhãn "Đã lưu ngoại tuyến".
**Vì sao:** Bỏ bottom nav + ẩn toolbar khi cuộn = **chế độ tập trung**. Chỉ báo Eye-Care minh bạch hóa cảm biến (P4, P5) – người dùng hiểu vì sao màu nền tự đổi, không nghĩ app lỗi. Độ rộng dòng ~60–70 ký tự là tối ưu cho đọc.

### 04 · Video Highlights (Tab 2)
**Bố cục:** (1) App bar "Highlights" + toggle phân đoạn **Video | Shorts** · (2) Chip Tất cả / Bóng đá / Esports · (3) Gợi ý "📳 Lắc máy để xem ngẫu nhiên" (chỉ hiện 3 lần đầu) · (4) Danh sách `Card/Video`: thumbnail 16:9 bo 16, badge thời lượng "10:20" góc dưới phải, tag, tiêu đề 2 dòng, "2 giờ trước".
**Trạng thái đang xem:** player 16:9 dính đầu màn hình, dưới là tiêu đề + nút "Thu nhỏ" + "Trận liên quan" (liên kết `matchId`) + danh sách video liên quan.
**Shorts:** PageView dọc full màn hình 9:16, tiêu đề overlay đáy.
**Floating mini-video:** khung 16:9 rộng 180 dp ở góc phải dưới (trên MiniPlayer), nút ✕ và play/pause, kéo thả được.
**Vì sao:** Bố cục *player trên – liên quan dưới* là mô hình tâm lý đã quen từ YouTube (giảm chi phí học). Gợi ý lắc chỉ hiện vài lần → khám phá được nhưng không gây phiền.

### 05a · Podcast Hub (Tab 3)
**Bố cục:** (1) App bar "Podcast" · (2) Thẻ **"Nghe tiếp"** lớn (nếu có tập dở): ảnh bìa, tên tập, thanh tiến trình, "Còn 18 phút" · (3) Hàng ngang **Kênh**: ảnh vuông bo 16 · (4) Danh sách `Tile/PodcastEpisode`: ảnh 64, tiêu đề, kênh, "24 phút · Hôm nay", nút Play tròn emerald; tập đang phát có sóng âm động.
### 05b · Full Player
**Bố cục:** (1) Nút thu nhỏ ⌄ · (2) Ảnh bìa vuông lớn (~300 dp) có bóng màu lấy từ ảnh · (3) Tiêu đề + kênh · (4) Thanh tua + thời gian hiện tại/tổng · (5) Hàng điều khiển: ⟲15s · ⏮ · ▶/⏸ (lớn 72 dp) · ⏭ · ⟳30s · (6) Hàng phụ: **tốc độ 1.0×** (chạm → 0.5/0.75/1/1.25/1.5/2.0), **hẹn giờ 🌙** (15/30/45/60 phút/hết tập), hàng đợi.
**Vì sao:** Nút tua 15s/30s thay vì chỉ next/prev vì nội dung podcast là lời nói (bỏ lỡ câu → tua lại ngắn). Nút Play lớn nhất ở trung tâm theo **định luật Fitts** (mục tiêu quan trọng → to và dễ chạm). "Nghe tiếp" đặt đầu trang vì hành vi phổ biến nhất là quay lại tập dở.
**Sheet phụ của 05b:** `05b-Speed` – bottom sheet 6 lựa chọn 0.5× · 0.75× · **1.0×** · 1.25× · 1.5× · 2.0× (radio, mục đang chọn có dấu ✓) · `05b-Sleep` – 15 / 30 / 45 / 60 phút / Hết tập này / Tắt hẹn giờ; khi đã hẹn, chip "🌙 Hẹn giờ" đổi thành "🌙 còn 28:41". Thêm **drag handle** ở mép trên 05b để vuốt xuống thu nhỏ.

### Persistent MiniPlayer (dùng chung)
Cao 64 dp, nằm ngay trên NavBar, nền `#1E293B`, bo 16, lề 8: ảnh bìa 48 · tiêu đề 1 dòng chạy chữ + kênh · nút ▶/⏸ · ✕ · **thanh tiến trình 2 dp emerald ở cạnh dưới**. Chạm → 05b (animation trượt lên). **Vì sao:** thumb zone, thấy ở mọi tab, không che nội dung (danh sách tự đệm 64 dp).

### 06 · Match Center (Tab 4)
**Bố cục:** (1) App bar "Trận đấu" + icon lịch · (2) Thanh **chọn ngày** ngang (Hôm qua · **Hôm nay** · Mai · …) · (3) Phân đoạn **LIVE (3)** | Sắp diễn ra | Kết thúc · (4) Chip giải: Tất cả · UCL · Premier League · LCK · Worlds · (5) Gợi ý nhỏ "📳 Lắc để cập nhật tỷ số" · (6) Danh sách `Card/Match` nhóm theo giải (header có logo giải).
**`Card/Match` (LIVE):** dòng trên "UEFA Champions League" + badge **● LIVE 78'** emerald nhấp nháy · thân: logo + tên đội nhà bên trái, **tỷ số "2 – 1" 36/800** ở giữa, đội khách bên phải · thanh mỏng possession 56/44 ở đáy. Esports: viền trái indigo, hiển thị "Game 3" thay phút.
**UPCOMING:** giờ "21:00" thay tỷ số, nút 🔔. **FINISHED:** "FT", đội thắng chữ đậm.
**Trạng thái:** shake → rung + vòng refresh trên đầu + toast "Đã cập nhật lúc 15:42"; tỷ số mới → số nháy emerald 600 ms; offline → banner + "Cập nhật lần cuối 15:30".
**Vì sao:** Tỷ số là thông tin quan trọng nhất (P2) → lớn nhất, ở giữa. Nhóm theo giải giống thói quen fan. Màu viền phân biệt Football/Esports ngay trong cùng danh sách.

### 07 · Match Detail & Realtime Chat
**Bố cục:** (1) **Header scoreboard** gradient (màu bóng đá / màu esports): giải, logo lớn 2 đội, tỷ số 40/800, phút + badge LIVE, "1.2K đang xem" · (2) TabBar: **Thống kê | Video | BXH | Chat** · (3a) Thống kê: thanh so sánh đôi (Kiểm soát bóng 56%–44%, Sút trúng đích 7–4, Phạt góc 5–3); Esports: Kills, Gold, Towers, Dragons · (3b) Video: `Card/Video` của trận · (3c) **BXH**: bảng xếp hạng giải (#, Đội, Tr, HS, Đ; Esports: W–L), 2 đội của trận được tô nền nhạt · (3d) Chat: danh sách bong bóng (avatar chữ cái, tên, giờ, nội dung; tin của mình căn phải), tin hệ thống (⚽ BÀN THẮNG) ở giữa, ô nhập + nút gửi đáy; chưa đăng nhập → ô nhập thay bằng nút "Đăng nhập để bình luận"; chưa có tin → empty state "Hãy là người đầu tiên bình luận".
**Header thu gọn** khi cuộn (SliverAppBar) chỉ còn "RMA 2–1 MIL 78'".
**Vì sao:** Header luôn hiện tỷ số kể cả khi đang chat → không cần chuyển tab để biết diễn biến. Chat đặt tab riêng tránh nhiễu cho người chỉ xem thống kê.

### 08 · Profile, Bookmarks & Sensor Settings
**Bố cục:** (1) Thẻ hồ sơ: avatar, tên, email, chip đội yêu thích, nút Sửa · (2) **Bài đã lưu (12)** – danh sách `Tile/Article` có nhãn "Có sẵn offline", vuốt trái để xóa · (3) **Cảm biến thông minh** – 3 `Toggle/Setting`, mỗi dòng: icon, tên, mô tả 1 dòng:
- 💡 *Tự động chế độ đọc theo ánh sáng* – "Chuyển nền dịu mắt khi phòng tối (< 30 lux)" (trạng thái *unavailable* + chú thích trên thiết bị không có cảm biến)
- 📳 *Lắc để làm mới* – "Lắc máy để cập nhật tỷ số / mở video ngẫu nhiên"
- 🔄 *Tự động xoay toàn màn hình* – "Xoay ngang để xem video toàn màn hình"
(4) **Giao diện:** Tối / Sáng / Theo hệ thống · (5) Đăng xuất (hỏi xác nhận bằng dialog).
**Biến thể Khách (`08-Guest`):** thẻ hồ sơ thay bằng "Bạn đang dùng với tư cách khách" + nút "Đăng nhập / Đăng ký"; vẫn có Bài đã lưu (lưu Hive cục bộ), Cảm biến, Giao diện; ẩn nút Đăng xuất.
**Vì sao:** Gom cảm biến vào một nơi + mô tả rõ = quyền kiểm soát cho người dùng (P5), đồng thời là "trang trình diễn" các tính năng kỹ thuật khi thuyết trình.

### Trạng thái hệ thống dùng chung (State frames)
> Ánh xạ 1-1 với mục 12 *Failure → UI State* của tài liệu kiến trúc.

| Trạng thái | Hình thức | Vẽ mẫu trên màn |
| :--- | :--- | :--- |
| Loading | Skeleton shimmer đúng hình card | 02, 04, 06 |
| Offline | Banner hổ phách dưới App bar + "Cập nhật lần cuối HH:mm" | 02, 06 |
| Lỗi server | Snackbar đáy "Không thể làm mới" + nút Thử lại | 02 |
| Rỗng | Minh họa + 1 câu + nút hành động | 02s (không kết quả), 07 Chat, 08 (chưa lưu bài) |
| Form lỗi | Viền đỏ + text lỗi dưới ô | 01b |
| Toast cảm biến | Viên thuốc nổi, tự ẩn sau 2.5 s | 03 (Eye-Care), 06 (Đã cập nhật lúc…) |

---

## 7. Cấu trúc file Figma & nối Prototype

### 7.1. Tổ chức Pages trong Figma
1. `🎨 Design System` – màu (Color Styles), chữ (Text Styles), icon, spacing.
2. `🧩 Components` – toàn bộ component + variant ở mục 5.
3. `📱 Screens` – 8 màn hình (+ các trạng thái: loading, offline, empty).
4. `🔀 Prototype` – bản sao màn hình đã nối tương tác.
5. `🗺 User Flows` – ảnh các sơ đồ flow (xuất từ mermaid.live).

### 7.2. Bảng nối Prototype
> Danh sách **đầy đủ từng frame + từng dây nối** (≈ 45 kết nối) nằm trong [`05_bo_sung_figma.md`](05_bo_sung_figma.md) – mục 4 & 5. Bảng dưới đây là các kết nối xương sống.

| Từ (frame · phần tử) | Trigger | Hành động | Đến | Animation |
| :--- | :--- | :--- | :--- | :--- |
| 00 · frame | After delay 1500 ms | Navigate | 01 | Dissolve 300 ms |
| 01 · nút "Bắt đầu" / "Khách" | On tap | Navigate | 02 | Dissolve 300 ms |
| 01 · "Đăng nhập" | On tap | Open overlay | 01b | Move in from bottom |
| NavBar · từng tab | On tap | Navigate | 02 / 04a / 05a / 06 | Instant (giống app thật) |
| 02 · icon tìm kiếm | On tap | Navigate | 02s | Dissolve |
| 02 · Tile/Article | On tap | Navigate | 03a | **Smart animate** (ảnh phóng to = Hero) |
| 03a · khung giả lập | After delay 2000 ms | Navigate | 03b Dark Sepia + Toast | Dissolve (mô phỏng cảm biến) |
| 03 · 3 chấm màu | On tap | Navigate | 03a / 03c / 03b | Dissolve |
| 04a · Card/Video | On tap | Navigate | 04b-Playing | Smart animate |
| 04b · nút xoay / fullscreen | On tap | Navigate | 04d-Landscape | Dissolve (mô phỏng xoay) |
| 04b · nút thu nhỏ | On tap | Navigate | 04e (02 + mini-video) | Smart animate |
| 04a · toggle "Shorts" | On tap | Navigate | 04c-Shorts | Instant |
| 05a · nút Play | On tap | Navigate | 05a-Playing (có MiniPlayer) | Instant |
| MiniPlayer | On tap | Open overlay | 05b | Move in from bottom 300 ms |
| 05b · ⌄ | On tap | Close overlay | — | Move out |
| 05b · "1.0×" / "Hẹn giờ" | On tap | Open overlay | 05b-Speed / 05b-Sleep | Move in from bottom |
| 06 · Card/Match | On tap | Navigate | 07a | Smart animate (logo, tỷ số) |
| 06 · gợi ý lắc | On tap (mô phỏng) | Navigate | 06b-Refreshed | Dissolve |
| 07 · TabBar | On tap | Navigate | 07a Stats / 07b Video / 07c BXH / 07d Chat | Instant |
| 07e · "Đăng nhập để bình luận" | On tap | Open overlay | 01b | Move in from bottom |
| Avatar App Bar | On tap | Navigate | 08 | Push left |
| 08 · Toggle | On tap | Change to variant | on/off | Smart animate |

> **Mẹo:** Figma không có cảm biến thật → dùng *After delay* hoặc nút nhỏ "Mô phỏng lắc / Mô phỏng tối" để trình diễn luồng cảm biến trong prototype.

---

## 8. Checklist khả năng tiếp cận (Accessibility)
- [x] Tương phản chữ ≥ 4.5:1 (đã kiểm tra bảng màu ở mục 2).
- [x] Vùng chạm ≥ 48 dp; nút Play chính 72 dp.
- [x] Không truyền đạt thông tin **chỉ** bằng màu: LIVE có cả chữ "LIVE" + chấm; Football/Esports có cả tag chữ.
- [x] Hỗ trợ cỡ chữ hệ thống (text scale) – Reader có A-/A+.
- [x] Mọi icon chức năng có nhãn (`Semantics`) cho TalkBack/VoiceOver.
- [x] Haptic + Toast song song cho sự kiện cảm biến (đa giác quan).

---

## 9. Câu hỏi bảo vệ UI/UX dự kiến

**Q1. Tại sao chọn Dark theme làm mặc định?** → (1) Người dùng xem bóng đá/esports thường vào buổi tối; (2) nội dung chủ yếu là ảnh/video – nền tối làm màu ảnh nổi bật (như rạp chiếu); (3) tiết kiệm pin trên màn OLED; (4) vẫn có Light theme cho ban ngày.

**Q2. Tại sao LIVE màu xanh mà không phải đỏ như các app khác?** → Hệ màu ArenaHub dành đỏ cho *lỗi/xóa*. Dùng đỏ cho LIVE sẽ khiến một màn hình vừa có lỗi vừa có trận LIVE trở nên khó phân biệt. Xanh emerald còn gợi màu sân cỏ và trạng thái "online".

**Q3. Tại sao MiniPlayer nằm trên thanh tab chứ không phải trên đầu màn hình?** → Vùng dưới màn hình là vùng ngón cái chạm thoải mái nhất khi cầm một tay; phía trên dành cho tiêu đề/tìm kiếm. Đây cũng là quy ước của Spotify/YouTube Music → người dùng không phải học lại.

**Q4. Shimmer khác gì vòng xoay loading?** → Shimmer cho người dùng thấy *hình dạng* nội dung sắp xuất hiện → não bộ bắt đầu xử lý bố cục trước, cảm giác chờ ngắn hơn; và khi nội dung hiện ra không bị "nhảy" bố cục.

**Q5. Làm sao người dùng biết có tính năng lắc máy?** → Gợi ý dạng chip nhỏ "📳 Lắc để…" hiện vài lần đầu ở màn 04/06, và mô tả trong mục Cảm biến của Profile.

**Q6. Tại sao Reader View dùng font có chân (serif) còn UI dùng không chân?** → Sans-serif rõ ràng ở cỡ nhỏ (nhãn, nút); serif dẫn mắt theo dòng khi đọc đoạn dài. Tách font cũng giúp phân biệt "đây là giao diện" và "đây là nội dung".

**Q7. Thiết kế có dùng được bằng một tay không?** → Có: tab, MiniPlayer, nút gửi chat, thanh công cụ đọc đều ở nửa dưới; thao tác nguy hiểm (đăng xuất, xóa) đặt xa vùng chạm vô tình.
