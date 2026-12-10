import 'package:flutter/material.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../domain/entities/match_entity.dart';

class MatchScoreCard extends StatelessWidget {
  const MatchScoreCard({
    super.key,
    required this.match,
    this.onTap,
  });

  final MatchEntity match;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final live = match.isLive;
    final upcoming = match.isUpcoming;

    final statusText = live
        ? match.liveEstimated
            ? '● THEO GIỜ DỰ KIẾN'
            : match.minuteOrGame != null && match.minuteOrGame!.isNotEmpty
                ? '● LIVE · ${match.minuteOrGame}'
                : "● LIVE${match.minute == null ? '' : "  ${match.minute}'"}"
        : upcoming
            ? 'SẮP DIỄN RA'
            : 'FT';

    final scoreText = upcoming
        ? arenaTime(match.startTime?.toIso8601String())
        : "${match.homeScore ?? '–'} : ${match.awayScore ?? '–'}";

    final homeWon = match.isFinished &&
        match.homeScore != null &&
        match.awayScore != null &&
        match.homeScore! > match.awayScore!;
    final awayWon = match.isFinished &&
        match.homeScore != null &&
        match.awayScore != null &&
        match.awayScore! > match.homeScore!;

    return Panel(
      onTap: onTap,
      background: live ? colors.secondaryContainer : null,
      child: Column(
        children: [
          Row(
            children: [
              CategoryLabel(match.sportType, game: match.game),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  statusText,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: live ? colors.primary : mutedColor(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _TeamColumn(team: match.homeTeam, highlight: homeWon),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  scoreText,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: upcoming ? 26 : 34,
                    fontWeight: FontWeight.w900,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Expanded(
                child: _TeamColumn(team: match.awayTeam, highlight: awayWon),
              ),
            ],
          ),
          if (match.highlightVideoId != null &&
              match.highlightVideoId!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.play_circle_filled_rounded,
                  size: 16,
                  color: colors.primary,
                ),
                const SizedBox(width: 5),
                Text(
                  'Có Video Highlight',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({required this.team, this.highlight = false});
  final TeamInfoEntity team;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final monogram = CircleAvatar(
      backgroundColor: const Color(0xFF334155),
      child: Text(
        team.code,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
    return Column(
      children: [
        SizedBox(
          width: 48,
          height: 48,
          child: team.logoUrl != null && team.logoUrl!.isNotEmpty
              ? ArenaImage(team.logoUrl, logo: true, fallback: monogram)
              : monogram,
        ),
        const SizedBox(height: 6),
        Text(
          team.name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: highlight ? FontWeight.w900 : FontWeight.w700,
            fontSize: 13,
            color: highlight ? Theme.of(context).colorScheme.primary : null,
          ),
        ),
      ],
    );
  }
}
