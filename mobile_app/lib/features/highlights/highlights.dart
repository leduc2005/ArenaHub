import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player/youtube_player.dart';

import '../../core/data/arena_api.dart';
import '../../core/presentation/ui.dart';

class HighlightsPage extends StatefulWidget {
  const HighlightsPage({super.key});

  @override
  State<HighlightsPage> createState() => _HighlightsPageState();
}

class _HighlightsPageState extends State<HighlightsPage> {
  static const all = 'Tất cả';
  String league = all;
  List<String> leagues = [];
  List<Json> videos = [];
  int page = 1;
  int requestId = 0;
  bool more = false;
  bool loading = false;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(load());
  }

  Future<void> load({bool append = false}) async {
    final store = context.read<ArenaStore>();
    final next = append ? page + 1 : 1;
    final id = ++requestId;
    final query = {'page': '$next', if (league != all) 'league': league};
    final cached = store.cached('/highlights', query);
    setState(() {
      failed = false;
      loading = true;
      if (!append) {
        videos = objects(cached?['items']);
        more = false;
      }
    });
    try {
      final result = await store.request(
        '/highlights',
        query: query,
        cache: true,
      );
      if (!mounted || id != requestId) return;
      setState(() {
        leagues = List<String>.from(result['leagues'] as List);
        final incoming = objects(result['items']);
        videos = append
            ? [
                ...videos,
                ...incoming.where(
                  (row) => !videos.any(
                    (video) => video['videoId'] == row['videoId'],
                  ),
                ),
              ]
            : incoming;
        page = next;
        more = result['hasMore'] == true;
      });
    } catch (_) {
      if (mounted && id == requestId) setState(() => failed = true);
    } finally {
      if (mounted && id == requestId) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: load,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Chips(
          labels: [all, ...leagues],
          value: league,
          onChanged: (value) {
            if (value == league) return;
            league = value;
            unawaited(load());
          },
        ),
        const SizedBox(height: 8),
        if (loading) const LinearProgressIndicator(),
        if (failed)
          EmptyPanel(
            videos.isEmpty
                ? 'Không tải được Highlights.'
                : 'Đang xem video đã lưu trong danh sách.',
            retry: load,
          ),
        if (!loading && !failed && videos.isEmpty)
          const EmptyPanel(
            'Chưa có highlights cho giải này.',
            icon: Icons.movie_outlined,
          ),
        for (final video in videos)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _VideoCard(video),
          ),
        if (more)
          OutlinedButton(
            onPressed: loading ? null : () => load(append: true),
            child: const Text('Xem thêm'),
          ),
      ],
    ),
  );
}

String _videoCaption(BuildContext context, Json video) {
  final date = DateTime.tryParse('${video['publishedAt']}')?.toLocal();
  return [
    '${video['channel']}',
    if (date != null) MaterialLocalizations.of(context).formatCompactDate(date),
  ].join(' · ');
}

class _VideoCard extends StatelessWidget {
  const _VideoCard(this.video);
  final Json video;

  @override
  Widget build(BuildContext context) => Panel(
    padding: EdgeInsets.zero,
    onTap: () =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => _VideoDetail(video))),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ArenaImage(video['thumbnailUrl']),
                const Center(
                  child: CircleAvatar(
                    backgroundColor: Color(0xb2141418),
                    radius: 25,
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 31,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 10, 2, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${video['league']}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${video['title']}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                _videoCaption(context, video),
                style: TextStyle(color: muted(context), fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _VideoDetail extends StatefulWidget {
  const _VideoDetail(this.video);
  final Json video;

  @override
  State<_VideoDetail> createState() => _VideoDetailState();
}

class _VideoDetailState extends State<_VideoDetail> {
  late final controller = YoutubePlayerController.fromVideoId(
    videoId: widget.video['videoId'] as String,
    autoPlay: false,
  );

  @override
  void dispose() {
    controller.close();
    super.dispose();
  }

  Future<void> openYoutube() async {
    final url = Uri.https('www.youtube.com', '/watch', {
      'v': widget.video['videoId'] as String,
    });
    if (!await launchUrl(url, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Không mở được YouTube.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Highlights')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            YoutubePlayer(controller: controller),
            const SizedBox(height: 16),
            Text(
              '${widget.video['title']}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              _videoCaption(context, widget.video),
              style: TextStyle(color: muted(context)),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: openYoutube,
              icon: const Icon(Icons.play_circle_outline),
              label: const Text('Mở trên YouTube'),
            ),
          ],
        ),
      ),
    ),
  );
}
