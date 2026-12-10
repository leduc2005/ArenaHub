# KẾ HOẠCH MỞ RỘNG ARENAHUB: NGUỒN TIN TỨC – HIGHLIGHT VIỆT NAM, ESPORTS (LMHT · VALORANT · LIÊN QUÂN), LỊCH KHOẢNG NGÀY & ĐỒNG BỘ UI BẢN WEB

> **Nhánh triển khai dự kiến:** `feat/arenahub-android-mvp`  
> **Trạng thái kiểm chứng nguồn:** Toàn bộ kênh YouTube và RSS Feed liệt kê bên dưới đã được **kiểm thử truy cập thực tế từ Việt Nam** (kiểm tra HTTP 200, số lượng bài/video, và cờ `playableInEmbed=true` của YouTube để đảm bảo không bị chặn vùng địa lý).

---

## 1. Đánh giá: Có nên mở rộng Esports thêm Valorant & Liên Quân Mobile không?

### Kết luận: **NÊN MỞ RỘNG (có kiểm soát phạm vi)**

| Khía cạnh | Phân tích |
| :--- | :--- |
| **Giá trị sản phẩm & Bảo vệ đồ án** | Tại Việt Nam, **LMHT (LoL)**, **Valorant** và **Liên Quân Mobile (ĐTDV / AIC / APL)** là 3 bộ môn Esports có lượng người xem sinh viên/giới trẻ lớn nhất. Hỗ trợ đủ cả 3 giúp ứng dụng thực tế hơn hẳn việc chỉ có mỗi LMHT. |
| **Chi phí kỹ thuật rất thấp** | Kiến trúc hiện tại (`Clean Architecture` + PostgreSQL JSONB) đã tách theo `category = 'Football' | 'Esports'`. Ta chỉ cần bổ sung trường phân loại phụ `game` (`LoL` / `Valorant` / `AoV`) và `region` (`VN` / `INTL`) trong DB + bộ lọc phụ khi người dùng chọn Esports, **không cần thay đổi kiến trúc tổng thể**. |
| **Nguyên tắc giữ gọn (tránh loãng)** | • Vẫn giữ 2 nhóm lớn: **Bóng đá** và **Esports**.<br>• Chỉ hiện hàng chip lọc phụ (*Tất cả · LMHT · Valorant · Liên Quân*) khi chọn **Esports**.<br>• Phần **Trận đấu Esports**: Dùng dữ liệu mẫu + **Live Match Simulator** cho cả 3 tựa game (vẫn giữ dữ liệu bóng đá thật từ OpenLigaDB/Football-Data) để đảm bảo luôn có dữ liệu sống động khi demo mà không phụ thuộc API trả phí. |

---

## 2. Nguồn Video Highlights YouTube KHÔNG bị chặn tại Việt Nam (Đã kiểm chứng Live)

Các kênh nước ngoài trước đây (`Premier League`, `Sky Sports`, `LALIGA`, `Sky Sport Bundesliga`) bị **geo-block tại Việt Nam** do vấn đề bản quyền truyền hình. Toàn bộ kênh thay thế dưới đây thuộc các **đơn vị nắm bản quyền chính thức tại Việt Nam** và kênh Esports chính chủ — **100% đã test `status=OK` & `playableInEmbed=true` từ Việt Nam**:

### 2.1. Bóng đá Quốc tế & Việt Nam (Kênh bản quyền tại Việt Nam)

| Kênh YouTube | `channel_id` (Đã xác thực) | Giải đấu chính | Trạng thái nhúng tại VN |
| :--- | :--- | :--- | :---: |
| **Kplus Sports** (`@KplusSportsOfficial`) | `UC9xeuekJd88ku9LDcmGdUOA` | **Ngoại hạng Anh (Premier League)** – Highlight từng trận & Tổng hợp bàn thắng vòng đấu | `playableInEmbed = true` |
| **TV360 Football News** (`@TV360FootballNews`) | `UCFT8xSYCzdRhef830ezgWKQ` | **UEFA Champions League (UCL)**, Bundesliga, Serie A (Highlight & Full trận) | `playableInEmbed = true` |
| **FPT Bóng Đá** (`@FPTBongDaOfficial`) | `UC4LvrpNXujjbGOS4RDvr41g` | **Bóng đá Quốc tế / Châu Âu**, Championship, FA Cup, FIFA U17/U20 | `playableInEmbed = true` |
| **FPT Bóng Đá Việt** (`@FPTBongDaViet`) | `UCljFFNaQoJWeP91Bz4m_3bw` | **Bóng đá Việt Nam** (V-League, ĐTQG Việt Nam, giải trẻ AFC) | `playableInEmbed = true` |
| **ON Sports** (`@OnSportschannel`) | `UCIWo7q6irZUBaoPOrlf5IVw` | Bóng đá châu Âu / LaLiga / Serie A *(lọc chặt loại bỏ Talk Sports & Livestream)* | `playableInEmbed = true` |

### 2.2. Esports (LMHT · Valorant · Liên Quân Mobile)

| Tựa game | Kênh YouTube | `channel_id` (Đã xác thực) | Giải đấu | Trạng thái nhúng |
| :--- | :--- | :--- | :--- | :---: |
| **LMHT (LoL)** | **VCS LMHT** (`@vcslmht`) | `UChHRanDWBQbCAs9wKRxcTCw` | VCS (Việt Nam) | `playableInEmbed = true` |
| **LMHT (LoL)** | **LCK Global** (`@LCKglobal`) | `UCKVlixycWmapnGQ_wht4cHQ` | LCK / Worlds | `playableInEmbed = true` |
| **LMHT (LoL)** | **LoL Esports** (`@lolesports`) | `UCvqRdlKsE5Q8mf8YXbdIJLw` | MSI / Worlds | `playableInEmbed = true` |
| **Valorant** | **VCT Vietnam** (`@VALORANTChampionsTourVietnam`) | `UCcr4x4DBzRD0871Vq9QyyaA` | VCT Việt Nam / Pacific | `playableInEmbed = true` |
| **Valorant** | **VCT Pacific** (`@VCTPacific`) | `UCA8fUfoBLWyUpAZTbXB0uoA` | VCT Pacific (Châu Á) | `playableInEmbed = true` |
| **Valorant** | **VALORANT Champions Tour** (`@ValorantEsports`) | `UCA1d3HFGFUmkKr2JIUA5Vlw` | Masters / Champions | `playableInEmbed = true` |
| **Liên Quân** | **Liên Quân Mobile eSports - Garena** (`@LienQuanMobileSportsGarena`) | `UCpnQwjzvDm1MOMtZV2zkVpA` | ĐTDV, AIC, APL | `playableInEmbed = true` |

### 2.3. Quy tắc lọc tiêu đề thông minh (tránh rác Shorts / Talkshow)
- **Loại bỏ tự động:** Tiêu đề chứa `#shorts`, `talk sport`, `football vibe`, `livestream`, `dances`, `bản tin`.
- **Giữ lại cho Bóng đá:** Khớp `highlight|tổng hợp|bàn thắng|full trận|vòng \d+|ucl|ngoại hạng anh|v-league`.
- **Giữ lại cho Esports:** Khớp `highlight|finals|chung kết|vs\.?|ván \d|game \d|plays|recap|clutch|ace|vcs|lck|vct|aic|apl|đtdv|worlds`.
- **Cập nhật bộ video Seed (`curated`)** sang các `videoId` đã kiểm chứng phát mượt tại Việt Nam (ví dụ: `cCAkAomXO3w` – *Highlight Arsenal vs Aston Villa | K+*, `iNq4MNIcxqQ` – *Real Madrid vs Bayern | TV360*, `OYQoIcZVZm8` – *HIGHLIGHTS VCS 2026 Finals*, `E9-NRl_DmJM` – *25 Peak VALORANT Plays VCT 2026*, `UyiDw5Iefbg` – *SGP vs BRU Liên Quân AIC*).

---

## 3. Nguồn Tin tức RSS (Đủ 4 nhóm: Bóng đá + Esports × Việt Nam + Quốc tế)

Toàn bộ danh sách dưới đây đã được kiểm thử thực tế (loại bỏ các nguồn chết/403 như `Thể Thao 247`, `Dot Esports`, `Esports Insider`):

| Nhóm | Nguồn báo | URL RSS (Đã test HTTP 200) | Ghi chú xử lý |
| :--- | :--- | :--- | :--- |
| **Bóng đá – VN** | **VTV** | `https://vtv.vn/rss/the-thao/bong-da-trong-nuoc.rss` | `region: 'VN'`, `game: 'Football'` |
| **Bóng đá – VN** | **Thanh Niên** | `https://thanhnien.vn/rss/the-thao/bong-da-viet-nam.rss` | `region: 'VN'`, `game: 'Football'` |
| **Bóng đá – Quốc tế (VN)** | **VTV** | `https://vtv.vn/rss/the-thao/bong-da-quoc-te.rss` | `region: 'INTL'`, `game: 'Football'` |
| **Bóng đá – Quốc tế (VN)** | **Thanh Niên** | `https://thanhnien.vn/rss/the-thao/bong-da-quoc-te.rss` | `region: 'INTL'`, `game: 'Football'` |
| **Bóng đá – Tổng hợp (VN)** | **VnExpress** | `https://vnexpress.net/rss/the-thao.rss` | Lọc từ khóa bóng đá (Ngoại hạng Anh, C1, LaLiga, V-League...) |
| **Bóng đá – Quốc tế (EN)** | **BBC Sport Football** | `https://feeds.bbci.co.uk/sport/football/rss.xml` | `region: 'INTL'`, tiếng Anh, ảnh & tóm tắt chuẩn |
| **Bóng đá – Quốc tế (EN)** | **ESPN Soccer** | `https://www.espn.com/espn/rss/soccer/news` | `region: 'INTL'`, tiếng Anh |
| **Bóng đá – Quốc tế (EN)** | **The Guardian Football** | `https://www.theguardian.com/football/rss` | `region: 'INTL'`, bài phân tích sâu |
| **Esports – VN** | **VTV Esports** | `https://vtv.vn/rss/the-thao/the-thao-dien-tu.rss` | Tự gắn nhãn `game` (`LoL` / `Valorant` / `AoV` / `Esports`) theo từ khóa |
| **Esports – VN** | **Thanh Niên Game** | `https://thanhnien.vn/rss/cong-nghe/game.rss` | Mở rộng regex lọc thêm **Valorant, VCT, Liên Quân, ĐTDV, AIC, APL, SGP, Team Flash** |
| **Esports – VN** | **GameK Esports** | `https://gamek.vn/esport.rss` | Nguồn Esports VN cập nhật nhanh (LMHT, Valorant, Liên Quân) |
| **Esports – Quốc tế (EN)** | **Dexerto – LoL** | `https://www.dexerto.com/league-of-legends/feed/` | `region: 'INTL'`, `game: 'LoL'` |
| **Esports – Quốc tế (EN)** | **Dexerto – Valorant** | `https://www.dexerto.com/valorant/feed/` | `region: 'INTL'`, `game: 'Valorant'` |
| **Esports – Quốc tế (EN)** | **Esports.net** | `https://www.esports.net/feed/` | `region: 'INTL'`, tin Esports đa bộ môn |

> **Cải tiến kỹ thuật đi kèm ở `backend/src/sources.js`:**
> - **Giải mã đầy đủ HTML Entities** (như `&iacute;`, `&ecirc;`, `&ograve;`, `&quot;`, `&#39;`) vì RSS Báo Thanh Niên và YouTube trả về chuỗi có entity mã hóa — khắc phục triệt để lỗi hiển thị ký tự lạ trên tiêu đề bài báo.
> - Hỗ trợ lọc thêm ở `GET /api/v1/news`: `region=VN|INTL` và `game=LoL|Valorant|AoV` để người dùng dễ xem riêng tin *Trong nước / Quốc tế* hoặc từng game Esports.

---

## 4. Nâng cấp Trận đấu: Bộ chọn Khoảng ngày (Date Range Picker)

Thay thế hoàn toàn 3 chip tĩnh `Hôm qua | Hôm nay | Ngày mai` bằng **1 nút chọn khoảng ngày mở Lịch trực quan**:

### 4.1. Thay đổi Backend (`backend/src/server.js`, `db.js`, `open-league.js`, `match-simulator.js`)
- **Quy tắc khoảng mùa giải động (không cần sửa code khi sang mùa mới):**
  - **Mốc bắt đầu lịch sử cố định:** `ARCHIVE_START_DATE = '2026-08-01'` (giới hạn các trận cũ bắt đầu từ mùa giải `2026/27` trở đi; mọi trận đã lưu vào PostgreSQL sẽ được giữ lại lâu dài qua các mùa sau).
  - **Tự động nhận diện & đồng bộ mùa mới:** Công thức `currentSeason = year - (month < 7 ? 1 : 0)` tự nhảy sang mùa mới vào tháng 7 hằng năm (`2026` $\rightarrow$ `2027` $\rightarrow$ `2028`...). Khi sang mùa mới, `open-league.js` tự động gọi `getmatchdata/{shortcut}/{currentSeason}` nạp trọn mùa mới mà vẫn giữ nguyên toàn bộ trận mùa cũ trong PostgreSQL.
- **API `GET /api/v1/matches`:**
  - Hỗ trợ cặp tham số mới: `dateFrom=YYYY-MM-DD&dateTo=YYYY-MM-DD` (vẫn tương thích ngược khi client gửi 1 tham số `date=YYYY-MM-DD`).
  - Validate hợp lệ: `dateFrom >= 2026-08-01`, `dateFrom <= dateTo` và khoảng tối đa **31 ngày/lần truy vấn** (`400 Bad Request` nếu vượt quá) để bảo vệ hiệu năng DB.
  - Trả kèm metadata `seasonRange: { minDate: '2026-08-01', maxDate: '<currentSeason+1>-06-30', currentSeason: '2026/27' }`.
- **Mở rộng vùng dữ liệu đồng bộ:**
  - `open-league.js`: Nạp **trọn mùa giải hiện tại** (`getmatchdata/{shortcut}/{season}`) cho **3 giải miễn phí không cần API key**: **Premier League (`pl`, 380 trận)**, **Bundesliga (`bl1`, 306 trận)** và **UEFA Champions League (`ucl`, 144 trận)** (~830 trận, chỉ mất ~2.3 giây khi khởi động), đồng thời vẫn chỉ poll nhẹ các vòng đang đá để cập nhật LIVE.
  - `sources.js` (Football-Data v4): Mở rộng cửa sổ từ `±2 ngày` lên `±7 ngày` (nếu có token).
  - `match-simulator.js`: Bổ sung thêm trận **LIVE / UPCOMING / FINISHED** cho đủ 3 tựa game Esports (**LMHT** – *T1 vs Gen.G*, **Valorant** – *Paper Rex vs DRX*, **Liên Quân** – *Saigon Phantom vs Buriram United*) rải trong khoảng `-3 ngày` đến `+4 ngày`, kèm bộ chỉ số `stats` đặc trưng từng game (Valorant: *Round thắng, ACS trung bình, First Blood, Clutch*; Liên Quân: *Mạng hạ gục, Vàng (k), Trụ, Caesar/Rồng*).

### 4.2. Thay đổi Flutter UI (`match_center_page.dart`, `match_provider.dart`)
- **1 nút chọn khoảng ngày gọn gàng ở đầu trang:**
  - Hiển thị biểu tượng lịch `Icons.date_range_rounded` + nhãn động (ví dụ: **`Hôm nay · 02/12`** nếu chọn 1 ngày, hoặc **`01/12/2026 – 05/12/2026`** nếu chọn khoảng nhiều ngày) + nút nhỏ *Hôm nay* để quay về nhanh.
  - Bấm vào mở **`showDateRangePicker`** chuẩn Material 3 tiếng Việt với:
    - `firstDate`: cố định **`01/08/2026`** (bắt đầu từ mùa giải này).
    - `lastDate`: tính **động** theo mùa hiện tại (`30/06/(currentSeason + 1)` — hiện là `30/06/2027`, sang tháng 7/2027 tự động mở rộng lên `30/06/2028` mà không cần cập nhật lại app!).
    - Giới hạn khoảng chọn tối đa **31 ngày/lần** để danh sách cuộn mượt.
- **Hiển thị kết quả thông minh:**
  - Nếu khoảng chọn là **1 ngày:** Nhóm theo **Giải đấu** như hiện tại.
  - Nếu khoảng chọn là **nhiều ngày:** Nhóm theo **Ngày (ví dụ: `Thứ Tư, 02/12`) $\rightarrow$ Giải đấu** để người dùng nhìn lịch cả tuần cực kỳ trực quan.

---

## 5. Khôi phục UI & Tông màu theo Phiên bản Web của nhóm (`feat/arenahub-mvp`)

Giữ nguyên toàn bộ nền **Clean Architecture (`data / domain / presentation` + `get_it` + `go_router` + `dartz`)**, đồng thời đưa **tông màu, kiểu dáng và cảm giác giao diện** về đúng bản Web MVP trên nhánh `feat/arenahub-mvp`:

| Thành phần UI | Bản Android vừa sửa (sẽ thay đổi) | Bản Web MVP gốc `feat/arenahub-mvp` (sẽ áp dụng) |
| :--- | :--- | :--- |
| **Theme mặc định** | Dark Theme (`#0F172A`) | **Light Theme mặc định** (vẫn giữ tùy chọn chuyển `Sáng / Tối / Hệ thống` ở Tab Cá nhân) |
| **Màu chủ đạo (Primary)** | Xanh Emerald `#10B981` | **Đỏ `arenaRed` (`#DB2637`)** (Light) / **Hồng đỏ `#FF8A98`** (Dark), nền tint **`arenaTint` (`#FFF1F3`)** (Light) / **`#481E28`** (Dark) |
| **Màu nền & Chữ** | Slate `#0F172A` / `#F8FAFC` | Light: Nền `#FFFFFF`, chữ `#19191D`, chữ phụ `#66636B`, chip nhàn `#F5F4F6`<br>Dark: Nền `#0F172A`, card `#1E293B`, chữ `#F8FAFC`, chữ phụ `#A5B4C7`, chip nhàn `#263449` |
| **Màu Esports** | `#6366F1` / `#818CF8` | **`#503BAA`** (Light, nền `#F1EDFF`) / **`#818CF8`** (Dark, nền `#28234D`) |
| **Logo `ArenaMark`** | Gradient xanh–tím | Khối bo góc màu đỏ thuần **`#DB2637`** + chữ **`A`** trắng đậm |
| **NavigationBar (4 Tab)** | Có pill nền xanh | Chiều cao `64`, **`indicatorColor: Colors.transparent`**, nền trắng tinh (Light) / `#1E293B` (Dark), tab đang chọn sáng màu đỏ primary |
| **Thẻ Trận đấu `LIVE`** | Viền xanh Emerald | Nền mềm `secondaryContainer` (`#FFF1F3` / `#481E28`), trạng thái `● LIVE` màu đỏ primary nổi bật |
| **Thanh Thống kê (`Stats`)** | Xanh Emerald vs Tím | Đội nhà **`arenaRed` (`#DB2637`)** vs Đội khách **`indigo` (`#818CF8`)** |
| **Fallback Ảnh (`ArenaImage`)** | Gradient xanh lá vs tím | Gradient **đỏ sẫm (`#731D32 → #0F172A`)** cho Bóng đá & **tím sẫm (`#44337A → #0F172A`)** cho Esports |

---

## 6. Lộ trình Triển khai Chi tiết (Theo Thứ tự File)

### Giai đoạn A – Backend (Dữ liệu thực & Date Range)
1. **`backend/src/schema.sql`:**
   - Thêm cột `game` cho bảng `highlights` (`Football | LoL | Valorant | AoV`) bằng `ALTER TABLE ... ADD COLUMN IF NOT EXISTS` (không mất dữ liệu cũ).
2. **`backend/src/sources.js`:**
   - Nạp đủ **14 nguồn RSS đã kiểm chứng** (Bóng đá VN + Quốc tế, Esports VN + Quốc tế).
   - Bổ sung bộ giải mã HTML Entities đầy đủ (sửa lỗi ký tự tiếng Việt Thanh Niên/YouTube).
   - Gắn `region` (`VN` / `INTL`) và tự phân loại `game` (`Football` / `LoL` / `Valorant` / `AoV`) vào `details`.
3. **`backend/src/highlights.js`:**
   - Thay toàn bộ 4 kênh nước ngoài bị chặn bằng **5 kênh bóng đá bản quyền VN** (`Kplus Sports`, `TV360`, `FPT Bóng Đá`, `FPT Bóng Đá Việt`, `ON Sports`) + **7 kênh Esports** (`VCS`, `LCK Global`, `LoL Esports`, `VCT Vietnam`, `VCT Pacific`, `VCT Global`, `Liên Quân Mobile eSports`).
   - Áp dụng bộ lọc tiêu đề thông minh + cập nhật `curated` video seed sống 100% ở Việt Nam.
   - Hỗ trợ lọc `GET /api/v1/highlights?category=&game=&league=&page=`.
4. **`backend/src/match-simulator.js`, `open-league.js`, `db.js`, `server.js`:**
   - Hỗ trợ `GET /api/v1/matches?dateFrom=&dateTo=` (tối đa 31 ngày, giữ tương thích ngược `date=`).
   - Mở rộng OpenLigaDB sync ±2 vòng đấu.
   - Thêm trận LIVE + lịch/kết quả cho đủ **LMHT, Valorant và Liên Quân Mobile** kèm `stats`, `events` và `highlightVideoId` sống tại VN.
5. **`backend/scripts/match-events.test.mjs` & `smoke.mjs`:**
   - Bổ sung test cho `dateFrom/dateTo`, lọc `game` (`Valorant`, `AoV`, `LoL`), giải mã HTML entities và nguồn highlight VN.

### Giai đoạn B – Flutter App (UI Bản Web + Date Range + Lọc Esports & Khu vực)
1. **Khôi phục Theme & Shared UI (`app_colors.dart`, `app_theme.dart`, `shared_widgets.dart`, `main_scaffold.dart`, `auth_local_datasource.dart`):**
   - Áp dụng đúng bảng màu `arenaRed (#DB2637)` / Light-first / `ArenaMark` đỏ / `NavigationBar` sạch / `ArenaImage` đỏ–tím từ nhánh `feat/arenahub-mvp`.
2. **Nâng cấp Tab Tin tức (`news_feed_page.dart`, `news_provider.dart`, `news_remote_datasource.dart`):**
   - Thêm bộ lọc khu vực (*Tất cả · Việt Nam · Quốc tế*) và lọc game con (*LMHT · Valorant · Liên Quân*) khi chọn Esports.
3. **Nâng cấp Tab Highlights (`video_highlights_page.dart`, `highlight_provider.dart`, `video_highlight_entity.dart`):**
   - Thêm chip lọc game con (*Tất cả · LMHT · Valorant · Liên Quân*) khi chọn Esports + giữ lọc giải đấu và danh sách *Video Highlight Liên quan*.
4. **Nâng cấp Tab Trận đấu (`match_center_page.dart`, `match_provider.dart`, `match_score_card.dart`, `live_match_detail_page.dart`):**
   - Thay 3 chip `Hôm qua/Hôm nay/Ngày mai` bằng **1 nút chọn khoảng ngày** mở `showDateRangePicker` (tiếng Việt).
   - Nhóm trận theo **Ngày $\rightarrow$ Giải đấu** khi chọn khoảng nhiều ngày; thêm lọc game con khi chọn Esports; đồng bộ màu `arenaRed` / `indigo` cho `MatchScoreCard` và `_StatBar`.
5. **Onboarding (`onboarding_page.dart`):**
   - Cập nhật danh sách đội yêu thích thêm đại diện **Valorant** (*Paper Rex, Sentinels, DRX*) và **Liên Quân** (*Saigon Phantom, FPT x Flash*) bên cạnh Bóng đá & LMHT.

### Giai đoạn C – Kiểm thử & Đóng gói
1. Chạy lại `node --test backend/scripts/match-events.test.mjs`, `docker compose up --build -d --wait`, `node backend/scripts/smoke.mjs`.
2. Chạy `flutter analyze`, `flutter test`, build lại `app-debug.apk` & `app-release.apk`.
3. Kiểm chứng trực tiếp trên máy ảo Android: xem thử **Highlight Ngoại hạng Anh (K+) / UCL (TV360) / Valorant / Liên Quân phát ngay trong app không bị chặn vùng**, mở **Date Range Picker** chọn khoảng 1 tuần, và đối chiếu tông màu đỏ–trắng chuẩn bản Web.
