import { createServer } from 'node:http';
import { randomBytes } from 'node:crypto';
import express from 'express';
import cors from 'cors';
import { rateLimit } from 'express-rate-limit';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { Server } from 'socket.io';
import {
  db, migrate, publicUser, listArticles, getArticle, listMatches, getMatch,
  listMatchComments, addMatchComment
} from './db.js';
import { dayKey, seedDemoArticles } from './demo.js';
import { scheduleImports } from './sources.js';
import { scheduleOpenLeagues } from './open-league.js';
import { listHighlights, scheduleHighlights, seedHighlights } from './highlights.js';

const demo = process.env.DEMO_MODE !== 'false';
const secret = process.env.JWT_SECRET || (demo ? randomBytes(48).toString('hex') : '');
if (secret.length < 32) throw new Error('JWT_SECRET must contain at least 32 characters.');
await migrate();
await seedHighlights();
if (demo) await seedDemoArticles();

const app = express();
const server = createServer(app);
const origin = (process.env.CORS_ORIGIN || 'http://localhost:8080,http://127.0.0.1:8080')
  .split(',').map((value) => value.trim());
const io = new Server(server, { cors: { origin }, maxHttpBufferSize: 8192 });
app.disable('x-powered-by');
app.use(cors({ origin }));
app.use(express.json({ limit: '16kb' }));
const api = express.Router();
app.use('/api/v1', api);

const text = (value) => typeof value === 'string' ? value.trim() : '';
const fail = (res, status, message) => res.status(status).json({ message });
const limit = (max, options = {}) => rateLimit({
  windowMs: 60000, limit: max, standardHeaders: 'draft-8', legacyHeaders: false,
  message: { message: 'Vui lòng thử lại sau ít phút.' }, ...options
});
const accounts = limit(15);
const authPayload = (user) => ({
  user, token: jwt.sign({}, secret, { subject: user.id, expiresIn: '7d', algorithm: 'HS256' })
});
const verify = (token) => jwt.verify(token, secret, { algorithms: ['HS256'] });
async function requireUser(req, res, next) {
  let id;
  try { id = verify((req.get('authorization') || '').replace(/^Bearer /i, '')).sub; }
  catch { return fail(res, 401, 'Vui lòng đăng nhập lại.'); }
  const { rows } = await db.query(`SELECT ${publicUser} FROM users WHERE id = $1`, [id]);
  req.user = rows[0];
  if (!req.user) return fail(res, 401, 'Tài khoản không tồn tại.');
  next();
}

api.get('/health', async (_req, res) => {
  try {
    await db.query('SELECT 1');
    res.json({ demo, database: 'postgresql' });
  } catch {
    res.status(503).json({ message: 'PostgreSQL chưa sẵn sàng.' });
  }
});
api.post('/auth/register', accounts, async (req, res) => {
  const email = text(req.body?.email).toLowerCase();
  const displayName = text(req.body?.displayName);
  const password = req.body?.password;
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || email.length > 254 ||
      displayName.length < 2 || displayName.length > 60 ||
      typeof password !== 'string' || password.length < 8 || Buffer.byteLength(password) > 72) {
    return fail(res, 400, 'Nhập email hợp lệ, tên 2–60 ký tự và mật khẩu từ 8 ký tự đến 72 byte.');
  }
  const passwordHash = await bcrypt.hash(password, 10);
  const { rows } = await db.query(`INSERT INTO users (email, display_name, password_hash)
    VALUES ($1,$2,$3) RETURNING ${publicUser}`, [email, displayName, passwordHash]);
  res.status(201).json(authPayload(rows[0]));
});
api.post('/auth/login', accounts, async (req, res) => {
  const password = req.body?.password;
  if (typeof password !== 'string' || Buffer.byteLength(password) > 72) return fail(res, 400, 'Mật khẩu không hợp lệ.');
  const { rows } = await db.query(`SELECT ${publicUser}, password_hash FROM users WHERE email = $1`, [text(req.body?.email).toLowerCase()]);
  if (!rows.length) return fail(res, 401, 'Email hoặc mật khẩu không chính xác.');
  const { password_hash: hash, ...user } = rows[0];
  if (!await bcrypt.compare(password, hash)) return fail(res, 401, 'Email hoặc mật khẩu không chính xác.');
  res.json(authPayload(user));
});
api.get('/users/me', requireUser, (req, res) => res.json(req.user));
api.put('/users/me/preferences', requireUser, async (req, res) => {
  const preferences = (value) => Array.isArray(value)
    ? [...new Set(value.map(text).filter(Boolean).map((item) => item.slice(0, 60)))].slice(0, 20)
    : null;
  const { rows } = await db.query(`UPDATE users SET favorite_sports = coalesce($2, favorite_sports),
    favorite_teams = coalesce($3, favorite_teams) WHERE id = $1 RETURNING ${publicUser}`,
  [req.user.id, preferences(req.body?.favoriteSports), preferences(req.body?.favoriteTeams)]);
  res.json(rows[0]);
});

api.get('/news', async (req, res) => {
  const category = text(req.query.category);
  const search = text(req.query.search).slice(0, 100);
  const tags = text(req.query.teams).split(',').map(text).filter(Boolean).slice(0, 20);
  const page = Math.max(1, Math.min(200, parseInt(req.query.page, 10) || 1));
  res.json(await listArticles({ demo, category, search, tags, page }));
});
async function articleRecord(req, res, next) {
  req.article = await getArticle(req.params.id, demo);
  if (!req.article) return fail(res, 404, 'Không tìm thấy bài viết.');
  next();
}
api.get('/news/:id', articleRecord, (req, res) => res.json(req.article));
api.get('/news/:id/comments', articleRecord, async (req, res) => {
  const { rows } = await db.query(`SELECT c.id, u.display_name AS "displayName", c.content,
    c.created_at AS "createdAt", (count(*) OVER ())::int AS total
    FROM article_comments c JOIN users u ON u.id = c.user_id
    WHERE c.article_id = $1 ORDER BY c.created_at DESC, c.id DESC LIMIT 100`, [req.article.id]);
  res.json({ items: rows.map(({ total, ...item }) => item), count: rows[0]?.total ?? 0 });
});
api.post('/news/:id/comments', requireUser, limit(5, { keyGenerator: (req) => req.user.id }), articleRecord, async (req, res) => {
  const content = text(req.body?.content);
  if (!content || [...content].length > 300) return fail(res, 400, 'Bình luận cần từ 1 đến 300 ký tự.');
  const { rows } = await db.query(`INSERT INTO article_comments (article_id, user_id, content)
    VALUES ($1,$2,$3) RETURNING id, content, created_at AS "createdAt"`,
  [req.article.id, req.user.id, content]);
  res.status(201).json({ ...rows[0], displayName: req.user.displayName });
});

api.get('/highlights', async (req, res) => {
  const league = text(req.query.league).slice(0, 60);
  const page = Math.max(1, Math.min(200, parseInt(req.query.page, 10) || 1));
  res.json(await listHighlights({ league, page }));
});

api.get('/matches', async (req, res) => {
  const date = text(req.query.date) || dayKey();
  const start = Date.parse(`${date}T00:00:00+07:00`);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(date) || !Number.isFinite(start) || dayKey(new Date(start)) !== date) {
    return fail(res, 400, 'Ngày phải có dạng YYYY-MM-DD.');
  }
  const source = text(req.query.source);
  if (!['', 'internet'].includes(source)) return fail(res, 400, 'Nguồn trận đấu không hợp lệ.');
  res.json({ items: await listMatches({
    start: new Date(start), end: new Date(start + 86400000),
    sportType: text(req.query.sportType), status: text(req.query.status), league: text(req.query.league)
  }) });
});
api.get('/matches/:id', async (req, res) => {
  const match = await getMatch(req.params.id);
  if (!match) return fail(res, 404, 'Không tìm thấy trận đấu.');
  res.json(match);
});
const publish = (match) => io.to(`match:${match.id}`).emit('match_live_updated', match);

api.get('/matches/:id/comments', async (req, res) => {
  const match = await getMatch(req.params.id);
  if (!match) return fail(res, 404, 'Không tìm thấy trận đấu.');
  res.json({ items: await listMatchComments(match.id) });
});
api.post('/matches/:id/comments', requireUser,
  limit(25, { keyGenerator: (req) => req.user.id }), async (req, res) => {
    const content = text(req.body?.content);
    if (!content || [...content].length > 300) return fail(res, 400, 'Bình luận cần từ 1 đến 300 ký tự.');
    const match = await getMatch(req.params.id);
    if (!match) return fail(res, 404, 'Không tìm thấy trận đấu.');
    const comment = await addMatchComment(match.id, req.user, content);
    if (!comment) return fail(res, 409, 'Chỉ gửi bình luận khi trận đang diễn ra.');
    io.to(`match:${match.id}`).emit('match_comment_added', comment);
    res.status(201).json(comment);
  });

app.use((_req, res) => fail(res, 404, 'Endpoint không tồn tại.'));
app.use((err, _req, res, _next) => {
  if (err.code === '23505') return fail(res, 409, 'Email đã được đăng ký.');
  if (err.status === 413) return fail(res, 413, 'Dữ liệu gửi lên quá lớn.');
  if (err.status === 400) return fail(res, 400, 'Dữ liệu gửi lên không hợp lệ.');
  console.error(err);
  return fail(res, 500, 'Máy chủ tạm thời gặp sự cố.');
});

io.use((socket, next) => {
  const token = socket.handshake.auth?.token;
  if (!token) return next();
  try { socket.data.userId = verify(token).sub; next(); }
  catch { next(new Error('Phiên đăng nhập đã hết hạn')); }
});
io.on('connection', (socket) => {
  let lastJoin = 0;
  socket.on('join_match_room', async (input) => {
    const id = text(typeof input === 'string' ? input : input?.matchId);
    if (!id || id.length > 100 || Date.now() - lastJoin < 500) return;
    lastJoin = Date.now();
    try {
      const match = await getMatch(id);
      if (!match || !socket.connected) return;
      for (const room of socket.rooms) if (room.startsWith('match:')) await socket.leave(room);
      await socket.join(`match:${id}`);
      const snapshot = await getMatch(id);
      if (snapshot) {
        socket.emit('match_live_updated', snapshot);
        socket.emit('match_room_joined', { matchId: id });
      }
    } catch (err) { console.error('Socket join failed', err); }
  });
  socket.on('leave_match_room', (input) => socket.leave(`match:${text(input?.matchId)}`));
});

scheduleImports(publish);
scheduleOpenLeagues(publish);
scheduleHighlights();
server.listen(3000, '0.0.0.0', () => console.log('ArenaHub API listening on :3000'));
for (const signal of ['SIGINT', 'SIGTERM']) {
  process.once(signal, () => io.close(async () => { await db.end(); process.exit(0); }));
}
