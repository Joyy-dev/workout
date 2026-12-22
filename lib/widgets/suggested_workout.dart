import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:workout/provider/workout_provider.dart';
import 'package:workout/screen/workout_detail_screen.dart';

class SuggestedWorkout extends StatelessWidget {
  const SuggestedWorkout({super.key});

  @override
  Widget build(BuildContext context) {
    final exercise = Provider.of<Pleasure>(context);
    final woe = exercise.execise;
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) {
        final gym = woe[index];
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          margin: EdgeInsets.only(bottom: 15),
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(gym.image),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                const Color.fromARGB(110, 0, 0, 0), 
                BlendMode.darken
              )
            ),
            borderRadius: BorderRadius.circular(15)
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                gym.title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold
                ),
              ),
              Text(
                gym.excerpt,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14
                ),
              ),
              SizedBox(height: 8,),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => WorkoutDetailScreen(workout: gym),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF12005F),
                  foregroundColor: Colors.white
                ),
                child: Text(
                  'Start Workout'
                )
              )
            ],
          ),
        );
      },
    );
  }
}