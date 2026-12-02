import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../domain/entities/match_entity.dart';
import '../providers/match_provider.dart';
import '../widgets/match_score_card.dart';

class MatchCenterPage extends StatefulWidget {
  const MatchCenterPage({super.key});

  @override
  State<MatchCenterPage> createState() => _MatchCenterPageState();
}

class _MatchCenterPageState extends State<MatchCenterPage> {
  Timer? _autoRefresh;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(context.read<MatchProvider>().loadMatches());
    });
    _autoRefresh = Timer.periodic(const Duration(seconds: 45), (_) {
      if (!mounted) return;
      final provider = context.read<MatchProvider>();
      if (provider.isTodaySingleDay && !provider.loading) {
        unawaited(provider.loadMatches(silent: true));
      }
    });
  }

  @override
  void dispose() {
    _autoRefresh?.cancel();
    super.dispose();
  }

  Future<void> _pickDateRange(MatchProvider provider) async {
    final firstDate = archiveStartDate;
    final lastDate = currentSeasonEndDate();
    final initialStart = provider.dateFrom.isBefore(firstDate)
        ? firstDate
        : provider.dateFrom;
    final initialEnd =
        provider.dateTo.isAfter(lastDate) ? lastDate : provider.dateTo;

    final picked = await showDateRangePicker(
      context: context,
      locale: const Locale('vi'),
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
      helpText: 'Chọn khoảng ngày thi đấu (tối đa 31 ngày)',
      saveText: 'Xem lịch',
      cancelText: 'Hủy',
    );
    if (picked == null || !mounted) return;
    final warning = provider.selectDateRange(picked);
    if (warning != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(warning)));
    }
  }

  Widget _buildMatchTile(MatchEntity match, MatchProvider provider) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: MatchScoreCard(
          match: match,
          onTap: () async {
            await context.push(
              '/match/${Uri.encodeComponent(match.id)}',
              extra: match,
            );
            if (mounted) unawaited(provider.loadMatches(silent: true));
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MatchProvider>();
    final leagues = provider.availableLeagues;
    final activeLeague = provider.activeLeague;
    final isMultiDay = provider.isMultiDay;
    final singleGroups = provider.groupedMatches;
    final multiGroups = provider.groupedByDayAndLeague;
    final hasAny = isMultiDay ? multiGroups.isNotEmpty : singleGroups.isNotEmpty;

    return RefreshIndicator(
      onRefresh: () => provider.loadMatches(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: [
          if (provider.offline ||
              (provider.error != null && provider.allMatches.isNotEmpty))
            OfflineBanner(
              message: provider.offline
                  ? 'Đang xem lịch & tỷ số đã lưu (Ngoại tuyến).'
                  : provider.error!,
              onRetry: () => provider.loadMatches(),
            ),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _pickDateRange(provider),
                  icon: const Icon(Icons.date_range_rounded, size: 20),
                  label: Text(
                    provider.dateRangeLabel,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              if (!provider.isTodaySingleDay) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: provider.resetToToday,
                  child: const Text('Hôm nay'),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Chips(
            labels: MatchProvider.sportLabels,
            value: provider.sport,
            onChanged: provider.selectSport,
          ),
          if (provider.sport == 'Esports') ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Chips(
                labels: MatchProvider.esportsGameLabels,
                value: provider.game,
                onChanged: provider.selectGame,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Chips(
            labels: MatchProvider.statusMap.keys.toList(),
            value: provider.status,
            onChanged: provider.selectStatus,
          ),
          const SizedBox(height: 14),
          Text('Giải đấu', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            key: ValueKey(
              '${provider.dateRangeLabel}_${provider.sport}_${provider.game}_$activeLeague',
            ),
            initialValue: activeLeague,
            isExpanded: true,
            items: [
              for (final name in leagues)
                DropdownMenuItem(value: name, child: Text(name)),
            ],
            onChanged: (value) {
              if (value != null) provider.selectLeague(value);
            },
          ),
          const SizedBox(height: 16),
          if (provider.loading && provider.allMatches.isEmpty)
            const ShimmerCardList(count: 3, height: 142),
          if (provider.error != null &&
              provider.allMatches.isEmpty &&
              !provider.loading)
            EmptyPanel(
              provider.error!,
              retry: () => provider.loadMatches(),
              icon: Icons.cloud_off_outlined,
            ),
          if (!hasAny && !provider.loading && provider.error == null)
            const EmptyPanel(
              'Không có trận đấu phù hợp trong khoảng ngày đã chọn.',
              icon: Icons.scoreboard_outlined,
            ),
          if (isMultiDay)
            for (final dayEntry in multiGroups.entries) ...[
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 6),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatViDayHeader(dayEntry.key),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              for (final leagueEntry in dayEntry.value.entries) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  child: Text(
                    leagueEntry.key,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: mutedColor(context),
                        ),
                  ),
                ),
                for (final match in leagueEntry.value)
                  _buildMatchTile(match, provider),
              ],
            ]
          else
            for (final entry in singleGroups.entries) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  entry.key,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final match in entry.value) _buildMatchTile(match, provider),
            ],
        ],
      ),
    );
  }
}
