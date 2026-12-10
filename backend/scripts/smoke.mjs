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
assert.equal(typeof health.simulatorEnabled, 'boolean');
assert.equal(health.seasonRange.minDate, `${new Date().getUTCFullYear()}-01-01`);

// Competitions & Standings (ESPN)
const comps = await request('/competitions');
assert.ok(Array.isArray(comps.items) && comps.items.some((c) => c.slug === 'eng.1'));
const standings = await request('/standings?league=eng.1');
assert.ok(Array.isArray(standings.items) && standings.items.length > 0);

// Push subscription register & cleanup
const fakeToken = `smoke-fcm-token-${randomUUID()}`;
const subRes = await request('/push-subscriptions', {
  method: 'PUT',
  body: JSON.stringify({
    token: fakeToken,
    teams: [{ id: '359', name: 'Arsenal' }],
    leagues: [{ slug: 'eng.1', name: 'Premier League' }],
    reminderMinutes: 30
  })
});
assert.equal(subRes.registered, true);
const delRes = await fetch(`${base}/api/v1/push-subscriptions/${encodeURIComponent(fakeToken)}`, {
  method: 'DELETE',
  signal: AbortSignal.timeout(10000)
});
assert.equal(delRes.status, 204);

// Team suggestions search (DB real clubs + curated Football/VN/Esports)
const livTeams = await request('/teams?q=liv');
assert.ok(livTeams.items.some((t) => t.name.toLowerCase().includes('liverpool')));
const sgpTeams = await request('/teams?q=saigon');
assert.ok(sgpTeams.items.some((t) => t.name === 'Saigon Phantom' && t.game === 'AoV'));

// News + Region + Game + Smart Team filters
const news = await request('/news?category=Football&search=' + encodeURIComponent('Siêu kinh điển: Cuộc đấu trí ở tuyến giữa'));
assert.equal(news.items.length, 1);
const teamNews = await request('/news?teams=' + encodeURIComponent('Arsenal'));
assert.ok(teamNews.items.length > 0);
const valNews = await request('/news?category=Esports&game=Valorant');
assert.ok(valNews.items.length > 0);
const aovNews = await request('/news?category=Esports&game=AoV');
assert.ok(aovNews.items.length > 0);

const articlePath = `/news/${news.items[0].id}`;
const commentsPath = `${articlePath}/comments`;
await request(commentsPath, { method: 'POST', body: JSON.stringify({ content: 'Guest' }) }, 401);

const email = `smoke-${randomUUID()}@example.test`;
const password = randomUUID();
const account = { email, password, displayName: 'Kiểm thử ArenaHub' };
const { user } = await request('/auth/register', { method: 'POST', body: JSON.stringify(account) }, 201);
await request('/auth/register', { method: 'POST', body: JSON.stringify(account) }, 409);
const { token } = await request('/auth/login', { method: 'POST', body: JSON.stringify({ email, password }) });
const headers = { authorization: `Bearer ${token}` };
assert.equal((await request('/users/me', { headers })).id, user.id);

const posted = await request(commentsPath, {
  method: 'POST', headers, body: JSON.stringify({ content: 'Bình luận kiểm thử.' })
}, 201);
assert.ok((await request(commentsPath)).items.some((item) => item.id === posted.id));

// Highlights (VN Football + LoL + Valorant + AoV)
const fbHighlights = await request('/highlights?category=Football');
assert.ok(fbHighlights.items.length > 0 && fbHighlights.items.every((v) => v.category === 'Football'));
const valHighlights = await request('/highlights?category=Esports&game=Valorant');
assert.ok(valHighlights.items.length > 0 && valHighlights.items.every((v) => v.game === 'Valorant'));
const aovHighlights = await request('/highlights?category=Esports&game=AoV');
assert.ok(aovHighlights.items.length > 0 && aovHighlights.items.every((v) => v.game === 'AoV'));
const detailHighlight = await request(`/highlights/${valHighlights.items[0].videoId}`);
assert.ok(Array.isArray(detailHighlight.related) && detailHighlight.related.length > 0);

// Matches Date Range
const date = (offset) => new Date(Date.now() + 7 * 3600000 + offset * 86400000).toISOString().slice(0, 10);
const rangeRes = await request(`/matches?dateFrom=${date(-3)}&dateTo=${date(7)}`);
assert.equal(rangeRes.range.dateFrom, date(-3));
assert.equal(rangeRes.range.dateTo, date(7));
assert.ok(rangeRes.items.length > 0, 'Expected matches in date window');
if (health.simulatorEnabled) {
  assert.ok(
    rangeRes.items.some((m) => m.id === 'sim-football-live' && m.status === 'LIVE' && m.simulated),
    'Expected simulated LIVE Football match'
  );
  assert.ok(
    rangeRes.items.some((m) => m.id === 'sim-lol-live' && m.status === 'LIVE' && m.simulated),
    'Expected simulated LIVE LoL match'
  );
  assert.ok(
    rangeRes.items.some((m) => m.id === 'sim-valorant-live' && m.status === 'LIVE' && m.simulated),
    'Expected simulated LIVE Valorant match'
  );
  assert.ok(
    rangeRes.items.some((m) => m.id === 'sim-aov-live' && m.status === 'LIVE' && m.simulated),
    'Expected simulated LIVE AoV match'
  );
} else {
  assert.ok(rangeRes.items.every((m) => !m.simulated), 'Simulated matches should be disabled when SIMULATOR_ENABLED=false');
}

// Date range guardrails
await request('/matches?dateFrom=2025-01-01&dateTo=2025-01-05', {}, 400);
await request('/matches?dateFrom=2026-12-10&dateTo=2026-12-01', {}, 400);
await request('/matches?dateFrom=2026-10-01&dateTo=2026-12-01', {}, 400);

// Socket.IO join + realtime updates
const targetMatchId = health.simulatorEnabled ? 'sim-football-live' : rangeRes.items[0].id;
const wsUrl = new URL('/socket.io/?EIO=4&transport=websocket', base);
wsUrl.protocol = wsUrl.protocol === 'https:' ? 'wss:' : 'ws:';
const ws = new WebSocket(wsUrl);
const packets = [];
let notify;
ws.addEventListener('message', ({ data }) => {
  if (data.startsWith('0')) ws.send(`40${JSON.stringify({ token })}`);
  else if (data === '2') ws.send('3');
  else if (data.startsWith('40')) ws.send(`42${JSON.stringify(['join_match_room', { matchId: targetMatchId }])}`);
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
  const snapshot = await waitFor((item) => item.event === 'match_live_updated' && item.id === targetMatchId);
  assert.equal(snapshot.id, targetMatchId);
  await waitFor((item) => item.event === 'match_room_joined' && item.matchId === targetMatchId);
  if (health.simulatorEnabled) {
    const simulated = await request(`/matches/${targetMatchId}/simulate-event`, {
      method: 'POST',
      body: JSON.stringify({ forceGoal: true })
    });
    assert.ok(simulated.revision > snapshot.revision);
    await waitFor((item) => item.event === 'match_live_updated' && item.revision === simulated.revision);

    const liveComment = await request(`/matches/${targetMatchId}/comments`, {
      method: 'POST',
      headers,
      body: JSON.stringify({ content: 'Bàn thắng quá đẹp!' })
    }, 201);
    await waitFor((item) => item.event === 'match_comment_added' && item.id === liveComment.id);
  }
} finally {
  ws.close();
}

console.log('OK: PostgreSQL, Team Search, 4-quadrant News, VN/Esports Highlights, Live Match Simulator, Date Range & Socket.IO');
