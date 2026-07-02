import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/location_record.dart';

/// Owns the raw SQLite connection and queries.
/// This is the only class in the app allowed to talk to sqflite directly —
/// everything else (ViewModel, UI) goes through [LocationRepository].
/// Single Responsibility: persistence mechanics only, no business logic.
class LocationDatabase {
  LocationDatabase._internal();
  static final LocationDatabase instance = LocationDatabase._internal();

  static const String _tableName = 'location_records';
  // Tiny key-value table used to hand the last known battery reading from
  // the UI isolate to the background isolate — the two isolates run
  // separate Flutter engines and can't share the battery platform channel,
  // but they share this SQLite file, so it's the simplest bridge.
  static const String _settingsTable = 'app_settings';
  static const String batteryLevelKey = 'last_battery_level';
  static const int _dbVersion = 2;

  Database? _database;

  Future<Database> get database async => _database ??= await _initDatabase();

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = p.join(databasesPath, 'location_tracker.db');
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            timestamp TEXT NOT NULL,
            accuracy REAL NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE $_settingsTable (
            key TEXT PRIMARY KEY,
            value TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS $_settingsTable (
              key TEXT PRIMARY KEY,
              value TEXT
            )
          ''');
        }
      },
    );
  }

  Future<int> insert(LocationRecord record) async {
    final db = await database;
    return db.insert(_tableName, record.toMap());
  }

  Future<List<LocationRecord>> getAll() async {
    final db = await database;
    final maps = await db.query(_tableName, orderBy: 'timestamp DESC');
    return maps.map(LocationRecord.fromMap).toList();
  }

  Future<void> clear() async {
    final db = await database;
    await db.delete(_tableName);
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(_settingsTable, {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query(
      _settingsTable,
      where: 'key = ?',
      whereArgs: [key],
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }
}
