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
      if (!provider.loading) {
        unawaited(provider.loadMatches(silent: true));
      }
    });
  }

  @override
  void dispose() {
    _autoRefresh?.cancel();
    super.dispose();
  }

  Future<void> _pickDate(MatchProvider provider) async {
    final firstDate = archiveStartDate;
    final lastDate = currentSeasonEndDate();
    final initialDate = provider.selectedDate.isBefore(firstDate)
        ? firstDate
        : provider.selectedDate.isAfter(lastDate)
        ? lastDate
        : provider.selectedDate;

    final picked = await showDatePicker(
      context: context,
      locale: const Locale('vi'),
      firstDate: firstDate,
      lastDate: lastDate,
      initialDate: initialDate,
      helpText: 'Chọn ngày thi đấu',
      confirmText: 'Xem lịch',
      cancelText: 'Hủy',
    );
    if (picked == null || !mounted) return;
    provider.selectDate(picked);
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
    final singleGroups = provider.groupedMatches;
    final hasAny = singleGroups.isNotEmpty;
    final selected = provider.selectedDate;
    final quickDates = List.generate(
      7,
      (index) => selected.add(Duration(days: index - 3)),
    );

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
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/standings'),
              icon: const Icon(Icons.leaderboard_rounded),
              label: const Text('Bảng xếp hạng & Đội bóng'),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              IconButton.filledTonal(
                tooltip: 'Ngày trước',
                onPressed: provider.selectPreviousDay,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _pickDate(provider),
                  icon: const Icon(Icons.calendar_month_rounded, size: 20),
                  label: Text(
                    provider.dateRangeLabel,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Ngày sau',
                onPressed: provider.selectNextDay,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: quickDates.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final date = quickDates[index];
                final active =
                    date.year == selected.year &&
                    date.month == selected.month &&
                    date.day == selected.day;
                return ChoiceChip(
                  selected: active,
                  onSelected: (_) => provider.selectDate(date),
                  label: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        date.weekday == DateTime.sunday
                            ? 'CN'
                            : 'T${date.weekday + 1}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      Text(
                        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  provider.loadedRangeLabel,
                  style: TextStyle(color: mutedColor(context), fontSize: 12),
                ),
              ),
              if (!provider.isTodaySingleDay)
                TextButton(
                  onPressed: provider.resetToToday,
                  child: const Text('Hôm nay'),
                ),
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
            labels: [
              for (final entry in MatchProvider.statusMap.entries)
                if (entry.value.isNotEmpty) entry.key,
            ],
            value: provider.status,
            onChanged: (status) => provider.selectStatus(
              status == provider.status
                  ? MatchProvider.statusMap.keys.first
                  : status,
            ),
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
              'Không có trận đấu phù hợp trong ngày đã chọn.',
              icon: Icons.scoreboard_outlined,
            ),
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
