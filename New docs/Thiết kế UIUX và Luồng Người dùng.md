# BƯỚC 1.3 – THIẾT KẾ UI/UX & LUỒNG NGƯỜI DÙNG ARENAHUB

> Tài liệu đặc tả giao diện người dùng (UI/UX) đã được chuẩn hóa 100% theo phạm vi chức năng chính thức nhóm đã chốt: **Đọc tin tức (News & Reader View), Bình luận trong bài báo (Article Comments), Xem Video Highlight (Video Highlights & Player), Lịch & Kết quả tỷ số (Match Schedule & Score Results), và Live Match giả lập trận đấu (Realtime Live Match Simulator)**.

---

## 1. Nguyên tắc Thiết kế (Design Principles)

| # | Nguyên tắc | Ý nghĩa | Thể hiện cụ thể trên ArenaHub |
| :-: | :--- | :--- | :--- |
| **P1** | **Content-First, Dark-First** | Nội dung bài viết, video highlight và diễn biến trận đấu là trung tâm | Nền tối xanh than `#0F172A`, thẻ `#1E293B` dịu mắt, ảnh bìa 16:9 sắc nét |
| **P2** | **Glanceable** (Nhìn lướt hiểu ngay) | Nắm bắt lịch đấu, kết quả tỷ số và trạng thái trận đấu trong $< 2\text{ giây}$ | Tỷ số dùng chữ số đồng độ rộng (*tabular figures*) cỡ lớn `36px`, chấm `LIVE` màu xanh ngọc lục bảo nổi bật |
| **P3** | **Đọc Tập trung & Thảo luận Liền mạch** | Tối ưu trải nghiệm đọc bài báo và bình luận ngay bên dưới | Font chữ có chân (*Lora*) trong Reader View, tùy chỉnh cỡ chữ/màu nền đọc và khu vực bình luận đặt ngay cuối bài viết |
| **P4** | **Giải trí & Tường thuật Sống động** | Xem video highlight mượt mà và nhận biết ngay sự kiện trận đấu mới | Trình phát video nhúng hỗ trợ phóng to ngang (*Fullscreen*), khung xương tải `Shimmer`, hiệu ứng nháy sáng tỷ số khi có bàn thắng từ Live Match Simulator |

---

## 2. Hệ thống Design Tokens

### 2.1. Bảng màu – Dark Theme (Mặc định) & Light Theme
* **Dark Theme:**
  * `bg/base`: `#0F172A` (Nền chính của ứng dụng)
  * `bg/surface`: `#1E293B` (Nền thẻ bài báo, thẻ video highlight, thẻ trận đấu, thanh điều hướng)
  * `bg/elevated`: `#334155` (Nền ô nhập bình luận, chip lọc chưa chọn)
  * `text/primary`: `#F8FAFC` (Tiêu đề, tỷ số, nội dung chính)
  * `text/secondary`: `#94A3B8` (Nguồn báo, thời gian, thông tin phụ)
  * `accent/live` & `accent/football`: `#10B981` (Emerald – biểu thị trận đang LIVE, tag Bóng đá, nút hành động chính)
  * `accent/esports`: `#6366F1` (Nền) / `#818CF8` (Chữ – biểu thị nội dung Esports/LoL)
  * `status/warning`: `#F59E0B` (Cảnh báo, thẻ vàng trong trận đấu)
  * `status/error`: `#F43F5E` (Thông báo lỗi, thẻ đỏ trong trận đấu)
* **Reader View Modes (Chế độ màu nền đọc báo):**
  * *Light:* Nền `#FFFFFF` / Chữ `#1E293B`
  * *Sepia:* Nền `#F4ECD8` / Chữ `#5B4636`
  * *Dark Sepia:* Nền `#1C1917` / Chữ `#D6C7A1`

### 2.2. Typography & Spacing
* **Font giao diện chung & Tỷ số:** **Be Vietnam Pro** (`12px` – `36px`, hỗ trợ hoàn hảo tiếng Việt và chữ số tỷ số không bị xô lệch khi nhảy số).
* **Font nội dung bài báo:** **Lora** (`17px` – `20px`, `line-height: 1.6`, giúp dẫn mắt tốt khi đọc bài viết dài).
* **Hệ lưới & Bo góc:** Lưới chuẩn `8pt` (khoảng cách `8`, `12`, `16`, `24`), bo góc thẻ `16px`, bo góc chip `999px`, vùng chạm tối thiểu $48 \times 48\text{ dp}$.

---

## 3. Kiến trúc Thông tin (Information Architecture – 4 Tabs)

```mermaid
flowchart TB
    SPLASH["00 Splash Screen"] --> ONB["01 Onboarding<br/>Chọn Bóng đá / Esports & Đội yêu thích"]
    ONB --> AUTH["01b Đăng nhập / 01c Đăng ký<br/>(Bottom Sheet)"]
    ONB --> SHELL{{"Main Shell (4 Tabs)"}}
    AUTH --> SHELL

    SHELL --> TAB1["Tab 1: Tin tức (News)"]
    SHELL --> TAB2["Tab 2: Highlights (Video)"]
    SHELL --> TAB3["Tab 3: Trận đấu (Matches)"]
    SHELL --> TAB4["Tab 4: Cá nhân (Profile)"]

    TAB1 --> S02["02 News Feed<br/>Hero Banner + Lọc chuyên mục + Danh sách tin"]
    S02 --> S02S["02s Tìm kiếm bài báo"]
    S02 --> S03["03 Article Reader & Comments<br/>Đọc bài báo + Bình luận trong bài viết"]
    S02S --> S03

    TAB2 --> S04["04 Video Highlights Feed<br/>Lọc Bóng đá / Esports + Danh sách Thẻ Video"]
    S04 --> S04P["04p Video Highlight Player<br/>Trình phát nhúng + Fullscreen + Video liên quan"]

    TAB3 --> S05["05 Match Center<br/>Lịch thi đấu theo ngày + Kết quả tỷ số"]
    S05 --> S06["06 Live Match Detail (Simulator)<br/>Tab Diễn biến trực tiếp · Tab Thống kê"]
    S06 -. "Bấm Xem Highlight trận đấu" .-> S04P

    TAB4 --> S07["07 Profile & Bookmarks<br/>Thông tin tài khoản + Bài báo đã lưu"]
    S07 -. "Mở bài đã lưu" .-> S03
    S03 -. "Khách bấm gửi bình luận" .-> AUTH
```

---

## 4. Đặc tả Chi tiết 7 Nhóm Màn hình Chính trên Figma

### Màn hình 01: Onboarding & Xác thực (`01_Onboarding`, `01b_Login`, `01c_Register`)
* **Mục tiêu:** Cá nhân hóa bảng tin, video highlight và lịch đấu trong $< 30\text{ giây}$, cho phép dùng ngay với tư cách Khách (Guest Mode).
* **Bố cục:**
  1. Logo **ArenaHub** và khẩu hiệu ứng dụng.
  2. Hai thẻ lớn chọn bộ môn quan tâm: **Bóng đá** (viền xanh `#10B981`) và **Esports - LoL** (viền tím `#6366F1`).
  3. Lưới chọn nhanh đội tuyển yêu thích (Real Madrid, Barcelona, Man City, Arsenal, T1, Gen.G, G2, Fnatic).
  4. Nút chính **"Bắt đầu khám phá"** (lưu tùy chọn vào Hive và vào thẳng màn hình chính) kèm nút phụ **"Đăng nhập / Đăng ký tài khoản"**.
* **Bottom Sheet Đăng nhập (`01b`) & Đăng ký (`01c`):** Trượt lên khi người dùng bấm đăng nhập tại Onboarding, tại trang Cá nhân hoặc khi bấm gửi bình luận dưới bài báo.

---

### Màn hình 02: Bảng tin Thể thao & Esports (`02_News_Feed` & `02s_Search`) – Tab 1
* **Bố cục từ trên xuống:**
  1. **App Bar:** Tiêu đề "Tin tức", nút kính lúp mở màn hình Tìm kiếm (`02s_Search`) và avatar người dùng.
  2. **Hero News Carousel:** Trình chiếu 3 bài báo tiêu điểm trong ngày với ảnh 16:9 tràn viền, lớp phủ tối dần phía dưới, nhãn chuyên mục và tiêu đề lớn 2 dòng.
  3. **Thanh lọc chuyên mục (`CategoryChips`):** *Tất cả | Bóng đá | Esports | Đội yêu thích*.
  4. **Danh sách bài báo (`ArticleTile`):** Ảnh thumbnail vuông $84 \times 84\text{ dp}$ bo góc `12px` bên trái; bên phải gồm nhãn chuyên mục, tiêu đề bài viết, thời gian đăng, thời lượng đọc dự kiến (*"4 phút đọc"*) và **số lượng bình luận** (*"💬 18"*).
* **Tương tác:** Kéo xuống để làm mới (`Pull-to-Refresh`), cuộn tải thêm bài viết, chạm vào bài viết mở màn hình `03_Article_Reader_And_Comments`.

---

### Màn hình 03: Đọc Bài báo & Bình luận (`03_Article_Reader_And_Comments`)
* **Bố cục phần Đọc báo (Trên):**
  1. **Thanh công cụ trên cùng:** Nút quay lại, nút tùy chỉnh cỡ chữ (`A-`, `A+`), 3 chấm chọn màu nền đọc (*Sáng / Sepia / Tối*) và nút **Bookmark** (lưu bài viết yêu thích).
  2. **Nội dung bài viết:** Ảnh bìa Hero, tiêu đề lớn font *Lora*, thông tin tác giả/ngày giờ và nội dung bài báo định dạng HTML sạch sẽ.
* **Bố cục phần Bình luận trong Bài báo (Cuối bài viết):**
  1. **Tiêu đề khu vực:** *"Bình luận độc giả (18)"* kèm bộ lọc *Mới nhất / Nổi bật*.
  2. **Ô nhập bình luận:** Nếu đã đăng nhập, hiển thị avatar người dùng + ô nhập văn bản (tối đa 300 ký tự) + nút Gửi. Nếu đang ở **Chế độ Khách**, hiển thị khung nhắc *"Đăng nhập để tham gia bình luận bài viết này"* (chạm vào mở ngay Bottom Sheet `01b_Login`).
  3. **Danh sách bình luận (`ArticleCommentTile`):** Hiển thị avatar, tên người dùng, thời gian gửi (ví dụ: *"5 phút trước"*) và nội dung bình luận.

---

### Màn hình 04: Kho Video Highlight & Trình phát (`04_Video_Highlights_Feed` & `04p_Video_Highlight_Player`) – Tab 2
* **Bố cục Màn hình Danh sách Video (`04_Video_Highlights_Feed`):**
  1. **App Bar & Thanh lọc chuyên mục:** Tiêu đề "Video Highlights" kèm thanh chip lọc *Tất cả | Bóng đá | Esports*.
  2. **Danh sách Thẻ Video (`VideoHighlightCard`):**
     - Ảnh bìa tỷ lệ `16:9` bo góc `16px`, chính giữa có nút Play tròn bán trong suốt, góc phải dưới có nhãn thời lượng (ví dụ `10:20`), góc trái trên có badge giải đấu (*Champions League* / *LCK*).
     - Bên dưới ảnh là tiêu đề trận đấu (ví dụ: *"Highlights: Real Madrid 2-1 AC Milan | Đêm rực lửa tại Bernabeu"* hoặc *"Highlights: T1 vs Gen.G – Ván 5 Chung kết"*), tên giải đấu và thời gian đăng.
* **Bố cục Màn hình Phát Video (`04p_Video_Highlight_Player`):**
  1. **Khung Trình phát Video (`youtube_player_flutter`):** Cố định ở phần trên cùng tỷ lệ `16:9`, tích hợp thanh tiến trình, nút Play/Pause, tua nhanh $10\text{ giây}$ và nút **Phóng to Toàn màn hình ngang (*Fullscreen Landscape*)**.
  2. **Thông tin Video đang phát:** Tiêu đề lớn, nhãn giải đấu, thời gian phát hành và nút mở nhanh sang màn hình thông số trận đấu tương ứng (nếu có `matchId`).
  3. **Danh sách "Video Highlight Liên quan" bên dưới:** Các thẻ video thu gọn; khi chạm vào sẽ gọi `loadVideoById()` phát ngay video mới trên trình phát hiện tại.

---

### Màn hình 05: Trung tâm Lịch thi đấu & Kết quả Tỷ số (`05_Match_Center`) – Tab 3
* **Bố cục từ trên xuống:**
  1. **App Bar & Thanh chọn ngày:** Tiêu đề "Lịch & Tỷ số" kèm thanh chọn nhanh ngày thi đấu (*Hôm qua | **Hôm nay** | Ngày mai*).
  2. **Thanh phân đoạn trạng thái:** **Đang diễn ra (`LIVE`)** | **Lịch sắp đá (`UPCOMING`)** | **Kết quả (`FINISHED`)**.
  3. **Thanh lọc giải đấu:** *Tất cả | Champions League | Premier League | LCK | Worlds*.
  4. **Danh sách Thẻ trận đấu (`MatchCard`) nhóm theo giải:**
     - **Trạng thái `LIVE` (Đang diễn ra):** Góc phải trên có huy hiệu `● LIVE 78'` (hoặc `LIVE - Ván 3` với Esports) nhấp nháy màu xanh `#10B981`; ở giữa là logo hai đội và tỷ số lớn `2 - 1`.
     - **Trạng thái `UPCOMING` (Lịch thi đấu):** Hiển thị giờ bắt đầu trận đấu (ví dụ: `21:00`).
     - **Trạng thái `FINISHED` (Kết quả tỷ số):** Hiển thị chữ `FT`, tỷ số chung cuộc, làm đậm tên đội chiến thắng và biểu tượng `🎬 Highlight` nếu trận đấu đã có video highlight.

---

### Màn hình 06: Chi tiết Trận đấu & Live Match Giả lập (`06_Live_Match_Detail`)
* **Bố cục Header Tỷ số Trực tiếp:**
  - Hiển thị tên giải đấu, logo lớn của hai đội, bảng tỷ số trung tâm (`40px`, tự động nháy sáng màu xanh ngọc lục bảo trong $600\text{ ms}$ mỗi khi có bàn thắng mới từ Simulator), phút thi đấu hiện tại, nút **"🎬 Xem Video Highlight"** (nếu trận đấu có gắn `highlightVideoId`) và nút nhỏ **"⚡ Kích hoạt sự kiện mẫu"** (dành riêng cho lúc Demo thuyết trình để tạo ngay bàn thắng/sự kiện mới).
* **Thanh 2 Tab Chi tiết bên dưới:**
  1. **Tab 1 – Diễn biến trực tiếp (`Timeline Events`):** Danh sách sự kiện theo thời gian thực do `Live Match Simulator` đẩy về từ phút mới nhất xuống:
     - Ví dụ Bóng đá: `78' ⚽ BÀN THẮNG! Vinicius Jr. nâng tỷ số lên 2-1`, `64' 🟨 Thẻ vàng cho Camavinga`, `46' 🔄 Thay người`.
     - Ví dụ Esports: `24' 🐉 T1 tiêu diệt Baron Nashor`, `18' ⚔️ Faker hạ gục Chovy (Solo Kill)`.
  2. **Tab 2 – Thống kê trận đấu (`Match Stats`):** Các thanh so sánh trực quan đối xứng hai bên (Kiểm soát bóng $56\% - 44\%$, Sút trúng đích $7 - 4$, Phạt góc $5 - 3$; hoặc Số mạng hạ gục / Tổng vàng / Trụ trong Esports).

---

### Màn hình 07: Hồ sơ & Bài báo Đã lưu (`07_Profile_And_Bookmarks`) – Tab 4
* **Bố cục:**
  1. **Thẻ thông tin tài khoản:** Hiển thị Avatar, Tên, Email và các đội bóng/Esports yêu thích (nếu là Khách thì hiển thị nút *"Đăng nhập / Tạo tài khoản"*).
  2. **Mục Bài báo đã lưu (`Saved Bookmarks`):** Danh sách các bài viết người dùng đã bấm lưu để đọc lại, hỗ trợ vuốt sang trái để xóa khỏi danh sách.
  3. **Mục Cài đặt Giao diện:** Chọn chế độ hiển thị *Tối (Dark) / Sáng (Light) / Theo hệ thống* và nút *Đăng xuất*.

---

## 5. Thư viện Component Figma & Ma trận Nối Prototype

### 5.1. Danh sách Component Chuẩn (Ánh xạ 1-1 sang Flutter Widget)

| Tên Component Figma | Các biến thể (Variants) | Màn hình sử dụng | Widget Flutter tương ứng |
| :--- | :--- | :--- | :--- |
| `NavBar/Bottom4Tab` | `active = news \| highlights \| matches \| profile` | Màn 02, 04, 05, 07 | `NavigationBar` (trong `MainScaffold`) |
| `Chip/Category` | `selected \| unselected` $\times$ `All \| Football \| Esports` | Màn 02, 04, 05 | `CategoryFilterChips` |
| `Card/HeroNews` | `default` | Màn 02 | `HeroNewsCarousel` |
| `Tile/Article` | `default \| bookmarked` | Màn 02, 02s, 07 | `ArticleListTile` |
| `Tile/ArticleComment` | `default` | Màn 03 | `ArticleCommentTile` |
| `Card/VideoHighlight` | `Football \| Esports` | Màn 04, 04p | `VideoHighlightCard` |
| `Card/Match` | `LIVE \| UPCOMING \| FINISHED` $\times$ `Football \| Esports` | Màn 05 | `MatchScoreCard` |
| `Item/TimelineEvent` | `goal \| yellow_card \| red_card \| esports_obj` | Màn 06 | `MatchTimelineEventTile` |

### 5.2. Bảng Nối Prototype Cốt lõi trên Figma

| # | Từ (Frame · Phần tử) | Trigger | Hành động | Đích đến (Frame) | Hiệu ứng (Animation) |
| :-: | :--- | :--- | :--- | :--- | :--- |
| 1 | `00_Splash` (Toàn frame) | After delay `1500 ms` | Navigate to | `01_Onboarding` | Dissolve (`300 ms`) |
| 2 | `01_Onboarding` · Nút *"Bắt đầu khám phá"* | On tap | Navigate to | `02_News_Feed` | Dissolve (`300 ms`) |
| 3 | `01_Onboarding` · Nút *"Đăng nhập"* | On tap | Open overlay | `01b_Login_Sheet` | Move in from bottom (`300 ms`) |
| 4 | `NavBar/Bottom4Tab` · Từng tab | On tap | Navigate to | `02_News` / `04_Highlights` / `05_Matches` / `07_Profile` | Instant (mô phỏng `IndexedStack`) |
| 5 | `02_News_Feed` · Icon Tìm kiếm | On tap | Navigate to | `02s_Search` | Dissolve (`200 ms`) |
| 6 | `02_News_Feed` · `Tile/Article` | On tap | Navigate to | `03_Article_Reader_Comments` | **Smart Animate** (`300 ms` - Hero ảnh) |
| 7 | `03_Article_Reader` · Ô bình luận (Khách) | On tap | Open overlay | `01b_Login_Sheet` | Move in from bottom (`300 ms`) |
| 8 | `04_Video_Highlights` · `Card/VideoHighlight` | On tap | Navigate to | `04p_Video_Highlight_Player` | **Smart Animate** (`300 ms`) |
| 9 | `05_Match_Center` · Phân đoạn *LIVE / Sắp đá / Kết quả* | On tap | Change state | Hiển thị danh sách tương ứng | Instant |
| 10 | `05_Match_Center` · `Card/Match` (LIVE) | On tap | Navigate to | `06a_Live_Match_Timeline` | **Smart Animate** (`300 ms`) |
| 11 | `06_Live_Match` · Nút *"🎬 Xem Highlight"* | On tap | Navigate to | `04p_Video_Highlight_Player` | Smart Animate (`300 ms`) |
| 12 | `06_Live_Match` · Nút *"⚡ Kích hoạt sự kiện"* | On tap | Navigate to | `06a_Live_Match_Goal_Updated` | Smart Animate (Nháy tỷ số mới) |
| 13 | `06_Live_Match` · Thanh 2 Tab (*Diễn biến / Thống kê*) | On tap | Navigate to | `06a_Timeline` / `06b_Stats` | Instant |

---

## 6. Câu hỏi & Giải trình Thiết kế UI/UX khi Bảo vệ

**Câu 1: Tại sao nhóm thiết kế thanh điều hướng đáy gồm 4 Tab (*Tin tức – Highlights – Trận đấu – Cá nhân*)?**
> **Trả lời:** Với việc bổ sung chức năng **Xem Video Highlight**, 4 Tab tương ứng chính xác với 4 luồng nhu cầu lớn nhất của người hâm mộ thể thao/Esports: đọc bài phân tích (*Tin tức*), xem lại video bàn thắng/highlight ván đấu (*Highlights*), theo dõi lịch đấu – tỷ số – tường thuật trực tiếp (*Trận đấu*), và quản lý tài khoản/bài viết đã lưu (*Cá nhân*). Bố cục 4 Tab cũng là chuẩn vàng của Material 3 trên thiết bị di động.

**Câu 2: Tại sao ngoài Tab Highlights riêng, nhóm còn đặt nút "Xem Video Highlight" ngay trong màn hình Chi tiết Trận đấu?**
> **Trả lời:** Điều này tạo ra sự liên kết ngữ cảnh hai chiều (*Contextual Cross-Linking*): người dùng thích xem video liên tục có thể vào thẳng Tab 2 (*Highlights*), trong khi người dùng đang tra cứu tỷ số một trận đấu đã kết thúc tại Tab 3 (*Trận đấu*) có thể bấm ngay vào nút *"🎬 Xem Video Highlight"* của trận đó mà không phải tự đi tìm lại.

**Câu 3: Làm sao để thể hiện tính năng "Live Match giả lập trận đấu" rõ ràng nhất trên giao diện?**
> **Trả lời:** Nhóm thiết kế 3 tín hiệu thị giác đồng bộ trên Màn hình 06 (`Live Match Detail`):
> 1. **Huy hiệu `● LIVE 78'` nhấp nháy** màu xanh ngọc lục bảo (`#10B981`).
> 2. **Hiệu ứng nháy sáng bảng tỷ số (`Score Flash`):** Mỗi khi Simulator đẩy bàn thắng mới qua Socket.io, khung tỷ số cỡ `40px` sáng rực lên trong $600\text{ ms}$.
> 3. **Dòng sự kiện trực tiếp (`Timeline Events`):** Tự động chèn thẻ sự kiện mới (Bàn thắng, Thẻ vàng, Hạ gục Baron) lên đầu danh sách kèm nút *"⚡ Kích hoạt sự kiện mẫu"* để biểu diễn trực tiếp trước hội đồng chấm bài.
