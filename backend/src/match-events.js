const hasScore = ({ homeScore, awayScore }) =>
  Number.isInteger(homeScore) && Number.isInteger(awayScore);
const scoreText = ({ homeScore, awayScore }) => `${homeScore}–${awayScore}`;

export function mergeMatchDetails(previous, snapshot, recordedAt = new Date().toISOString()) {
  const { status, ...incoming } = snapshot;
  const past = previous?.details ?? {};
  const { events: legacyEvents, ...previousDetails } = past;
  const details = {
    ...previousDetails,
    ...incoming,
    eventFeeds: { ...past.eventFeeds, ...incoming.eventFeeds }
  };
  if (!Object.keys(details.eventFeeds).length && legacyEvents) details.events = legacyEvents;
  if (status !== 'UPCOMING' && hasScore(past) && !hasScore(details)) {
    details.homeScore = past.homeScore;
    details.awayScore = past.awayScore;
  }

  const observed = [...(past.observedEvents ?? [])];
  const canRecordScore = status !== 'UPCOMING' && hasScore(details);
  const knownScore = hasScore(past);
  const scoreChanged = knownScore
    ? past.homeScore !== details.homeScore || past.awayScore !== details.awayScore
    : status === 'LIVE' && (details.homeScore > 0 || details.awayScore > 0);
  if (canRecordScore && scoreChanged) {
    const corrected = knownScore && (details.homeScore < past.homeScore || details.awayScore < past.awayScore);
    observed.push({
      type: 'SCORE_UPDATE', minute: details.minute ?? null, recordedAt,
      homeScore: details.homeScore, awayScore: details.awayScore, corrected,
      text: `${corrected ? 'Nguồn điều chỉnh tỷ số' : 'Cập nhật tỷ số'}: ${scoreText(details)}`
    });
  }

  if (previous && details.phase && past.phase !== details.phase) {
    if (details.phase === 'PAUSED') observed.push({
      type: 'PAUSE', minute: details.minute ?? null, recordedAt, text: 'Tạm nghỉ'
    });
    if (details.phase === 'IN_PLAY' && previous.status === 'UPCOMING') observed.push({
      type: 'START', minute: 0, recordedAt, text: 'Bắt đầu trận đấu'
    });
    if (details.phase === 'IN_PLAY' && past.phase === 'PAUSED') observed.push({
      type: 'RESUME', minute: details.minute ?? null, recordedAt, text: 'Trận đấu tiếp tục'
    });
  }

  details.observedEvents = observed.slice(-100);
  return details;
}

export function matchTimeline(status, details) {
  const goals = details.eventFeeds?.goals ?? details.events ?? [];
  const simulated = details.eventFeeds?.simulated ?? [];
  const events = [
    ...goals,
    ...simulated,
    ...(details.eventFeeds?.bookings ?? []),
    ...(details.eventFeeds?.substitutions ?? []),
    ...(details.observedEvents ?? []).filter((event) =>
      event.type !== 'SCORE_UPDATE' || event.corrected || !goals.some((goal) =>
        goal.homeScore === event.homeScore && goal.awayScore === event.awayScore))
  ];
  events.sort((a, b) =>
    (b.minute ?? 10000) - (a.minute ?? 10000) ||
    (b.addedTime ?? 0) - (a.addedTime ?? 0) ||
    (b.recordedAt ?? '').localeCompare(a.recordedAt ?? ''));
  if (status === 'FINISHED') {
    events.unshift({
      type: 'END',
      minute: details.minute ?? null,
      text: hasScore(details) ? `Kết thúc trận · ${scoreText(details)}` : 'Kết thúc trận'
    });
  }
  return events;
}
