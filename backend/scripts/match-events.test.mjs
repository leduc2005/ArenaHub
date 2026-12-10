import test from 'node:test';
import assert from 'node:assert/strict';
import { currentSeasonRange } from '../src/db.js';
import { isValidHighlightTitle } from '../src/highlights.js';
import { matchTimeline, mergeMatchDetails } from '../src/match-events.js';
import { nextSimulatedState } from '../src/match-simulator.js';
import { decodeEntities, detectGame, extractThumbnail } from '../src/sources.js';
import { normalizeStandings } from '../src/standings.js';

const fixture = { status: 'UPCOMING', phase: 'TIMED', homeScore: null, awayScore: null };
const record = (previous, snapshot, time) => ({
  status: snapshot.status, details: mergeMatchDetails(previous, snapshot, time)
});

test('live score updates persist once and give way to the provider goal', () => {
  const upcoming = record(null, fixture);
  const started = record(upcoming, { status: 'LIVE', phase: 'IN_PLAY', homeScore: 0, awayScore: 0 });
  const score = { status: 'LIVE', phase: 'IN_PLAY', homeScore: 1, awayScore: 0, minute: 23 };
  const scored = record(started, score, '2026-11-29T14:12:00Z');
  assert.deepEqual(matchTimeline('LIVE', scored.details).map((event) => event.type), ['SCORE_UPDATE', 'START']);
  const repeated = record(scored, score, '2026-11-29T14:13:00Z');
  assert.deepEqual(repeated, scored);
  const goal = { type: 'SCORE', minute: 23, homeScore: 1, awayScore: 0, text: 'A. Player · 1–0' };
  const expanded = record(scored, { ...score, eventFeeds: { goals: [goal] } });
  assert.deepEqual(matchTimeline('LIVE', expanded.details).map((event) => event.type), ['SCORE', 'START']);
});

test('missing feed fields preserve existing provider events and score corrections are visible', () => {
  const booking = { type: 'YELLOW_CARD', minute: 11, text: 'Thẻ vàng' };
  const sub = { type: 'SUBSTITUTION', minute: 48, text: 'Thay người' };
  const pre = record(null, { status: 'LIVE', homeScore: 1, awayScore: 0, eventFeeds: { bookings: [booking], substitutions: [sub] } });
  const unknown = record(pre, { status: 'LIVE', homeScore: null, awayScore: null });
  assert.equal(unknown.details.homeScore, 1);
  assert.deepEqual(unknown.details.observedEvents, pre.details.observedEvents);
  const corrected = record(unknown, { status: 'LIVE', homeScore: 0, awayScore: 0, minute: 52 });
  const events = matchTimeline('LIVE', corrected.details);
  assert.ok(events.some((event) => event.type === 'SCORE_UPDATE' && event.corrected));
  assert.ok(events.includes(booking));
  assert.ok(events.includes(sub));
});

test('simulated match generator handles Football, LoL, Valorant and AoV cleanly', () => {
  const football = nextSimulatedState({
    sportType: 'Football',
    details: { homeTeam: { name: 'Real Madrid' }, awayTeam: { name: 'AC Milan' }, minute: 70, homeScore: 2, awayScore: 1, stats: [], eventFeeds: { simulated: [] } }
  }, '2026-12-02T12:00:00Z', true);
  assert.equal(football.minute, 73);
  assert.equal(football.homeScore + football.awayScore, 4);

  const valorant = nextSimulatedState({
    sportType: 'Esports',
    details: { game: 'Valorant', homeTeam: { name: 'Paper Rex' }, awayTeam: { name: 'DRX' }, minute: 20, homeScore: 11, awayScore: 9, stats: [], eventFeeds: { simulated: [] } }
  }, '2026-12-02T12:00:00Z', true);
  assert.equal(valorant.minute, 21);
  assert.ok(valorant.minuteOrGame.includes('Round 21'));

  const aov = nextSimulatedState({
    sportType: 'Esports',
    details: { game: 'AoV', homeTeam: { name: 'Saigon Phantom' }, awayTeam: { name: 'Buriram United' }, minute: 16, homeScore: 2, awayScore: 1, stats: [], eventFeeds: { simulated: [] } }
  }, '2026-12-02T12:00:00Z', true);
  assert.equal(aov.minute, 18);
  assert.equal(aov.homeScore + aov.awayScore, 4);
});

test('HTML entity decoder, game classifier, highlight filter and dynamic season range work accurately', () => {
  assert.equal(decodeEntities('Chủ tịch tiếp ch&iacute;nh thức &quot;VFF&quot; v&ograve;ng 16'), 'Chủ tịch tiếp chính thức "VFF" vòng 16');
  assert.equal(detectGame('Esports', 'Paper Rex thắng đậm tại VCT Pacific Valorant'), 'Valorant');
  assert.equal(detectGame('Esports', 'Saigon Phantom vô địch Đấu Trường Danh Vọng Liên Quân'), 'AoV');
  assert.equal(detectGame('Esports', 'T1 hạ Gen.G ở LCK'), 'LoL');
  assert.equal(isValidHighlightTitle('Highlight | Arsenal - Aston Villa | Ngoại Hạng Anh', 'Football'), true);
  assert.equal(isValidHighlightTitle('Tranh cãi trọng tài | Talk Sports', 'Football'), false);
  assert.equal(isValidHighlightTitle('25 Peak VALORANT Plays from VCT 2026', 'Esports'), true);
  assert.equal(isValidHighlightTitle('THE BEST AKAME DANCES OF 2026', 'Esports'), false);
  assert.equal(extractThumbnail({ content: '<img src="https://cdn.vtv.vn/photo.jpg" />' }), 'https://cdn.vtv.vn/photo.jpg');

  const dec2026 = currentSeasonRange(new Date('2026-12-02T00:00:00Z'));
  assert.equal(dec2026.minDate, '2026-01-01');
  assert.equal(dec2026.maxDate, '2027-06-30');
  const aug2027 = currentSeasonRange(new Date('2027-08-15T00:00:00Z'));
  assert.equal(aug2027.minDate, '2026-01-01');
  assert.equal(aug2027.maxDate, '2028-06-30');
});

test('ESPN standings are normalized for the mobile table and team navigation', () => {
  const table = normalizeStandings({
    children: [{
      name: '2026-27 Premier League',
      standings: {
        seasonDisplayName: '2026-27 Premier League',
        entries: [{
          team: { id: '359', displayName: 'Arsenal', abbreviation: 'ARS', logos: [{ href: 'crest.png' }] },
          stats: [
            { name: 'rank', value: 1 }, { name: 'gamesPlayed', value: 14 },
            { name: 'wins', value: 9 }, { name: 'ties', value: 4 },
            { name: 'losses', value: 1 }, { name: 'pointDifferential', value: 10 },
            { name: 'points', value: 31 }
          ]
        }]
      }
    }]
  }, { slug: 'eng.1', name: 'Premier League', code: 'PL' });
  assert.equal(table.items.length, 1);
  assert.equal(table.items[0].teamId, '359');
  assert.equal(table.items[0].points, 31);
  assert.equal(table.items[0].goalDifference, 10);
});
