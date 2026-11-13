import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../hydration/hydration_provider.dart';
import '../../data/database_helper.dart';
import '../../domain/models.dart';
import '../../core/theme.dart';
import '../../core/rank_utils.dart';
import 'package:intl/intl.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  String _formatValue(int ml, String units) {
    if (units == 'L') {
      return "${(ml / 1000.0).toStringAsFixed(2)} L";
    }
    return "$ml ml";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(hydrationProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final allLogs = state.allLogs;
    final seasons = state.seasons;
        
        // Calculate weekly stats (last 7 days)
        final today = DateTime.now();
        final weeklyData = List.generate(7, (index) {
          final date = today.subtract(Duration(days: 6 - index));
          final dateStr = date.toIso8601String().split('T')[0];
          
          final dayTotal = allLogs
              .where((log) => log.timestamp.toIso8601String().split('T')[0] == dateStr)
              .fold(0, (sum, log) => sum + log.amount);

          final percentage = (dayTotal / state.dailyGoal).clamp(0.0, 1.0);
          final dayName = DateFormat('E').format(date).toUpperCase();
          
          return {
            'name': dayName,
            'amount': dayTotal,
            'pct': percentage,
          };
        });

        // Calculate Average
        int averageIntake = 0;
        if (allLogs.isNotEmpty) {
          final grouped = allLogs.fold<Map<String, int>>({}, (acc, log) {
            final date = log.timestamp.toIso8601String().split('T')[0];
            acc[date] = (acc[date] ?? 0) + log.amount;
            return acc;
          });
          final totalSum = grouped.values.fold(0, (sum, val) => sum + val);
          averageIntake = grouped.isNotEmpty ? (totalSum ~/ grouped.length) : 0;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Hydration Analytics",
                style: TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                "Averages based on local logs",
                style: TextStyle(
                  fontSize: 12.0,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24.0),

              // Weekly Progress chart card
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[850] : Colors.white,
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(
                    color: isDark ? Colors.grey[800]! : Colors.grey[100]!,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "7-DAY PERFORMANCE",
                      style: TextStyle(
                        fontSize: 10.0,
                        fontWeight: FontWeight.w900,
                        color: Colors.grey,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 24.0),
                    
                    // Chart bars row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: weeklyData.map((day) {
                        final pct = day['pct'] as double;
                        final amount = day['amount'] as int;
                        final height = 120.0 * pct;
                        
                        return Column(
                          children: [
                            Tooltip(
                              message: "$amount ml",
                              child: Container(
                                width: 12.0,
                                height: 120.0,
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.grey[900] : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                                child: Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    Container(
                                      width: 12.0,
                                      height: height,
                                      decoration: BoxDecoration(
                                        color: WaterFlowTheme.primarySky,
                                        borderRadius: BorderRadius.circular(10.0),
                                        gradient: const LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: [
                                            Color(0xFF0284C7),
                                            WaterFlowTheme.primarySky,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              day['name'] as String,
                              style: TextStyle(
                                fontSize: 9.0,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24.0),

              // Summary Metrics Grid
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[850] : const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "DAILY AVG",
                            style: TextStyle(
                              fontSize: 9.0,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.grey[400] : Colors.white70,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            _formatValue(averageIntake, state.units),
                            style: const TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: WaterFlowTheme.primarySky,
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "GOAL RATE",
                            style: TextStyle(
                              fontSize: 9.0,
                              fontWeight: FontWeight.w800,
                              color: Colors.white70,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            averageIntake >= state.dailyGoal ? "100% Good" : "Active Daily",
                            style: const TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24.0),

              if (seasons.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: RankUtils.getRankColor(seasons.first.finalLevel).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: RankUtils.getRankColor(seasons.first.finalLevel).withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        RankUtils.getRankIcon(seasons.first.finalLevel),
                        size: 40.0,
                        color: RankUtils.getRankColor(seasons.first.finalLevel),
                      ),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "LAST SEASON",
                              style: TextStyle(
                                fontSize: 9.0,
                                fontWeight: FontWeight.w900,
                                color: RankUtils.getRankColor(seasons.first.finalLevel),
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              RankUtils.getFullRank(seasons.first.finalLevel),
                              style: TextStyle(
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold,
                                color: RankUtils.getRankColor(seasons.first.finalLevel),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            "Level",
                            style: TextStyle(fontSize: 10.0, color: Colors.grey, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "${seasons.first.finalLevel}",
                            style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w900),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 24.0),
              ],

              // Suggestion box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[850] : Colors.grey[50],
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(
                    color: isDark ? Colors.grey[800]! : Colors.grey[100]!,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "💡 SMART SUGGESTION",
                      style: TextStyle(
                        color: WaterFlowTheme.primarySky,
                        fontWeight: FontWeight.w900,
                        fontSize: 10.0,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      "Keep logging with the custom amount tool. Drink small sips to avoid cellular flush!",
                      style: TextStyle(
                        fontSize: 12.0,
                        color: isDark ? Colors.grey[300] : Colors.grey[700],
                        height: 1.5,
                        fontWeight: FontWeight.w500,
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
