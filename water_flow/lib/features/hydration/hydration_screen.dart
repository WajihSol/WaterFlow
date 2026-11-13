import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'hydration_provider.dart';
import '../../core/theme.dart';
import '../../core/rank_utils.dart';
import 'dart:math' as math;

class HydrationScreen extends ConsumerStatefulWidget {
  const HydrationScreen({super.key});

  @override
  ConsumerState<HydrationScreen> createState() => _HydrationScreenState();
}

class _HydrationScreenState extends ConsumerState<HydrationScreen> {
  final TextEditingController _customController = TextEditingController();
  final List<String> _quotes = [
    "Water is the driving force of all nature. Keep sipping!",
    "Stay active, stay hydrated, stay fresh! ✨",
    "Drinking water before meals can boost your metabolism.",
    "Feeling tired? A tall glass of water is the ultimate energy booster.",
    "Stay refreshed! Even a 2% drop in hydration can reduce focus.",
    "Your brain is 75% water. Power up your synapses with a cool sip!",
    "Sip by sip, you are taking care of your skin and wellness today."
  ];
  late String _activeQuote;

  @override
  void initState() {
    super.initState();
    _activeQuote = _quotes[0];
  }

  void _rotateQuote() {
    setState(() {
      _activeQuote = _quotes[math.Random().nextInt(_quotes.length)];
    });
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(hydrationProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final totalDrank = state.totalDrank;
    final dailyGoal = state.dailyGoal;
    final percentage = state.percentage;
    
    final currentLevel = state.level;
    final currentXp = state.xp;
    final nextLevelXp = 100 + ((currentLevel) * 10);
    final progress = currentXp / nextLevelXp;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.userName.isEmpty
                        ? "Hello, fellow disciple!"
                        : "Hello, ${state.userName}!",
                    style: const TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    "Stay hydrated, stay fresh.",
                    style: TextStyle(
                      fontSize: 12.0,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: 44.0,
                height: 44.0,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: progress),
                      duration: const Duration(seconds: 1),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return SizedBox(
                          width: 44.0,
                          height: 44.0,
                          child: CircularProgressIndicator(
                            value: value,
                            strokeWidth: 3.0,
                            backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(RankUtils.getRankColor(state.level)),
                          ),
                        );
                      },
                    ),
                    Container(
                      padding: const EdgeInsets.all(6.0),
                      decoration: BoxDecoration(
                        color: RankUtils.getRankColor(state.level).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        RankUtils.getRankIcon(state.level),
                        color: RankUtils.getRankColor(state.level),
                        size: 20.0,
                      ),
                    ),
                    Positioned(
                      bottom: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 1.0),
                        decoration: BoxDecoration(
                          color: RankUtils.getRankColor(state.level),
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(color: isDark ? const Color(0xFF151D30) : Colors.white, width: 1.5),
                        ),
                        child: Text(
                          "${state.level}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.0,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32.0),

          // Circular progress ring
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: 1.0,
                  strokeWidth: 14.0,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    theme.brightness == Brightness.dark ? Colors.grey[800]! : Colors.grey[200]!,
                  ),
                ),
              ),
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: percentage,
                  strokeWidth: 14.0,
                  valueColor: const AlwaysStoppedAnimation<Color>(WaterFlowTheme.primarySky),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.water_drop,
                    size: 32.0,
                    color: WaterFlowTheme.primarySky,
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    state.units == 'L' 
                        ? (totalDrank / 1000.0).toStringAsFixed(2)
                        : "$totalDrank",
                    style: const TextStyle(
                      fontSize: 32.0,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.0,
                    ),
                  ),
                  Text(
                    state.units == 'L'
                        ? "of ${(dailyGoal / 1000.0).toStringAsFixed(2)} L"
                        : "of $dailyGoal ml",
                    style: TextStyle(
                      fontSize: 10.0,
                      fontWeight: FontWeight.w900,
                      color: Colors.grey[500],
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    "${(percentage * 100).toStringAsFixed(1)}%",
                    style: const TextStyle(
                      color: WaterFlowTheme.primarySky,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.0,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24.0),

          // Quote banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.dark
                  ? Colors.grey[850]
                  : Colors.grey[50],
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(
                color: theme.brightness == Brightness.dark
                    ? Colors.grey[800]!
                    : Colors.grey[200]!,
              ),
            ),
            child: Text(
              '"$_activeQuote"',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.0,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 32.0),

          // Quick log grid
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "QUICK REGISTER LOGS",
              style: TextStyle(
                fontSize: 10.0,
                fontWeight: FontWeight.w900,
                color: Colors.grey,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 12.0),
          Builder(
            builder: (context) {
              final amounts = [
                state.quickLog1,
                state.quickLog2,
                state.quickLog3,
                state.quickLog4
              ].where((v) => v > 0).toList()..sort();
              
              final activeButtons = <Widget>[];
              final titles = ["Small", "Glass", "Bottle", "Large Sip"];
              
              for (int i = 0; i < amounts.length; i++) {
                // Highlight the 3rd option (or the largest if less than 3) as primary just like before
                bool isPrimary = (amounts.length >= 3 && i == 2) || (amounts.length < 3 && i == amounts.length - 1);
                activeButtons.add(_buildQuickLogButton(titles[i], amounts[i], primary: isPrimary));
              }

              if (activeButtons.isEmpty) {
                return const SizedBox.shrink();
              }

              return Column(
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10.0,
                    crossAxisSpacing: 10.0,
                    childAspectRatio: 2.2,
                    children: activeButtons,
                  ),
                  const SizedBox(height: 12.0),
                ],
              );
            },
          ),

          // Custom amount form
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: "Custom ml (e.g., 350)",
                    hintStyle: const TextStyle(fontSize: 12.0),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    filled: true,
                    fillColor: theme.brightness == Brightness.dark
                        ? Colors.grey[850]
                        : Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12.0),
              ElevatedButton(
                onPressed: () {
                  final text = _customController.text;
                  final amount = int.tryParse(text);
                  if (amount != null && amount > 0) {
                    ref.read(hydrationProvider.notifier).logWater(amount);
                    _customController.clear();
                    _rotateQuote();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.brightness == Brightness.dark ? Colors.grey[200] : Colors.grey[900],
                  foregroundColor: theme.brightness == Brightness.dark ? Colors.grey[900] : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                ),
                child: const Text("Add", style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 32.0),

          // Streaks
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  Icons.local_fire_department,
                  "Current Streak",
                  "${state.streak} Days",
                  Colors.orange[50]!,
                  Colors.orange[800]!,
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: _buildMetricCard(
                  Icons.emoji_events,
                  "Streak Record",
                  "${state.streak} Days",
                  Colors.amber[50]!,
                  Colors.amber[800]!,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildQuickLogButton(String label, int amount, {bool primary = false}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () {
        ref.read(hydrationProvider.notifier).logWater(amount);
        _rotateQuote();
      },
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        decoration: BoxDecoration(
          color: primary
              ? WaterFlowTheme.primarySky
              : (isDark ? Colors.grey[850] : const Color(0xFFE0F2FE).withOpacity(0.5)),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: primary ? Colors.transparent : (isDark ? Colors.grey[800]! : const Color(0xFFE0F2FE)),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 9.0,
                fontWeight: FontWeight.w800,
                color: primary ? Colors.white70 : (isDark ? Colors.grey[400] : const Color(0xFF0C4A6E)),
                letterSpacing: 0.5,
              ),
            ),
            Text(
              "$amount ml",
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w900,
                color: primary ? Colors.white : (isDark ? Colors.white : const Color(0xFF0369A1)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(IconData icon, String title, String value, Color bgColor, Color iconColor) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[100]!,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.05),
                  spreadRadius: 1,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[800] : bgColor,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Icon(
              icon,
              color: isDark ? Colors.white70 : iconColor,
              size: 24.0,
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 10.0,
                    fontWeight: FontWeight.w800,
                    color: Colors.grey[500],
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.bold,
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
