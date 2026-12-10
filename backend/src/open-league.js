import { saveMatch } from './db.js';

const coverage = {
  pl: ['Premier League', 'PL'],
  bl1: ['Bundesliga', 'BL1'],
  ucl: ['UEFA Champions League', 'CL'],
};
const hour = 3600000;

async function openData(path) {
  const response = await fetch(`https://api.openligadb.de/${path}`, {
    headers: { 'User-Agent': 'ArenaHub/1.0 (local football scoreboard)' },
    signal: AbortSignal.timeout(20000)
  });
  if (!response.ok) throw new Error(`OpenLigaDB HTTP ${response.status}`);
  return response.json();
}

const crest = (url) => typeof url === 'string' && /^https:\/\//i.test(url) ? url : undefined;
const team = (entry) => ({
  name: entry.shortName || entry.teamName,
  code: (entry.shortName || entry.teamName || '?').slice(0, 3).toUpperCase(),
  logoUrl: crest(entry.teamIconUrl)
});

export function normalizeOpenMatch(row, [league, leagueCode], now = Date.now()) {
  const { matchID, matchDateTimeUTC: startTime, matchIsFinished } = row;
  const kickoff = Date.parse(startTime);
  if (!Number.isInteger(matchID) || !Number.isFinite(kickoff) || !row.team1 || !row.team2) return null;
  const goals = row.goals ?? [];
  const events = goals.map((goal) => ({
    minute: goal.matchMinute ?? null, type: 'SCORE',
    homeScore: goal.scoreTeam1 ?? null, awayScore: goal.scoreTeam2 ?? null,
    text: [
      goal.goalGetterName || 'Bàn thắng',
      goal.isOwnGoal ? 'Phản lưới' : goal.isPenalty ? 'Phạt đền' : null,
      Number.isInteger(goal.scoreTeam1) && Number.isInteger(goal.scoreTeam2)
        ? `${goal.scoreTeam1}–${goal.scoreTeam2}` : null
    ].filter(Boolean).join(' · ')
  })).reverse();
  const result = [...(row.matchResults ?? [])].sort((a, b) => b.resultOrderID - a.resultOrderID)[0];
  const lastGoal = goals.at(-1);
  const recent = now >= kickoff && now - kickoff < 3 * hour;
  const status = matchIsFinished ? 'FINISHED' : recent ? 'LIVE' : 'UPCOMING';
  const score = matchIsFinished ? (result ?? lastGoal) : (lastGoal ?? result);
  return {
    id: `old-${matchID}`,
    sportType: 'Football',
    game: 'Football',
    league,
    leagueCode,
    startTime,
    status,
    source: 'OpenLigaDB',
    sourceUrl: 'https://www.openligadb.de/en/license',
    sourceUpdatedAt: row.lastUpdateDateTime ?? null,
    liveEstimated: status === 'LIVE',
    homeTeam: team(row.team1),
    awayTeam: team(row.team2),
    minute: null,
    homeScore: status === 'UPCOMING' ? null : (score?.pointsTeam1 ?? score?.scoreTeam1 ?? null),
    awayScore: status === 'UPCOMING' ? null : (score?.pointsTeam2 ?? score?.scoreTeam2 ?? null),
    eventFeeds: { goals: events },
  };
}

export function scheduleOpenLeagues(publish) {
  if (process.env.OPENLIGA_ENABLED === 'false') return;
  for (const [index, [shortcut, league]] of Object.entries(coverage).entries()) {
    let seasonSyncedAt = 0;
    let currentGroup = 0;
    let season;
    let failures = 0;
    let groups = new Map();

    async function syncFullSeason(targetSeason) {
      const rows = await openData(`getmatchdata/${shortcut}/${targetSeason}`);
      for (const row of rows) {
        const normalized = normalizeOpenMatch(row, league);
        if (normalized) {
          await saveMatch(normalized);
        }
      }
      const group = await openData(`getcurrentgroup/${shortcut}`);
      currentGroup = group.groupOrderID;
      groups.clear();
      for (const order of [currentGroup - 1, currentGroup, currentGroup + 1].filter((day) => day > 0)) {
        const groupRows = rows.filter((row) => row.group?.groupOrderID === order);
        groups.set(order, { stamp: null, rows: groupRows });
      }
      season = targetSeason;
      seasonSyncedAt = Date.now();
    }

    async function syncGroup(order) {
      const key = `${shortcut}/${season}/${order}`;
      const previous = groups.get(order);
      if (!previous) return;
      const stamp = await openData(`getlastchangedate/${key}`);
      const rows = stamp !== previous.stamp
        ? await openData(`getmatchdata/${key}`)
        : previous.rows;
      groups.set(order, { stamp, rows });
      for (const row of rows) {
        const normalized = normalizeOpenMatch(row, league);
        if (normalized) {
          const match = await saveMatch(normalized);
          if (match) publish(match);
        }
      }
    }

    async function poll() {
      let delay = 90_000;
      try {
        const now = new Date();
        // Automatically transitions to the new European season every July 1 without code changes.
        const nextSeason = now.getUTCFullYear() - (now.getUTCMonth() < 6 ? 1 : 0);
        const needFullRefresh = !seasonSyncedAt || nextSeason !== season || Date.now() - seasonSyncedAt > 12 * hour;
        if (needFullRefresh) {
          await syncFullSeason(nextSeason);
        } else {
          const activeGroups = [...groups].filter(([, group]) =>
            group.rows.some((row) => !row.matchIsFinished &&
              Math.abs(Date.now() - Date.parse(row.matchDateTimeUTC)) < 4 * hour));
          if (!activeGroups.length) {
            delay = 30 * 60_000;
          } else {
            for (const [order] of activeGroups) await syncGroup(order);
          }
        }
        failures = 0;
      } catch (error) {
        failures++;
        delay = Math.min(30 * 60_000, 120_000 * 2 ** Math.min(failures - 1, 4));
        console.warn(`OpenLigaDB (${shortcut}): ${error.message}`);
      }
      setTimeout(poll, delay + Math.random() * 10_000).unref();
    }
    setTimeout(poll, index * 1800).unref();
  }
}
