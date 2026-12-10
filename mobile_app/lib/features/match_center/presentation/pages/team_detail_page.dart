import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/shared_widgets.dart';
import '../../../../injection_container.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../domain/entities/match_entity.dart';
import '../../domain/entities/standings_entity.dart';
import '../providers/standings_provider.dart';
import '../widgets/match_score_card.dart';

class TeamDetailPage extends StatefulWidget {
  const TeamDetailPage({super.key, required this.league, required this.teamId});

  final String league;
  final String teamId;

  @override
  State<TeamDetailPage> createState() => _TeamDetailPageState();
}

class _TeamDetailPageState extends State<TeamDetailPage> {
  late final StandingsProvider _provider = sl<StandingsProvider>();

  @override
  void initState() {
    super.initState();
    unawaited(_provider.loadTeam(league: widget.league, teamId: widget.teamId));
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: _provider,
    child: Scaffold(
      appBar: AppBar(title: const Text('Thông tin đội bóng')),
      body: Consumer<StandingsProvider>(
        builder: (context, provider, _) {
          final team = provider.team;
          if (provider.loading && team == null) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: ShimmerCardList(count: 5, height: 92),
            );
          }
          if (team == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: EmptyPanel(
                  provider.error ?? 'Không tìm thấy đội bóng.',
                  icon: Icons.shield_outlined,
                  retry: () => provider.loadTeam(
                    league: widget.league,
                    teamId: widget.teamId,
                  ),
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () =>
                provider.loadTeam(league: widget.league, teamId: widget.teamId),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _TeamHeader(
                  team,
                  followed: context
                      .watch<NotificationProvider>()
                      .preferences
                      .followsTeam(team.id),
                  onFollow: () =>
                      context.read<NotificationProvider>().toggleTeam(
                        id: team.id,
                        name: team.name,
                        upcoming: team.upcoming,
                      ),
                ),
                const SizedBox(height: 18),
                _SectionTitle(
                  'Vị trí tại các giải',
                  icon: Icons.emoji_events_outlined,
                ),
                const SizedBox(height: 8),
                if (team.positions.isEmpty)
                  const EmptyPanel('Chưa có dữ liệu xếp hạng của đội này.'),
                if (team.positions.isNotEmpty)
                  SizedBox(
                    height: 112,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: team.positions.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (_, index) =>
                          _PositionCard(team.positions[index]),
                    ),
                  ),
                const SizedBox(height: 20),
                _SectionTitle(
                  'Lịch sắp tới',
                  icon: Icons.calendar_month_outlined,
                ),
                const SizedBox(height: 8),
                if (team.upcoming.isEmpty)
                  const EmptyPanel('Chưa có lịch thi đấu sắp tới.'),
                for (final match in team.upcoming.take(8))
                  _MatchItem(match: match),
                const SizedBox(height: 20),
                _SectionTitle('Kết quả gần đây', icon: Icons.history_rounded),
                const SizedBox(height: 8),
                if (team.results.isEmpty)
                  const EmptyPanel('Chưa có kết quả gần đây.'),
                for (final match in team.results.take(8))
                  _MatchItem(match: match),
                const SizedBox(height: 20),
                _SectionTitle(
                  'Đội hình (${team.players.length})',
                  icon: Icons.groups_2_outlined,
                ),
                const SizedBox(height: 8),
                _PlayersList(players: team.players),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _TeamHeader extends StatelessWidget {
  const _TeamHeader(
    this.team, {
    required this.followed,
    required this.onFollow,
  });
  final TeamProfileEntity team;
  final bool followed;
  final VoidCallback onFollow;

  @override
  Widget build(BuildContext context) => Panel(
    child: Row(
      children: [
        SizedBox(
          width: 82,
          height: 82,
          child: ArenaImage(team.logoUrl, logo: true),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                team.name,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                '${team.abbreviation} · ${team.primaryLeague}',
                style: TextStyle(color: mutedColor(context)),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: followed ? 'Bỏ theo dõi đội' : 'Theo dõi đội',
          onPressed: onFollow,
          icon: Icon(
            followed ? Icons.notifications_active : Icons.add_alert_outlined,
          ),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {required this.icon});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 8),
      Text(text, style: Theme.of(context).textTheme.titleLarge),
    ],
  );
}

class _PositionCard extends StatelessWidget {
  const _PositionCard(this.position);
  final TeamPositionEntity position;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 190,
    child: Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            position.league,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const Spacer(),
          Text(
            '#${position.rank}',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text('${position.points} điểm · ${position.played} trận'),
        ],
      ),
    ),
  );
}

class _MatchItem extends StatelessWidget {
  const _MatchItem({required this.match});
  final MatchEntity match;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: MatchScoreCard(
      match: match,
      onTap: () =>
          context.push('/match/${Uri.encodeComponent(match.id)}', extra: match),
    ),
  );
}

class _PlayersList extends StatelessWidget {
  const _PlayersList({required this.players});
  final List<PlayerEntity> players;

  @override
  Widget build(BuildContext context) {
    if (players.isEmpty) {
      return const EmptyPanel('Chưa có dữ liệu cầu thủ của đội này.');
    }
    final groups = <String, List<PlayerEntity>>{};
    for (final player in players) {
      groups
          .putIfAbsent(
            player.position.isEmpty ? 'Khác' : player.position,
            () => [],
          )
          .add(player);
    }
    return Column(
      children: [
        for (final group in groups.entries)
          Card(
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              initiallyExpanded: true,
              title: Text(
                '${group.key} (${group.value.length})',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              children: [
                for (final player in group.value)
                  ListTile(
                    leading: CircleAvatar(
                      child: player.jersey.isEmpty
                          ? const Icon(Icons.person_outline)
                          : Text(player.jersey),
                    ),
                    title: Text(player.name),
                    subtitle: Text(
                      [
                        if (player.nationality.isNotEmpty) player.nationality,
                        if (player.age != null) '${player.age} tuổi',
                      ].join(' · '),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
