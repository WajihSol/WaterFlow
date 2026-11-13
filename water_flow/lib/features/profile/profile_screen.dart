import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../hydration/hydration_provider.dart';

import '../../core/rank_utils.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(hydrationProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    int currentLevel = state.level;
    int currentXp = state.xp;
    int nextLevelXp = 100 + (currentLevel * 10);
    double progress = (currentXp / nextLevelXp).clamp(0.0, 1.0);
    
    // Season remaining days
    DateTime seasonStart = DateTime.parse(state.seasonStartDate.isNotEmpty ? state.seasonStartDate : DateTime.now().toIso8601String());
    DateTime seasonEnd = DateTime(seasonStart.year, seasonStart.month + 2, seasonStart.day);
    int daysLeft = seasonEnd.difference(DateTime.now()).inDays;
    if (daysLeft < 0) daysLeft = 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Profile & Rank",
            style: TextStyle(
              fontSize: 24.0,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : WaterFlowTheme.charcoalDark,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            "Track your hydration journey and rank up.",
            style: TextStyle(
              fontSize: 14.0,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32.0),
          
          // The Rank Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF151D30) : Colors.white,
              borderRadius: BorderRadius.circular(24.0),
              boxShadow: [
                BoxShadow(
                  color: RankUtils.getRankColor(currentLevel).withOpacity(isDark ? 0.2 : 0.4),
                  blurRadius: 20.0,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: Column(
              children: [
                // Rank Icon with Circular Progress
                SizedBox(
                  width: 140.0,
                  height: 140.0,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Animated Circular Progress
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.0, end: progress),
                        duration: const Duration(seconds: 1),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return SizedBox(
                            width: 140.0,
                            height: 140.0,
                            child: CircularProgressIndicator(
                              value: value,
                              strokeWidth: 8.0,
                              backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                              valueColor: AlwaysStoppedAnimation<Color>(RankUtils.getRankColor(currentLevel)),
                            ),
                          );
                        },
                      ),
                      // Inner Logo Box
                      Container(
                        padding: const EdgeInsets.all(24.0),
                        decoration: BoxDecoration(
                          color: RankUtils.getRankColor(currentLevel).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          RankUtils.getRankIcon(currentLevel),
                          size: 52.0,
                          color: RankUtils.getRankColor(currentLevel),
                        ),
                      ),
                      // Level Badge at bottom
                      Positioned(
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: RankUtils.getRankColor(currentLevel),
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(color: isDark ? const Color(0xFF151D30) : Colors.white, width: 3.0),
                          ),
                          child: Text(
                            "LVL $currentLevel",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24.0),
                Text(
                  (state.userName.isNotEmpty ? state.userName.toUpperCase() : "DISCIPLE"),
                  style: const TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8.0),
                Text(
                  RankUtils.getFullRank(currentLevel),
                  style: TextStyle(
                    fontSize: 28.0,
                    fontWeight: FontWeight.w900,
                    color: RankUtils.getRankColor(currentLevel),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 24.0),
                
                // Progress Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Level $currentLevel", style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text("$currentXp / $nextLevelXp XP", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 8.0),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.0),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 12.0,
                    backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(RankUtils.getRankColor(currentLevel)),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32.0),
          
          // Season Timer
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: WaterFlowTheme.primarySky.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: WaterFlowTheme.primarySky.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined, color: WaterFlowTheme.primarySky, size: 32.0),
                const SizedBox(width: 16.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Current Season Ends In", style: TextStyle(fontWeight: FontWeight.bold, color: WaterFlowTheme.primarySky)),
                      Text("$daysLeft days", style: const TextStyle(fontSize: 24.0, fontWeight: FontWeight.w900, color: WaterFlowTheme.primarySky)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
