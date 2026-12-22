import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:workout/model/workout.dart';
import 'package:workout/provider/workout_provider.dart';
import 'package:workout/screen/workout_detail_screen.dart';
import 'package:workout/widgets/all_workouts.dart';

class AllWorkoutsScreen extends StatefulWidget {
  static const routeName = '/all-workouts';

  const AllWorkoutsScreen({super.key});

  @override
  State<AllWorkoutsScreen> createState() => _AllWorkoutsScreenState();
}

class _AllWorkoutsScreenState extends State<AllWorkoutsScreen> {
  static const List<String> _filters = [
    'All',
    'Strength',
    'Cardio',
    'Flexibility',
  ];

  String _selectedFilter = 'All';

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter Workouts',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ..._filters.map((filter) {
                  final isSelected =
                      _selectedFilter.toLowerCase() == filter.toLowerCase();
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      filter,
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected
                            ? const Color(0xFF12005F)
                            : Colors.black87,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check,
                            color: Color(0xFF12005F),
                          )
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedFilter = filter;
                      });
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Workout> _getFilteredWorkouts(List<Workout> workouts) {
    if (_selectedFilter.toLowerCase() == 'all') {
      return workouts;
    }
    return workouts
        .where(
          (w) => w.category.toLowerCase() == _selectedFilter.toLowerCase(),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final workouts = Provider.of<Pleasure>(context).execise;
    final filteredWorkouts = _getFilteredWorkouts(workouts);

    final recommendedWorkout = Workout(
      id: 'rec-01',
      title: 'Strength Builder',
      excerpt:
          'Full-body strength session designed to build power, endurance, and lean muscle in 35 minutes.',
      image: 'assets/images/gym.png',
      category: 'Strength',
      duration: '35 min',
      level: 'Intermediate',
      calories: '360 kcal',
      exercises: const [
        '5 min dynamic full-body warm-up',
        '3 x 12 squats & lunges',
        '3 x 10 push-ups & bent-over rows',
        '3 x 30s plank & 5 min cool-down stretch',
      ],
    );

    return Scaffold(
      backgroundColor: const Color(0xFFD4D4D4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFD4D4D4),
        elevation: 0,
        title: const Text(
          'All Workouts',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _openFilterSheet,
            child: Text(
              _selectedFilter == 'All' ? 'Filter' : 'Filter: $_selectedFilter',
              style: const TextStyle(
                color: Color(0xFF12005F),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0),
        child: SafeArea(
          child: SingleChildScrollView(
            child: workouts.isEmpty
                ? const Center(
                    child: Text(
                      'No workouts available.',
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Find your next workout',
                        style: TextStyle(
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Recommended',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => WorkoutDetailScreen(
                                workout: recommendedWorkout,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          height: 200,
                          width: double.infinity,
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.blueGrey,
                            image: const DecorationImage(
                              image: AssetImage('assets/images/workout.png'),
                              fit: BoxFit.cover,
                              opacity: 0.3,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FULL BODY . 35MIN',
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Strength Builder',
                                style: TextStyle(
                                  fontSize: 25,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Browse Workouts',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (_selectedFilter != 'All')
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedFilter = 'All';
                                });
                              },
                              child: Text(
                                '$_selectedFilter (Clear)',
                                style: const TextStyle(
                                  color: Color(0xFF12005F),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      AllWorkouts(workouts: filteredWorkouts),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
