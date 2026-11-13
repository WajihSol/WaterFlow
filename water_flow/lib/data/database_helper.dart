import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../domain/models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('waterflow.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Water logs table
    await db.execute('''
      CREATE TABLE water_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount INTEGER NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');

    // Add index on timestamp for performance optimization
    await db.execute('CREATE INDEX IF NOT EXISTS idx_water_logs_timestamp ON water_logs (timestamp)');

    // Badges state table
    await db.execute('''
      CREATE TABLE badges (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        icon_name TEXT NOT NULL,
        unlocked_at TEXT
      )
    ''');

    // Initialize default badges
    final defaultBadges = [
      {'id': 'first_sip', 'title': 'First Sip', 'description': 'Log water for the first time', 'icon_name': 'tint', 'unlocked_at': null},
      {'id': 'goal_getter', 'title': 'Goal Getter', 'description': 'Achieve your first daily goal', 'icon_name': 'star', 'unlocked_at': null},
      {'id': 'streak_7', 'title': '7-Day Champion', 'description': 'Keep up a 7-day streak', 'icon_name': 'fire', 'unlocked_at': null},
      {'id': 'streak_30', 'title': 'Hydration Elite', 'description': 'Maintain hydration for 30 days', 'icon_name': 'award', 'unlocked_at': null}
    ];

    for (var badge in defaultBadges) {
      await db.insert('badges', badge);
    }
    
    // Season History table
    await db.execute('''
      CREATE TABLE season_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        season_name TEXT NOT NULL,
        end_date TEXT NOT NULL,
        final_level INTEGER NOT NULL,
        final_xp INTEGER NOT NULL
      )
    ''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE season_history (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          season_name TEXT NOT NULL,
          end_date TEXT NOT NULL,
          final_level INTEGER NOT NULL,
          final_xp INTEGER NOT NULL
        )
      ''');
    }

    if (oldVersion < 3) {
      await db.execute('CREATE INDEX IF NOT EXISTS idx_water_logs_timestamp ON water_logs (timestamp)');
    }
  }

  Future<int> insertLog(WaterLog log) async {
    final db = await instance.database;
    return await db.insert('water_logs', log.toMap());
  }

  Future<List<WaterLog>> getLogsByDate(DateTime date) async {
    final db = await instance.database;
    final startOfDay = DateTime(date.year, date.month, date.day).toIso8601String();
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59).toIso8601String();

    final result = await db.query(
      'water_logs',
      where: 'timestamp BETWEEN ? AND ?',
      whereArgs: [startOfDay, endOfDay],
    );

    return result.map((json) => WaterLog.fromMap(json)).toList();
  }

  Future<List<WaterLog>> getAllLogs() async {
    final db = await instance.database;
    final result = await db.query('water_logs', orderBy: 'timestamp DESC');
    return result.map((json) => WaterLog.fromMap(json)).toList();
  }

  Future<int> deleteLog(int id) async {
    final db = await instance.database;
    return await db.delete('water_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearAllLogs() async {
    final db = await instance.database;
    return await db.delete('water_logs');
  }

  Future<void> resetBadges() async {
    final db = await instance.database;
    await db.update('badges', {'unlocked_at': null});
  }

  Future<int> insertSeasonHistory(SeasonHistory season) async {
    final db = await instance.database;
    return await db.insert('season_history', season.toMap());
  }

  Future<List<SeasonHistory>> getSeasonHistory() async {
    final db = await instance.database;
    final result = await db.query('season_history', orderBy: 'end_date DESC');
    return result.map((json) => SeasonHistory.fromMap(json)).toList();
  }

  Future<void> updateBadge(String id, DateTime unlockedAt) async {
    final db = await instance.database;
    await db.update(
      'badges',
      {'unlocked_at': unlockedAt.toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getBadges() async {
    final db = await instance.database;
    return await db.query('badges');
  }
}
