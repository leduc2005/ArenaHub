import { createHash } from 'node:crypto';
import Parser from 'rss-parser';
import sanitize from 'sanitize-html';
import { db, saveArticle, saveMatch } from './db.js';
import { dayKey } from './demo.js';

const namedEntities = {
  amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", nbsp: ' ',
  ndash: '–', mdash: '—', hellip: '…', lsquo: '‘', rsquo: '’', ldquo: '“', rdquo: '”',
  agrave: 'à', aacute: 'á', acirc: 'â', atilde: 'ã', egrave: 'è', eacute: 'é', ecirc: 'ê',
  igrave: 'ì', iacute: 'í', icirc: 'î', ograve: 'ò', oacute: 'ó', ocirc: 'ô', otilde: 'õ',
  ugrave: 'ù', uacute: 'ú', ucirc: 'û', yacute: 'ý',
  Agrave: 'À', Aacute: 'Á', Acirc: 'Â', Atilde: 'Ã', Egrave: 'È', Eacute: 'É', Ecirc: 'Ê',
  Igrave: 'Ì', Iacute: 'Í', Icirc: 'Î', Ograve: 'Ò', Oacute: 'Ó', Ocirc: 'Ô', Otilde: 'Õ',
  Ugrave: 'Ù', Uacute: 'Ú', Ucirc: 'Û', Yacute: 'Ý',
};

export function decodeEntities(value) {
  return String(value ?? '')
    .replace(/&#x([0-9a-f]+);/gi, (_, hex) => {
      const code = parseInt(hex, 16);
      return Number.isFinite(code) ? String.fromCodePoint(code) : '';
    })
    .replace(/&#(\d+);/g, (_, dec) => {
      const code = parseInt(dec, 10);
      return Number.isFinite(code) ? String.fromCodePoint(code) : '';
    })
    .replace(/&([a-zA-Z]+);/g, (full, name) => namedEntities[name] ?? full);
}

export const plain = (value) => decodeEntities(
  sanitize(String(value ?? ''), { allowedTags: [], allowedAttributes: {} })
).replace(/\s+/g, ' ').trim();

const safeHtml = (value) => sanitize(decodeEntities(String(value ?? '')), {
  allowedTags: ['p', 'br', 'strong', 'em', 'b', 'i', 'ul', 'ol', 'li', 'blockquote'],
  allowedAttributes: {}
}).trim();

const footballTerms = /bóng đá|ngoại hạng anh|premier league|champions league|\bucl\b|la liga|laliga|bundesliga|serie a|ligue 1|v-league|world cup|euro|uefa|fifa|arsenal|man utd|man united|man city|liverpool|chelsea|real madrid|barcelona|bayern|inter|milan|psg|đội tuyển việt nam|u23|u17|vff|aff|asean/iu;
const vnFootballTerms = /việt nam|v-league|vff|hà nội|công an hà nội|thể công|nam định|hagl|quang hải|tiến linh|xuân son|kim sang|u23 việt nam|u17 việt nam|đông nam á|aff|asean/iu;

const valorantTerms = /\bvalorant\b|\bvct\b|vct pacific|vct americas|vct emea|vct masters|valorant champions|paper rex|\bprx\b|\bdrx\b|\bsentinels\b|\bfnatic\b.*valorant|tenz|aspas|crazyguy|zmjjkk/iu;
const aovTerms = /liên quân|đấu trường danh vọng|\bđtdv\b|\baic\b|\bapl\b|arena of valor|\baov\b|saigon phantom|\bsgp\b|fpt x flash|team flash.*liên quân|buriram united|one star|lai bâng|nunu|maris|\bgcs\b|\brpl\b/iu;
const lolTerms = /liên minh huyền thoại|\blmht\b|league of legends|\blck\b|\blpl\b|\bvcs\b|\blec\b|\blta\b|\blcp\b|\bmsi\b|\bworlds\b|cktg|\bt1\b|gen\.?g|\bg2\b|faker|chovy|gumayusi|zeus|keria|gam esports|vikings esports/iu;
const esportsTerms = new RegExp(
  `${valorantTerms.source}|${aovTerms.source}|${lolTerms.source}|\\be-?sports?\\b|thể thao điện tử|đấu trường sinh tồn|the international|counter-strike major|\\bcs2\\b|pubg mobile`,
  'iu'
);

export function detectGame(category, text, defaultGame) {
  if (category === 'Football') return 'Football';
  if (defaultGame && ['LoL', 'Valorant', 'AoV'].includes(defaultGame)) return defaultGame;
  if (valorantTerms.test(text)) return 'Valorant';
  if (aovTerms.test(text)) return 'AoV';
  if (lolTerms.test(text)) return 'LoL';
  return 'LoL';
}

export function detectTags(category, game, text) {
  const tags = new Set();
  if (game && game !== 'Football') tags.add(game);
  const teams = [
    'Real Madrid', 'Barcelona', 'Man City', 'Arsenal', 'Man United', 'Liverpool', 'Chelsea', 'Bayern Munich',
    'T1', 'Gen.G', 'G2', 'Fnatic', 'GAM',
    'Paper Rex', 'Sentinels', 'DRX',
    'Saigon Phantom', 'FPT x Flash', 'Team Flash',
  ];
  const lower = text.toLowerCase();
  for (const team of teams) {
    if (lower.includes(team.toLowerCase())) tags.add(team);
  }
  if (category === 'Football' && vnFootballTerms.test(text)) tags.add('Việt Nam');
  return [...tags];
}

const vietnameseFeeds = [
  // Bóng đá Việt Nam
  { publisher: 'Báo điện tử VTV', domain: 'vtv.vn', url: 'https://vtv.vn/rss/the-thao/bong-da-trong-nuoc.rss', category: 'Football', region: 'VN', game: 'Football' },
  { publisher: 'Báo Thanh Niên', domain: 'thanhnien.vn', url: 'https://thanhnien.vn/rss/the-thao/bong-da-viet-nam.rss', category: 'Football', region: 'VN', game: 'Football' },
  // Bóng đá Quốc tế (tiếng Việt)
  { publisher: 'Báo điện tử VTV', domain: 'vtv.vn', url: 'https://vtv.vn/rss/the-thao/bong-da-quoc-te.rss', category: 'Football', region: 'INTL', game: 'Football' },
  { publisher: 'Báo Thanh Niên', domain: 'thanhnien.vn', url: 'https://thanhnien.vn/rss/the-thao/bong-da-quoc-te.rss', category: 'Football', region: 'INTL', game: 'Football' },
  {
    publisher: 'VnExpress Thể thao', domain: 'vnexpress.net', url: 'https://vnexpress.net/rss/the-thao.rss',
    category: 'Football', game: 'Football',
    matches: (title, summary) => footballTerms.test(`${title} ${summary}`),
    resolveRegion: (title, summary) => (vnFootballTerms.test(`${title} ${summary}`) ? 'VN' : 'INTL')
  },
  // Esports Việt Nam (LMHT, Valorant, Liên Quân)
  { publisher: 'Báo điện tử VTV', domain: 'vtv.vn', url: 'https://vtv.vn/rss/the-thao/the-thao-dien-tu.rss', category: 'Esports', region: 'VN' },
  {
    publisher: 'Báo Thanh Niên', domain: 'thanhnien.vn', url: 'https://thanhnien.vn/rss/cong-nghe/game.rss',
    category: 'Esports', region: 'VN',
    matches: (title, summary) => esportsTerms.test(`${title} ${summary}`)
  },
  { publisher: 'GameK Esports', domain: 'gamek.vn', url: 'https://gamek.vn/esport.rss', category: 'Esports', region: 'VN' },
];

const internationalFeeds = [
  // Bóng đá Quốc tế (tiếng Anh)
  { publisher: 'BBC Sport Football', url: 'https://feeds.bbci.co.uk/sport/football/rss.xml', category: 'Football', region: 'INTL', game: 'Football' },
  { publisher: 'ESPN Soccer', url: 'https://www.espn.com/espn/rss/soccer/news', category: 'Football', region: 'INTL', game: 'Football' },
  { publisher: 'The Guardian Football', url: 'https://www.theguardian.com/football/rss', category: 'Football', region: 'INTL', game: 'Football' },
  // Esports Quốc tế (tiếng Anh: LoL, Valorant, tổng hợp)
  { publisher: 'Dexerto LoL', url: 'https://www.dexerto.com/league-of-legends/feed/', category: 'Esports', region: 'INTL', game: 'LoL' },
  { publisher: 'Dexerto Valorant', url: 'https://www.dexerto.com/valorant/feed/', category: 'Esports', region: 'INTL', game: 'Valorant' },
  { publisher: 'Esports.net', url: 'https://www.esports.net/feed/', category: 'Esports', region: 'INTL' },
];

function publicUrl(value) {
  try {
    const url = new URL(value);
    return ['http:', 'https:'].includes(url.protocol) ? url.href : undefined;
  } catch {
    return undefined;
  }
}

export function extractThumbnail(item) {
  if (item.enclosure?.url && (!item.enclosure.type || item.enclosure.type.startsWith('image/'))) {
    const url = publicUrl(item.enclosure.url);
    if (url) return url;
  }
  const mediaContent = item['media:content'];
  const mediaThumb = item['media:thumbnail'];
  const mediaUrl = (Array.isArray(mediaContent) ? mediaContent[0]?.$?.url : mediaContent?.$?.url)
    || (Array.isArray(mediaThumb) ? mediaThumb[0]?.$?.url : mediaThumb?.$?.url);
  if (mediaUrl) {
    const url = publicUrl(mediaUrl);
    if (url) return url;
  }
  const rawHtml = String(item['content:encoded'] || item.content || item.summary || item.description || '');
  const match = rawHtml.match(/<img[^>]+src=["']([^"']+)["']/i);
  return match ? publicUrl(match[1]) : undefined;
}

async function importRss({ url, category, publisher, domain, region, game, matches, resolveRegion }, notify) {
  const parser = new Parser({
    timeout: 12000,
    headers: { 'User-Agent': 'ArenaHub/1.0 (+https://arenahub.local)' },
    customFields: { item: ['media:content', 'media:thumbnail', 'description'] }
  });
  const feed = await parser.parseURL(url);
  let saved = 0;
  for (const item of feed.items) {
    let sourceUrl = publicUrl(item.link);
    const title = plain(item.title);
    const rawContent = item['content:encoded'] || item.content || item.summary || item.description || '';
    const snippet = plain(item.contentSnippet || item.summary || rawContent);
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
    const cleanedHtml = safeHtml(rawContent);
    const contentHtml = cleanedHtml.length > 20 ? cleanedHtml : (summary ? `<p>${summary}</p>` : '');
    const wordCount = plain(contentHtml).split(/\s+/).filter(Boolean).length;
    const combinedText = `${title} ${summary}`;
    const detectedGame = detectGame(category, combinedText, game);
    const detectedRegion = resolveRegion ? resolveRegion(title, summary) : (region || 'INTL');
    const tags = detectTags(category, detectedGame, combinedText);
    const id = 'rss-' + createHash('sha256').update(sourceUrl).digest('hex').slice(0, 24);
    const publishedAt = new Date(item.isoDate || item.pubDate);
    const article = {
      id,
      publishedAt: Number.isNaN(+publishedAt) ? new Date() : publishedAt,
      sourceUrl,
      title,
      category,
      game: detectedGame,
      region: detectedRegion,
      tags,
      summary,
      sourceName: publisher || plain(feed.title) || 'RSS',
      thumbnailUrl: extractThumbnail(item),
      contentHtml,
      readingTimeMinutes: Math.max(1, Math.ceil(wordCount / 200))
    };
    const inserted = await saveArticle(article);
    if (inserted && notify) await notify(article);
    if (++saved >= 25) break;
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
  const from = dayKey(new Date(now - 7 * 86400000));
  const to = dayKey(new Date(now + 7 * 86400000));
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
      sportType: 'Football',
      game: 'Football',
      league: item.competition.code === 'PD' ? 'LaLiga' : item.competition.name,
      leagueCode: item.competition.code,
      startTime: item.utcDate,
      status,
      source: 'Football-Data.org',
      sourceUrl: 'https://www.football-data.org/',
      sourceUpdatedAt: item.lastUpdated ?? null,
      phase: item.status,
      homeTeam: team(item.homeTeam),
      awayTeam: team(item.awayTeam),
      minute: item.minute ?? null,
      homeScore: item.score?.fullTime?.home ?? null,
      awayScore: item.score?.fullTime?.away ?? null,
      eventFeeds: footballDataEvents(item)
    });
    if (match) publish(match);
  }
}

const pandaStatus = { running: 'LIVE', not_started: 'UPCOMING', finished: 'FINISHED' };
const pandaGames = [
  ['lol', 'LoL', 'LoL Esports'],
  ['valorant', 'Valorant', 'VCT'],
  ['kog', 'AoV', 'AoV / KoG'],
];

async function importPandaScore(token, publish) {
  for (const [slug, game, fallbackLeague] of pandaGames) {
    for (const bucket of ['running', 'upcoming', 'past']) {
      const url = `https://api.pandascore.co/${slug}/matches/${bucket}?per_page=20`;
      const response = await fetch(url, {
        headers: { Authorization: `Bearer ${token}` },
        signal: AbortSignal.timeout(15000)
      });
      if (!response.ok) throw new Error(`PandaScore ${slug}/${bucket} HTTP ${response.status}`);
      const list = await response.json();
      if (!Array.isArray(list)) continue;
      for (const item of list) {
        const status = pandaStatus[item.status];
        const oppA = item.opponents?.[0]?.opponent;
        const oppB = item.opponents?.[1]?.opponent;
        if (!status || !oppA || !oppB || !(item.begin_at || item.scheduled_at)) continue;
        const resultA = item.results?.find((r) => r.team_id === oppA.id)?.score ?? null;
        const resultB = item.results?.find((r) => r.team_id === oppB.id)?.score ?? null;
        const match = await saveMatch({
          id: `ps-${item.id}`,
          sportType: 'Esports',
          game,
          league: item.league?.name || fallbackLeague,
          leagueCode: item.league?.slug?.toUpperCase().slice(0, 8) || game.toUpperCase(),
          startTime: item.begin_at || item.scheduled_at,
          status,
          source: 'PandaScore',
          sourceUpdatedAt: item.modified_at ?? new Date().toISOString(),
          homeTeam: {
            name: oppA.name || 'TBD',
            code: (oppA.acronym || oppA.name || 'TBD').slice(0, 5).toUpperCase(),
            logoUrl: publicUrl(oppA.image_url)
          },
          awayTeam: {
            name: oppB.name || 'TBD',
            code: (oppB.acronym || oppB.name || 'TBD').slice(0, 5).toUpperCase(),
            logoUrl: publicUrl(oppB.image_url)
          },
          minuteOrGame: status === 'LIVE' && item.number_of_games ? `Bo${item.number_of_games}` : null,
          homeScore: status === 'UPCOMING' ? null : resultA,
          awayScore: status === 'UPCOMING' ? null : resultB,
        });
        if (match) publish(match);
      }
    }
  }
}

export function scheduleImports(publish, notifyArticle) {
  const customFeeds = [
    { category: 'Football', region: 'INTL', game: 'Football', url: process.env.FOOTBALL_RSS_URL },
    { category: 'Esports', region: 'INTL', url: process.env.ESPORTS_RSS_URL },
  ].filter(({ url }) => url);
  const defaults = [
    ...(process.env.VN_NEWS_ENABLED === 'false' ? [] : vietnameseFeeds),
    ...(process.env.INTL_NEWS_ENABLED === 'false' ? [] : internationalFeeds),
  ];
  const extra = customFeeds.filter(({ url }) => !defaults.some((feed) => feed.url === url));
  const jobs = [
    ...[...defaults, ...extra].map((feed) =>
      [`RSS ${feed.publisher || 'ngoài'} (${feed.category}/${feed.region || 'ALL'})`, () => importRss(feed, notifyArticle), 900_000]),
  ];
  const token = process.env.FOOTBALL_DATA_TOKEN;
  if (token) jobs.unshift(['Football-data', () => importMatches(token, publish), 60_000]);
  const pandaToken = process.env.PANDASCORE_TOKEN;
  if (pandaToken) jobs.unshift(['PandaScore Esports', () => importPandaScore(pandaToken, publish), 90_000]);
  for (const [index, [name, run, interval]] of jobs.entries()) {
    let failures = 0;
    const refresh = async () => {
      try { await run(); failures = 0; }
      catch (error) { failures++; console.warn(`Đồng bộ ${name}: ${error.message}`); }
      setTimeout(refresh, interval * 2 ** Math.min(failures, 4)).unref();
    };
    setTimeout(refresh, index * 900).unref();
  }
}
