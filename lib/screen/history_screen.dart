import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:workout/model/workoutactivity.dart';
import 'package:workout/provider/workout_activity_provider.dart';
import 'package:workout/widgets/distance.dart';
import 'package:workout/widgets/weekly.dart';

class HistoryScreen extends StatefulWidget {
  static const routeName = '/history-screen';
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const List<int> _rangeDays = [7, 14, 21, 30];
  static const List<String> _rangeLabels = [
    'Last 7 days',
    'Last 14 days',
    'Last 21 days',
    'Last 30 days',
  ];

  int _selectedRangeIndex = 0;

  List<Workoutactivity> _filterActivities(List<Workoutactivity> all) {
    final now = DateTime.now();
    final cutoff = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: _rangeDays[_selectedRangeIndex]));
    return all.where((item) => !item.date.isBefore(cutoff)).toList();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    if (target == today) return 'Today';
    if (target == today.subtract(const Duration(days: 1))) return 'Yesterday';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _openLogActivitySheet() async {
    final titleController = TextEditingController();
    final distanceController = TextEditingController(text: '2.5');
    final stepsController = TextEditingController(text: '3200');
    final bpmController = TextEditingController(text: '118');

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
                  'Log Activity',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Activity Title',
                    hintText: 'e.g. Evening Run',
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
                      final bpm = int.tryParse(bpmController.text.trim()) ?? 80;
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
                      backgroundColor: const Color(0xFF12005F),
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

  @override
  Widget build(BuildContext context) {
    final allActivities = Provider.of<WorkoutActivityProvider>(context).activity;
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
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: const Color(0xFFD4D4D4),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      if (canPop)
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back),
                        ),
                      if (canPop) const SizedBox(width: 8),
                      const Text(
                        'Activity History',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _openLogActivitySheet,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Log'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF12005F),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Walk & Run Activity (${_rangeLabels[_selectedRangeIndex]})',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  const Icon(
                    Icons.directions_run_outlined,
                    color: Color(0xFF12005F),
                    size: 32,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$totalSteps',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Steps',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Weekly(
                selectedIndex: _selectedRangeIndex,
                onSelected: (index) {
                  setState(() {
                    _selectedRangeIndex = index;
                  });
                },
              ),
              const SizedBox(height: 18),
              Distance(
                distanceKm: totalDistance,
                calories: estimatedCalories,
                avgBpm: avgBpm,
                headline: 'Period Summary',
                subtitle:
                    '${activities.length} session${activities.length == 1 ? '' : 's'} · ${totalDistance.toStringAsFixed(1)} km total',
              ),
              const SizedBox(height: 20),
              const Text(
                'Recent Sessions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              if (activities.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Center(
                    child: Text(
                      'No activities recorded in this timeframe.',
                      style: TextStyle(fontSize: 15, color: Colors.black54),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: activities.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = activities[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFECE9F7),
                            child: Icon(
                              Icons.directions_run,
                              color: Color(0xFF12005F),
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
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${_formatDate(item.date)} · ${item.timeRange}',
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
                                '${item.distance.toStringAsFixed(1)} km',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Color(0xFF12005F),
                                ),
                              ),
                              Text(
                                '${item.step} steps · ${item.bpm} bpm',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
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
      ),
    );
  }
}
