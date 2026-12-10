export const supportedCompetitions = [
  { slug: 'eng.1', name: 'Premier League', code: 'PL' },
  { slug: 'esp.1', name: 'LaLiga', code: 'PD' },
  { slug: 'uefa.champions', name: 'UEFA Champions League', code: 'CL' },
  { slug: 'ger.1', name: 'Bundesliga', code: 'BL1' },
  { slug: 'ita.1', name: 'Serie A', code: 'SA' },
  { slug: 'fra.1', name: 'Ligue 1', code: 'FL1' },
  { slug: 'afc.champions', name: 'AFC Champions League', code: 'AFC' },
];

const cache = new Map();
const standingsTtl = 5 * 60_000;
const profileTtl = 30 * 60_000;

async function fetchJson(url, ttl = standingsTtl) {
  const hit = cache.get(url);
  if (hit && hit.expiresAt > Date.now()) return hit.value;
  const response = await fetch(url, {
    headers: { Accept: 'application/json', 'User-Agent': 'ArenaHub/1.0' },
    signal: AbortSignal.timeout(20_000),
  });
  if (!response.ok) throw new Error(`ESPN HTTP ${response.status}`);
  const value = await response.json();
  cache.set(url, { value, expiresAt: Date.now() + ttl });
  return value;
}

const logoOf = (team) => team?.logos?.find((logo) =>
  !Array.isArray(logo.rel) || logo.rel.includes('default'))?.href
  ?? team?.logos?.[0]?.href
  ?? null;

const statMap = (stats = []) => Object.fromEntries(
  stats.map((stat) => [stat.name, stat.value ?? stat.displayValue]),
);

function standingGroups(payload) {
  const groups = [];
  const visit = (node, inheritedName = '') => {
    const groupName = node?.name || inheritedName;
    if (Array.isArray(node?.standings?.entries)) {
      groups.push({ name: groupName, standings: node.standings, entries: node.standings.entries });
    }
    for (const child of node?.children ?? []) visit(child, groupName);
  };
  visit(payload);
  return groups;
}

export function normalizeStandings(payload, competition) {
  const groups = standingGroups(payload);
  const seen = new Set();
  const items = [];
  for (const group of groups) {
    for (const entry of group.entries) {
      const team = entry.team;
      if (!team?.id || seen.has(`${group.name}:${team.id}`)) continue;
      seen.add(`${group.name}:${team.id}`);
      const stats = statMap(entry.stats);
      items.push({
        teamId: String(team.id),
        teamName: team.displayName || team.name || 'Chưa xác định',
        abbreviation: team.abbreviation || '',
        logoUrl: logoOf(team),
        group: groups.length > 1 ? group.name : '',
        rank: Number(stats.rank ?? items.length + 1),
        played: Number(stats.gamesPlayed ?? 0),
        wins: Number(stats.wins ?? 0),
        draws: Number(stats.ties ?? 0),
        losses: Number(stats.losses ?? 0),
        goalsFor: Number(stats.pointsFor ?? 0),
        goalsAgainst: Number(stats.pointsAgainst ?? 0),
        goalDifference: Number(stats.pointDifferential ?? 0),
        points: Number(stats.points ?? 0),
        form: stats.streak || '',
        note: entry.note?.description || '',
      });
    }
  }
  items.sort((a, b) => a.group.localeCompare(b.group) || a.rank - b.rank);
  return {
    competition,
    season: groups[0]?.standings?.seasonDisplayName || payload?.season?.displayName || '',
    items,
  };
}

const competitionFor = (slug) =>
  supportedCompetitions.find((item) => item.slug === slug);

export async function getStandings(slug) {
  const competition = competitionFor(slug);
  if (!competition) return null;
  const payload = await fetchJson(
    `https://site.api.espn.com/apis/v2/sports/soccer/${slug}/standings?region=us&lang=en`,
  );
  return normalizeStandings(payload, competition);
}

function normalizePlayer(player) {
  return {
    id: String(player.id ?? ''),
    name: player.displayName || player.fullName || 'Chưa xác định',
    shortName: player.shortName || '',
    jersey: player.jersey || '',
    position: player.position?.displayName || player.position?.name || '',
    positionCode: player.position?.abbreviation || '',
    nationality: player.citizenship || '',
    flagUrl: player.flag?.href || null,
    headshotUrl: player.headshot?.href || null,
    age: Number.isFinite(player.age) ? player.age : null,
  };
}

export async function getTeamProfile({ league, teamId, listTeamMatches }) {
  const competition = competitionFor(league);
  if (!competition) return null;
  const base = `https://site.api.espn.com/apis/site/v2/sports/soccer/${league}/teams/${teamId}`;
  const [teamPayload, rosterPayload, positionResults, matches] = await Promise.all([
    fetchJson(base, profileTtl),
    fetchJson(`${base}/roster`, profileTtl).catch(() => ({ athletes: [] })),
    Promise.all(supportedCompetitions.map(async (item) => {
      try {
        const table = await getStandings(item.slug);
        const standing = table.items.find((row) => row.teamId === teamId);
        return standing ? {
          league: item.name,
          leagueSlug: item.slug,
          rank: standing.rank,
          points: standing.points,
          played: standing.played,
          group: standing.group,
        } : null;
      } catch {
        return null;
      }
    })),
    listTeamMatches(teamId),
  ]);

  const team = teamPayload?.team;
  if (!team?.id) return null;
  const sortedMatches = [...matches].sort((a, b) =>
    Date.parse(a.startTime) - Date.parse(b.startTime));
  const upcoming = sortedMatches.filter((match) => match.status !== 'FINISHED').slice(0, 20);
  const results = sortedMatches.filter((match) => match.status === 'FINISHED').reverse().slice(0, 20);
  const players = (rosterPayload?.athletes ?? []).map(normalizePlayer)
    .sort((a, b) => a.position.localeCompare(b.position) || a.name.localeCompare(b.name));

  return {
    team: {
      id: String(team.id),
      name: team.displayName || team.name || 'Chưa xác định',
      abbreviation: team.abbreviation || '',
      logoUrl: logoOf(team),
      color: team.color || '',
      alternateColor: team.alternateColor || '',
      primaryLeague: competition.name,
    },
    positions: positionResults.filter(Boolean),
    players,
    upcoming,
    results,
  };
}
