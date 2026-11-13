export const flutterFiles = [
  {
    name: "pubspec.yaml",
    path: "pubspec.yaml",
    language: "yaml",
    code: `name: waterflow
description: A modern minimalist hydration tracking application.
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.5.1
  sqflite: ^2.3.3+1
  path: ^1.9.0
  flutter_local_notifications: ^17.1.2
  intl: ^0.19.0
  shared_preferences: ^2.2.3
  fl_chart: ^0.66.0
  font_awesome_flutter: ^10.7.0`
  },
  {
    name: "theme.dart",
    path: "lib/core/theme.dart",
    language: "dart",
    code: `import 'package:flutter/material.dart';

class WaterFlowTheme {
  static const Color primarySky = Color(0xFF0EA5E9);
  static const Color primarySkyLight = Color(0xFFE0F2FE);
  static const Color charcoalDark = Color(0xFF0F172A);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySky,
        brightness: Brightness.light,
        primary: primarySky,
        background: const Color(0xFFF4F7F9),
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFF4F7F9),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(color: charcoalDark, fontWeight: FontWeight.bold, fontSize: 20),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySky,
        brightness: Brightness.dark,
        primary: primarySky,
        background: const Color(0xFF0B0F19),
        surface: const Color(0xFF151D30),
      ),
      scaffoldBackgroundColor: const Color(0xFF0B0F19),
    );
  }
}`
  },
  {
    name: "database_helper.dart",
    path: "lib/data/database_helper.dart",
    language: "dart",
    code: `import 'package:sqflite/sqflite.dart';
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
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE water_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount INTEGER NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE badges (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        unlocked_at TEXT
      )
    ''');
  }

  Future<int> insertLog(WaterLog log) async {
    final db = await instance.database;
    return await db.insert('water_logs', log.toMap());
  }

  Future<List<WaterLog>> getLogsByDate(DateTime date) async {
    final db = await instance.database;
    final start = DateTime(date.year, date.month, date.day).toIso8601String();
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59).toIso8601String();
    final result = await db.query(
      'water_logs',
      where: 'timestamp BETWEEN ? AND ?',
      whereArgs: [start, end],
    );
    return result.map((json) => WaterLog.fromMap(json)).toList();
  }
}`
  },
  {
    name: "hydration_provider.dart",
    path: "lib/features/hydration/hydration_provider.dart",
    language: "dart",
    code: `import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/database_helper.dart';
import '../../domain/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HydrationState {
  final List<WaterLog> todaysLogs;
  final int dailyGoal;
  final String units;

  HydrationState({required this.todaysLogs, required this.dailyGoal, required this.units});

  int get totalDrank => todaysLogs.fold(0, (sum, log) => sum + log.amount);
  double get percentage => (totalDrank / dailyGoal).clamp(0.0, 1.0);
}

class HydrationNotifier extends StateNotifier<HydrationState> {
  HydrationNotifier() : super(HydrationState(todaysLogs: [], dailyGoal: 2000, units: 'ml')) {
    loadData();
  }

  final db = DatabaseHelper.instance;

  Future<void> loadData() async {
    final logs = await db.getLogsByDate(DateTime.now());
    final prefs = await SharedPreferences.getInstance();
    final goal = prefs.getInt('dailyGoal') ?? 2000;
    final units = prefs.getString('units') ?? 'ml';
    state = HydrationState(todaysLogs: logs, dailyGoal: goal, units: units);
  }

  Future<void> logWater(int amount) async {
    await db.insertLog(WaterLog(amount: amount, timestamp: DateTime.now()));
    await loadData();
  }
}`
  },
  {
    name: "notification_service.dart",
    path: "lib/services/notification_service.dart",
    language: "dart",
    code: `import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _plugin.initialize(const InitializationSettings(android: android, iOS: ios));
  }

  Future<void> scheduleReminders({required int intervalMinutes}) async {
    await _plugin.cancelAll();
    const details = NotificationDetails(
      android: AndroidNotificationDetails('water_reminders', 'Water Reminders', importance: Importance.high),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.periodicallyShow(
      0,
      'Time to drink! 💧',
      'Keep up your hydration goal. Stay fresh, stay active!',
      RepeatInterval.everyMinute, // or configure hourly custom intervals
      details,
    );
  }
}`
  },
  {
    name: "main.dart",
    path: "lib/main.dart",
    language: "dart",
    code: `import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'features/hydration/hydration_screen.dart';

void main() {
  runApp(const ProviderScope(child: WaterFlowApp()));
}

class WaterFlowApp extends StatelessWidget {
  const WaterFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WaterFlow',
      theme: WaterFlowTheme.lightTheme,
      darkTheme: WaterFlowTheme.darkTheme,
      home: const MainNavigationFrame(),
      debugShowCheckedModeBanner: false,
    );
  }
}`
  }
];
