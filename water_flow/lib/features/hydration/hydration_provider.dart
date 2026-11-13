import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/database_helper.dart';
import '../../domain/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HydrationState {
  final List<WaterLog> todaysLogs;
  final List<WaterLog> allLogs;
  final List<Map<String, dynamic>> badges;
  final List<SeasonHistory> seasons;
  final int dailyGoal;
  final String units;
  final int streak;
  final String userName;
  final bool isFirstLaunch;
  final int quickLog1;
  final int quickLog2;
  final int quickLog3;
  final int quickLog4;
  final bool remindersEnabled;
  final int reminderInterval;
  final bool isLoading;
  
  final int level;
  final int xp;
  final String seasonStartDate;

  HydrationState({
    required this.todaysLogs,
    required this.allLogs,
    required this.badges,
    required this.seasons,
    required this.dailyGoal,
    required this.units,
    required this.streak,
    required this.userName,
    required this.isFirstLaunch,
    required this.quickLog1,
    required this.quickLog2,
    required this.quickLog3,
    required this.quickLog4,
    required this.remindersEnabled,
    this.reminderInterval = 60,
    this.isLoading = false,
    required this.level,
    required this.xp,
    required this.seasonStartDate,
  });

  int get totalDrank => todaysLogs.fold(0, (sum, item) => sum + item.amount);
  double get percentage => (totalDrank / dailyGoal).clamp(0.0, 1.0);

  HydrationState copyWith({
    List<WaterLog>? todaysLogs,
    List<WaterLog>? allLogs,
    List<Map<String, dynamic>>? badges,
    List<SeasonHistory>? seasons,
    int? dailyGoal,
    String? units,
    int? streak,
    String? userName,
    bool? isFirstLaunch,
    int? quickLog1,
    int? quickLog2,
    int? quickLog3,
    int? quickLog4,
    bool? remindersEnabled,
    int? reminderInterval,
    bool? isLoading,
    int? level,
    int? xp,
    String? seasonStartDate,
  }) {
    return HydrationState(
      todaysLogs: todaysLogs ?? this.todaysLogs,
      allLogs: allLogs ?? this.allLogs,
      badges: badges ?? this.badges,
      seasons: seasons ?? this.seasons,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      units: units ?? this.units,
      streak: streak ?? this.streak,
      userName: userName ?? this.userName,
      isFirstLaunch: isFirstLaunch ?? this.isFirstLaunch,
      quickLog1: quickLog1 ?? this.quickLog1,
      quickLog2: quickLog2 ?? this.quickLog2,
      quickLog3: quickLog3 ?? this.quickLog3,
      quickLog4: quickLog4 ?? this.quickLog4,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderInterval: reminderInterval ?? this.reminderInterval,
      isLoading: isLoading ?? this.isLoading,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      seasonStartDate: seasonStartDate ?? this.seasonStartDate,
    );
  }
}

class HydrationNotifier extends StateNotifier<HydrationState> {
  HydrationNotifier()
      : super(HydrationState(
            todaysLogs: [],
            allLogs: [],
            badges: [],
            seasons: [],
            dailyGoal: 2000,
            units: 'ml',
            streak: 0,
            userName: '',
            isFirstLaunch: true,
            quickLog1: 100,
            quickLog2: 250,
            quickLog3: 500,
            quickLog4: 750,
            remindersEnabled: false,
            reminderInterval: 60,
            isLoading: true,
            level: 1,
            xp: 0,
            seasonStartDate: '',
          )) {
    loadInitialData();
  }

  final db = DatabaseHelper.instance;

  Future<void> loadInitialData() async {
    final logs = await db.getLogsByDate(DateTime.now());
    final prefs = await SharedPreferences.getInstance();
    final goal = prefs.getInt('dailyGoal') ?? 2000;
    final unitString = prefs.getString('units') ?? 'ml';
    final name = prefs.getString('userName') ?? '';
    final isFirst = prefs.getBool('isFirstLaunch') ?? true;
    final q1 = prefs.getInt('quickLog1') ?? 100;
    final q2 = prefs.getInt('quickLog2') ?? 250;
    final q3 = prefs.getInt('quickLog3') ?? 500;
    final q4 = prefs.getInt('quickLog4') ?? 750;
    final reminders = prefs.getBool('remindersEnabled') ?? false;
    final interval = prefs.getInt('reminderInterval') ?? 60;
    
    int level = prefs.getInt('level') ?? 1;
    int xp = prefs.getInt('xp') ?? 0;
    
    String seasonStartStr = prefs.getString('seasonStartDate') ?? '';
    if (seasonStartStr.isEmpty) {
      seasonStartStr = DateTime.now().toIso8601String();
      await prefs.setString('seasonStartDate', seasonStartStr);
    }
    
    DateTime seasonStart = DateTime.parse(seasonStartStr);
    DateTime now = DateTime.now();
    DateTime seasonEnd = DateTime(seasonStart.year, seasonStart.month + 2, seasonStart.day);
    
    if (now.isAfter(seasonEnd)) {
      await db.insertSeasonHistory(SeasonHistory(
        seasonName: 'Season ${seasonStart.month}/${seasonStart.year}',
        endDate: now,
        finalLevel: level,
        finalXp: xp,
      ));
      
      level = 1;
      xp = 0;
      seasonStartStr = now.toIso8601String();
      await prefs.setInt('level', level);
      await prefs.setInt('xp', xp);
      await prefs.setString('seasonStartDate', seasonStartStr);
    }
    
    // Recalculate streak to ensure accuracy
    final allLogs = await db.getAllLogs();
    final streak = _calculateStreak(allLogs);
    await prefs.setInt('streak', streak);

    final badgesList = await db.getBadges();
    final seasonsList = await db.getSeasonHistory();

    state = HydrationState(
      todaysLogs: logs,
      allLogs: allLogs,
      badges: badgesList,
      seasons: seasonsList,
      dailyGoal: goal,
      units: unitString,
      streak: streak,
      userName: name,
      isFirstLaunch: isFirst,
      quickLog1: q1,
      quickLog2: q2,
      quickLog3: q3,
      quickLog4: q4,
      remindersEnabled: reminders,
      reminderInterval: interval,
      isLoading: false,
      level: level,
      xp: xp,
      seasonStartDate: seasonStartStr,
    );
  }

  Future<void> saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name.trim());
    await prefs.setBool('isFirstLaunch', false);
    await loadInitialData();
  }

  Future<void> skipWelcome() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', '');
    await prefs.setBool('isFirstLaunch', false);
    await loadInitialData();
  }

  Future<void> resetFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isFirstLaunch', true);
    await prefs.remove('userName');
    await loadInitialData();
  }

  Future<void> updateQuickLogs(int q1, int q2, int q3, int q4) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('quickLog1', q1);
    await prefs.setInt('quickLog2', q2);
    await prefs.setInt('quickLog3', q3);
    await prefs.setInt('quickLog4', q4);
    await loadInitialData();
  }

  Future<void> clearAllHistory() async {
    await db.clearAllLogs();
    await db.resetBadges();
    await loadInitialData();
  }

  Future<void> updateRemindersEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('remindersEnabled', enabled);
    await loadInitialData();
  }

  Future<void> updateReminderInterval(int interval) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reminderInterval', interval);
    await loadInitialData();
  }

  Future<void> logWater(int amount) async {
    final newLog = WaterLog(amount: amount, timestamp: DateTime.now());
    await db.insertLog(newLog);
    
    int xpGained = amount ~/ 20;
    final beforeTotal = state.totalDrank;
    final afterTotal = beforeTotal + amount;
    
    if (beforeTotal < state.dailyGoal && afterTotal >= state.dailyGoal) {
      xpGained += 100;
      xpGained += state.streak * 20;
    }
    
    int newXp = state.xp + xpGained;
    int newLevel = state.level;
    
    while (newXp >= (100 + (newLevel * 10))) {
      newXp -= (100 + (newLevel * 10));
      newLevel++;
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('xp', newXp);
    await prefs.setInt('level', newLevel);
    
    await checkBadgesAndRewards();
    await loadInitialData();
  }

  Future<void> deleteWaterLog(int id) async {
    await db.deleteLog(id);
    await loadInitialData();
  }

  Future<void> updateGoal(int newGoal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dailyGoal', newGoal);
    await loadInitialData();
  }

  Future<void> updateUnits(String newUnits) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('units', newUnits);
    await loadInitialData();
  }

  Future<void> resetTodayLogs() async {
    final todayLogs = state.todaysLogs;
    for (var log in todayLogs) {
      if (log.id != null) {
        await db.deleteLog(log.id!);
      }
    }
    await loadInitialData();
  }

  int _calculateStreak(List<WaterLog> allLogs) {
    if (allLogs.isEmpty) return 0;

    final grouped = allLogs.fold<Map<String, int>>({}, (acc, log) {
      final date = log.timestamp.toIso8601String().split('T')[0];
      acc[date] = (acc[date] ?? 0) + log.amount;
      return acc;
    });

    int streak = 0;
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    final yesterdayStr = DateTime.now().subtract(const Duration(days: 1)).toIso8601String().split('T')[0];

    final hasLogRecently = grouped.containsKey(todayStr) || grouped.containsKey(yesterdayStr);
    if (hasLogRecently) {
      var checkDate = DateTime.now();
      if (!grouped.containsKey(todayStr) && grouped.containsKey(yesterdayStr)) {
        checkDate = DateTime.now().subtract(const Duration(days: 1));
      }

      while (true) {
        final checkStr = checkDate.toIso8601String().split('T')[0];
        if (grouped.containsKey(checkStr)) {
          streak++;
          checkDate = checkDate.subtract(const Duration(days: 1));
        } else {
          break;
        }
      }
    }
    return streak;
  }

  Future<void> checkBadgesAndRewards() async {
    final allLogs = await db.getAllLogs();
    if (allLogs.isNotEmpty) {
      await db.updateBadge('first_sip', DateTime.now());
    }

    final todayTotal = state.totalDrank;
    if (todayTotal >= state.dailyGoal) {
      await db.updateBadge('goal_getter', DateTime.now());
    }

    final streak = _calculateStreak(allLogs);
    if (streak >= 7) {
      await db.updateBadge('streak_7', DateTime.now());
    }
    if (streak >= 30) {
      await db.updateBadge('streak_30', DateTime.now());
    }
  }
}

final hydrationProvider = StateNotifierProvider<HydrationNotifier, HydrationState>((ref) {
  return HydrationNotifier();
});
