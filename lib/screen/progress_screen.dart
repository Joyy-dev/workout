import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout/model/workoutactivity.dart';
import 'package:workout/provider/user_provider.dart';
import 'package:workout/provider/workout_activity_provider.dart';
import 'package:workout/screen/history_screen.dart';
import 'package:workout/widgets/goal.dart';
import 'package:workout/widgets/weekly.dart';
import 'package:workout/widgets/weekly_summary.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  static const String _goalPrefKey = 'progress_step_goal_v1';
  static const Color _primaryColor = Color(0xFF12005F);
  static const Color _bgColor = Color(0xFFD4D4D4);

  static const List<int> _rangeDays = [7, 14, 21, 30];
  static const List<String> _rangeTitles = [
    'This Week\'s Summary',
    '2-Week Summary',
    '3-Week Summary',
    'Monthly Summary',
  ];
  static const List<String> _rangeLabels = [
    'Last 7 days',
    'Last 14 days',
    'Last 21 days',
    'Last 30 days',
  ];

  int _selectedRangeIndex = 0;
  int _weeklyStepGoal = 20000;

  @override
  void initState() {
    super.initState();
    _loadStepGoal();
  }

  Future<void> _loadStepGoal() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt(_goalPrefKey);
    if (!mounted) return;
    if (saved != null && saved > 0) {
      setState(() {
        _weeklyStepGoal = saved;
      });
    }
  }

  Future<void> _saveStepGoal(int goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_goalPrefKey, goal);
    if (!mounted) return;
    setState(() {
      _weeklyStepGoal = goal;
    });
  }

  int get _activeGoalForPeriod {
    final days = _rangeDays[_selectedRangeIndex];
    return ((_weeklyStepGoal / 7) * days).round();
  }

  List<Workoutactivity> _filterActivities(List<Workoutactivity> all) {
    final now = DateTime.now();
    final cutoff = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: _rangeDays[_selectedRangeIndex] - 1));
    return all.where((item) {
      final itemDay = DateTime(item.date.year, item.date.month, item.date.day);
      return !itemDay.isBefore(cutoff);
    }).toList();
  }

  int _estimateDurationMinutes(Workoutactivity item) {
    final match = RegExp(
      r'(\d{1,2}):(\d{2})\s*(AM|PM)\s*-\s*(\d{1,2}):(\d{2})\s*(AM|PM)',
      caseSensitive: false,
    ).firstMatch(item.timeRange);

    if (match != null) {
      int toMinutes(String hStr, String mStr, String meridiem) {
        var h = int.parse(hStr) % 12;
        if (meridiem.toUpperCase() == 'PM') h += 12;
        return h * 60 + int.parse(mStr);
      }

      final start = toMinutes(match.group(1)!, match.group(2)!, match.group(3)!);
      final end = toMinutes(match.group(4)!, match.group(5)!, match.group(6)!);
      final diff = end >= start ? end - start : (24 * 60 - start) + end;
      if (diff > 0) return diff;
    }

    if (item.step > 0) {
      return (item.step / 110).round().clamp(10, 180);
    }
    return 25;
  }

  String _formatInt(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final reverseIndex = s.length - i;
      if (i > 0 && reverseIndex % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(s[i]);
    }
    return buffer.toString();
  }

  String _formatDuration(int minutes) {
    if (minutes <= 0) return '0m';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours == 0) return '${mins}m';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  int _countActiveDays(List<Workoutactivity> activities) {
    final uniqueDays = <String>{};
    for (final item in activities) {
      uniqueDays.add('${item.date.year}-${item.date.month}-${item.date.day}');
    }
    return uniqueDays.length;
  }

  List<bool> _computeLast7DaysActive(List<Workoutactivity> all) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final activeSet = <String>{};
    for (final item in all) {
      activeSet.add('${item.date.year}-${item.date.month}-${item.date.day}');
    }
    return List.generate(7, (index) {
      final day = today.subtract(Duration(days: 6 - index));
      return activeSet.contains('${day.year}-${day.month}-${day.day}');
    });
  }

  List<_ChartBucket> _buildChartBuckets(List<Workoutactivity> activities) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = _rangeDays[_selectedRangeIndex];

    const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    if (days <= 7) {
      return List.generate(7, (index) {
        final day = today.subtract(Duration(days: 6 - index));
        final steps = activities
            .where((a) =>
                a.date.year == day.year &&
                a.date.month == day.month &&
                a.date.day == day.day)
            .fold<int>(0, (sum, a) => sum + a.step);
        return _ChartBucket(
          label: weekdayNames[(day.weekday - 1) % 7],
          tooltipLabel: '${day.month}/${day.day}',
          steps: steps,
        );
      });
    }

    // Group into 7 even buckets for 14, 21, or 30 days
    final bucketSize = (days / 7).ceil();
    return List.generate(7, (index) {
      final endOffset = (6 - index) * bucketSize;
      final startOffset = endOffset + bucketSize - 1;
      final bucketStart = today.subtract(Duration(days: startOffset));
      final bucketEnd = today.subtract(Duration(days: endOffset));

      final steps = activities.where((a) {
        final d = DateTime(a.date.year, a.date.month, a.date.day);
        return !d.isBefore(bucketStart) && !d.isAfter(bucketEnd);
      }).fold<int>(0, (sum, a) => sum + a.step);

      return _ChartBucket(
        label: '${bucketStart.month}/${bucketStart.day}',
        tooltipLabel:
            '${bucketStart.month}/${bucketStart.day} - ${bucketEnd.month}/${bucketEnd.day}',
        steps: steps,
      );
    });
  }

  String _buildShareText({
    required String userName,
    required int totalSteps,
    required double totalDistance,
    required int calories,
    required int avgBpm,
    required int totalMinutes,
    required int workoutCount,
    required int activeDays,
    required int goalPercent,
  }) {
    final period = _rangeLabels[_selectedRangeIndex];
    final header = userName.isNotEmpty
        ? '$userName\'s Workout Progress ($period)'
        : 'My Workout Progress ($period)';

    return '''$header
• Steps: ${_formatInt(totalSteps)} ($goalPercent% of ${_formatInt(_activeGoalForPeriod)} goal)
• Distance: ${totalDistance.toStringAsFixed(1)} km
• Calories: ${_formatInt(calories)} kcal
• Avg Heart Rate: ${avgBpm > 0 ? '$avgBpm bpm' : 'N/A'}
• Active Time: ${_formatDuration(totalMinutes)} across $workoutCount workout${workoutCount == 1 ? '' : 's'}
• Active Days: $activeDays / ${_rangeDays[_selectedRangeIndex]} days''';
  }

  Future<void> _openShareSheet({
    required String shareText,
    required int totalSteps,
    required double totalDistance,
    required int calories,
    required int goalPercent,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Share Your Progress',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _rangeLabels[_selectedRangeIndex],
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _primaryColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_formatInt(totalSteps)} steps',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$goalPercent% Goal',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${totalDistance.toStringAsFixed(1)} km · ${_formatInt(calories)} kcal burned',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: shareText));
                        if (!sheetContext.mounted) return;
                        Navigator.of(sheetContext).pop();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Progress summary copied to clipboard!'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy Text'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _primaryColor,
                        side: const BorderSide(color: _primaryColor),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        Navigator.of(sheetContext).pop();
                        try {
                          await SharePlus.instance.share(
                            ShareParams(
                              text: shareText,
                              subject: 'My Workout Progress',
                            ),
                          );
                        } catch (_) {
                          await Clipboard.setData(ClipboardData(text: shareText));
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Copied progress summary to clipboard!',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text('Share Now'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openEditGoalDialog() async {
    final controller = TextEditingController(text: '$_weeklyStepGoal');
    const presets = [10000, 20000, 35000, 50000];

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Weekly Step Goal',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Set your weekly step target. Longer timeframes scale automatically.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Steps per week',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: presets.map((preset) {
                  return ActionChip(
                    label: Text(_formatInt(preset)),
                    backgroundColor: const Color(0xFFEEEEFC),
                    labelStyle: const TextStyle(
                      color: _primaryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onPressed: () {
                      controller.text = '$preset';
                    },
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final parsed = int.tryParse(controller.text.trim());
                if (parsed != null && parsed >= 1000) {
                  _saveStepGoal(parsed);
                  Navigator.of(dialogContext).pop();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('Save Goal'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openPeriodSummarySheet({
    required List<Workoutactivity> activities,
    required int totalSteps,
    required double totalDistance,
    required int calories,
    required int avgBpm,
    required int totalMinutes,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.62,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _rangeTitles[_selectedRangeIndex],
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _rangeLabels[_selectedRangeIndex],
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        _openHistoryScreen();
                      },
                      child: const Text('Full History'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5FA),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _MiniStat(label: 'Steps', value: _formatInt(totalSteps)),
                      _MiniStat(
                        label: 'Distance',
                        value: '${totalDistance.toStringAsFixed(1)} km',
                      ),
                      _MiniStat(label: 'Calories', value: '$calories'),
                      _MiniStat(
                        label: 'Time',
                        value: _formatDuration(totalMinutes),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Sessions (${activities.length})',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                if (activities.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'No workouts logged in this period yet.',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  )
                else
                  ...activities.map(
                    (item) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE6E6F0)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEEEFC),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.directions_run,
                              color: _primaryColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  item.timeRange,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${_formatInt(item.step)} steps',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _primaryColor,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '${item.distance.toStringAsFixed(1)} km · ${item.bpm} bpm',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openLogActivitySheet() async {
    final titleController = TextEditingController();
    final distanceController = TextEditingController(text: '3.0');
    final stepsController = TextEditingController(text: '3800');
    final bpmController = TextEditingController(text: '124');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Log Workout',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Activity Title',
                    hintText: 'e.g. Afternoon Run',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: distanceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Distance (km)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: stepsController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Steps',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bpmController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Avg Heart Rate (bpm)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      final title = titleController.text.trim();
                      if (title.isEmpty) return;

                      final distance =
                          double.tryParse(distanceController.text.trim()) ?? 0.0;
                      final steps =
                          int.tryParse(stepsController.text.trim()) ?? 0;
                      final bpm = int.tryParse(bpmController.text.trim()) ?? 85;
                      final now = TimeOfDay.now().format(context);

                      Provider.of<WorkoutActivityProvider>(
                        context,
                        listen: false,
                      ).addActivity(
                        Workoutactivity(
                          title: title,
                          distance: distance,
                          date: DateTime.now(),
                          step: steps,
                          bpm: bpm,
                          timeRange: 'Logged at $now',
                        ),
                      );
                      Navigator.of(sheetContext).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Text(
                      'Save Activity',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openHistoryScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const HistoryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allActivities = Provider.of<WorkoutActivityProvider>(context).activity;
    final user = Provider.of<UserProvider>(context).user;
    final userName = user?.firstName.trim() ?? '';

    final activities = _filterActivities(allActivities);
    final totalSteps =
        activities.fold<int>(0, (sum, item) => sum + item.step);
    final totalDistance =
        activities.fold<double>(0, (sum, item) => sum + item.distance);
    final avgBpm = activities.isEmpty
        ? 0
        : (activities.fold<int>(0, (sum, item) => sum + item.bpm) /
                activities.length)
            .round();
    final estimatedCalories = (totalDistance * 65).round();
    final totalMinutes = activities.fold<int>(
      0,
      (sum, item) => sum + _estimateDurationMinutes(item),
    );
    final activeDays = _countActiveDays(activities);
    final last7DaysActive = _computeLast7DaysActive(allActivities);
    final chartBuckets = _buildChartBuckets(activities);

    final activeGoal = _activeGoalForPeriod;
    final goalPercent = activeGoal <= 0
        ? 0
        : ((totalSteps / activeGoal) * 100).round().clamp(0, 999);

    final heroTitle = goalPercent >= 100
        ? 'Goal Crushed!'
        : goalPercent >= 70
            ? 'Almost There!'
            : totalSteps > 0
                ? 'Keep Moving!'
                : 'Stay Active!';

    final heroSubtitle = activities.isEmpty
        ? 'Log your first workout to track steps and progress.'
        : '${_formatInt(totalSteps)} steps · ${totalDistance.toStringAsFixed(1)} km across ${activities.length} session${activities.length == 1 ? '' : 's'}.';

    final shareText = _buildShareText(
      userName: userName,
      totalSteps: totalSteps,
      totalDistance: totalDistance,
      calories: estimatedCalories,
      avgBpm: avgBpm,
      totalMinutes: totalMinutes,
      workoutCount: activities.length,
      activeDays: activeDays,
      goalPercent: goalPercent,
    );

    final latest = allActivities.isNotEmpty ? allActivities.first : null;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(15, 15, 15, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Progress',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        userName.isNotEmpty
                            ? '$userName\'s ${_rangeLabels[_selectedRangeIndex].toLowerCase()}'
                            : _rangeLabels[_selectedRangeIndex],
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _openLogActivitySheet,
                        icon: const Icon(Icons.add, size: 17),
                        label: const Text('Log'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Tooltip(
                        message: 'Share progress',
                        child: Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => _openShareSheet(
                              shareText: shareText,
                              totalSteps: totalSteps,
                              totalDistance: totalDistance,
                              calories: estimatedCalories,
                              goalPercent: goalPercent,
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(10),
                              child: Icon(
                                Icons.share_outlined,
                                color: _primaryColor,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  image: const DecorationImage(
                    image: AssetImage('assets/images/active.png'),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Color.fromARGB(165, 0, 0, 0),
                      BlendMode.darken,
                    ),
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.78,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$goalPercent% of ${_formatInt(activeGoal)} step goal',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        heroTitle,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        heroSubtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () => _openPeriodSummarySheet(
                          activities: activities,
                          totalSteps: totalSteps,
                          totalDistance: totalDistance,
                          calories: estimatedCalories,
                          avgBpm: avgBpm,
                          totalMinutes: totalMinutes,
                        ),
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.only(
                            left: 14,
                            right: 6,
                            top: 5,
                            bottom: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'View Summary',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const CircleAvatar(
                                radius: 15,
                                backgroundColor: _primaryColor,
                                child: Icon(
                                  Icons.arrow_outward,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Weekly(
                selectedIndex: _selectedRangeIndex,
                onSelected: (index) {
                  setState(() {
                    _selectedRangeIndex = index;
                  });
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _rangeTitles[_selectedRangeIndex],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: _openHistoryScreen,
                    child: const Text(
                      'See all',
                      style: TextStyle(
                        color: _primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              WeeklySummary(
                totalSteps: totalSteps,
                calories: estimatedCalories,
                avgBpm: avgBpm,
                totalMinutes: totalMinutes,
                totalDistanceKm: totalDistance,
                workoutCount: activities.length,
                onMetricTap: (_) => _openPeriodSummarySheet(
                  activities: activities,
                  totalSteps: totalSteps,
                  totalDistance: totalDistance,
                  calories: estimatedCalories,
                  avgBpm: avgBpm,
                  totalMinutes: totalMinutes,
                ),
              ),
              const SizedBox(height: 14),
              _DailyStepsChartCard(
                buckets: chartBuckets,
                totalSteps: totalSteps,
                formatInt: _formatInt,
              ),
              const SizedBox(height: 14),
              Goal(
                currentSteps: totalSteps,
                goalSteps: activeGoal,
                activeDays: activeDays,
                totalDays: _rangeDays[_selectedRangeIndex],
                last7DaysActive: last7DaysActive,
                latestActivityTitle: latest?.title,
                latestActivityDistance: latest?.distance,
                onEditGoal: _openEditGoalDialog,
                onViewHistory: _openHistoryScreen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartBucket {
  final String label;
  final String tooltipLabel;
  final int steps;

  const _ChartBucket({
    required this.label,
    required this.tooltipLabel,
    required this.steps,
  });
}

class _DailyStepsChartCard extends StatelessWidget {
  final List<_ChartBucket> buckets;
  final int totalSteps;
  final String Function(int) formatInt;

  const _DailyStepsChartCard({
    required this.buckets,
    required this.totalSteps,
    required this.formatInt,
  });

  @override
  Widget build(BuildContext context) {
    final maxSteps = buckets.fold<int>(
      1000,
      (maxVal, b) => b.steps > maxVal ? b.steps : maxVal,
    );
    final maxY = (maxSteps * 1.2).ceilToDouble();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.bar_chart_rounded,
                    color: Color(0xFF12005F),
                    size: 20,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Step Activity',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                '${formatInt(totalSteps)} total',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 170,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                alignment: BarChartAlignment.spaceAround,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: false),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final bucket = buckets[group.x.toInt()];
                      return BarTooltipItem(
                        '${bucket.tooltipLabel}\n${formatInt(bucket.steps)} steps',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= buckets.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            buckets[idx].label,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(buckets.length, (index) {
                  final steps = buckets[index].steps.toDouble();
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: steps,
                        width: 16,
                        color: steps > 0
                            ? const Color(0xFF12005F)
                            : const Color(0xFFEEEEFC),
                        borderRadius: BorderRadius.circular(8),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxY,
                          color: const Color(0xFFEEEEFC),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Color(0xFF12005F),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }
}
