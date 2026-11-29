import Parser from 'rss-parser';
import { db } from './db.js';

const matchHighlights = /\bhighlights?\b|\bresumen\b|\ball goals\b|\bzusammenfassung\b|\bspieltags? highlights?\b/i;
const channels = [
  ['UCG5qGWdu8nIRZqJ_GgDwQ-w', 'Premier League', 'Premier League'],
  ['UCNAf1k0yIjyGu3k9BwAg3lg', 'Premier League', 'Sky Sports Premier League'],
  ['UCTv-XvfzLX3i4IGWAm4sbmA', 'LaLiga', 'LALIGA'],
  ['UCnMoVIRPPjjzWhAUYdjVMLw', 'Bundesliga', 'Sky Sport Bundesliga'],
];
const parser = new Parser({ timeout: 12000, customFields: { item: ['yt:videoId'] } });

const curated = [
  ['a8-mx2O9FPs', 'Brighton 3–0 Arsenal | Premier League Highlights', 'Premier League', 'Sky Sports Premier League', '2026-09-19'],
  ['H3KClYYb2AM', 'FC Barcelona 6–1 Deportivo Alavés | Highlights', 'LaLiga', 'LALIGA', '2026-10-31'],
];

async function saveVideo(id, title, league, channel, publishedAt) {
  if (typeof id !== 'string' || !/^[\w-]{11}$/.test(id) || !title || !Number.isFinite(+new Date(publishedAt))) return;
  await db.query(`INSERT INTO highlights (youtube_id, title, league, channel, published_at)
    VALUES ($1,$2,$3,$4,$5) ON CONFLICT (youtube_id) DO UPDATE SET title = EXCLUDED.title`,
  [id, title.slice(0, 240), league, channel, publishedAt]);
}

export async function seedHighlights() {
  for (const video of curated) {
    await db.query(`INSERT INTO highlights (youtube_id, title, league, channel, published_at)
      VALUES ($1,$2,$3,$4,$5) ON CONFLICT (youtube_id) DO NOTHING`, video);
  }
}

export function scheduleHighlights() {
  for (const [index, [channelId, league, channel]] of channels.entries()) {
    let failures = 0;
    async function sync() {
      try {
        const url = `https://www.youtube.com/feeds/videos.xml?channel_id=${channelId}`;
        const feed = await parser.parseURL(url);
        for (const item of feed.items) {
          if (!matchHighlights.test(item.title)) continue;
          const id = item['yt:videoId'] ?? item.id?.replace(/^yt:video:/, '');
          await saveVideo(id, item.title, league, channel, item.isoDate ?? item.pubDate);
        }
        failures = 0;
      } catch (error) {
        console.warn(`YouTube (${channel}): ${error.message}`);
        failures++;
      }
      setTimeout(sync, Math.min(1800000, 300000 * 2 ** Math.min(failures, 3))).unref();
    }
    setTimeout(sync, index * 1400).unref();
  }
}

export async function listHighlights({ league, page }) {
  const { rows } = await db.query(`SELECT youtube_id AS "videoId", title, league, channel, published_at AS "publishedAt"
    FROM highlights WHERE ($1 = '' OR league = $1)
    ORDER BY published_at DESC, youtube_id LIMIT 21 OFFSET $2`, [league, (page - 1) * 20]);
  const { rows: leagues } = await db.query('SELECT DISTINCT league FROM highlights ORDER BY league');
  return {
    items: rows.slice(0, 20).map((video) => ({
      ...video, thumbnailUrl: `https://i.ytimg.com/vi/${video.videoId}/hqdefault.jpg`
    })),
    leagues: leagues.map((row) => row.league),
    hasMore: rows.length > 20
  };
}
