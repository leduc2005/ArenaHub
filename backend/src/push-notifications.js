import { cert, getApps, initializeApp } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';
import { db } from './db.js';

let messaging = null;

function firebaseApp() {
  if (getApps().length) return getApps()[0];
  const raw = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
  if (raw) return initializeApp({ credential: cert(JSON.parse(raw)) });
  if (process.env.GOOGLE_APPLICATION_CREDENTIALS) return initializeApp();
  return null;
}

try {
  const app = firebaseApp();
  if (app) messaging = getMessaging(app);
  else console.log('Firebase push disabled: service account is not configured.');
} catch (error) {
  console.warn(`Firebase push disabled: ${error.message}`);
}

const cleanList = (value, max = 50) => Array.isArray(value)
  ? [...new Set(value.map((item) => String(item).trim()).filter(Boolean))].slice(0, max)
  : [];

export async function savePushSubscription(input, userId = null) {
  const token = String(input?.token ?? '').trim();
  if (token.length < 20 || token.length > 4096) return null;
  const teams = Array.isArray(input.teams) ? input.teams : [];
  const leagues = Array.isArray(input.leagues) ? input.leagues : [];
  const values = {
    teamIds: cleanList(teams.map((item) => item?.id)),
    teamNames: cleanList(teams.map((item) => item?.name)),
    leagueSlugs: cleanList(leagues.map((item) => item?.slug)),
    leagueNames: cleanList(leagues.map((item) => item?.name)),
  };
  const enabled = (key) => input[key] !== false;
  await db.query(`INSERT INTO push_subscriptions (
      token, user_id, team_ids, team_names, league_slugs, league_names,
      reminder_minutes, notify_reminder, notify_started, notify_goals,
      notify_ended, notify_highlights, notify_news, updated_at
    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,now())
    ON CONFLICT (token) DO UPDATE SET
      user_id = EXCLUDED.user_id, team_ids = EXCLUDED.team_ids,
      team_names = EXCLUDED.team_names, league_slugs = EXCLUDED.league_slugs,
      league_names = EXCLUDED.league_names, reminder_minutes = EXCLUDED.reminder_minutes,
      notify_reminder = EXCLUDED.notify_reminder, notify_started = EXCLUDED.notify_started,
      notify_goals = EXCLUDED.notify_goals, notify_ended = EXCLUDED.notify_ended,
      notify_highlights = EXCLUDED.notify_highlights, notify_news = EXCLUDED.notify_news,
      updated_at = now()`, [
    token, userId, values.teamIds, values.teamNames, values.leagueSlugs,
    values.leagueNames, input.reminderMinutes === 15 ? 15 : 30,
    enabled('matchReminder'), enabled('matchStarted'), enabled('goals'),
    enabled('matchEnded'), enabled('highlights'), enabled('breakingNews')
  ]);
  return { registered: true };
}

export async function removePushSubscription(token) {
  await db.query('DELETE FROM push_subscriptions WHERE token = $1', [token]);
}

async function claim(key) {
  const { rowCount } = await db.query(
    `INSERT INTO notification_deliveries (delivery_key) VALUES ($1)
     ON CONFLICT DO NOTHING`, [key]
  );
  return rowCount === 1;
}

const normalized = (value) => String(value ?? '').toLocaleLowerCase('vi');
const related = (subscription, names, league) => {
  const targets = [...subscription.team_names, ...subscription.league_names]
    .map(normalized).filter(Boolean);
  const haystack = [...names, league].map(normalized).join(' ');
  return targets.some((target) => haystack.includes(target) || target.includes(haystack));
};

async function send({ key, type, title, body, route, names = [], league = '' }) {
  if (!messaging || !await claim(key)) return;
  const flag = {
    started: 'notify_started', goal: 'notify_goals', ended: 'notify_ended',
    highlight: 'notify_highlights', news: 'notify_news'
  }[type];
  if (!flag) return;
  const { rows } = await db.query(`SELECT token, team_names, league_names
    FROM push_subscriptions WHERE ${flag} AND updated_at > now() - interval '180 days'`);
  const recipients = rows.filter((row) => related(row, names, league));
  for (let offset = 0; offset < recipients.length; offset += 500) {
    const tokens = recipients.slice(offset, offset + 500).map((row) => row.token);
    if (!tokens.length) continue;
    const response = await messaging.sendEachForMulticast({
      tokens,
      notification: { title, body },
      data: { route, type },
      android: { priority: 'high', notification: { channelId: 'live_updates' } }
    });
    const invalid = response.responses.flatMap((item, index) =>
      item.error?.code?.includes('registration-token-not-registered') ? [tokens[index]] : []
    );
    if (invalid.length) await db.query('DELETE FROM push_subscriptions WHERE token = ANY($1)', [invalid]);
  }
}

export async function notifyMatch(match) {
  if (!match) return;
  const home = match.homeTeam?.name ?? '';
  const away = match.awayTeam?.name ?? '';
  const score = `${match.homeScore ?? 0}–${match.awayScore ?? 0}`;
  const base = { names: [home, away], league: match.league, route: `/match/${encodeURIComponent(match.id)}` };
  if (match.status === 'FINISHED') {
    return send({ ...base, key: `match:${match.id}:ended`, type: 'ended', title: `Kết thúc: ${home} ${score} ${away}`, body: match.league });
  }
  if (match.status !== 'LIVE') return;
  const latestScore = match.events?.find((event) => event.type === 'SCORE');
  if (latestScore && (match.homeScore ?? 0) + (match.awayScore ?? 0) > 0) {
    return send({ ...base, key: `match:${match.id}:goal:${score}`, type: 'goal', title: `Bàn thắng! ${home} ${score} ${away}`, body: latestScore.text || match.league });
  }
  return send({ ...base, key: `match:${match.id}:started`, type: 'started', title: `Trận đấu bắt đầu: ${home} – ${away}`, body: match.league });
}

export function notifyArticle(article) {
  return send({
    key: `news:${article.id}`, type: 'news', title: 'Tin nóng ArenaHub',
    body: article.title, route: `/article/${encodeURIComponent(article.id)}`,
    names: article.tags ?? [], league: article.league ?? ''
  });
}

export function notifyHighlight(video) {
  return send({
    key: `highlight:${video.videoId}`, type: 'highlight', title: 'Highlight mới',
    body: video.title, route: `/video/${encodeURIComponent(video.videoId)}`,
    names: [video.title], league: video.league
  });
}
