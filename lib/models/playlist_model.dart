class Playlist {
  final int? id;
  final String title;
  final String url;

  Playlist({this.id, required this.title, required this.url});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'url': url,
    };
  }

  factory Playlist.fromMap(Map<String, dynamic> map) {
    return Playlist(
      id: map['id'],
      title: map['title'],
      url: map['url'],
    );
  }
}
