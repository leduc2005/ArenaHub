import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:url_launcher/url_launcher.dart';

import '../../core/data/arena_api.dart';
import '../../core/presentation/ui.dart';
import 'discussion.dart';

const _days = ['Hôm qua', 'Hôm nay', 'Ngày mai'];
const _statuses = {
  'Tất cả': '',
  'Đang diễn ra': 'LIVE',
  'Lịch sắp đá': 'UPCOMING',
  'Kết quả': 'FINISHED',
};

class MatchPage extends StatefulWidget {
  const MatchPage({super.key, required this.active});
  final bool active;
  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  String day = _days[1];
  String status = _statuses.keys.first;
  String league = 'Tất cả giải đấu';
  List<Json> matches = [];
  bool loading = true;
  bool failed = false;
  bool openingMatch = false;
  int sequence = 0;
  Timer? autoRefresh;

  @override
  void initState() {
    super.initState();
    unawaited(load());
    autoRefresh = Timer.periodic(const Duration(seconds: 45), (_) {
      if (widget.active && day == _days[1] && !loading)
        unawaited(load(silent: true));
    });
  }

  @override
  void dispose() {
    autoRefresh?.cancel();
    super.dispose();
  }

  Future<void> load({bool silent = false}) async {
    if (!mounted) return;
    final run = ++sequence;
    final store = context.read<ArenaStore>();
    final query = {
      'date': arenaDay(_days.indexOf(day) - 1),
      'source': 'internet',
    };
    setState(() {
      loading = !silent;
      failed = false;
      if (!silent) matches = objects(store.cached('/matches', query)?['items']);
    });
    try {
      final result = await store.request('/matches', query: query, cache: true);
      if (mounted && run == sequence) {
        setState(() => matches = objects(result['items']));
      }
    } catch (_) {
      if (mounted && run == sequence) setState(() => failed = true);
    } finally {
      if (mounted && run == sequence) setState(() => loading = false);
    }
  }

  Future<void> openMatch(Json match) async {
    if (openingMatch) return;
    openingMatch = true;
    try {
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => MatchDetail(match)));
    } finally {
      openingMatch = false;
    }
    await load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = matches
        .where(
          (match) =>
              _statuses[status]!.isEmpty ||
              match['status'] == _statuses[status],
        )
        .toList();
    final leagues = [
      'Tất cả giải đấu',
      ...{for (final match in filtered) '${match['league']}'},
    ];
    final activeLeague = leagues.contains(league) ? league : leagues.first;
    final groups = <String, List<Json>>{};
    for (final match in filtered) {
      final name = '${match['league']}';
      if (activeLeague == leagues.first || name == activeLeague) {
        groups.putIfAbsent(name, () => []).add(match);
      }
    }
    return RefreshIndicator(
      onRefresh: load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: [
          Chips(
            labels: _days,
            value: day,
            onChanged: (value) {
              day = value;
              status = value == _days.first
                  ? 'Kết quả'
                  : value == _days.last
                  ? 'Lịch sắp đá'
                  : 'Tất cả';
              league = leagues.first;
              load();
            },
          ),
          const SizedBox(height: 12),
          Chips(
            labels: _statuses.keys.toList(),
            value: status,
            onChanged: (value) => setState(() => status = value),
          ),
          const SizedBox(height: 16),
          Text('Giải đấu', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          Semantics(
            label: 'Giải đấu',
            child: DropdownButtonFormField<String>(
              key: ValueKey(activeLeague),
              initialValue: activeLeague,
              isExpanded: true,
              items: [
                for (final name in leagues)
                  DropdownMenuItem(value: name, child: Text(name)),
              ],
              onChanged: (value) =>
                  setState(() => league = value ?? leagues.first),
            ),
          ),
          const SizedBox(height: 16),
          if (loading) const LinearProgressIndicator(),
          if (failed)
            EmptyPanel(
              matches.isEmpty
                  ? 'Không thể tải lịch đấu.'
                  : 'Đang xem dữ liệu đã lưu.',
              retry: load,
              icon: Icons.cloud_off_outlined,
            ),
          if (groups.isEmpty && !loading && !failed)
            const EmptyPanel('Không có trận đấu phù hợp cho ngày này.'),
          for (final group in groups.entries) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                group.key,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final match in group.value)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ScoreCard(match, onTap: () => openMatch(match)),
              ),
          ],
          if (matches.any((match) => match['source'] == 'OpenLigaDB'))
            TextButton(
              onPressed: () => launchUrl(
                Uri.https('www.openligadb.de', '/en/license'),
                mode: LaunchMode.externalApplication,
              ),
              child: const Text('Dữ liệu OpenLigaDB · ODbL 1.0'),
            ),
        ],
      ),
    );
  }
}

class ScoreCard extends StatelessWidget {
  const ScoreCard(this.match, {super.key, this.onTap});
  final Json match;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final live = match['status'] == 'LIVE';
    final upcoming = match['status'] == 'UPCOMING';
    final colors = Theme.of(context).colorScheme;
    final status = live
        ? match['liveEstimated'] == true
              ? '● THEO GIỜ DỰ KIẾN'
              : "● LIVE${match['minute'] == null ? '' : "  ${match['minute']}'"}"
        : upcoming
        ? 'SẮP DIỄN RA'
        : 'FT';
    final score = upcoming
        ? arenaTime(match['startTime'])
        : "${match['homeScore'] ?? '–'} : ${match['awayScore'] ?? '–'}";
    return Panel(
      onTap: onTap,
      background: live ? colors.secondaryContainer : null,
      child: Column(
        children: [
          Row(
            children: [
              CategoryLabel(match['sportType']),
              const Spacer(),
              Text(
                status,
                style: TextStyle(
                  color: live ? colors.primary : muted(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _Team(object(match['homeTeam']))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  score,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: upcoming ? 26 : 34,
                    fontWeight: FontWeight.w900,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Expanded(child: _Team(object(match['awayTeam']))),
            ],
          ),
        ],
      ),
    );
  }
}

class _Team extends StatelessWidget {
  const _Team(this.team);
  final Json team;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        width: 48,
        height: 48,
        child: team['logoUrl'] is String
            ? ArenaImage(team['logoUrl'], logo: true)
            : CircleAvatar(
                backgroundColor: const Color(0xff334155),
                child: Text(
                  '${team['code'] ?? '?'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
      ),
      const SizedBox(height: 6),
      Text(
        '${team['name']}',
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
    ],
  );
}

class MatchDetail extends StatefulWidget {
  const MatchDetail(this.initial, {super.key});
  final Json initial;
  @override
  State<MatchDetail> createState() => _MatchDetailState();
}

class _MatchDetailState extends State<MatchDetail> {
  late Json match = widget.initial;
  late final String id = '${widget.initial['id']}';
  late final String path = '/matches/${Uri.encodeComponent(id)}';
  late final io.Socket socket;
  bool connected = false;
  bool refreshing = false;
  String? refreshError;
  int liveSnapshots = 0;
  String tab = 'Diễn biến trực tiếp';
  bool glow = false;
  Timer? flash;

  @override
  void initState() {
    super.initState();
    unawaited(refresh());
    socket = io.io(
      serverUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableForceNew()
          .build(),
    );
    socket
      ..onConnect((_) {
        socket.emit('join_match_room', {'matchId': id});
      })
      ..onDisconnect((_) {
        if (mounted) setState(() => connected = false);
      })
      ..on('match_live_updated', (value) {
        if (!mounted || value is! Map || value['id'] != id) return;
        liveSnapshots++;
        update(object(value), fromSocket: true);
      })
      ..connect();
  }

  void update(Json next, {bool fromSocket = false}) {
    if (!mounted ||
        next['id'] != id ||
        (next['revision'] as int? ?? 0) < (match['revision'] as int? ?? 0)) {
      return;
    }
    final changed =
        next['homeScore'] != match['homeScore'] ||
        next['awayScore'] != match['awayScore'];
    setState(() {
      match = next;
      refreshError = null;
      if (fromSocket) connected = true;
      if (changed) glow = true;
    });
    if (changed) {
      flash?.cancel();
      flash = Timer(const Duration(milliseconds: 600), () {
        if (mounted) setState(() => glow = false);
      });
    }
  }

  Future<void> refresh() async {
    if (!mounted || refreshing) return;
    final snapshotsBefore = liveSnapshots;
    final store = context.read<ArenaStore>();
    setState(() {
      refreshing = true;
      refreshError = null;
    });
    try {
      update(await store.request(path));
    } catch (_) {
      if (mounted && liveSnapshots == snapshotsBefore) {
        setState(() {
          refreshError =
              'Chưa tải được chi tiết trận. Đang hiển thị dữ liệu gần nhất.';
        });
      }
    } finally {
      if (mounted) setState(() => refreshing = false);
    }
  }

  @override
  void dispose() {
    flash?.cancel();
    socket.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statistics = tab == 'Thống kê';
    final discussion = tab == 'Bình luận';
    final rows = objects(match[statistics ? 'stats' : 'events']);
    return Scaffold(
      appBar: AppBar(
        title: Text('${match['league']}'),
        actions: [
          IconButton(
            onPressed: refreshing ? null : refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: glow
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                ),
                child: ScoreCard(match),
              ),
              if (refreshing) const LinearProgressIndicator(),
              if (refreshError case final String message)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: EmptyPanel(
                    message,
                    retry: refresh,
                    icon: Icons.cloud_off_outlined,
                  ),
                ),
              if (match['status'] == 'LIVE')
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    match['liveEstimated'] == true
                        ? 'Đang trong khung giờ thi đấu dự kiến. Tỷ số có thể cập nhật trễ.'
                        : connected
                        ? 'Đã kết nối cập nhật trực tiếp'
                        : 'Đang kết nối cập nhật trực tiếp…',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted(context)),
                  ),
                ),
              if (match['sourceUrl'] case final String sourceUrl)
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.parse(sourceUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text(
                    'Nguồn: ${match['source']}${match['source'] == 'OpenLigaDB' ? ' · ODbL 1.0' : ''}',
                  ),
                ),
              const SizedBox(height: 8),
              Chips(
                labels: const ['Diễn biến trực tiếp', 'Thống kê', 'Bình luận'],
                value: tab,
                onChanged: (value) => setState(() => tab = value),
              ),
              const SizedBox(height: 8),
              if (discussion)
                MatchDiscussion(
                  matchId: id,
                  socket: socket,
                  live: match['status'] == 'LIVE',
                )
              else ...[
                if (rows.isEmpty)
                  EmptyPanel(
                    statistics
                        ? 'Nguồn chưa cung cấp thống kê.'
                        : 'Nguồn chưa cung cấp sự kiện cho trận này.',
                  ),
                for (final row in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: statistics
                        ? _Stat(row)
                        : Panel(
                            child: Row(
                              children: [
                                Text(
                                  _eventTime(row),
                                  style: const TextStyle(
                                    color: arenaRed,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Icon(
                                  switch (row['type']) {
                                    'SCORE' => Icons.sports_soccer,
                                    'SCORE_UPDATE' => Icons.scoreboard_outlined,
                                    'CARD' ||
                                    'YELLOW_CARD' ||
                                    'RED_CARD' => Icons.style_rounded,
                                    'SUBSTITUTION' => Icons.swap_horiz_rounded,
                                    'END' => Icons.flag_outlined,
                                    'PAUSE' => Icons.pause_circle_outline,
                                    'START' ||
                                    'RESUME' => Icons.play_circle_outline,
                                    _ => Icons.timer_outlined,
                                  },
                                  size: 20,
                                  color: switch (row['type']) {
                                    'YELLOW_CARD' => const Color(0xffad7100),
                                    'RED_CARD' => Theme.of(
                                      context,
                                    ).colorScheme.error,
                                    _ => muted(context),
                                  },
                                ),
                                const SizedBox(width: 10),
                                Expanded(child: Text('${row['text']}')),
                              ],
                            ),
                          ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _eventTime(Json event) {
  final minute = event['minute'];
  final added = event['addedTime'];
  if (minute != null)
    return "$minute${added is int && added > 0 ? '+$added' : ''}'";
  return arenaTime(event['recordedAt']);
}

class _Stat extends StatelessWidget {
  const _Stat(this.row);
  final Json row;
  @override
  Widget build(BuildContext context) {
    final home = row['home'] as num;
    final away = row['away'] as num;
    final unit = row['unit'] ?? '';
    final sum = home + away;
    return Panel(
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '$home$unit',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              Expanded(
                child: Text('${row['label']}', textAlign: TextAlign.center),
              ),
              Text(
                '$away$unit',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: LinearProgressIndicator(
                    value: sum == 0 ? 0 : home / sum,
                    color: arenaRed,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: LinearProgressIndicator(
                  value: sum == 0 ? 0 : away / sum,
                  color: indigo,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
