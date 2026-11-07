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
3. **Xem Video Highlight (Video Highlights & Player):**
   - Duyệt danh sách video tổng hợp bàn thắng bóng đá và highlight ván đấu Esports, lọc theo bộ môn (*Tất cả / Bóng đá / Esports*).
   - Phát video trực tiếp trong ứng dụng (`youtube_player_flutter`), hỗ trợ phóng to toàn màn hình ngang (*Fullscreen*), chuyển nhanh giữa các video liên quan và mở trực tiếp từ màn hình chi tiết trận đấu.
4. **Lịch thi đấu & Kết quả Tỷ số (Match Schedule & Score Results):**
   - Tra cứu lịch thi đấu và kết quả theo ngày (*Hôm qua / Hôm nay / Ngày mai*), lọc theo bộ môn (*Bóng đá / Esports*) và giải đấu.
   - Phân tách rõ 3 trạng thái: **Lịch sắp đá (`UPCOMING`)**, **Kết quả tỷ số (`FINISHED`)** và **Đang diễn ra (`LIVE`)**.
5. **Live Match Giả lập Trận đấu Trực tiếp (Realtime Live Match Simulator):**
   - Tích hợp bộ giả lập **Live Match Simulator** trên Backend Node.js kết hợp **Socket.io** tự động đẩy diễn biến trận đấu theo thời gian thực: nhảy phút thi đấu, cập nhật tỷ số mới, thanh thống kê trận đấu (*Match Stats*) và dòng sự kiện trực tiếp (*Timeline Events: Bàn thắng, Thẻ phạt, Thay người, Hạ gục Baron/Rồng*).

---

## 🛠️ Công nghệ Sử dụng (Tech Stack)

- **Mobile App (Flutter):** Modular Clean Architecture (`presentation`, `domain`, `data`) chia theo 4 module (`news`, `highlights`, `match_center`, `auth_profile`), `provider` (`ChangeNotifier`), `get_it`, `go_router` (`StatefulShellRoute.indexedStack` 4 Tabs), `youtube_player_flutter` (v10+), `dio`, `socket_io_client`, `hive` (Local Cache & Bookmarks), `dartz`.
- **Backend Server (Node.js):** Express.js, MongoDB & Mongoose (`User`, `Article`, `ArticleComment`, `VideoHighlight`, `Match`), `Socket.io` (Room `match:<id>` & `LiveMatchSimulator`), xác thực JWT & `bcryptjs`.

---

## 📚 Danh mục Tài liệu Dự án (`New docs/`)

- [1. Tài liệu Đặc tả Dự án & GitHub Wiki (Assignment 1)](New%20docs/Wiki_BTL1_Project_Documentation.md): Tổng quan dự án (Project Overview), Nghiên cứu thị trường 5 đối thủ (Market Research), Yêu cầu Chức năng (FR) & Phi chức năng (NFR), Danh sách User Stories, Tính năng MVP & Ma trận Impact-Effort, 4 Sơ đồ User Flow, Kiến trúc hệ thống và Tech Stack.
- [2. Phân tích Repository Mẫu](New%20docs/Ph%C3%A2n%20t%C3%ADch%20Repo%20M%E1%BA%ABu.md): Báo cáo đối chiếu mã nguồn từ 5 repository tham khảo cho Clean Architecture, Lịch & Tỷ số, Lưu đệm Hive, Giao diện đọc báo và Trình phát Video Highlight (`youtube_player_flutter` v10).
- [3. Thiết kế Kiến trúc Hệ thống ArenaHub](New%20docs/Thi%E1%BA%BFt%20k%E1%BA%BF%20Ki%E1%BA%BFn%20tr%C3%BAc%20H%E1%BB%87%20th%E1%BB%91ng%20ArenaHub.md): Sơ đồ kiến trúc tổng thể, Backend & Live Match Simulator, Flutter Clean Architecture 4 Tab, Sequence Diagrams, ER Diagram, Chiến lược xử lý lỗi/bảo mật/kiểm thử, Bảng quyết định kiến trúc (ADR) và Câu hỏi bảo vệ.
- [4. Thiết kế UI/UX và Luồng Người dùng](New%20docs/Thi%E1%BA%BFt%20k%E1%BA%BF%20UIUX%20v%C3%A0%20Lu%E1%BB%93ng%20Ng%C6%B0%E1%BB%9Di%20d%C3%B9ng.md): Hệ thống Design Tokens, Kiến trúc thông tin 4 Tab, Đặc tả chi tiết 7 nhóm màn hình Figma, Thư viện Component và Bảng nối Prototype.
