import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/shared_widgets.dart';
import '../../../../injection_container.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../domain/entities/standings_entity.dart';
import '../providers/standings_provider.dart';

class StandingsPage extends StatefulWidget {
  const StandingsPage({super.key, this.initialLeague = 'eng.1'});

  final String initialLeague;

  @override
  State<StandingsPage> createState() => _StandingsPageState();
}

class _StandingsPageState extends State<StandingsPage> {
  late final StandingsProvider _provider = sl<StandingsProvider>();

  @override
  void initState() {
    super.initState();
    unawaited(_provider.initialize(initialLeague: widget.initialLeague));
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
      appBar: AppBar(title: const Text('Bảng xếp hạng')),
      body: Consumer<StandingsProvider>(
        builder: (context, provider, _) {
          final table = provider.standings;
          return RefreshIndicator(
            onRefresh: () => provider.selectCompetition(
              table?.competition.slug ?? widget.initialLeague,
            ),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                if (provider.competitions.isNotEmpty)
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: provider.competitions.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final item = provider.competitions[index];
                        return ChoiceChip(
                          label: Text(item.name),
                          selected: table?.competition.slug == item.slug,
                          onSelected: (_) =>
                              provider.selectCompetition(item.slug),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 14),
                if (provider.loading && table == null)
                  const ShimmerCardList(count: 5, height: 58),
                if (provider.error != null && table == null)
                  EmptyPanel(
                    provider.error!,
                    icon: Icons.leaderboard_outlined,
                    retry: () => provider.initialize(
                      initialLeague: widget.initialLeague,
                    ),
                  ),
                if (table != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              table.competition.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              table.season,
                              style: TextStyle(color: mutedColor(context)),
                            ),
                          ],
                        ),
                      ),
                      if (provider.loading)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      const SizedBox(width: 8),
                      Builder(
                        builder: (context) {
                          final notifications = context
                              .watch<NotificationProvider>();
                          final followed = notifications.preferences
                              .followsLeague(table.competition.slug);
                          return IconButton.filledTonal(
                            tooltip: followed
                                ? 'Bỏ theo dõi giải'
                                : 'Theo dõi giải',
                            onPressed: () => notifications.toggleLeague(
                              slug: table.competition.slug,
                              name: table.competition.name,
                            ),
                            icon: Icon(
                              followed
                                  ? Icons.notifications_active
                                  : Icons.add_alert_outlined,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _StandingsTable(
                    table: table,
                    onTeamTap: (entry) => context.push(
                      '/team/${Uri.encodeComponent(table.competition.slug)}/${Uri.encodeComponent(entry.teamId)}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Chạm vào tên đội để xem cầu thủ, lịch đấu, kết quả và vị trí ở các giải.',
                    style: TextStyle(color: mutedColor(context), fontSize: 12),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _StandingsTable extends StatelessWidget {
  const _StandingsTable({required this.table, required this.onTeamTap});

  final StandingsEntity table;
  final ValueChanged<StandingEntryEntity> onTeamTap;

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<StandingEntryEntity>>{};
    for (final entry in table.items) {
      grouped.putIfAbsent(entry.group, () => []).add(entry);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final group in grouped.entries) ...[
          if (group.key.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 6),
              child: Text(
                group.key,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 650,
                child: Column(
                  children: [
                    const _TableHeader(),
                    for (final entry in group.value)
                      _StandingRow(entry: entry, onTap: () => onTeamTap(entry)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) => Container(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: const Row(
      children: [
        SizedBox(width: 42, child: Center(child: Text('#'))),
        SizedBox(width: 260, child: Text('Đội bóng')),
        _HeaderCell('Tr'),
        _HeaderCell('T'),
        _HeaderCell('H'),
        _HeaderCell('B'),
        _HeaderCell('HS'),
        _HeaderCell('Đ', bold: true),
      ],
    ),
  );
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.value, {this.bold = false});
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 48,
    child: Center(
      child: Text(
        value,
        style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w600),
      ),
    ),
  );
}

class _StandingRow extends StatelessWidget {
  const _StandingRow({required this.entry, required this.onTap});

  final StandingEntryEntity entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    child: InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Theme.of(context).dividerColor),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            SizedBox(
              width: 42,
              child: Center(
                child: Text(
                  '${entry.rank}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            SizedBox(
              width: 260,
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                    height: 30,
                    child: ArenaImage(entry.logoUrl, logo: true),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      entry.teamName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            _NumberCell(entry.played),
            _NumberCell(entry.wins),
            _NumberCell(entry.draws),
            _NumberCell(entry.losses),
            _NumberCell(entry.goalDifference, signed: true),
            _NumberCell(entry.points, bold: true),
          ],
        ),
      ),
    ),
  );
}

class _NumberCell extends StatelessWidget {
  const _NumberCell(this.value, {this.bold = false, this.signed = false});

  final int value;
  final bool bold;
  final bool signed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 48,
    child: Center(
      child: Text(
        signed && value > 0 ? '+$value' : '$value',
        style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w500),
      ),
    ),
  );
}
