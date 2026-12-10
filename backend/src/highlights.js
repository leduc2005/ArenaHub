import Parser from 'rss-parser';
import { db } from './db.js';
import { decodeEntities } from './sources.js';

const rejectNoisePattern = /#shorts|talk sports?|football vibe|livestream|dances|bản tin|bánh giày|mock draft|tưởng tượng/i;
const footballHighlightPattern = /highlights?|tổng hợp|bàn thắng|full trận|vòng\s*\d+|ngoại hạng anh|\bucl\b|champions league|v-league|fa cup|cup/i;
const esportsHighlightPattern = /highlights?|finals?|chung kết|\bvs\.?\b|ván\s*\d|game\s*\d|plays|recap|clutch|ace|\bvcs\b|\blck\b|\bvct\b|\baic\b|\bapl\b|đtdv|worlds|rampage|bo5|bo3|trailer/i;

export function isValidHighlightTitle(title, category) {
  const clean = decodeEntities(title || '').trim();
  if (!clean || rejectNoisePattern.test(clean)) return false;
  return category === 'Esports'
    ? esportsHighlightPattern.test(clean)
    : footballHighlightPattern.test(clean);
}

// 100% live-verified channels accessible & embeddable in Vietnam (playableInEmbed=true)
const channels = [
  // Bóng đá (bản quyền tại Việt Nam — không bị geo-block)
  ['UC9xeuekJd88ku9LDcmGdUOA', 'Football', 'Football', 'Ngoại hạng Anh', 'Kplus Sports'],
  ['UCFT8xSYCzdRhef830ezgWKQ', 'Football', 'Football', 'UEFA Champions League', 'TV360 Football News'],
  ['UC4LvrpNXujjbGOS4RDvr41g', 'Football', 'Football', 'Bóng đá Châu Âu', 'FPT Bóng Đá'],
  ['UCljFFNaQoJWeP91Bz4m_3bw', 'Football', 'Football', 'Bóng đá Việt Nam', 'FPT Bóng Đá Việt'],
  ['UCIWo7q6irZUBaoPOrlf5IVw', 'Football', 'Football', 'Bóng đá Quốc tế', 'ON Sports'],
  // Esports – LMHT (LoL)
  ['UChHRanDWBQbCAs9wKRxcTCw', 'Esports', 'LoL', 'VCS', 'VCS LMHT'],
  ['UCKVlixycWmapnGQ_wht4cHQ', 'Esports', 'LoL', 'LCK', 'LCK Global'],
  ['UCvqRdlKsE5Q8mf8YXbdIJLw', 'Esports', 'LoL', 'Worlds', 'LoL Esports'],
  // Esports – Valorant
  ['UCcr4x4DBzRD0871Vq9QyyaA', 'Esports', 'Valorant', 'VCT Vietnam', 'VCT Vietnam'],
  ['UCA8fUfoBLWyUpAZTbXB0uoA', 'Esports', 'Valorant', 'VCT Pacific', 'VCT Pacific'],
  ['UCA1d3HFGFUmkKr2JIUA5Vlw', 'Esports', 'Valorant', 'VCT Global', 'VALORANT Champions Tour'],
  // Esports – Liên Quân Mobile (AoV)
  ['UCpnQwjzvDm1MOMtZV2zkVpA', 'Esports', 'AoV', 'ĐTDV / AIC', 'Liên Quân Mobile eSports'],
];

const parser = new Parser({ timeout: 12000, customFields: { item: ['yt:videoId'] } });

// Curated seed highlights verified playableInEmbed=true in Vietnam
const curated = [
  ['cCAkAomXO3w', 'Highlight | Arsenal - Aston Villa | Ngoại Hạng Anh', 'Football', 'Football', 'Ngoại hạng Anh', 'Kplus Sports', '2026-11-30T19:00:00Z'],
  ['dJGWLmwsGT8', 'Highlight | Man United - Wolves | Vòng 19 Ngoại Hạng Anh', 'Football', 'Football', 'Ngoại hạng Anh', 'Kplus Sports', '2026-11-29T20:00:00Z'],
  ['iNq4MNIcxqQ', 'Real Madrid vs Bayern Munich | UEFA Champions League', 'Football', 'Football', 'UEFA Champions League', 'TV360 Football News', '2026-11-28T21:00:00Z'],
  ['_NIUaC0OhLo', 'Atletico Madrid vs Barcelona | UEFA Champions League', 'Football', 'Football', 'UEFA Champions League', 'TV360 Football News', '2026-11-27T21:00:00Z'],
  ['_0Zst-sZBro', 'HIGHLIGHTS: Coventry City - Ipswich Town | Bóng đá Anh', 'Football', 'Football', 'Bóng đá Châu Âu', 'FPT Bóng Đá', '2026-11-26T18:00:00Z'],
  ['OYQoIcZVZm8', 'HIGHLIGHTS | MVKA vs SGW | VCS 2026 Finals - Chung Kết Tổng', 'Esports', 'LoL', 'VCS', 'VCS LMHT', '2026-11-25T16:00:00Z'],
  ['Qo5Yh0-emtI', 'BACKLINE RAMPAGE | LCK Esports Highlights', 'Esports', 'LoL', 'LCK', 'LCK Global', '2026-11-24T12:00:00Z'],
  ['E9-NRl_DmJM', '25 Peak VALORANT Plays from VCT 2026', 'Esports', 'Valorant', 'VCT Global', 'VALORANT Champions Tour', '2026-11-23T14:00:00Z'],
  ['Ljjosjs0oc8', 'VCT Pacific Recap - 4 Năm 9 Dấu Ấn', 'Esports', 'Valorant', 'VCT Pacific', 'VCT Vietnam', '2026-11-22T11:00:00Z'],
  ['UyiDw5Iefbg', 'SGP vs BRU | Cặp đấu oan gia ngõ hẹp AIC 2026', 'Esports', 'AoV', 'ĐTDV / AIC', 'Liên Quân Mobile eSports', '2026-11-21T15:00:00Z'],
];

const formatHighlight = (video) => ({
  ...video,
  title: decodeEntities(video.title),
  thumbnailUrl: `https://i.ytimg.com/vi/${video.videoId}/hqdefault.jpg`
});

async function saveVideo(id, title, category, game, league, channel, publishedAt) {
  const cleanTitle = decodeEntities(title || '').trim();
  if (typeof id !== 'string' || !/^[\w-]{11}$/.test(id) || !cleanTitle || !Number.isFinite(+new Date(publishedAt))) return null;
  const { rows } = await db.query(`INSERT INTO highlights (youtube_id, title, category, game, league, channel, published_at)
    VALUES ($1,$2,$3,$4,$5,$6,$7)
    ON CONFLICT (youtube_id) DO UPDATE SET
      title = EXCLUDED.title,
      category = EXCLUDED.category,
      game = EXCLUDED.game,
      league = EXCLUDED.league,
      channel = EXCLUDED.channel
    RETURNING (xmax = 0) AS inserted`,
  [id, cleanTitle.slice(0, 240), category, game, league, channel, publishedAt]);
  return rows[0]?.inserted ? {
    videoId: id, title: cleanTitle.slice(0, 240), category, game, league, channel, publishedAt
  } : null;
}

export async function seedHighlights() {
  // Remove highlights from retired or geo-blocked channels kept in older volumes
  const activeChannels = channels.map(([, , , , name]) => name);
  await db.query(`DELETE FROM highlights WHERE NOT (channel = ANY($1::text[]))`, [activeChannels]);
  // Normalize existing rows so every channel matches its canonical category and game
  for (const [, category, game, , channel] of channels) {
    await db.query(
      `UPDATE highlights SET category = $1, game = $2
       WHERE channel = $3 AND (category <> $1 OR game <> $2)`,
      [category, game, channel]
    );
  }
  for (const video of curated) {
    await db.query(`INSERT INTO highlights (youtube_id, title, category, game, league, channel, published_at)
      VALUES ($1,$2,$3,$4,$5,$6,$7)
      ON CONFLICT (youtube_id) DO UPDATE SET
        title = EXCLUDED.title,
        category = EXCLUDED.category,
        game = EXCLUDED.game,
        league = EXCLUDED.league,
        channel = EXCLUDED.channel`, video);
  }
}

export function scheduleHighlights(notifyHighlight) {
  for (const [index, [channelId, category, game, league, channel]] of channels.entries()) {
    let failures = 0;
    async function sync() {
      try {
        const url = `https://www.youtube.com/feeds/videos.xml?channel_id=${channelId}`;
        const feed = await parser.parseURL(url);
        for (const item of feed.items) {
          if (!isValidHighlightTitle(item.title, category)) continue;
          const id = item['yt:videoId'] ?? item.id?.replace(/^yt:video:/, '');
          const video = await saveVideo(id, item.title, category, game, league, channel, item.isoDate ?? item.pubDate);
          if (video && notifyHighlight) await notifyHighlight(video);
        }
        failures = 0;
      } catch (error) {
        console.warn(`YouTube (${channel}): ${error.message}`);
        failures++;
      }
      setTimeout(sync, Math.min(1800000, 300000 * 2 ** Math.min(failures, 3))).unref();
    }
    setTimeout(sync, index * 1200).unref();
  }
}

export async function listHighlights({ category = '', game = '', league = '', page = 1 }) {
  const normalizedCategory = ['Football', 'Esports'].includes(category) ? category : '';
  const normalizedGame = ['Football', 'LoL', 'Valorant', 'AoV'].includes(game) ? game : '';
  const { rows } = await db.query(`SELECT youtube_id AS "videoId", title, category, game, league, channel, published_at AS "publishedAt"
    FROM highlights
    WHERE ($1 = '' OR category = $1)
      AND ($2 = '' OR game = $2)
      AND ($3 = '' OR league = $3)
    ORDER BY published_at DESC, youtube_id LIMIT 21 OFFSET $4`,
  [normalizedCategory, normalizedGame, league, (page - 1) * 20]);
  const { rows: leagues } = await db.query(
    `SELECT DISTINCT league FROM highlights
     WHERE ($1 = '' OR category = $1) AND ($2 = '' OR game = $2)
     ORDER BY league`,
    [normalizedCategory, normalizedGame]
  );
  return {
    items: rows.slice(0, 20).map(formatHighlight),
    leagues: leagues.map((row) => row.league),
    hasMore: rows.length > 20
  };
}

export async function getHighlight(videoId) {
  const { rows } = await db.query(
    `SELECT youtube_id AS "videoId", title, category, game, league, channel, published_at AS "publishedAt"
     FROM highlights WHERE youtube_id = $1`,
    [videoId]
  );
  if (!rows.length) return null;
  const video = formatHighlight(rows[0]);
  const { rows: related } = await db.query(
    `SELECT youtube_id AS "videoId", title, category, game, league, channel, published_at AS "publishedAt"
     FROM highlights
     WHERE youtube_id <> $1
     ORDER BY (game = $2) DESC, (category = $3) DESC, (league = $4) DESC, published_at DESC, youtube_id
     LIMIT 6`,
    [videoId, video.game, video.category, video.league]
  );
  return { ...video, related: related.map(formatHighlight) };
}
