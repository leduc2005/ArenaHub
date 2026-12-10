import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player/youtube_player.dart';

import '../../../../core/lifecycle/app_lifecycle_observer.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/video_highlight_entity.dart';
import '../providers/highlight_provider.dart';
import '../widgets/video_highlight_card.dart';

class VideoHighlightPlayerPage extends StatefulWidget {
  const VideoHighlightPlayerPage({
    super.key,
    required this.videoId,
    this.initial,
  });

  final String videoId;
  final VideoHighlightEntity? initial;

  @override
  State<VideoHighlightPlayerPage> createState() =>
      _VideoHighlightPlayerPageState();
}

class _VideoHighlightPlayerPageState extends State<VideoHighlightPlayerPage> {
  late final YoutubePlayerController _controller;
  StreamSubscription<AppLifecycleState>? _lifecycleSub;
  VideoHighlightEntity? _current;
  List<VideoHighlightEntity> _related = const [];
  bool _loadingMeta = true;

  @override
  void initState() {
    super.initState();
    _current = widget.initial;
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: false,
    );
    _lifecycleSub = sl<AppLifecycleObserver>().stream.listen((state) {
      if (state == AppLifecycleState.paused ||
          state == AppLifecycleState.inactive) {
        _controller.pauseVideo();
      }
    });
    unawaited(_loadDetail(widget.videoId));
  }

  Future<void> _loadDetail(String id) async {
    setState(() => _loadingMeta = true);
    final detail = await context.read<HighlightProvider>().fetchDetail(id);
    if (!mounted) return;
    setState(() {
      if (detail != null) {
        _current = detail.video;
        _related = detail.related;
      }
      _loadingMeta = false;
    });
  }

  void _switchVideo(VideoHighlightEntity next) {
    setState(() => _current = next);
    _controller.loadVideoById(videoId: next.videoId);
    unawaited(_loadDetail(next.videoId));
  }

  Future<void> _openYoutube() async {
    final id = _current?.videoId ?? widget.videoId;
    final url = Uri.https('www.youtube.com', '/watch', {'v': id});
    if (!await launchUrl(url, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không mở được YouTube.')),
      );
    }
  }

  @override
  void dispose() {
    _lifecycleSub?.cancel();
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = _current;
    return Scaffold(
      appBar: AppBar(title: const Text('Video Highlight')),
      body: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: YoutubePlayer(controller: _controller),
              ),
            ),
            const SizedBox(height: 16),
            if (video != null) ...[
              Row(
                children: [
                  CategoryLabel(video.category, game: video.game),
                  const SizedBox(width: 8),
                  if (video.league.isNotEmpty)
                    Expanded(
                      child: Text(
                        video.league,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                video.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                formatVideoCaption(context, video),
                style: TextStyle(color: mutedColor(context), fontSize: 13),
              ),
            ] else if (_loadingMeta)
              const ShimmerCardList(count: 1, height: 68),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _openYoutube,
              icon: const Icon(Icons.play_circle_outline),
              label: const Text('Mở trên YouTube'),
            ),
            const SizedBox(height: 24),
            Text(
              'Video Highlight Liên quan',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (_loadingMeta && _related.isEmpty)
              const ShimmerCardList(count: 3, height: 84),
            if (!_loadingMeta && _related.isEmpty)
              const EmptyPanel(
                'Chưa có video liên quan.',
                icon: Icons.video_library_outlined,
              ),
            for (final item in _related)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VideoHighlightCard(
                  video: item,
                  compact: true,
                  onTap: () => _switchVideo(item),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
