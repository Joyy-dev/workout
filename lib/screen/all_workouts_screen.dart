import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:workout/provider/workout_provider.dart';
import 'package:workout/widgets/all_workouts.dart';

class AllWorkoutsScreen extends StatelessWidget {
  static const routeName = '/all-workouts';

  const AllWorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final workouts = Provider.of<Pleasure>(context).execise;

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
            onPressed: () {}, 
            child: Text('Filter')
          )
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
                    Text(
                      'Find your next workout',
                      style: TextStyle(
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 10,),
                    Text(
                      'Recommended',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold
                      ),
                    ),
                    Container(
                      height: 200,
                      width: double.infinity,
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey,
                        image: DecorationImage(
                          image: AssetImage('assets/images/workout.png'), 
                          fit: BoxFit.cover,
                          opacity: 0.3
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FULL BODY . 35MIN',
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              fontWeight: FontWeight.bold
                            ),
                          ),
                          Text(
                            'Strength Builder',
                            style: TextStyle(
                              fontSize: 25,
                              color: Colors.white,
                              fontWeight: FontWeight.bold
                            ),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 20,),
                    Text(
                      'Browse Workouts',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold
                      ),
                    ),
                    AllWorkouts()
                  ],
                ),
          ),
        ),
      ),
    );
  }
}
