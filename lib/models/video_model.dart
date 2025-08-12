class Video {
  final String videoId;
  final String title;
  final String thumbnailUrl;
  bool watched;

  Video({
    required this.videoId,
    required this.title,
    required this.thumbnailUrl,
    this.watched = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'videoId': videoId,
      'title': title,
      'thumbnailUrl': thumbnailUrl,
      'watched': watched ? 1 : 0,
    };
  }

  factory Video.fromMap(Map<String, dynamic> map) {
    return Video(
      videoId: map['videoId'],
      title: map['title'],
      thumbnailUrl: map['thumbnailUrl'],
      watched: map['watched'] == 1,
    );
  }
}
