class WaterLog {
  final int? id;
  final int amount; // Stored in ml
  final DateTime timestamp;

  WaterLog({this.id, required this.amount, required this.timestamp});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory WaterLog.fromMap(Map<String, dynamic> map) {
    return WaterLog(
      id: map['id'],
      amount: map['amount'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}

class UserSettings {
  final int dailyGoal; // Stored in ml
  final String units; // 'ml' or 'L'
  final bool notificationsEnabled;
  final int notificationInterval; // In minutes
  final bool isDarkMode;

  UserSettings({
    required this.dailyGoal,
    required this.units,
    required this.notificationsEnabled,
    required this.notificationInterval,
    required this.isDarkMode,
  });

  UserSettings copyWith({
    int? dailyGoal,
    String? units,
    bool? notificationsEnabled,
    int? notificationInterval,
    bool? isDarkMode,
  }) {
    return UserSettings(
      dailyGoal: dailyGoal ?? this.dailyGoal,
      units: units ?? this.units,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationInterval: notificationInterval ?? this.notificationInterval,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}

class HydrationBadge {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final DateTime? unlockedAt;

  HydrationBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    this.unlockedAt,
  });

  bool get isUnlocked => unlockedAt != null;

  HydrationBadge unlock() {
    return HydrationBadge(
      id: id,
      title: title,
      description: description,
      iconName: iconName,
      unlockedAt: DateTime.now(),
    );
  }
}

class SeasonHistory {
  final int? id;
  final String seasonName;
  final DateTime endDate;
  final int finalLevel;
  final int finalXp;

  SeasonHistory({this.id, required this.seasonName, required this.endDate, required this.finalLevel, required this.finalXp});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'season_name': seasonName,
      'end_date': endDate.toIso8601String(),
      'final_level': finalLevel,
      'final_xp': finalXp,
    };
  }

  factory SeasonHistory.fromMap(Map<String, dynamic> map) {
    return SeasonHistory(
      id: map['id'],
      seasonName: map['season_name'],
      endDate: DateTime.parse(map['end_date']),
      finalLevel: map['final_level'],
      finalXp: map['final_xp'],
    );
  }
}

