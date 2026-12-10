import { saveMatch } from './db.js';

// Real football leagues not covered by OpenLigaDB (zero API key required)
const espnLeagues = [
  // These three are also covered by OpenLigaDB. ESPN remains an independent
  // fallback so schedules keep updating when OpenLigaDB is unavailable.
  ['eng.1', 'Premier League', 'PL'],
  ['ger.1', 'Bundesliga', 'BL1'],
  ['uefa.champions', 'UEFA Champions League', 'CL'],
  ['esp.1', 'LaLiga', 'PD'],
  ['ita.1', 'Serie A', 'SA'],
  ['fra.1', 'Ligue 1', 'FL1'],
  ['afc.champions', 'AFC Champions League', 'AFC'],
];

function mapStatus(state) {
  if (state === 'in') return 'LIVE';
  if (state === 'post') return 'FINISHED';
  return 'UPCOMING';
}

function parseMinute(displayClock) {
  const match = String(displayClock || '').match(/(\d+)/);
  return match ? Number(match[1]) : null;
}

function parseScore(raw, status) {
  if (status === 'UPCOMING') return null;
  const n = Number(raw);
  return Number.isInteger(n) ? n : null;
}

function teamCode(abbr, name) {
  if (abbr && abbr.length <= 5) return abbr.toUpperCase();
  const letters = String(name || 'TBD').replace(/[^A-Za-zÀ-ỹ0-9 ]/g, '').trim().split(/\s+/);
  return (letters.length >= 2 ? letters.slice(0, 3).map((w) => w[0]).join('') : letters[0]?.slice(0, 3) || 'TBD').toUpperCase();
}

function buildEvents(competition, teamById) {
  const details = Array.isArray(competition.details) ? competition.details : [];
  const items = [];
  for (const item of details) {
    const minute = parseMinute(item.clock?.displayValue);
    const player = item.athletesInvolved?.[0]?.displayName || item.athletesInvolved?.[0]?.shortName || '';
    const teamName = teamById.get(String(item.team?.id ?? '')) || '';
    const parts = (...vals) => vals.filter(Boolean).join(' · ');

    if (item.scoringPlay) {
      items.push({
        type: 'SCORE',
        minute,
        text: parts(
          player || 'Bàn thắng',
          teamName,
          item.ownGoal ? 'Phản lưới' : item.penaltyKick ? 'Phạt đền' : null
        )
      });
    } else if (item.redCard) {
      items.push({
        type: 'RED_CARD',
        minute,
        text: parts('Thẻ đỏ', player, teamName)
      });
    } else if (item.yellowCard) {
      items.push({
        type: 'YELLOW_CARD',
        minute,
        text: parts('Thẻ vàng', player, teamName)
      });
    }
  }
  return items.length ? { espn: items.reverse() } : {};
}

async function syncEspnLeague(slug, leagueName, leagueCode, publish, year) {
  const query = year ? `?dates=${year}&limit=1000` : '';
  const response = await fetch(
    `https://site.api.espn.com/apis/site/v2/sports/soccer/${slug}/scoreboard${query}`,
    {
      headers: { Accept: 'application/json' },
      signal: AbortSignal.timeout(15000)
    }
  );
  if (!response.ok) throw new Error(`ESPN ${slug} HTTP ${response.status}`);
  const payload = await response.json();
  const events = Array.isArray(payload.events) ? payload.events : [];
  for (const event of events) {
    const competition = event.competitions?.[0];
    if (!competition || !Array.isArray(competition.competitors)) continue;
    const home = competition.competitors.find((c) => c.homeAway === 'home');
    const away = competition.competitors.find((c) => c.homeAway === 'away');
    if (!home || !away) continue;

    const status = mapStatus(competition.status?.type?.state);
    const teamById = new Map([
      [String(home.team?.id ?? ''), home.team?.shortDisplayName || home.team?.displayName || ''],
      [String(away.team?.id ?? ''), away.team?.shortDisplayName || away.team?.displayName || ''],
    ]);
    const match = await saveMatch({
      id: `espn-${event.id}`,
      sportType: 'Football',
      game: 'Football',
      league: leagueName,
      leagueCode,
      startTime: event.date,
      status,
      source: 'ESPN Soccer',
      sourceUpdatedAt: new Date().toISOString(),
      liveEstimated: false,
      homeTeam: {
        id: String(home.team?.id ?? ''),
        name: home.team?.shortDisplayName || home.team?.displayName || 'Chưa xác định',
        code: teamCode(home.team?.abbreviation, home.team?.shortDisplayName),
        logoUrl: home.team?.logo || undefined,
      },
      awayTeam: {
        id: String(away.team?.id ?? ''),
        name: away.team?.shortDisplayName || away.team?.displayName || 'Chưa xác định',
        code: teamCode(away.team?.abbreviation, away.team?.shortDisplayName),
        logoUrl: away.team?.logo || undefined,
      },
      minute: status === 'LIVE' ? parseMinute(competition.status?.displayClock) : null,
      homeScore: parseScore(home.score, status),
      awayScore: parseScore(away.score, status),
      eventFeeds: buildEvents(competition, teamById),
    });
    if (match && publish) publish(match);
  }
}

export function scheduleEspnLeagues(publish) {
  if (process.env.ESPN_SOCCER_ENABLED === 'false') return;
  for (const [index, [slug, leagueName, leagueCode]] of espnLeagues.entries()) {
    let failures = 0;
    const refresh = async () => {
      try {
        await syncEspnLeague(slug, leagueName, leagueCode, publish);
        failures = 0;
      } catch (error) {
        failures++;
        console.warn(`ESPN (${leagueName}): ${error.message}`);
      }
      setTimeout(refresh, Math.min(600_000, 90_000 * 2 ** Math.min(failures, 3))).unref();
    };
    setTimeout(refresh, 1500 + index * 1200).unref();

    // Keep a complete calendar archive as well as the fast live scoreboard.
    // ESPN accepts a calendar year and returns finished + scheduled fixtures.
    let archiveFailures = 0;
    const refreshArchive = async () => {
      try {
        const year = new Date().getUTCFullYear();
        await syncEspnLeague(slug, leagueName, leagueCode, null, year);
        await syncEspnLeague(slug, leagueName, leagueCode, null, year + 1);
        archiveFailures = 0;
      } catch (error) {
        archiveFailures++;
        console.warn(`ESPN archive (${leagueName}): ${error.message}`);
      }
      const normalDelay = 12 * 60 * 60_000;
      const retryDelay = Math.min(
        normalDelay,
        5 * 60_000 * 2 ** Math.min(archiveFailures, 4),
      );
      setTimeout(refreshArchive, archiveFailures ? retryDelay : normalDelay)
        .unref();
    };
    setTimeout(refreshArchive, 5000 + index * 10_000).unref();
  }
}
