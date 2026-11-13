import 'package:flutter/material.dart';

class RankUtils {
  static String getRankName(int level) {
    if (level >= 101) return "Supreme";
    int rankIdx = (level - 1) ~/ 10;
    const ranks = ["Wood", "Iron", "Bronze", "Silver", "Gold", "Platinum", "Diamond", "Master", "Grandmaster", "Challenger"];
    return ranks[rankIdx];
  }

  static String getSubRank(int level) {
    if (level >= 101) return "Water Master";
    int subRankIdx = ((level - 1) % 10) ~/ 2;
    const numerals = ["I", "II", "III", "IV", "V"];
    return numerals[subRankIdx];
  }

  static String getFullRank(int level) {
    if (level >= 101) return "Supreme Water Master";
    return "${getRankName(level)} ${getSubRank(level)}";
  }

  static Color getRankColor(int level) {
    if (level >= 101) return Colors.purpleAccent;
    int rankIdx = (level - 1) ~/ 10;
    switch (rankIdx) {
      case 0: return Colors.brown[400]!;
      case 1: return Colors.blueGrey[300]!;
      case 2: return Colors.orange[800]!;
      case 3: return Colors.grey[400]!;
      case 4: return Colors.amber;
      case 5: return Colors.tealAccent[400]!;
      case 6: return Colors.cyanAccent;
      case 7: return Colors.purple[400]!;
      case 8: return Colors.redAccent;
      case 9: return Colors.yellowAccent;
      default: return Colors.white;
    }
  }

  static IconData getRankIcon(int level) {
    if (level >= 101) return Icons.diamond_outlined;
    int rankIdx = (level - 1) ~/ 10;
    switch (rankIdx) {
      case 0: return Icons.eco_outlined;
      case 1: return Icons.hardware_outlined;
      case 2: return Icons.shield_outlined;
      case 3: return Icons.shield;
      case 4: return Icons.military_tech;
      case 5: return Icons.diamond;
      case 6: return Icons.diamond_outlined;
      case 7: return Icons.bolt;
      case 8: return Icons.local_fire_department;
      case 9: return Icons.emoji_events;
      default: return Icons.star;
    }
  }
}
