import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:workout/provider/workout_provider.dart';

class AllWorkouts extends StatelessWidget {
  const AllWorkouts({super.key});

  @override
  Widget build(BuildContext context) {
    final workouts = Provider.of<Pleasure>(context).execise;
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: workouts.length,
      itemBuilder: (context, index) {
        final workout = workouts[index];
        return Container(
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
              opacity: 0.6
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
                          // Text(
                          //   workout.excerpt,
                          //   style: const TextStyle(
                          //     color: Colors.white,
                          //     fontSize: 14,
                          //   ),
                          // ),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF12005F),
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Start Workout'),
              ),
            ],
          ),
        );
      },
    );
  }
}