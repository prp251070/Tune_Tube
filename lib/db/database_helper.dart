import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/video_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'watched_videos.db');

    return openDatabase(
      path,
      version: 1,
        onCreate: (db, version) async {
          await db.execute('''
          CREATE TABLE watched_videos (
            videoId TEXT PRIMARY KEY,
            title TEXT,
            thumbnailUrl TEXT,
            watched INTEGER
          )
        ''');
          await createPlaylistsTable(db);
        }

    );
  }
  Future<void> createPlaylistsTable(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS playlists (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT,
      url TEXT
    )
  ''');
  }
  Future<void> insertPlaylist(String title, String url) async {
    final db = await database;
    await db.insert('playlists', {'title': title, 'url': url});
  }

  Future<List<Map<String, dynamic>>> getPlaylists() async {
    final db = await database;
    return await db.query('playlists');
  }
  Future<void> deletePlaylist(int id) async {
    final db = await database;
    await db.delete(
      'playlists',
      where: 'id = ?',
      whereArgs: [id],
    );
  }


  Future<void> markAsWatched(Video video) async {
    final db = await database;
    await db.insert(
      'watched_videos',
      video.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<String>> getWatchedVideoIds() async {
    final db = await database;
    final result = await db.query('watched_videos', columns: ['videoId']);
    return result.map((row) => row['videoId'] as String).toList();
  }

  Future<bool> isWatched(String videoId) async {
    final db = await database;
    final result = await db.query(
      'watched_videos',
      where: 'videoId = ?',
      whereArgs: [videoId],
    );
    return result.isNotEmpty;
  }

}
