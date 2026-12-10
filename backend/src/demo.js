import { saveArticle } from './db.js';

export const dayKey = (date = new Date()) => new Intl.DateTimeFormat('en-CA', {
  timeZone: 'Asia/Ho_Chi_Minh', year: 'numeric', month: '2-digit', day: '2-digit'
}).format(date);

const images = {
  Football: 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=900&auto=format&fit=crop',
  LoL: 'https://images.unsplash.com/photo-1542751371-adc38448a05e?w=900&auto=format&fit=crop',
  Valorant: 'https://images.unsplash.com/photo-1511512578047-dfb367046420?w=900&auto=format&fit=crop',
  AoV: 'https://images.unsplash.com/photo-1538481199705-c710c4e965fc?w=900&auto=format&fit=crop',
};

const articles = [
  ['Football', 'Football', 'INTL', 'Siêu kinh điển: Cuộc đấu trí ở tuyến giữa', 'Real Madrid và Barcelona có thể tạo khác biệt bằng cách khai thác khoảng trống sau hàng tiền vệ.', ['Real Madrid', 'Barcelona']],
  ['Esports', 'LoL', 'INTL', 'T1 và bài toán kiểm soát mục tiêu tại LCK', 'Cách ưu tiên tầm nhìn trước giao tranh giúp T1 tạo áp lực quanh hang Baron trước Gen.G.', ['T1', 'Gen.G']],
  ['Esports', 'Valorant', 'INTL', 'Paper Rex mang lối chơi tấn công tổng lực trở lại VCT Pacific', 'Tốc độ kiểm soát site và các pha đổi mạng chuẩn xác giúp PRX tạo thế trận áp đảo trước DRX.', ['Paper Rex', 'DRX']],
  ['Esports', 'AoV', 'VN', 'Saigon Phantom quyết tâm bảo vệ ngôi vương Đấu Trường Danh Vọng', 'Lai Bâng cùng đồng đội đang có phong độ cao trước cuộc chạm trán nảy lửa tại AIC và ĐTDV.', ['Saigon Phantom', 'FPT x Flash']],
  ['Football', 'Football', 'INTL', 'Arsenal tìm lợi thế từ các tình huống cố định tại Ngoại hạng Anh', 'Những pha chạy chỗ và cách bố trí người trong vòng cấm là chìa khóa để tạo cơ hội.', ['Arsenal', 'Man City']],
  ['Football', 'Football', 'VN', 'Bóng đá Việt Nam chuẩn bị lực lượng cho loạt trận quốc tế cuối năm', 'Các câu lạc bộ V-League đẩy mạnh nhịp độ thi đấu nhằm tạo phong độ tốt nhất cho đội tuyển.', ['Việt Nam', 'V-League']],
];

export async function seedDemoArticles(date = new Date()) {
  await Promise.all(articles.map(([category, game, region, title, summary, tags], i) => saveArticle({
    id: `demo-news-${i + 1}`,
    simulated: true,
    title,
    summary,
    category,
    game,
    region,
    tags,
    featured: i < 3,
    contentHtml: `<p>${summary}</p><p>Khi đối thủ thay đổi cách pressing hoặc kiểm soát mục tiêu, quyết định giữ nhịp hay tăng tốc phụ thuộc vào vị trí của toàn đội. Hãy chú ý đến các pha di chuyển và phối hợp ở thời điểm bản lề của trận đấu.</p><p>Đây là bài phân tích minh họa của ArenaHub.</p>`,
    thumbnailUrl: images[game] ?? images.Football,
    sourceName: region === 'VN' ? 'ArenaHub Việt Nam · Bài mẫu' : 'ArenaHub Quốc tế · Bài mẫu',
    readingTimeMinutes: 2,
    publishedAt: new Date(date.getTime() - i * 2700000)
  })));
}
