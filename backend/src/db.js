import pg from 'pg';
import { readFile } from 'node:fs/promises';
import { matchTimeline, mergeMatchDetails } from './match-events.js';

export const ARCHIVE_START_DATE = `${new Date().getUTCFullYear()}-01-01`;

export function currentSeasonRange(now = new Date()) {
  const startYear = now.getUTCFullYear() - (now.getUTCMonth() < 6 ? 1 : 0);
  return {
    minDate: ARCHIVE_START_DATE,
    maxDate: `${startYear + 1}-06-30`,
    currentSeason: `${startYear}/${String(startYear + 1).slice(-2)}`
  };
}

const databaseUrl = process.env.DATABASE_URL || '';
const useSsl = Boolean(
  process.env.PGSSLMODE === 'require' ||
  /sslmode=require/i.test(databaseUrl) ||
  (databaseUrl && !/@(localhost|127\.0\.0\.1|db)(:|\/)/i.test(databaseUrl))
);

export const db = new pg.Pool({
  connectionString: databaseUrl || undefined,
  ssl: useSsl ? { rejectUnauthorized: false } : undefined,
  connectionTimeoutMillis: 15000,
  statement_timeout: 15000
});
db.on('error', (error) => console.error('PostgreSQL connection:', error.message));

export async function migrate() {
  await db.query(await readFile(new URL('./schema.sql', import.meta.url), 'utf8'));
}

export const publicUser = `id, email, display_name AS "displayName",
  favorite_sports AS "favoriteSports", favorite_teams AS "favoriteTeams", created_at AS "createdAt"`;
const articleColumns = `id, category, title, summary, tags, published_at AS "publishedAt", details`;
export const matchColumns = `id, sport_type AS "sportType", league, start_time AS "startTime",
  status, simulated, revision, details`;

function unpack(row) {
  if (!row) return null;
  const { details, ...fields } = row;
  return { ...details, ...fields };
}

export function unpackMatch(row) {
  if (!row) return null;
  const { eventFeeds, observedEvents, ...match } = unpack(row);
  return { ...match, events: matchTimeline(row.status, row.details) };
}

export async function saveArticle(article) {
  const { id, category, title, summary, tags = [], publishedAt, simulated = false, ...details } = article;
  const { rows } = await db.query(`INSERT INTO articles (id, category, title, summary, tags, published_at, simulated, details)
    VALUES ($1,$2,$3,$4,$5,$6,$7,$8)
    ON CONFLICT (id) DO UPDATE SET
      category = EXCLUDED.category,
      title = EXCLUDED.title,
      summary = EXCLUDED.summary,
      tags = EXCLUDED.tags,
      details = EXCLUDED.details
    RETURNING (xmax = 0) AS inserted`,
    [id, category, title, summary, tags, publishedAt, simulated, details]);
  return rows[0]?.inserted === true;
}

export async function listArticles({ demo, category = '', region = '', game = '', search = '', tags = [], page = 1 }) {
  const { rows } = await db.query(`SELECT page.*, (
      SELECT count(*)::int FROM article_comments c WHERE c.article_id = page.id
    ) AS "commentCount"
    FROM (
      SELECT ${articleColumns}, simulated FROM articles WHERE ($1 OR NOT simulated)
        AND ($2 = '' OR category = $2)
        AND ($3 = '' OR coalesce(details->>'region', 'VN') = $3)
        AND ($4 = '' OR coalesce(details->>'game', category) = $4)
        AND ($5 = '' OR strpos(lower(title), lower($5)) > 0 OR strpos(lower(summary), lower($5)) > 0)
        AND (
          cardinality($6::text[]) = 0
          OR tags && $6
          OR EXISTS (
            SELECT 1 FROM unnest($6::text[]) AS team
            WHERE strpos(lower(title), lower(team)) > 0
               OR strpos(lower(summary), lower(team)) > 0
          )
        )
      ORDER BY simulated, published_at DESC, id LIMIT 21 OFFSET $7
    ) page ORDER BY simulated, "publishedAt" DESC, id`,
    [demo, category, region, game, search, tags, (page - 1) * 20]);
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

export async function upsertSimulatedMatch(match) {
  const { id, sportType, league, startTime, status, ...details } = match;
  const { rows } = await db.query(
    `INSERT INTO matches (id, sport_type, league, start_time, status, simulated, visible, details)
     VALUES ($1, $2, $3, $4, $5, true, true, $6)
     ON CONFLICT (id) DO UPDATE SET
       league = EXCLUDED.league,
       start_time = EXCLUDED.start_time,
       visible = true,
       details = matches.details || jsonb_build_object(
         'game', EXCLUDED.details->'game',
         'highlightVideoId', EXCLUDED.details->'highlightVideoId'
       )
     WHERE matches.simulated
     RETURNING ${matchColumns}`,
    [id, sportType, league, startTime, status, details]
  );
  return unpackMatch(rows[0]);
}

export async function listMatches({
  demo = false,
  source = '',
  start,
  end,
  sportType = '',
  game = '',
  status = '',
  league = ''
}) {
  const includeSimulated = demo && source !== 'internet';
  const { rows } = await db.query(`SELECT ${matchColumns} FROM matches
    WHERE visible AND ($7 OR NOT simulated) AND start_time >= $1 AND start_time < $2
      AND ($3 = '' OR sport_type = $3)
      AND ($4 = '' OR coalesce(details->>'game', sport_type) = $4)
      AND ($5 = '' OR status = $5)
      AND ($6 = '' OR league = $6)
      AND NOT (coalesce(details->>'source', '') = 'OpenLigaDB' AND EXISTS (
        SELECT 1 FROM matches official WHERE official.visible AND NOT official.simulated
          AND official.details->>'source' IN ('Football-Data.org', 'ESPN Soccer')
          AND official.details->>'leagueCode' = matches.details->>'leagueCode'
          AND official.start_time >= $1 AND official.start_time < $2
      ))
    ORDER BY CASE status WHEN 'LIVE' THEN 0 WHEN 'UPCOMING' THEN 1 ELSE 2 END,
      simulated DESC, start_time, league, id
    LIMIT 1200`, [start, end, sportType, game, status, league, includeSimulated]);
  return rows.map(unpackMatch);
}

export async function getMatch(id, demo = false) {
  const { rows } = await db.query(
    `SELECT ${matchColumns} FROM matches WHERE id = $1 AND visible AND ($2 OR NOT simulated)`,
    [id, demo]
  );
  return unpackMatch(rows[0]);
}

export async function listTeamMatches(teamId, limit = 80) {
  const { rows } = await db.query(`SELECT ${matchColumns} FROM matches
    WHERE visible AND NOT simulated
      AND (details->'homeTeam'->>'id' = $1 OR details->'awayTeam'->>'id' = $1)
    ORDER BY start_time DESC, id
    LIMIT $2`, [teamId, limit]);
  return rows.map(unpackMatch);
}

export async function listMatchComments(matchId) {
  const { rows } = await db.query(`SELECT c.id, c.match_id AS "matchId", c.content,
    c.created_at AS "createdAt", u.display_name AS "displayName"
    FROM match_comments c JOIN users u ON u.id = c.user_id
    WHERE c.match_id = $1 ORDER BY c.created_at DESC, c.id DESC LIMIT 100`, [matchId]);
  return rows;
}

export async function addMatchComment(matchId, user, content, demo = false) {
  const { rows } = await db.query(`INSERT INTO match_comments (match_id, user_id, content)
    SELECT id, $2, $3 FROM matches
    WHERE id = $1 AND visible AND ($4 OR NOT simulated) AND status = 'LIVE' FOR SHARE
    RETURNING id, match_id AS "matchId", content, created_at AS "createdAt"`,
    [matchId, user.id, content, demo]);
  return rows.length ? { ...rows[0], displayName: user.displayName } : null;
}

const curatedTeams = [
  // Bóng đá Quốc tế
  { name: 'Real Madrid', sport: 'Football', game: 'Football', league: 'LaLiga' },
  { name: 'Barcelona', sport: 'Football', game: 'Football', league: 'LaLiga' },
  { name: 'Atlético Madrid', sport: 'Football', game: 'Football', league: 'LaLiga' },
  { name: 'Arsenal', sport: 'Football', game: 'Football', league: 'Premier League' },
  { name: 'Man City', sport: 'Football', game: 'Football', league: 'Premier League' },
  { name: 'Liverpool', sport: 'Football', game: 'Football', league: 'Premier League' },
  { name: 'Man United', sport: 'Football', game: 'Football', league: 'Premier League' },
  { name: 'Chelsea', sport: 'Football', game: 'Football', league: 'Premier League' },
  { name: 'Tottenham', sport: 'Football', game: 'Football', league: 'Premier League' },
  { name: 'Newcastle', sport: 'Football', game: 'Football', league: 'Premier League' },
  { name: 'Aston Villa', sport: 'Football', game: 'Football', league: 'Premier League' },
  { name: 'Bayern Munich', sport: 'Football', game: 'Football', league: 'Bundesliga' },
  { name: 'Borussia Dortmund', sport: 'Football', game: 'Football', league: 'Bundesliga' },
  { name: 'Bayer Leverkusen', sport: 'Football', game: 'Football', league: 'Bundesliga' },
  { name: 'Inter Milan', sport: 'Football', game: 'Football', league: 'Serie A' },
  { name: 'AC Milan', sport: 'Football', game: 'Football', league: 'Serie A' },
  { name: 'Juventus', sport: 'Football', game: 'Football', league: 'Serie A' },
  { name: 'Napoli', sport: 'Football', game: 'Football', league: 'Serie A' },
  { name: 'PSG', sport: 'Football', game: 'Football', league: 'Ligue 1' },
  // Bóng đá Việt Nam
  { name: 'Đội tuyển Việt Nam', sport: 'Football', game: 'Football', league: 'Bóng đá Việt Nam' },
  { name: 'U23 Việt Nam', sport: 'Football', game: 'Football', league: 'Bóng đá Việt Nam' },
  { name: 'CAHN', sport: 'Football', game: 'Football', league: 'V-League' },
  { name: 'Hà Nội FC', sport: 'Football', game: 'Football', league: 'V-League' },
  { name: 'Thể Công Viettel', sport: 'Football', game: 'Football', league: 'V-League' },
  { name: 'Thép Xanh Nam Định', sport: 'Football', game: 'Football', league: 'V-League' },
  { name: 'HAGL', sport: 'Football', game: 'Football', league: 'V-League' },
  { name: 'Hải Phòng', sport: 'Football', game: 'Football', league: 'V-League' },
  { name: 'Thanh Hóa', sport: 'Football', game: 'Football', league: 'V-League' },
  { name: 'SLNA', sport: 'Football', game: 'Football', league: 'V-League' },
  // Esports - LMHT (LoL)
  { name: 'T1', sport: 'Esports', game: 'LoL', league: 'LCK' },
  { name: 'Gen.G', sport: 'Esports', game: 'LoL', league: 'LCK' },
  { name: 'Hanwha Life Esports', sport: 'Esports', game: 'LoL', league: 'LCK' },
  { name: 'Dplus KIA', sport: 'Esports', game: 'LoL', league: 'LCK' },
  { name: 'KT Rolster', sport: 'Esports', game: 'LoL', league: 'LCK' },
  { name: 'GAM Esports', sport: 'Esports', game: 'LoL', league: 'VCS / LCP' },
  { name: 'Vikings Esports', sport: 'Esports', game: 'LoL', league: 'VCS / LCP' },
  { name: 'Team Secret Whales', sport: 'Esports', game: 'LoL', league: 'VCS / LCP' },
  { name: 'BLG', sport: 'Esports', game: 'LoL', league: 'LPL' },
  { name: 'Top Esports', sport: 'Esports', game: 'LoL', league: 'LPL' },
  { name: 'G2 Esports', sport: 'Esports', game: 'LoL', league: 'LEC' },
  { name: 'Fnatic', sport: 'Esports', game: 'LoL', league: 'LEC' },
  { name: 'Team Liquid', sport: 'Esports', game: 'LoL', league: 'LTA' },
  // Esports - Valorant
  { name: 'Paper Rex', sport: 'Esports', game: 'Valorant', league: 'VCT Pacific' },
  { name: 'DRX', sport: 'Esports', game: 'Valorant', league: 'VCT Pacific' },
  { name: 'Talon Esports', sport: 'Esports', game: 'Valorant', league: 'VCT Pacific' },
  { name: 'RRQ', sport: 'Esports', game: 'Valorant', league: 'VCT Pacific' },
  { name: 'Sentinels', sport: 'Esports', game: 'Valorant', league: 'VCT Americas' },
  { name: '100 Thieves', sport: 'Esports', game: 'Valorant', league: 'VCT Americas' },
  { name: 'NRG', sport: 'Esports', game: 'Valorant', league: 'VCT Americas' },
  { name: 'Team Heretics', sport: 'Esports', game: 'Valorant', league: 'VCT EMEA' },
  { name: 'EDward Gaming', sport: 'Esports', game: 'Valorant', league: 'VCT CN' },
  // Esports - Liên Quân Mobile (AoV)
  { name: 'Saigon Phantom', sport: 'Esports', game: 'AoV', league: 'ĐTDV / AIC' },
  { name: 'FPT x Flash', sport: 'Esports', game: 'AoV', league: 'ĐTDV / AIC' },
  { name: 'One Star Esports', sport: 'Esports', game: 'AoV', league: 'ĐTDV / AIC' },
  { name: 'Heavy', sport: 'Esports', game: 'AoV', league: 'ĐTDV' },
  { name: 'TDT Esports', sport: 'Esports', game: 'AoV', league: 'ĐTDV' },
  { name: 'Buriram United', sport: 'Esports', game: 'AoV', league: 'RPL / AIC' },
  { name: 'Bacon Time', sport: 'Esports', game: 'AoV', league: 'RPL / AIC' },
  { name: 'Flash Wolves', sport: 'Esports', game: 'AoV', league: 'GCS / AIC' },
];

function foldText(value) {
  return String(value ?? '')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd')
    .replace(/Đ/g, 'd')
    .toLowerCase()
    .trim();
}

export async function listTeamSuggestions(query = '') {
  const { rows } = await db.query(`
    SELECT DISTINCT name, sport, game, league
    FROM (
      SELECT details->'homeTeam'->>'name' AS name,
             sport_type AS sport,
             coalesce(details->>'game', sport_type) AS game,
             league
      FROM matches WHERE visible AND NOT simulated
      UNION
      SELECT details->'awayTeam'->>'name' AS name,
             sport_type AS sport,
             coalesce(details->>'game', sport_type) AS game,
             league
      FROM matches WHERE visible AND NOT simulated
    ) teams
    WHERE name IS NOT NULL AND length(trim(name)) > 1
    ORDER BY name
  `);

  const byKey = new Map();
  for (const item of curatedTeams) {
    byKey.set(foldText(item.name), item);
  }
  for (const row of rows) {
    const name = String(row.name || '').trim();
    const key = foldText(name);
    if (!key || byKey.has(key)) continue;
    byKey.set(key, {
      name,
      sport: row.sport || 'Football',
      game: row.game || 'Football',
      league: row.league || ''
    });
  }

  const all = [...byKey.values()];
  const q = foldText(query);
  if (!q) return all.slice(0, 36);

  return all
    .map((item) => {
      const nameFold = foldText(item.name);
      const leagueFold = foldText(item.league);
      const gameFold = foldText(item.game);
      let rank = 99;
      if (nameFold === q) rank = 0;
      else if (nameFold.startsWith(q)) rank = 1;
      else if (nameFold.includes(q)) rank = 2;
      else if (leagueFold.includes(q) || gameFold.includes(q)) rank = 3;
      return { item, rank };
    })
    .filter((entry) => entry.rank < 99)
    .sort((a, b) => a.rank - b.rank || a.item.name.localeCompare(b.item.name))
    .slice(0, 40)
    .map((entry) => entry.item);
}
