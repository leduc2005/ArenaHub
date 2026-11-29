import { saveArticle } from './db.js';

export const dayKey = (date = new Date()) => new Intl.DateTimeFormat('en-CA', {
  timeZone: 'Asia/Ho_Chi_Minh', year: 'numeric', month: '2-digit', day: '2-digit'
}).format(date);

const images = {
  Football: 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=900&auto=format&fit=crop',
  Esports: 'https://images.unsplash.com/photo-1542751371-adc38448a05e?w=900&auto=format&fit=crop'
};

const articles = [
  ['Football', 'Siêu kinh điển: Cuộc đấu trí ở tuyến giữa', 'Real Madrid và Barcelona có thể tạo khác biệt bằng cách khai thác khoảng trống sau hàng tiền vệ.', ['Real Madrid', 'Barcelona']],
  ['Esports', 'T1 và bài toán kiểm soát mục tiêu', 'Cách ưu tiên tầm nhìn trước giao tranh giúp T1 tạo áp lực quanh hang Baron.', ['T1', 'Gen.G']],
  ['Football', 'Arsenal tìm lợi thế từ các tình huống cố định', 'Những pha chạy chỗ và cách bố trí người trong vòng cấm là chìa khóa để tạo cơ hội.', ['Arsenal', 'Man City']],
  ['Esports', 'G2 thay đổi nhịp độ khi bước vào giữa trận', 'Luân chuyển người sớm giúp đội tạo lợi thế quân số ở cánh đối diện.', ['G2', 'Fnatic']],
  ['Football', 'Khoảng trống phía sau hàng thủ dâng cao', 'Phân tích lựa chọn của tiền đạo khi đối mặt hàng thủ chủ động bẫy việt vị.', ['Man City']],
  ['Esports', 'Đọc bản đồ trước pha tranh Rồng', 'Quản lý lính và biến về đúng lúc có thể quyết định thế trận trước khi giao tranh bắt đầu.', ['T1']]
];

export async function seedDemoArticles(date = new Date()) {
  await Promise.all(articles.map(([category, title, summary, tags], i) => saveArticle({
        id: `demo-news-${i + 1}`, simulated: true,
        title, summary, category, tags, featured: i < 3,
        contentHtml: `<p>${summary}</p><p>Khi đối thủ thay đổi cách pressing, quyết định giữ nhịp hay tăng tốc phụ thuộc vào vị trí của đồng đội. Hãy chú ý đến các pha di chuyển không bóng trước khi đường chuyền quyết định xuất hiện.</p><p>Đây là bài phân tích minh họa của ArenaHub.</p>`,
        thumbnailUrl: images[category], sourceName: 'ArenaHub · Bài mẫu',
        readingTimeMinutes: 2, publishedAt: new Date(date.getTime() - i * 2700000)
  })));
}
