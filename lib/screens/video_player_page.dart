import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../models/video_model.dart';
import '../db/database_helper.dart';
import '../theme/theme_notifier.dart';

class VideoPlayerPage extends StatefulWidget {
  final Video video;
  final List<Video>? allVideos;

  const VideoPlayerPage({super.key, required this.video, this.allVideos});

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late YoutubePlayerController _controller;
  final dbHelper = DatabaseHelper();
  bool _watched = false;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _watched = widget.video.watched;
    _currentIndex = widget.allVideos?.indexWhere((v) => v.videoId == widget.video.videoId) ?? 0;
    _initController(widget.video.videoId);
  }

  void _initController(String videoId) {
    _controller = YoutubePlayerController(
      params: YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        enableCaption: true,
        interfaceLanguage: 'en',
        color: 'red',
      ),
    )..loadVideoById(videoId: videoId);
  }

  Future<void> _markAsWatched() async {
    final watchedVideo = Video(
      videoId: widget.video.videoId,
      title: widget.video.title,
      thumbnailUrl: widget.video.thumbnailUrl,
      watched: true,
    );
    await dbHelper.markAsWatched(watchedVideo);

    setState(() {
      _watched = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Marked as watched')),
    );
  }

  void _goToVideo(int index) {
    if (widget.allVideos == null || index < 0 || index >= widget.allVideos!.length) return;
    final nextVideo = widget.allVideos![index];

    setState(() {
      _currentIndex = index;
      _watched = nextVideo.watched;
    });

    _controller.loadVideoById(videoId: nextVideo.videoId);
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.allVideos?[_currentIndex] ?? widget.video;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bool canGoPrevious = _currentIndex > 0;
    final bool canGoNext = widget.allVideos != null && _currentIndex < widget.allVideos!.length - 1;

    return YoutubePlayerScaffold(
      controller: _controller,
      builder: (context, player) => Scaffold(
        appBar: AppBar(
          title: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Colors.red, Colors.orangeAccent],
            ).createShader(bounds),
            child: Text(
              video.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          actions: [
            IconButton(
              tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () {
                context.read<ThemeNotifier>().toggleTheme();
              },
            ),
          ],
        ),
        body: GestureDetector(
          onHorizontalDragEnd: (details) {
            if (details.primaryVelocity! < 0) {
              _goToVideo(_currentIndex + 1);
            } else if (details.primaryVelocity! > 0) {
              _goToVideo(_currentIndex - 1);
            }
          },
          child: SingleChildScrollView(
            child: Column(
              children: [
                player,
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    video.title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.skip_previous),
                        label: const Text("Previous"),
                        onPressed: canGoPrevious ? () => _goToVideo(_currentIndex - 1) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        ),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.check),
                        label: Text(_watched ? "Already Watched" : "Mark as Watched"),
                        onPressed: _watched ? null : _markAsWatched,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _watched ? Colors.grey : Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        ),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.skip_next),
                        label: const Text("Next"),
                        onPressed: canGoNext ? () => _goToVideo(_currentIndex + 1) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
