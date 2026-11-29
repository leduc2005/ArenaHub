import test from 'node:test';
import assert from 'node:assert/strict';
import { matchTimeline, mergeMatchDetails } from '../src/match-events.js';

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

test('estimated kickoff does not generate a confirmed event and final scores are recorded', () => {
  const estimated = record(record(null, fixture), {
    status: 'LIVE', liveEstimated: true, homeScore: null, awayScore: null, phase: null
  });
  assert.deepEqual(matchTimeline('LIVE', estimated.details), []);
  const final = record(estimated, { status: 'FINISHED', liveEstimated: false, homeScore: 2, awayScore: 2 });
  assert.deepEqual(matchTimeline('FINISHED', final.details), [
    { type: 'END', minute: null, text: 'Kết thúc trận · 2–2' }
  ]);
});
