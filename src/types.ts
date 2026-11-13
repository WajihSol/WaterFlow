export interface WaterLog {
  id: string;
  amount: number; // always stored in ml
  timestamp: string; // ISO string
}

export interface DailyTotal {
  date: string; // YYYY-MM-DD
  amount: number;
  goal: number;
}

export interface Badge {
  id: string;
  title: string;
  description: string;
  iconName: string; // Lucide icon identifier
  unlockedAt: string | null; // ISO string or null
}

export interface UserSettings {
  dailyGoal: number; // in ml (e.g. 2000)
  units: 'ml' | 'L';
  notificationsEnabled: boolean;
  notificationInterval: number; // in minutes (e.g. 60, 90, 120, 180)
  isDarkMode: boolean;
}

export interface WaterStats {
  currentStreak: number;
  longestStreak: number;
  averageIntake: number;
  goalsAchieved: number;
}

export interface SimulatedNotification {
  id: string;
  title: string;
  body: string;
  timestamp: string; // ISO string
  read: boolean;
}
