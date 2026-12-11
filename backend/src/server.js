import { createServer } from 'node:http';
import { randomBytes } from 'node:crypto';
import express from 'express';
import cors from 'cors';
import { rateLimit } from 'express-rate-limit';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { Server } from 'socket.io';
import {
  ARCHIVE_START_DATE, currentSeasonRange,
  db, migrate, publicUser, listArticles, getArticle, listMatches, getMatch,
  listMatchComments, addMatchComment, listTeamSuggestions, listTeamMatches
} from './db.js';
import { dayKey, seedDemoArticles } from './demo.js';
import { scheduleImports } from './sources.js';
import { scheduleOpenLeagues } from './open-league.js';
import { scheduleEspnLeagues } from './espn-leagues.js';
import { getHighlight, listHighlights, scheduleHighlights, seedHighlights } from './highlights.js';
import { scheduleSimulator, seedDemoMatches, simulateMatchEvent } from './match-simulator.js';
import {
  supportedCompetitions, getStandings, getTeamProfile
} from './standings.js';
import {
  notifyArticle, notifyHighlight, notifyMatch, removePushSubscription,
  savePushSubscription
} from './push-notifications.js';

const demo = process.env.DEMO_MODE !== 'false';
const port = Number(process.env.PORT ?? 3000);
const simulatorEnabled = process.env.SIMULATOR_ENABLED === 'true';
const secret = process.env.JWT_SECRET || (demo ? randomBytes(48).toString('hex') : '');
if (secret.length < 32) throw new Error('JWT_SECRET must contain at least 32 characters.');
await migrate();
await seedHighlights();
if (demo) {
  await seedDemoArticles();
}
if (simulatorEnabled) {
  await seedDemoMatches();
} else {
  await db.query('DELETE FROM match_comments WHERE match_id IN (SELECT id FROM matches WHERE simulated)');
  await db.query('DELETE FROM matches WHERE simulated');
}

const app = express();
app.set('trust proxy', 1);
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

function parseVnDate(raw) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(raw)) return null;
  const ms = Date.parse(`${raw}T00:00:00+07:00`);
  if (!Number.isFinite(ms) || dayKey(new Date(ms)) !== raw) return null;
  return ms;
}

api.get('/health', async (_req, res) => {
  try {
    await db.query('SELECT 1');
    res.json({ demo, simulatorEnabled, database: 'postgresql', seasonRange: currentSeasonRange() });
  } catch {
    res.status(503).json({ message: 'PostgreSQL chưa sẵn sàng.' });
  }
});
api.get('/teams', async (req, res) => {
  const q = text(req.query.q).slice(0, 60);
  res.json({ items: await listTeamSuggestions(q) });
});
api.get('/competitions', (_req, res) => {
  res.json({ items: supportedCompetitions });
});
api.get('/standings', async (req, res) => {
  const league = text(req.query.league);
  const result = await getStandings(league);
  if (!result) return fail(res, 400, 'Giải đấu không được hỗ trợ.');
  res.json(result);
});
api.get('/teams/:id/profile', async (req, res) => {
  const league = text(req.query.league);
  const id = text(req.params.id);
  if (!id || id.length > 20) return fail(res, 400, 'Đội bóng không hợp lệ.');
  const profile = await getTeamProfile({ league, teamId: id, listTeamMatches });
  if (!profile) return fail(res, 404, 'Không tìm thấy thông tin đội bóng.');
  res.json(profile);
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

api.put('/push-subscriptions', async (req, res) => {
  const result = await savePushSubscription(req.body);
  if (!result) return fail(res, 400, 'Mã thiết bị không hợp lệ.');
  res.json(result);
});
api.delete('/push-subscriptions/:token', async (req, res) => {
  const token = text(req.params.token);
  if (token.length > 4096) return fail(res, 400, 'Mã thiết bị không hợp lệ.');
  await removePushSubscription(token);
  res.status(204).end();
});

api.get('/news', async (req, res) => {
  const category = text(req.query.category);
  const region = text(req.query.region).toUpperCase();
  const game = text(req.query.game);
  const search = text(req.query.search).slice(0, 100);
  const tags = text(req.query.teams).split(',').map(text).filter(Boolean).slice(0, 20);
  const page = Math.max(1, Math.min(200, parseInt(req.query.page, 10) || 1));
  res.json(await listArticles({
    demo,
    category: ['Football', 'Esports'].includes(category) ? category : '',
    region: ['VN', 'INTL'].includes(region) ? region : '',
    game: ['Football', 'LoL', 'Valorant', 'AoV'].includes(game) ? game : '',
    search,
    tags,
    page
  }));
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
  const category = text(req.query.category).slice(0, 30);
  const game = text(req.query.game).slice(0, 30);
  const league = text(req.query.league).slice(0, 60);
  const page = Math.max(1, Math.min(200, parseInt(req.query.page, 10) || 1));
  res.json(await listHighlights({ category, game, league, page }));
});
api.get('/highlights/:videoId', async (req, res) => {
  const video = await getHighlight(text(req.params.videoId));
  if (!video) return fail(res, 404, 'Không tìm thấy video highlight.');
  res.json(video);
});

api.get('/matches', async (req, res) => {
  const fallbackDay = text(req.query.date) || dayKey();
  const dateFrom = text(req.query.dateFrom) || fallbackDay;
  const dateTo = text(req.query.dateTo) || dateFrom;
  const startMs = parseVnDate(dateFrom);
  const endDayMs = parseVnDate(dateTo);
  if (startMs === null || endDayMs === null) {
    return fail(res, 400, 'Ngày phải có dạng YYYY-MM-DD.');
  }
  if (startMs > endDayMs) {
    return fail(res, 400, 'Ngày bắt đầu phải nhỏ hơn hoặc bằng ngày kết thúc.');
  }
  const seasonRange = currentSeasonRange();
  if (dateFrom < ARCHIVE_START_DATE) {
    return fail(res, 400, `Lịch sử trận đấu bắt đầu từ đầu năm hiện tại (${ARCHIVE_START_DATE}).`);
  }
  const daysSpan = Math.round((endDayMs - startMs) / 86400000) + 1;
  if (daysSpan > 61) {
    return fail(res, 400, 'Khoảng thời gian tối đa cho mỗi lần tra cứu là 61 ngày.');
  }
  const source = text(req.query.source);
  if (!['', 'all', 'internet', 'demo'].includes(source)) {
    return fail(res, 400, 'Nguồn trận đấu không hợp lệ.');
  }
  const game = text(req.query.game);
  res.json({
    items: await listMatches({
      demo: simulatorEnabled,
      source,
      start: new Date(startMs),
      end: new Date(endDayMs + 86400000),
      sportType: text(req.query.sportType),
      game: ['Football', 'LoL', 'Valorant', 'AoV'].includes(game) ? game : '',
      status: text(req.query.status),
      league: text(req.query.league)
    }),
    range: { dateFrom, dateTo },
    seasonRange
  });
});
api.get('/matches/:id', async (req, res) => {
  const match = await getMatch(req.params.id, simulatorEnabled);
  if (!match) return fail(res, 404, 'Không tìm thấy trận đấu.');
  res.json(match);
});
const publish = (match) => {
  io.to(`match:${match.id}`).emit('match_live_updated', match);
  notifyMatch(match).catch((error) => console.warn(`Push trận đấu: ${error.message}`));
};

api.post('/matches/:id/simulate-event', limit(30), async (req, res) => {
  if (!simulatorEnabled) return fail(res, 404, 'Chế độ giả lập trận đấu đang tắt.');
  const forceGoal = req.body?.forceGoal === true;
  const updated = await simulateMatchEvent(req.params.id, { forceGoal });
  if (!updated) return fail(res, 404, 'Không tìm thấy trận đấu LIVE giả lập.');
  publish(updated);
  res.json(updated);
});

api.get('/matches/:id/comments', async (req, res) => {
  const match = await getMatch(req.params.id, simulatorEnabled);
  if (!match) return fail(res, 404, 'Không tìm thấy trận đấu.');
  res.json({ items: await listMatchComments(match.id) });
});
api.post('/matches/:id/comments', requireUser,
  limit(25, { keyGenerator: (req) => req.user.id }), async (req, res) => {
    const content = text(req.body?.content);
    if (!content || [...content].length > 300) return fail(res, 400, 'Bình luận cần từ 1 đến 300 ký tự.');
    const match = await getMatch(req.params.id, simulatorEnabled);
    if (!match) return fail(res, 404, 'Không tìm thấy trận đấu.');
    const comment = await addMatchComment(match.id, req.user, content, simulatorEnabled);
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

const broadcastViewers = (matchId) => {
  const room = `match:${matchId}`;
  const count = io.sockets.adapter.rooms.get(room)?.size ?? 0;
  io.to(room).emit('viewer_count', { matchId, count });
};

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
      const match = await getMatch(id, simulatorEnabled);
      if (!match || !socket.connected) return;
      for (const room of socket.rooms) {
        if (room.startsWith('match:')) {
          const prevId = room.slice(6);
          await socket.leave(room);
          broadcastViewers(prevId);
        }
      }
      await socket.join(`match:${id}`);
      const snapshot = await getMatch(id, simulatorEnabled);
      if (snapshot) {
        socket.emit('match_live_updated', snapshot);
        socket.emit('match_room_joined', { matchId: id });
        broadcastViewers(id);
      }
    } catch (err) { console.error('Socket join failed', err); }
  });
  socket.on('leave_match_room', async (input) => {
    const id = text(input?.matchId);
    if (!id) return;
    await socket.leave(`match:${id}`);
    broadcastViewers(id);
  });
  socket.on('disconnecting', () => {
    for (const room of socket.rooms) {
      if (room.startsWith('match:')) {
        const matchId = room.slice(6);
        setTimeout(() => broadcastViewers(matchId), 0);
      }
    }
  });
});

scheduleImports(publish, notifyArticle);
scheduleOpenLeagues(publish);
scheduleEspnLeagues(publish);
scheduleHighlights(notifyHighlight);
if (simulatorEnabled) scheduleSimulator(publish);
server.listen(port, '0.0.0.0', () => console.log(`ArenaHub API listening on :${port}`));
for (const signal of ['SIGINT', 'SIGTERM']) {
  process.once(signal, () => io.close(async () => { await db.end(); process.exit(0); }));
}
