import 'package:flutter/material.dart';
import '../models/video_model.dart';
import '../services/youtube_api_service.dart';
import 'video_player_page.dart';
import '../db/database_helper.dart';
import '../widgets/video_tile.dart';

class VideoListPage extends StatefulWidget {
  final String playlistUrl;

  const VideoListPage({super.key, required this.playlistUrl});

  @override
  State<VideoListPage> createState() => _VideoListPageState();
}

class _VideoListPageState extends State<VideoListPage> {
  final _apiService = YouTubeApiService();
  List<Video> _videos = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchVideos();
  }

  Future<void> _fetchVideos() async {
    try {
      final apiVideos = await _apiService.fetchPlaylistVideos(widget.playlistUrl);
      final watchedIds = await DatabaseHelper().getWatchedVideoIds();

      for (var video in apiVideos) {
        if (watchedIds.contains(video.videoId)) {
          video.watched = true;
        }
      }

      setState(() {
        _videos = apiVideos;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _refresh() async {
    setState(() => _isLoading = true);
    await _fetchVideos();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Playlist Videos"),
        centerTitle: true,
        elevation: 4,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Text(
          "❌ Error:\n$_error",
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.colorScheme.error),
        ),
      )
          : RefreshIndicator(
        onRefresh: _refresh,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          itemCount: _videos.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final video = _videos[index];
            return GestureDetector(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VideoPlayerPage(
                      video: video,
                      allVideos: _videos,
                    ),
                  ),
                );
                _fetchVideos();
              },
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      child: Image.network(
                        video.thumbnailUrl,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            video.title,
                            style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                video.watched ? Icons.check_circle : Icons.radio_button_unchecked,
                                size: 18,
                                color: video.watched ? Colors.green : Colors.grey,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                video.watched ? "Watched" : "Not watched",
                                style: TextStyle(
                                  color: video.watched ? Colors.green : Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
