import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../hydration/hydration_provider.dart';
import '../../data/database_helper.dart';
import '../../domain/models.dart';
import '../../core/theme.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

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

    final todayLogs = state.todaysLogs;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Hydration Log History",
            style: TextStyle(
              fontSize: 20.0,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            "Logs of standard registered amounts",
            style: TextStyle(
              fontSize: 12.0,
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24.0),

          // Today logs card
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "TODAY LOGS",
                      style: TextStyle(
                        fontSize: 10.0,
                        fontWeight: FontWeight.w900,
                        color: Colors.grey,
                        letterSpacing: 0.5,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        ref.read(hydrationProvider.notifier).resetTodayLogs();
                      },
                      icon: const Icon(Icons.refresh, size: 14.0),
                      label: const Text(
                        "Reset Today",
                        style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.bold),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: WaterFlowTheme.primarySky,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),
                
                // Logs list
                if (todayLogs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.0),
                    child: Center(
                      child: Text(
                        "No sips recorded today yet.",
                        style: TextStyle(
                          fontSize: 12.0,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: todayLogs.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8.0),
                    itemBuilder: (context, index) {
                      final log = todayLogs[index];
                      final time = DateFormat('hh:mm a').format(log.timestamp);
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[900] : Colors.grey[50],
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 8.0,
                                  height: 8.0,
                                  decoration: const BoxDecoration(
                                    color: WaterFlowTheme.primarySky,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12.0),
                                Text(
                                  _formatValue(log.amount, state.units),
                                  style: const TextStyle(
                                    fontSize: 13.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  time,
                                  style: TextStyle(
                                    fontSize: 10.0,
                                    color: Colors.grey[500],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 12.0),
                                IconButton(
                                  onPressed: () {
                                    if (log.id != null) {
                                      ref.read(hydrationProvider.notifier).deleteWaterLog(log.id!);
                                    }
                                  },
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18.0),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 32.0),

          // Monthly outline section
          const Text(
            "MONTHLY CALENDAR OUTLINE",
            style: TextStyle(
              fontSize: 10.0,
              fontWeight: FontWeight.w900,
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12.0),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[850] : Colors.white,
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(
                color: isDark ? Colors.grey[800]! : Colors.grey[100]!,
              ),
            ),
            child: Builder(
              builder: (context) {
                final allLogs = state.allLogs;
                final groupedLogs = <String, int>{};
                for (var log in allLogs) {
                  final dateStr = log.timestamp.toIso8601String().split('T')[0];
                  groupedLogs[dateStr] = (groupedLogs[dateStr] ?? 0) + log.amount;
                }

                // Show current month
                final now = DateTime.now();
                final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
                
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 8.0,
                    crossAxisSpacing: 8.0,
                  ),
                  itemCount: daysInMonth,
                  itemBuilder: (context, index) {
                    final day = index + 1;
                    final dateStr = DateTime(now.year, now.month, day).toIso8601String().split('T')[0];
                    final amount = groupedLogs[dateStr] ?? 0;
                    
                    // If they drank anything at all, we can light it up, or require the goal?
                    // Let's require at least 1 sip to light it up, but give it a different color if goal met.
                    // For simplicity and to match the previous UI, if amount > 0, it's active.
                    final achieved = amount > 0;
                    
                    return Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: achieved 
                            ? WaterFlowTheme.primarySky 
                            : (isDark ? Colors.grey[900] : Colors.grey[200]),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Text(
                        "$day",
                        style: TextStyle(
                          fontSize: 10.0,
                          fontWeight: FontWeight.bold,
                          color: achieved ? Colors.white : (isDark ? Colors.grey[400] : Colors.grey[600]),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
