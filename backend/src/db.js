import pg from 'pg';
import { readFile } from 'node:fs/promises';
import { matchTimeline, mergeMatchDetails } from './match-events.js';

export const db = new pg.Pool({
  connectionString: process.env.DATABASE_URL,
  connectionTimeoutMillis: 5000,
  statement_timeout: 5000
});
db.on('error', (error) => console.error('PostgreSQL connection:', error.message));

export async function migrate() {
  await db.query(await readFile(new URL('./schema.sql', import.meta.url), 'utf8'));
}

export const publicUser = `id, email, display_name AS "displayName",
  favorite_sports AS "favoriteSports", favorite_teams AS "favoriteTeams", created_at AS "createdAt"`;
const articleColumns = `id, category, title, summary, tags, published_at AS "publishedAt", details`;
const matchColumns = `id, sport_type AS "sportType", league, start_time AS "startTime",
  status, simulated, revision, details`;

function unpack(row) {
  if (!row) return null;
  const { details, ...fields } = row;
  return { ...details, ...fields };
}

function unpackMatch(row) {
  if (!row) return null;
  const { eventFeeds, observedEvents, ...match } = unpack(row);
  return { ...match, events: matchTimeline(row.status, row.details) };
}

export async function saveArticle(article) {
  const { id, category, title, summary, tags = [], publishedAt, simulated = false, ...details } = article;
  const conflict = simulated ? 'DO NOTHING' : `DO UPDATE SET title = EXCLUDED.title,
    summary = EXCLUDED.summary, category = EXCLUDED.category, details = EXCLUDED.details`;
  await db.query(`INSERT INTO articles (id, category, title, summary, tags, published_at, simulated, details)
    VALUES ($1,$2,$3,$4,$5,$6,$7,$8) ON CONFLICT (id) ${conflict}`,
  [id, category, title, summary, tags, publishedAt, simulated, details]);
}

export async function listArticles({ demo, category, search, tags, page }) {
  const { rows } = await db.query(`SELECT page.*, (
      SELECT count(*)::int FROM article_comments c WHERE c.article_id = page.id
    ) AS "commentCount"
    FROM (
      SELECT ${articleColumns}, simulated FROM articles WHERE ($1 OR NOT simulated)
        AND ($2 = '' OR category = $2)
        AND ($3 = '' OR strpos(lower(title), lower($3)) > 0 OR strpos(lower(summary), lower($3)) > 0)
        AND (cardinality($4::text[]) = 0 OR tags && $4)
      ORDER BY simulated, published_at DESC, id LIMIT 21 OFFSET $5
    ) page ORDER BY simulated, "publishedAt" DESC, id`, [demo, category, search, tags, (page - 1) * 20]);
  return {
    items: rows.slice(0, 20).map(({ simulated, ...row }) => unpack(row)),
    page, hasMore: rows.length > 20
  };
}

export async function getArticle(id, demo) {
  const { rows } = await db.query(`SELECT ${articleColumns} FROM articles WHERE id = $1 AND ($2 OR NOT simulated)`, [id, demo]);
  return unpack(rows[0]);
}

export async function saveMatch(match) {
  const { id, sportType, league, startTime, status, ...providerData } = match;
  const snapshot = { status, ...providerData };
  const connection = await db.connect();
  try {
    await connection.query('BEGIN');
    const { rows: inserted } = await connection.query(
      `INSERT INTO matches (id,sport_type,league,start_time,status,details)
       VALUES ($1,$2,$3,$4,$5,$6) ON CONFLICT (id) DO NOTHING RETURNING ${matchColumns}`,
      [id, sportType, league, startTime, status, mergeMatchDetails(null, snapshot)]
    );
    let row = inserted[0];
    if (!row) {
      const { rows: [previous] } = await connection.query(
        'SELECT status, details FROM matches WHERE id = $1 AND NOT simulated FOR UPDATE', [id]
      );
      if (previous) {
        const details = mergeMatchDetails(previous, snapshot);
        const { rows: updated } = await connection.query(`UPDATE matches SET
          league = $2, start_time = $3, status = $4, details = $5, visible = true,
          revision = revision + 1
          WHERE id = $1 AND (league, start_time, status, details, visible)
            IS DISTINCT FROM ($2::text, $3::timestamptz, $4::text, $5::jsonb, true)
          RETURNING ${matchColumns}`, [id, league, startTime, status, details]);
        row = updated[0];
      }
    }
    await connection.query('COMMIT');
    return unpackMatch(row);
  } catch (error) {
    await connection.query('ROLLBACK');
    throw error;
  } finally {
    connection.release();
  }
}

export async function listMatches({ start, end, sportType, status, league }) {
  const { rows } = await db.query(`SELECT ${matchColumns} FROM matches
    WHERE visible AND NOT simulated AND start_time >= $1 AND start_time < $2
      AND ($3 = '' OR sport_type = $3) AND ($4 = '' OR status = $4) AND ($5 = '' OR league = $5)
      AND NOT (coalesce(details->>'source', '') = 'OpenLigaDB' AND EXISTS (
        SELECT 1 FROM matches official WHERE official.visible AND NOT official.simulated
          AND official.details->>'source' = 'Football-Data.org'
          AND official.details->>'leagueCode' = matches.details->>'leagueCode'
          AND official.start_time >= $1 AND official.start_time < $2
      ))
    ORDER BY start_time, league, id LIMIT 200`, [start, end, sportType, status, league]);
  return rows.map(unpackMatch);
}

export async function getMatch(id) {
  const { rows } = await db.query(`SELECT ${matchColumns} FROM matches WHERE id = $1 AND visible AND NOT simulated`, [id]);
  return unpackMatch(rows[0]);
}

export async function listMatchComments(matchId) {
  const { rows } = await db.query(`SELECT c.id, c.match_id AS "matchId", c.content,
    c.created_at AS "createdAt", u.display_name AS "displayName"
    FROM match_comments c JOIN users u ON u.id = c.user_id
    WHERE c.match_id = $1 ORDER BY c.created_at DESC, c.id DESC LIMIT 100`, [matchId]);
  return rows;
}

export async function addMatchComment(matchId, user, content) {
  const { rows } = await db.query(`INSERT INTO match_comments (match_id, user_id, content)
    SELECT id, $2, $3 FROM matches WHERE id = $1 AND visible AND NOT simulated AND status = 'LIVE' FOR SHARE
    RETURNING id, match_id AS "matchId", content, created_at AS "createdAt"`,
  [matchId, user.id, content]);
  return rows.length ? { ...rows[0], displayName: user.displayName } : null;
}
