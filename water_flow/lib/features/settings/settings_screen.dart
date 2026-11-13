import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../hydration/hydration_provider.dart';
import '../../services/notification_service.dart';
import '../../core/theme.dart';

// App theme mode provider to handle dynamic Light/Dark switching
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _goalController = TextEditingController();
  final TextEditingController _nameSettingsController = TextEditingController();
  final TextEditingController _log1Controller = TextEditingController();
  final TextEditingController _log2Controller = TextEditingController();
  final TextEditingController _log3Controller = TextEditingController();
  final TextEditingController _log4Controller = TextEditingController();
  int _selectedPreset = 50;
  final TextEditingController _customPresetController = TextEditingController();
  
  final TextEditingController _customReminderController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(hydrationProvider);
      _goalController.text = state.dailyGoal.toString();
      _nameSettingsController.text = state.userName;
      _log1Controller.text = state.quickLog1 == 0 ? '' : state.quickLog1.toString();
      _log2Controller.text = state.quickLog2 == 0 ? '' : state.quickLog2.toString();
      _log3Controller.text = state.quickLog3 == 0 ? '' : state.quickLog3.toString();
      _log4Controller.text = state.quickLog4 == 0 ? '' : state.quickLog4.toString();
    });
  }

  @override
  void dispose() {
    _goalController.dispose();
    _nameSettingsController.dispose();
    _log1Controller.dispose();
    _log2Controller.dispose();
    _log4Controller.dispose();
    _customPresetController.dispose();
    _customReminderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(hydrationProvider);
    final currentThemeMode = ref.watch(themeModeProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Tracker Settings",
            style: TextStyle(
              fontSize: 20.0,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            "Device local variables",
            style: TextStyle(
              fontSize: 12.0,
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24.0),

          // Goal Target Config
          const Text(
            "TARGET HYDRATION GOAL (ML)",
            style: TextStyle(
              fontSize: 10.0,
              fontWeight: FontWeight.w900,
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12.0),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _goalController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    filled: true,
                    fillColor: isDark ? Colors.grey[850] : Colors.grey[100],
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
                  final text = _goalController.text;
                  final goal = int.tryParse(text);
                  if (goal != null && goal > 100) {
                    ref.read(hydrationProvider.notifier).updateGoal(goal);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Goal updated to $goal ml")),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: WaterFlowTheme.primarySky,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                ),
                child: const Text("Save", style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 32.0),

          // Quick Register Log Config
          const Text(
            "QUICK REGISTER LOG VOLUMES (ML)",
            style: TextStyle(
              fontSize: 10.0,
              fontWeight: FontWeight.w900,
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12.0),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: [50, 100, 250, -1].map((value) {
              final isSelected = _selectedPreset == value;
              final label = value == -1 ? "Custom" : "$value ml";
              return ChoiceChip(
                label: Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.0)),
                selected: isSelected,
                selectedColor: WaterFlowTheme.primarySky,
                labelStyle: TextStyle(color: isSelected ? Colors.white : (isDark ? Colors.grey[300] : Colors.grey[700])),
                onSelected: (bool selected) {
                  if (selected) {
                    setState(() {
                      _selectedPreset = value;
                    });
                  }
                },
              );
            }).toList(),
          ),
          if (_selectedPreset == -1) ...[
            const SizedBox(height: 12.0),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customPresetController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "Enter custom amount (ml)",
                      filled: true,
                      fillColor: isDark ? Colors.grey[850] : Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12.0),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                int amountToAdd = _selectedPreset;
                if (amountToAdd == -1) {
                  amountToAdd = int.tryParse(_customPresetController.text) ?? 0;
                  if (amountToAdd <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter a valid custom amount")));
                    return;
                  }
                }
                
                int q1 = state.quickLog1;
                int q2 = state.quickLog2;
                int q3 = state.quickLog3;
                int q4 = state.quickLog4;
                
                bool added = false;
                if (q1 == 0) { q1 = amountToAdd; added = true; }
                else if (q2 == 0) { q2 = amountToAdd; added = true; }
                else if (q3 == 0) { q3 = amountToAdd; added = true; }
                else if (q4 == 0) { q4 = amountToAdd; added = true; }
                
                if (added) {
                  ref.read(hydrationProvider.notifier).updateQuickLogs(q1, q2, q3, q4);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Added $amountToAdd ml to quick logs!")));
                  _customPresetController.clear();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Maximum 4 quick logs reached. Delete one first.")));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: WaterFlowTheme.primarySky,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                padding: const EdgeInsets.symmetric(vertical: 14.0),
              ),
              child: const Text("Save Option", style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 32.0),

          // Capacity Units Mode
          const Text(
            "CAPACITY UNITS MODE",
            style: TextStyle(
              fontSize: 10.0,
              fontWeight: FontWeight.w900,
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12.0),
          Row(
            children: [
              Expanded(
                child: _buildUnitButton("Milliliters (ml)", state.units == 'ml', () {
                  ref.read(hydrationProvider.notifier).updateUnits('ml');
                }),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: _buildUnitButton("Liters (L)", state.units == 'L', () {
                  ref.read(hydrationProvider.notifier).updateUnits('L');
                }),
              ),
            ],
          ),
          const SizedBox(height: 32.0),

          // Profile Name Target Config
          const Text(
            "PROFILE GREETING NAME",
            style: TextStyle(
              fontSize: 10.0,
              fontWeight: FontWeight.w900,
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12.0),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameSettingsController,
                  decoration: InputDecoration(
                    hintText: "Enter name (leave empty for fellow disciple)",
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    filled: true,
                    fillColor: isDark ? Colors.grey[850] : Colors.grey[100],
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
                  final newName = _nameSettingsController.text.trim();
                  ref.read(hydrationProvider.notifier).saveUserName(newName);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(newName.isEmpty
                          ? "Updated profile to anonymous disciple"
                          : "Profile name updated to $newName"),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: WaterFlowTheme.primarySky,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                ),
                child: const Text("Save", style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 32.0),

          // Toggles List
          const Text(
            "PREFERENCES",
            style: TextStyle(
              fontSize: 10.0,
              fontWeight: FontWeight.w900,
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12.0),
          Container(
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[850] : Colors.white,
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(
                color: isDark ? Colors.grey[800]! : Colors.grey[100]!,
              ),
            ),
            child: Column(
              children: [
                // Toggle 1: Local Reminders
                SwitchListTile(
                  title: const Text(
                    "Local Reminders",
                    style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    "Notify every hour periodically",
                    style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w500),
                  ),
                  activeColor: WaterFlowTheme.primarySky,
                  value: state.remindersEnabled,
                  onChanged: (bool val) async {
                    final messenger = ScaffoldMessenger.of(context);
                    await ref.read(hydrationProvider.notifier).updateRemindersEnabled(val);
                    
                    void showPremiumSnackbar(String message, IconData icon, Color color) {
                      messenger.hideCurrentSnackBar();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8.0),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(icon, color: color, size: 20.0),
                              ),
                              const SizedBox(width: 16.0),
                              Expanded(
                                child: Text(
                                  message,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                          margin: const EdgeInsets.all(24.0),
                          elevation: 10.0,
                          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }

                    if (val) {
                      await NotificationService().scheduleHourlyReminder(intervalMinutes: state.reminderInterval);
                      showPremiumSnackbar("Reminders Enabled", Icons.notifications_active, WaterFlowTheme.primarySky);
                    } else {
                      await NotificationService().cancelAll();
                      showPremiumSnackbar("Reminders Disabled", Icons.notifications_off_outlined, Colors.grey);
                    }
                  },
                ),
                if (state.remindersEnabled)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Reminder Interval",
                          style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                        const SizedBox(height: 8.0),
                        Wrap(
                          spacing: 8.0,
                          runSpacing: 8.0,
                          children: [
                            _buildUnitButton("30 min", state.reminderInterval == 30, () async {
                              await ref.read(hydrationProvider.notifier).updateReminderInterval(30);
                              await NotificationService().scheduleHourlyReminder(intervalMinutes: 30);
                            }),
                            _buildUnitButton("60 min", state.reminderInterval == 60, () async {
                              await ref.read(hydrationProvider.notifier).updateReminderInterval(60);
                              await NotificationService().scheduleHourlyReminder(intervalMinutes: 60);
                            }),
                            _buildUnitButton("90 min", state.reminderInterval == 90, () async {
                              await ref.read(hydrationProvider.notifier).updateReminderInterval(90);
                              await NotificationService().scheduleHourlyReminder(intervalMinutes: 90);
                            }),
                            _buildUnitButton("Custom", ![30, 60, 90].contains(state.reminderInterval), () {
                               if ([30, 60, 90].contains(state.reminderInterval)) {
                                 ref.read(hydrationProvider.notifier).updateReminderInterval(120);
                                 NotificationService().scheduleHourlyReminder(intervalMinutes: 120);
                                 _customReminderController.text = "120";
                               }
                            }),
                          ],
                        ),
                        if (![30, 60, 90].contains(state.reminderInterval)) ...[
                          const SizedBox(height: 12.0),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _customReminderController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: "Enter custom interval (min)",
                                    hintStyle: TextStyle(fontSize: 12.0, color: Colors.grey[400]),
                                    filled: true,
                                    fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.0),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8.0),
                              ElevatedButton(
                                onPressed: () async {
                                  final val = int.tryParse(_customReminderController.text);
                                  if (val != null && val >= 5) {
                                    await ref.read(hydrationProvider.notifier).updateReminderInterval(val);
                                    await NotificationService().scheduleHourlyReminder(intervalMinutes: val);
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Interval saved")));
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: WaterFlowTheme.primarySky,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                                ),
                                child: const Text("Save"),
                              ),
                            ],
                          ),
                        ]
                      ],
                    ),
                  ),
                Divider(height: 1.0, color: isDark ? Colors.grey[800] : Colors.grey[100]),
                ListTile(
                  title: const Text(
                    "Delete Quick Register Option",
                    style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold, color: Colors.redAccent),
                  ),
                  subtitle: const Text(
                    "Remove a quick add button from home screen",
                    style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w500),
                  ),
                  trailing: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text("Delete Quick Option"),
                          content: SizedBox(
                            width: double.maxFinite,
                            height: 250,
                            child: Consumer(
                              builder: (context, ref, child) {
                                final currentState = ref.watch(hydrationProvider);
                                
                                final options = [
                                  {"index": 1, "amount": currentState.quickLog1},
                                  {"index": 2, "amount": currentState.quickLog2},
                                  {"index": 3, "amount": currentState.quickLog3},
                                  {"index": 4, "amount": currentState.quickLog4},
                                ].where((opt) => (opt["amount"] as int) > 0).toList();

                                if (options.isEmpty) {
                                  return const Center(
                                    child: Text(
                                      "No quick options available.",
                                      style: TextStyle(fontStyle: FontStyle.italic, fontSize: 13.0),
                                    ),
                                  );
                                }
                                return ListView.separated(
                                  itemCount: options.length,
                                  separatorBuilder: (_, __) => const Divider(height: 1.0),
                                  itemBuilder: (context, index) {
                                    final opt = options[index];
                                    final amount = opt["amount"] as int;
                                    final optIndex = opt["index"] as int;
                                    
                                    return ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(
                                        "$amount ml",
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0),
                                      ),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                        onPressed: () {
                                          int q1 = currentState.quickLog1;
                                          int q2 = currentState.quickLog2;
                                          int q3 = currentState.quickLog3;
                                          int q4 = currentState.quickLog4;
                                          
                                          if (optIndex == 1) { q1 = 0; _log1Controller.text = ""; }
                                          if (optIndex == 2) { q2 = 0; _log2Controller.text = ""; }
                                          if (optIndex == 3) { q3 = 0; _log3Controller.text = ""; }
                                          if (optIndex == 4) { q4 = 0; _log4Controller.text = ""; }
                                          
                                          ref.read(hydrationProvider.notifier).updateQuickLogs(q1, q2, q3, q4);
                                          
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text("Deleted $amount ml option")),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                          actions: [
                            TextButton(
                              child: const Text("Close"),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),

        ],
      ),
    );
  }

  Widget _buildUnitButton(String text, bool active, VoidCallback onTap) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: active ? WaterFlowTheme.primarySky : (isDark ? Colors.grey[850] : Colors.grey[100]),
        foregroundColor: active ? Colors.white : (isDark ? Colors.grey[300] : Colors.grey[700]),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
          side: BorderSide(
            color: active ? Colors.transparent : (isDark ? Colors.grey[800]! : Colors.grey[200]!),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14.0),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold),
      ),
    );
  }
}
