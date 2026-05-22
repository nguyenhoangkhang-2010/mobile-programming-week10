import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/favorite_model.dart';

class FavoriteDB {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await init();
    return _db!;
  }

  Future<Database> init() async {
    final path = join(await getDatabasesPath(), "favorites.db");

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE favorites(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            start_name TEXT,
            start_lat REAL,
            start_lng REAL,
            end_name TEXT,
            end_lat REAL,
            end_lng REAL,
            mode TEXT,
            distance TEXT,
            duration TEXT,
            polyline TEXT
          )
        ''');
      },
    );
  }

  Future<void> insert(FavoriteRoute f) async {
    final database = await db;

    await database.insert("favorites", {
      "start_name": f.startName,
      "start_lat": f.startLat,
      "start_lng": f.startLng,
      "end_name": f.endName,
      "end_lat": f.endLat,
      "end_lng": f.endLng,
      "mode": f.mode,
      "distance": f.distance,
      "duration": f.duration,
      "polyline": f.polyline,
    });
  }

  Future<List<FavoriteRoute>> getAll() async {
    final database = await db;
    final data = await database.query("favorites");

    return data.map((e) {
      return FavoriteRoute(
        id: e["id"] as int,
        startName: e["start_name"] as String,
        startLat: e["start_lat"] as double,
        startLng: e["start_lng"] as double,
        endName: e["end_name"] as String,
        endLat: e["end_lat"] as double,
        endLng: e["end_lng"] as double,
        mode: e["mode"] as String,
        distance: e["distance"] as String,
        duration: e["duration"] as String,
        polyline: e["polyline"] as String,
      );
    }).toList();
  }
}