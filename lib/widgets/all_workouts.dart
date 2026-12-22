import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:workout/model/workout.dart';
import 'package:workout/provider/workout_provider.dart';
import 'package:workout/screen/workout_detail_screen.dart';

class AllWorkouts extends StatelessWidget {
  final List<Workout>? workouts;

  const AllWorkouts({super.key, this.workouts});

  @override
  Widget build(BuildContext context) {
    final displayedWorkouts =
        workouts ?? Provider.of<Pleasure>(context).execise;

    if (displayedWorkouts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            'No workouts found for this category.',
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: displayedWorkouts.length,
      itemBuilder: (context, index) {
        final workout = displayedWorkouts[index];
        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => WorkoutDetailScreen(workout: workout),
              ),
            );
          },
          child: Container(
            height: 150,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              vertical: 14,
              horizontal: 20,
            ),
            margin: const EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(workout.image),
                fit: BoxFit.cover,
                colorFilter: const ColorFilter.mode(
                  Color.fromARGB(110, 0, 0, 0),
                  BlendMode.darken,
                ),
                opacity: 0.6,
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  workout.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => WorkoutDetailScreen(workout: workout),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF12005F),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Start Workout'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
