import { createHash } from 'node:crypto';
import Parser from 'rss-parser';
import sanitize from 'sanitize-html';
import { db, saveArticle, saveMatch } from './db.js';
import { dayKey } from './demo.js';

const textEntities = { amp: '&', lt: '<', gt: '>' };
export const plain = (value) => sanitize(String(value ?? ''), { allowedTags: [], allowedAttributes: {} })
  .replace(/&(amp|lt|gt);/g, (_, name) => textEntities[name])
  .replace(/\s+/g, ' ')
  .trim();

const esportsTerms = /\be-?sports?\b|thể thao điện tử|\b(?:LCK|LPL|LCP|VCS|VCT|MSI|LTA|LEC)\b|đấu trường danh vọng|đấu trường sinh tồn|\bworlds\b|\bvalorant champions\b|\bthe international\b|\bcounter-strike major\b/iu;
const vietnameseFeeds = [
  { publisher: 'Báo điện tử VTV', domain: 'vtv.vn', url: 'https://vtv.vn/rss/the-thao/the-thao-dien-tu.rss', category: 'Esports' },
  { publisher: 'Báo Thanh Niên', domain: 'thanhnien.vn', url: 'https://thanhnien.vn/rss/cong-nghe/game.rss',
    category: 'Esports', matches: (title, summary) => esportsTerms.test(`${title} ${summary}`) },
  { publisher: 'Báo điện tử VTV', domain: 'vtv.vn', url: 'https://vtv.vn/rss/the-thao/bong-da-trong-nuoc.rss', category: 'Football' },
  { publisher: 'Báo Thanh Niên', domain: 'thanhnien.vn', url: 'https://thanhnien.vn/rss/the-thao/bong-da-viet-nam.rss', category: 'Football' },
];

function publicUrl(value) {
  try {
    const url = new URL(value);
    return ['http:', 'https:'].includes(url.protocol) ? url.href : undefined;
  } catch {
    return undefined;
  }
}

async function importRss({ url, category, publisher, domain, matches }) {
  const feed = await new Parser({ timeout: 10000 }).parseURL(url);
  let saved = 0;
  for (const item of feed.items) {
    let sourceUrl = publicUrl(item.link);
    const title = plain(item.title);
    const snippet = plain(item.contentSnippet || item.summary || item.content);
    if (!sourceUrl || !title) continue;
    if (matches && !matches(title, snippet)) continue;
    if (domain) {
      const canonical = new URL(sourceUrl);
      if (canonical.hostname !== domain && canonical.hostname !== `www.${domain}`) continue;
      canonical.hash = '';
      for (const key of [...canonical.searchParams.keys()]) {
        if (key.startsWith('utm_')) canonical.searchParams.delete(key);
      }
      sourceUrl = canonical.href;
    }
    const summary = snippet.length > 450 ? snippet.slice(0, 447).replace(/\s+\S*$/, '') + '…' : snippet;
    const id = 'rss-' + createHash('sha256').update(sourceUrl).digest('hex').slice(0, 24);
    const publishedAt = new Date(item.isoDate || item.pubDate);
    await saveArticle({
      id, publishedAt: Number.isNaN(+publishedAt) ? new Date() : publishedAt,
      sourceUrl, title, category, summary, sourceName: publisher || plain(feed.title) || 'RSS',
      thumbnailUrl: !publisher && item.enclosure?.type?.startsWith('image/')
        ? publicUrl(item.enclosure.url) : undefined,
      contentHtml: '',
      readingTimeMinutes: 1
    });
    if (++saved >= 30) break;
  }
}

const statuses = {
  TIMED: 'UPCOMING', SCHEDULED: 'UPCOMING', IN_PLAY: 'LIVE', PAUSED: 'LIVE', FINISHED: 'FINISHED'
};
const clock = ({ minute, injuryTime }) => ({ minute: minute ?? null, addedTime: injuryTime ?? null });
const teamName = (event) => event.team?.shortName || event.team?.name;
const eventText = (...parts) => parts.filter(Boolean).join(' · ');

function footballDataEvents(item) {
  const feeds = {};
  if (Array.isArray(item.goals)) feeds.goals = item.goals.map((goal) => ({
    ...clock(goal), type: 'SCORE',
    homeScore: goal.score?.home ?? null, awayScore: goal.score?.away ?? null,
    text: eventText(
      goal.scorer?.name || 'Bàn thắng', teamName(goal),
      goal.type === 'OWN' ? 'Phản lưới' : goal.type === 'PENALTY' ? 'Phạt đền' : null,
      Number.isInteger(goal.score?.home) && Number.isInteger(goal.score?.away)
        ? `${goal.score.home}–${goal.score.away}` : null
    )
  })).reverse();
  if (Array.isArray(item.bookings)) feeds.bookings = item.bookings.map((booking) => {
    const [type, label] = ({
      YELLOW: ['YELLOW_CARD', 'Thẻ vàng'],
      RED: ['RED_CARD', 'Thẻ đỏ'],
      YELLOW_RED: ['RED_CARD', 'Thẻ vàng thứ hai']
    })[booking.card] ?? ['CARD', 'Thẻ phạt'];
    return { ...clock(booking), type, text: eventText(label, booking.player?.name, teamName(booking)) };
  }).reverse();
  if (Array.isArray(item.substitutions)) feeds.substitutions = item.substitutions.map((sub) => ({
    ...clock(sub), type: 'SUBSTITUTION',
    text: eventText('Thay người', teamName(sub),
      sub.playerIn?.name && `${sub.playerIn.name} vào`,
      sub.playerOut?.name && `${sub.playerOut.name} ra`)
  })).reverse();
  return feeds;
}

async function importMatches(token, publish) {
  const now = Date.now();
  const from = dayKey(new Date(now - 172800000));
  const to = dayKey(new Date(now + 172800000));
  const response = await fetch(`https://api.football-data.org/v4/matches?dateFrom=${from}&dateTo=${to}`, {
    headers: {
      'X-Auth-Token': token,
      'X-Unfold-Goals': 'true',
      'X-Unfold-Bookings': 'true',
      'X-Unfold-Subs': 'true'
    },
    signal: AbortSignal.timeout(20000)
  });
  if (!response.ok) throw new Error(`Football-data HTTP ${response.status}`);
  const { matches } = await response.json();
  const team = (value) => ({
    name: value.shortName || value.name || 'Chưa xác định', code: value.tla,
    logoUrl: publicUrl(value.crest)
  });
  for (const item of matches) {
    const id = `fd-${item.id}`;
    const status = statuses[item.status];
    if (!status) {
      await db.query('UPDATE matches SET visible = false WHERE id = $1 AND NOT simulated', [id]);
      continue;
    }
    const match = await saveMatch({
      id,
      sportType: 'Football', league: item.competition.code === 'PD' ? 'LaLiga' : item.competition.name,
      leagueCode: item.competition.code, startTime: item.utcDate, status,
      source: 'Football-Data.org', sourceUrl: 'https://www.football-data.org/',
      sourceUpdatedAt: item.lastUpdated ?? null, phase: item.status,
      homeTeam: team(item.homeTeam), awayTeam: team(item.awayTeam), minute: item.minute ?? null,
      homeScore: item.score?.fullTime?.home ?? null, awayScore: item.score?.fullTime?.away ?? null,
      eventFeeds: footballDataEvents(item)
    });
    if (match) publish(match);
  }
}

export function scheduleImports(publish) {
  const customFeeds = [
    { category: 'Football', url: process.env.FOOTBALL_RSS_URL },
    { category: 'Esports', url: process.env.ESPORTS_RSS_URL },
  ].filter(({ url }) => url);
  const defaults = process.env.VN_NEWS_ENABLED === 'false' ? [] : vietnameseFeeds;
  const extra = customFeeds.filter(({ url }) => !defaults.some((feed) => feed.url === url))
    .map((custom) => vietnameseFeeds.find((feed) => feed.url === custom.url) ?? custom);
  const jobs = [
    ...[...defaults, ...extra].map((feed) =>
      [`RSS ${feed.publisher || 'ngoài'} (${feed.category})`, () => importRss(feed), 900_000]),
  ];
  const token = process.env.FOOTBALL_DATA_TOKEN;
  if (token) jobs.unshift(['Football-data', () => importMatches(token, publish), 60_000]);
  for (const [index, [name, run, interval]] of jobs.entries()) {
    let failures = 0;
    const refresh = async () => {
      try { await run(); failures = 0; }
      catch (error) { failures++; console.warn(`Đồng bộ ${name}: ${error.message}`); }
      setTimeout(refresh, interval * 2 ** Math.min(failures, 4)).unref();
    };
    setTimeout(refresh, index * 1200).unref();
  }
}
