import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';

const base = process.env.API_BASE_URL || 'http://localhost:3000';

async function request(path, options = {}, status = 200) {
  const response = await fetch(`${base}/api/v1${path}`, {
    ...options,
    headers: { 'content-type': 'application/json', ...options.headers },
    signal: AbortSignal.timeout(10000)
  });
  const result = await response.json();
  assert.equal(response.status, status, `${path}: ${JSON.stringify(result)}`);
  return result;
}

const health = await request('/health');
assert.equal(health.database, 'postgresql');
assert.equal(health.demo, true);
const news = await request('/news?category=Football&search=' + encodeURIComponent('Siêu kinh điển: Cuộc đấu trí ở tuyến giữa'));
assert.equal(news.items.length, 1);
const articlePath = `/news/${news.items[0].id}`;
assert.equal((await request(articlePath)).id, news.items[0].id);
const commentsPath = `${articlePath}/comments`;
await request(commentsPath, { method: 'POST', body: JSON.stringify({ content: 'Guest' }) }, 401);

const email = `smoke-${randomUUID()}@example.test`;
const password = randomUUID();
const account = { email, password, displayName: 'Kiểm thử ArenaHub' };
const { user } = await request('/auth/register', { method: 'POST', body: JSON.stringify(account) }, 201);
assert.equal(user.email, email);
assert.equal(Object.keys(user).some((key) => key.toLowerCase().includes('password')), false);
await request('/auth/register', { method: 'POST', body: JSON.stringify(account) }, 409);
const { token } = await request('/auth/login', { method: 'POST', body: JSON.stringify({ email, password }) });
const headers = { authorization: `Bearer ${token}` };
assert.equal((await request('/users/me', { headers })).id, user.id);
const preferences = await request('/users/me/preferences', {
  method: 'PUT', headers, body: JSON.stringify({ favoriteTeams: ['Arsenal'], favoriteSports: ['Football'] })
});
assert.deepEqual(preferences.favoriteTeams, ['Arsenal']);
const posted = await request(commentsPath, {
  method: 'POST', headers, body: JSON.stringify({ content: 'Bình luận kiểm thử.' })
}, 201);
assert.ok((await request(commentsPath)).items.some((item) => item.id === posted.id));

const date = (offset) => new Date(Date.now() + 7 * 3600000 + offset * 86400000).toISOString().slice(0, 10);
const batches = await Promise.all([-1, 0, 1].map((offset) => request(`/matches?date=${date(offset)}`)));
const matches = batches.flatMap((batch) => batch.items);
assert.ok(matches.length, 'Wait for at least one internet match to sync before running smoke checks.');
assert.ok(matches.every((item) => !item.simulated && item.source));
const match = matches.find((item) => item.status === 'FINISHED') ?? matches[0];
await request('/matches?date=2026-02-30', {}, 400);
await request('/matches?source=demo', {}, 400);
await request(`/matches/demo-${date(0)}-el-clasico`, {}, 404);
const path = `/matches/${match.id}`;
const matchComments = `${path}/comments`;
const highlights = await request('/highlights?league=LaLiga');
assert.ok(highlights.items.some((video) => video.league === 'LaLiga' && video.videoId.length === 11));
await request(matchComments, { method: 'POST', body: JSON.stringify({ content: 'Guest' }) }, 401);
assert.ok(Array.isArray((await request(matchComments)).items));
await request(`${path}/simulate-event`, { method: 'POST' }, 404);
const wsUrl = new URL('/socket.io/?EIO=4&transport=websocket', base);
wsUrl.protocol = wsUrl.protocol === 'https:' ? 'wss:' : 'ws:';
const ws = new WebSocket(wsUrl);
const packets = [];
let notify;
ws.addEventListener('message', ({ data }) => {
  if (data.startsWith('0')) ws.send(`40${JSON.stringify({ token })}`);
  else if (data === '2') ws.send('3');
  else if (data.startsWith('40')) ws.send(`42${JSON.stringify(['join_match_room', { matchId: match.id }])}`);
  else if (data.startsWith('42')) {
    const [event, payload] = JSON.parse(data.slice(2));
    packets.push({ event, ...payload });
    notify?.();
  }
});

function waitFor(predicate) {
  return new Promise((resolve, reject) => {
    const deadline = setTimeout(() => reject(new Error('Socket.IO update timed out')), 8000);
    notify = () => {
      const value = packets.find(predicate);
      if (!value) return;
      clearTimeout(deadline);
      resolve(value);
    };
    notify();
  });
}

try {
  const snapshot = await waitFor((item) => item.event === 'match_live_updated' && item.id === match.id);
  await waitFor((item) => item.event === 'match_room_joined' && item.matchId === match.id);
  assert.ok(Array.isArray(snapshot.events));
  if (snapshot.status === 'FINISHED') assert.equal(snapshot.events[0].type, 'END');
  const stored = await request(path);
  assert.ok(stored.revision >= snapshot.revision);
} finally {
  ws.close();
}

console.log('OK: PostgreSQL, REST, auth, highlights, real match timeline, match chat access and Socket.IO');
