import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/video_model.dart';

class YouTubeApiService {
  static const String _apiKey = ''; // Replace this
  static const String _baseUrl = '';

  Future<List<Video>> fetchPlaylistVideos(String playlistUrl) async {
    final String? playlistId = _extractPlaylistId(playlistUrl);
    if (playlistId == null) throw Exception('Invalid playlist URL');

    List<Video> videos = [];
    String? nextPageToken;

    do {
      final response = await http.get(Uri.https(
        _baseUrl,
        '/youtube/v3/playlistItems',
        {
          'part': 'snippet',
          'playlistId': playlistId,
          'maxResults': '50',
          'pageToken': nextPageToken ?? '',
          'key': _apiKey,
        },
      ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final items = data['items'];

        for (var item in items) {
          final snippet = item['snippet'];
          final videoId = snippet['resourceId']['videoId'];
          final title = snippet['title'];
          final thumbnail = snippet['thumbnails']['default']['url'];

          videos.add(Video(
            videoId: videoId,
            title: title,
            thumbnailUrl: thumbnail,
          ));
        }

        nextPageToken = data['nextPageToken'];
      } else {
        throw Exception('Failed to fetch playlist videos');
      }
    } while (nextPageToken != null);

    return videos;
  }

  String? _extractPlaylistId(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    if (uri.queryParameters.containsKey('list')) {
      return uri.queryParameters['list'];
    }

    return null;
  }
}
