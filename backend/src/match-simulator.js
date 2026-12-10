import { db, matchColumns, unpackMatch, upsertSimulatedMatch } from './db.js';
import { dayKey } from './demo.js';

function vnTime(dayOffset, hour, minute = 0) {
  const target = new Date(Date.now() + dayOffset * 86400000);
  const key = dayKey(target);
  const hh = String(hour).padStart(2, '0');
  const mm = String(minute).padStart(2, '0');
  return new Date(`${key}T${hh}:${mm}:00+07:00`).toISOString();
}

function demoMatches() {
  return [
    {
      id: 'sim-football-live',
      sportType: 'Football',
      game: 'Football',
      league: 'UEFA Champions League',
      leagueCode: 'CL',
      startTime: vnTime(0, 20, 0),
      status: 'LIVE',
      source: 'ArenaHub Live Simulator',
      sourceUpdatedAt: new Date().toISOString(),
      liveEstimated: false,
      homeTeam: { name: 'Real Madrid', code: 'RMA' },
      awayTeam: { name: 'AC Milan', code: 'ACM' },
      minute: 68,
      homeScore: 2,
      awayScore: 1,
      highlightVideoId: 'iNq4MNIcxqQ',
      stats: [
        { label: 'Kiểm soát bóng', home: 56, away: 44, unit: '%' },
        { label: 'Sút trúng đích', home: 7, away: 4 },
        { label: 'Phạt góc', home: 5, away: 3 },
        { label: 'Tổng cú sút', home: 14, away: 9 },
      ],
      eventFeeds: {
        simulated: [
          {
            type: 'SCORE', minute: 62, homeScore: 2, awayScore: 1,
            recordedAt: vnTime(0, 21, 5),
            text: 'Vinicius Jr. · Real Madrid · Bàn thắng nâng tỷ số 2–1'
          },
          {
            type: 'YELLOW_CARD', minute: 54,
            recordedAt: vnTime(0, 20, 57),
            text: 'Thẻ vàng · Theo Hernandez · AC Milan'
          },
          {
            type: 'SCORE', minute: 39, homeScore: 1, awayScore: 1,
            recordedAt: vnTime(0, 20, 39),
            text: 'Rafael Leao · AC Milan · Gỡ hòa 1–1'
          },
          {
            type: 'SCORE', minute: 18, homeScore: 1, awayScore: 0,
            recordedAt: vnTime(0, 20, 18),
            text: 'Jude Bellingham · Real Madrid · Mở tỷ số 1–0'
          },
        ]
      }
    },
    {
      id: 'sim-lol-live',
      sportType: 'Esports',
      game: 'LoL',
      league: 'LCK',
      leagueCode: 'LCK',
      startTime: vnTime(0, 19, 0),
      status: 'LIVE',
      source: 'ArenaHub Live Simulator',
      sourceUpdatedAt: new Date().toISOString(),
      liveEstimated: false,
      homeTeam: { name: 'T1', code: 'T1' },
      awayTeam: { name: 'Gen.G', code: 'GEN' },
      minute: 22,
      minuteOrGame: "Ván 3 · 22'",
      homeScore: 1,
      awayScore: 1,
      highlightVideoId: 'Qo5Yh0-emtI',
      stats: [
        { label: 'Mạng hạ gục', home: 11, away: 9 },
        { label: 'Tổng vàng', home: 44, away: 41, unit: 'k' },
        { label: 'Trụ phá hủy', home: 5, away: 3 },
        { label: 'Rồng nguyên tố', home: 2, away: 1 },
      ],
      eventFeeds: {
        simulated: [
          {
            type: 'OBJECTIVE', minute: 20,
            recordedAt: vnTime(0, 19, 55),
            text: 'T1 kiểm soát tầm nhìn & hạ gục Rồng Nguyên Tố thứ 2'
          },
          {
            type: 'SCORE', minute: 16, homeScore: 1, awayScore: 1,
            recordedAt: vnTime(0, 19, 50),
            text: 'Faker (T1) có pha Solo Kill Chovy ở đường giữa!'
          },
        ]
      }
    },
    {
      id: 'sim-valorant-live',
      sportType: 'Esports',
      game: 'Valorant',
      league: 'VCT Pacific',
      leagueCode: 'VCT',
      startTime: vnTime(0, 18, 30),
      status: 'LIVE',
      source: 'ArenaHub Live Simulator',
      sourceUpdatedAt: new Date().toISOString(),
      liveEstimated: false,
      homeTeam: { name: 'Paper Rex', code: 'PRX' },
      awayTeam: { name: 'DRX', code: 'DRX' },
      minute: 20,
      minuteOrGame: 'Map 3 · Round 21',
      homeScore: 11,
      awayScore: 9,
      highlightVideoId: 'E9-NRl_DmJM',
      stats: [
        { label: 'Round thắng', home: 11, away: 9 },
        { label: 'First Blood', home: 12, away: 8 },
        { label: 'Đặt Spike', home: 8, away: 6 },
        { label: 'Clutch', home: 3, away: 2 },
      ],
      eventFeeds: {
        simulated: [
          {
            type: 'SCORE', minute: 20, homeScore: 11, awayScore: 9,
            recordedAt: vnTime(0, 19, 25),
            text: 'f0rsakeN (Paper Rex) ghi 4K giữ site A, nâng tỷ số lên 11–9!'
          },
          {
            type: 'OBJECTIVE', minute: 18,
            recordedAt: vnTime(0, 19, 18),
            text: 'DRX gỡ Spike thành công ở giây cuối cùng (Clutch 1v2 bởi MaKo)'
          },
        ]
      }
    },
    {
      id: 'sim-aov-live',
      sportType: 'Esports',
      game: 'AoV',
      league: 'ĐTDV / AIC',
      leagueCode: 'AIC',
      startTime: vnTime(0, 18, 0),
      status: 'LIVE',
      source: 'ArenaHub Live Simulator',
      sourceUpdatedAt: new Date().toISOString(),
      liveEstimated: false,
      homeTeam: { name: 'Saigon Phantom', code: 'SGP' },
      awayTeam: { name: 'Buriram United', code: 'BRU' },
      minute: 16,
      minuteOrGame: "Ván 4 · 16'",
      homeScore: 2,
      awayScore: 1,
      highlightVideoId: 'UyiDw5Iefbg',
      stats: [
        { label: 'Mạng hạ gục', home: 14, away: 10 },
        { label: 'Tổng vàng', home: 52, away: 47, unit: 'k' },
        { label: 'Trụ phá hủy', home: 6, away: 4 },
        { label: 'Tà Thần Caesar', home: 2, away: 1 },
      ],
      eventFeeds: {
        simulated: [
          {
            type: 'OBJECTIVE', minute: 15,
            recordedAt: vnTime(0, 18, 45),
            text: 'Saigon Phantom ăn thành công Tà Thần Caesar Bạo Chúa, ép thẳng đường giữa!'
          },
          {
            type: 'SCORE', minute: 12, homeScore: 2, awayScore: 1,
            recordedAt: vnTime(0, 18, 38),
            text: 'Lai Bâng (SGP) đoạt Triple Kill giúp SGP vượt lên dẫn trước 2–1'
          },
        ]
      }
    },
    // Lịch đấu & Kết quả rải nhiều ngày để test Date Range Picker
    {
      id: 'sim-lol-upcoming',
      sportType: 'Esports',
      game: 'LoL',
      league: 'VCS',
      leagueCode: 'VCS',
      startTime: vnTime(1, 17, 0),
      status: 'UPCOMING',
      source: 'ArenaHub Live Simulator',
      homeTeam: { name: 'GAM Esports', code: 'GAM' },
      awayTeam: { name: 'Vikings Esports', code: 'VKE' },
      minute: null,
      homeScore: null,
      awayScore: null,
      stats: [],
      eventFeeds: { simulated: [] }
    },
    {
      id: 'sim-valorant-upcoming',
      sportType: 'Esports',
      game: 'Valorant',
      league: 'VCT Global',
      leagueCode: 'VCT',
      startTime: vnTime(2, 20, 0),
      status: 'UPCOMING',
      source: 'ArenaHub Live Simulator',
      homeTeam: { name: 'Sentinels', code: 'SEN' },
      awayTeam: { name: 'Fnatic', code: 'FNC' },
      minute: null,
      homeScore: null,
      awayScore: null,
      stats: [],
      eventFeeds: { simulated: [] }
    },
    {
      id: 'sim-aov-upcoming',
      sportType: 'Esports',
      game: 'AoV',
      league: 'ĐTDV / AIC',
      leagueCode: 'DTDV',
      startTime: vnTime(3, 19, 0),
      status: 'UPCOMING',
      source: 'ArenaHub Live Simulator',
      homeTeam: { name: 'FPT x Flash', code: 'FL' },
      awayTeam: { name: 'One Star Esports', code: '1S' },
      minute: null,
      homeScore: null,
      awayScore: null,
      stats: [],
      eventFeeds: { simulated: [] }
    },
    {
      id: 'sim-lol-finished',
      sportType: 'Esports',
      game: 'LoL',
      league: 'VCS',
      leagueCode: 'VCS',
      startTime: vnTime(-1, 18, 0),
      status: 'FINISHED',
      source: 'ArenaHub Live Simulator',
      homeTeam: { name: 'MVKA', code: 'MVK' },
      awayTeam: { name: 'SGW', code: 'SGW' },
      minute: 34,
      homeScore: 3,
      awayScore: 1,
      highlightVideoId: 'OYQoIcZVZm8',
      stats: [
        { label: 'Mạng hạ gục', home: 22, away: 14 },
        { label: 'Tổng vàng', home: 68, away: 59, unit: 'k' },
        { label: 'Trụ phá hủy', home: 9, away: 4 },
        { label: 'Rồng nguyên tố', home: 4, away: 1 },
      ],
      eventFeeds: {
        simulated: [
          {
            type: 'OBJECTIVE', minute: 31,
            recordedAt: vnTime(-1, 19, 31),
            text: 'MVKA hạ gục Baron Nashor và đẩy thẳng đường giữa kết thúc ván 4'
          },
        ]
      }
    },
    {
      id: 'sim-valorant-finished',
      sportType: 'Esports',
      game: 'Valorant',
      league: 'VCT Pacific',
      leagueCode: 'VCT',
      startTime: vnTime(-2, 16, 0),
      status: 'FINISHED',
      source: 'ArenaHub Live Simulator',
      homeTeam: { name: 'Gen.G Valorant', code: 'GEN' },
      awayTeam: { name: 'Team Secret', code: 'TS' },
      minute: 24,
      homeScore: 13,
      awayScore: 8,
      highlightVideoId: 'Ljjosjs0oc8',
      stats: [
        { label: 'Round thắng', home: 13, away: 8 },
        { label: 'First Blood', home: 13, away: 8 },
        { label: 'Clutch', home: 4, away: 1 },
      ],
      eventFeeds: {
        simulated: [
          {
            type: 'SCORE', minute: 21, homeScore: 13, awayScore: 8,
            recordedAt: vnTime(-2, 17, 20),
            text: 'Gen.G khép lại bản đồ quyết định với chiến thắng 13–8'
          }
        ]
      }
    },
    {
      id: 'sim-football-finished',
      sportType: 'Football',
      game: 'Football',
      league: 'Ngoại hạng Anh',
      leagueCode: 'PL',
      startTime: vnTime(-3, 21, 30),
      status: 'FINISHED',
      source: 'ArenaHub Live Simulator',
      homeTeam: { name: 'Arsenal', code: 'ARS' },
      awayTeam: { name: 'Aston Villa', code: 'AVL' },
      minute: 90,
      homeScore: 2,
      awayScore: 0,
      highlightVideoId: 'cCAkAomXO3w',
      stats: [
        { label: 'Kiểm soát bóng', home: 58, away: 42, unit: '%' },
        { label: 'Sút trúng đích', home: 7, away: 3 },
        { label: 'Phạt góc', home: 8, away: 4 },
      ],
      eventFeeds: {
        simulated: [
          {
            type: 'SCORE', minute: 77, homeScore: 2, awayScore: 0,
            recordedAt: vnTime(-3, 23, 5),
            text: 'Bukayo Saka (Arsenal) ấn định chiến thắng 2–0'
          },
          {
            type: 'SCORE', minute: 34, homeScore: 1, awayScore: 0,
            recordedAt: vnTime(-3, 22, 4),
            text: 'Martin Odegaard (Arsenal) mở tỷ số 1–0'
          }
        ]
      }
    }
  ];
}

export async function seedDemoMatches() {
  const seeds = demoMatches();
  const activeIds = seeds.map((match) => match.id);
  await db.query(
    `DELETE FROM matches WHERE simulated AND NOT (id = ANY($1::text[]))`,
    [activeIds]
  );
  for (const match of seeds) {
    await upsertSimulatedMatch(match);
    // Reset corrupted or runaway scores accumulated in older volumes
    const maxScore = match.game === 'Valorant' ? 13 : match.game === 'Football' ? 6 : 3;
    await db.query(
      `UPDATE matches
       SET details = details || jsonb_build_object(
         'homeScore', $2::int,
         'awayScore', $3::int,
         'minute', $4::int
       )
       WHERE id = $1 AND simulated AND (
         COALESCE((details->>'homeScore')::int, 0) > $5
         OR COALESCE((details->>'awayScore')::int, 0) > $5
       )`,
      [match.id, match.homeScore ?? 0, match.awayScore ?? 0, match.minute ?? 0, maxScore]
    );
  }
}

const playersByGame = {
  Football: {
    home: ['Vinicius Jr.', 'Jude Bellingham', 'Kylian Mbappe', 'Federico Valverde', 'Rodrygo'],
    away: ['Rafael Leao', 'Christian Pulisic', 'Alvaro Morata', 'Tijjani Reijnders', 'Theo Hernandez'],
  },
  LoL: {
    home: ['Faker', 'Gumayusi', 'Zeus', 'Oner', 'Keria'],
    away: ['Chovy', 'Peyz', 'Kiin', 'Canyon', 'Lehends'],
  },
  Valorant: {
    home: ['f0rsakeN', 'Jinggg', 'something', 'd4v41', 'mindfreak'],
    away: ['MaKo', 'BuZz', 'Flashback', 'BeYN', 'Foxy9'],
  },
  AoV: {
    home: ['Lai Bâng', 'Fish', 'Red', 'Khoa', 'Jiro'],
    away: ['Nunu', 'Difoxn', 'Ligky', 'KSSA', 'Littleboyz'],
  },
};

const pick = (list) => list[Math.floor(Math.random() * list.length)];

export function nextSimulatedState(match, nowIso = new Date().toISOString(), forceGoal = false) {
  const details = structuredClone(match.details ?? {});
  const sportType = match.sportType ?? match.sport_type ?? 'Football';
  const game = details.game ?? (sportType === 'Esports' ? 'LoL' : 'Football');
  const homeName = details.homeTeam?.name ?? 'Đội nhà';
  const awayName = details.awayTeam?.name ?? 'Đội khách';
  let homeScore = Number.isInteger(details.homeScore) ? details.homeScore : 0;
  let awayScore = Number.isInteger(details.awayScore) ? details.awayScore : 0;

  const homeSide = Math.random() < 0.55;
  const teamName = homeSide ? homeName : awayName;
  const roster = playersByGame[game] ?? playersByGame.Football;
  const player = pick(homeSide ? roster.home : roster.away);
  const stats = Array.isArray(details.stats) ? details.stats.map((row) => ({ ...row })) : [];
  const bumpStat = (label, deltaHome, deltaAway) => {
    const stat = stats.find((row) => row.label === label);
    if (!stat) return;
    stat.home = Math.max(0, (Number(stat.home) || 0) + deltaHome);
    stat.away = Math.max(0, (Number(stat.away) || 0) + deltaAway);
  };

  let minute = Number.isInteger(details.minute) ? details.minute : 15;
  let event;
  const roll = forceGoal ? 0.1 : Math.random();

  if (game === 'Valorant') {
    minute = minute >= 24 ? 10 : minute + 1;
    if (roll < 0.55) {
      if (homeSide) homeScore += 1;
      else awayScore += 1;
      if (homeScore > 13 || awayScore > 13) {
        homeScore = 10;
        awayScore = 9;
      }
      bumpStat('Round thắng', homeSide ? 1 : 0, homeSide ? 0 : 1);
      bumpStat('First Blood', homeSide ? 1 : 0, homeSide ? 0 : 1);
      event = {
        type: 'SCORE', minute, homeScore, awayScore, recordedAt: nowIso,
        text: `THẮNG ROUND! ${player} (${teamName}) tỏa sáng với pha Clutch nâng tỷ số ${homeScore}–${awayScore}`
      };
    } else if (roll < 0.8) {
      bumpStat('Đặt Spike', homeSide ? 1 : 0, homeSide ? 0 : 1);
      event = {
        type: 'OBJECTIVE', minute, recordedAt: nowIso,
        text: `${teamName} kiểm soát site thành công và đặt Spike!`
      };
    } else {
      bumpStat('Clutch', homeSide ? 1 : 0, homeSide ? 0 : 1);
      event = {
        type: 'SCORE_UPDATE', minute, recordedAt: nowIso,
        text: `ACE! ${player} (${teamName}) quét sạch đội hình đối phương!`
      };
    }
    details.minuteOrGame = `Map 3 · Round ${minute}`;
  } else if (game === 'AoV') {
    minute = minute >= 28 ? 10 : minute + 2;
    if (roll < 0.35) {
      if (homeSide) homeScore += 1;
      else awayScore += 1;
      if (homeScore > 3 || awayScore > 3) {
        homeScore = 1;
        awayScore = 1;
      }
      bumpStat('Mạng hạ gục', homeSide ? 4 : 1, homeSide ? 1 : 4);
      bumpStat('Tổng vàng', homeSide ? 5 : 1, homeSide ? 1 : 5);
      bumpStat('Trụ phá hủy', homeSide ? 2 : 0, homeSide ? 0 : 2);
      event = {
        type: 'SCORE', minute, homeScore, awayScore, recordedAt: nowIso,
        text: `QUÉT SẠCH! ${player} (${teamName}) dẫn dắt giao tranh đẩy nhà chính, tỷ số ${homeScore}–${awayScore}`
      };
    } else if (roll < 0.7) {
      const obj = pick(['Tà Thần Caesar Bạo Chúa', 'Rồng Ánh Sáng', 'Caesar Hắc Ám']);
      bumpStat('Tà Thần Caesar', homeSide ? 1 : 0, homeSide ? 0 : 1);
      bumpStat('Tổng vàng', homeSide ? 2 : 0, homeSide ? 0 : 2);
      event = {
        type: 'OBJECTIVE', minute, recordedAt: nowIso,
        text: `${teamName} ăn thành công ${obj}!`
      };
    } else {
      bumpStat('Mạng hạ gục', homeSide ? 2 : 0, homeSide ? 0 : 2);
      event = {
        type: 'SCORE_UPDATE', minute, recordedAt: nowIso,
        text: `DOUBLE KILL! ${player} (${teamName}) càn quét giao tranh đường giữa!`
      };
    }
    details.minuteOrGame = `Ván ${Math.min(5, homeScore + awayScore + 1)} · ${minute}'`;
  } else if (game === 'LoL') {
    minute = minute >= 44 ? 15 : Math.min(44, minute + 2);
    if (roll < 0.35) {
      if (homeSide) homeScore += 1;
      else awayScore += 1;
      if (homeScore > 3 || awayScore > 3) {
        homeScore = 1;
        awayScore = 1;
      }
      bumpStat('Mạng hạ gục', homeSide ? 3 : 1, homeSide ? 1 : 3);
      bumpStat('Tổng vàng', homeSide ? 4 : 1, homeSide ? 1 : 4);
      bumpStat('Trụ phá hủy', homeSide ? 2 : 0, homeSide ? 0 : 2);
      event = {
        type: 'SCORE', minute, homeScore, awayScore, recordedAt: nowIso,
        text: `QUÉT SẠCH! ${player} (${teamName}) dẫn dắt giao tranh nâng tỷ số ${homeScore}–${awayScore}`
      };
    } else if (roll < 0.7) {
      const obj = pick(['Baron Nashor', 'Rồng Nguyên Tố', 'Rồng Ngàn Tuổi', 'Sứ Giả Khe Nứt']);
      bumpStat('Rồng nguyên tố', homeSide ? 1 : 0, homeSide ? 0 : 1);
      bumpStat('Tổng vàng', homeSide ? 2 : 0, homeSide ? 0 : 2);
      event = {
        type: 'OBJECTIVE', minute, recordedAt: nowIso,
        text: `${teamName} tiêu diệt thành công ${obj}!`
      };
    } else {
      bumpStat('Mạng hạ gục', homeSide ? 1 : 0, homeSide ? 0 : 1);
      bumpStat('Tổng vàng', homeSide ? 1 : 0, homeSide ? 0 : 1);
      event = {
        type: 'SCORE_UPDATE', minute, recordedAt: nowIso,
        text: `${player} (${teamName}) tỏa sáng với pha hạ gục mãn nhãn!`
      };
    }
    details.minuteOrGame = `Ván ${Math.min(5, homeScore + awayScore + 1)} · ${minute}'`;
  } else {
    minute = minute >= 89 ? 46 : Math.min(89, minute + 3);
    if (roll < 0.4) {
      if (homeSide) homeScore += 1;
      else awayScore += 1;
      if (homeScore > 6 || awayScore > 6) {
        homeScore = 2;
        awayScore = 1;
      }
      bumpStat('Sút trúng đích', homeSide ? 1 : 0, homeSide ? 0 : 1);
      bumpStat('Tổng cú sút', homeSide ? 1 : 0, homeSide ? 0 : 1);
      event = {
        type: 'SCORE', minute, homeScore, awayScore, recordedAt: nowIso,
        text: `BÀN THẮNG! ${player} (${teamName}) ghi bàn nâng tỷ số ${homeScore}–${awayScore}`
      };
    } else if (roll < 0.65) {
      event = {
        type: 'YELLOW_CARD', minute, recordedAt: nowIso,
        text: `Thẻ vàng · ${player} · ${teamName}`
      };
    } else if (roll < 0.85) {
      bumpStat('Phạt góc', homeSide ? 1 : 0, homeSide ? 0 : 1);
      bumpStat('Tổng cú sút', homeSide ? 1 : 0, homeSide ? 0 : 1);
      const possession = stats.find((row) => row.label === 'Kiểm soát bóng');
      if (possession) {
        const delta = homeSide ? 1 : -1;
        possession.home = Math.min(70, Math.max(30, possession.home + delta));
        possession.away = 100 - possession.home;
      }
      event = {
        type: 'SCORE_UPDATE', minute, recordedAt: nowIso,
        text: `Cơ hội nguy hiểm! ${player} (${teamName}) dứt điểm buộc thủ môn đẩy bóng chịu phạt góc`
      };
    } else {
      event = {
        type: 'SUBSTITUTION', minute, recordedAt: nowIso,
        text: `Thay người · ${teamName} điều chỉnh nhân sự chiến thuật`
      };
    }
  }

  const simulated = [event, ...(details.eventFeeds?.simulated ?? [])].slice(0, 40);
  details.game = game;
  details.minute = minute;
  details.homeScore = homeScore;
  details.awayScore = awayScore;
  details.stats = stats;
  details.sourceUpdatedAt = nowIso;
  details.eventFeeds = { ...(details.eventFeeds ?? {}), simulated };
  return details;
}

export async function simulateMatchEvent(matchId, { forceGoal = false } = {}) {
  const connection = await db.connect();
  try {
    await connection.query('BEGIN');
    const { rows: [current] } = await connection.query(
      `SELECT ${matchColumns} FROM matches
       WHERE id = $1 AND simulated AND visible AND status = 'LIVE' FOR UPDATE`,
      [matchId]
    );
    if (!current) {
      await connection.query('ROLLBACK');
      return null;
    }
    const nextDetails = nextSimulatedState(current, new Date().toISOString(), forceGoal);
    const { rows: [updated] } = await connection.query(
      `UPDATE matches SET details = $2, revision = revision + 1
       WHERE id = $1 RETURNING ${matchColumns}`,
      [matchId, nextDetails]
    );
    await connection.query('COMMIT');
    return unpackMatch(updated);
  } catch (error) {
    await connection.query('ROLLBACK');
    throw error;
  } finally {
    connection.release();
  }
}

export function scheduleSimulator(publish) {
  const liveIds = ['sim-football-live', 'sim-lol-live', 'sim-valorant-live', 'sim-aov-live'];
  let cursor = 0;
  const timer = setInterval(async () => {
    const id = liveIds[cursor++ % liveIds.length];
    try {
      const updated = await simulateMatchEvent(id);
      if (updated) publish(updated);
    } catch (error) {
      console.warn(`LiveMatchSimulator (${id}): ${error.message}`);
    }
  }, 15_000);
  timer.unref();
  return timer;
}
