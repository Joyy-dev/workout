import 'package:flutter/widgets.dart';
import 'package:workout/model/workout.dart';

class Pleasure with ChangeNotifier {
  final List<Workout> _excercise = [
    Workout(
      id: '01',
      title: 'Running',
      excerpt:
          'Great cardio exercise that boosts endurance, burns calories, and strengthens the lower body.',
      image: 'assets/images/run.png',
      category: 'Cardio',
      duration: '30 min',
      level: 'Intermediate',
      calories: '350 kcal',
      exercises: [
        '5 min brisk warm-up walk',
        '15 min steady-pace run',
        '5 min interval sprints (30s fast / 30s jog)',
        '5 min cool-down walk & calf stretch',
      ],
    ),
    Workout(
      id: '02',
      title: 'Walking',
      excerpt:
          'Low-impact workout that improves cardiovascular health and is easy for all fitness levels.',
      image: 'assets/images/walk.png',
      category: 'Cardio',
      duration: '40 min',
      level: 'Beginner',
      calories: '180 kcal',
      exercises: [
        '5 min easy warm-up stroll',
        '25 min brisk power walk',
        '5 min incline or fast-paced finish',
        '5 min gentle cool-down & hamstring stretch',
      ],
    ),
    Workout(
      id: '03',
      title: 'Swimming',
      excerpt:
          'Full-body workout that builds strength, endurance, and flexibility while being gentle on joints.',
      image: 'assets/images/swim.png',
      category: 'Strength',
      duration: '35 min',
      level: 'Intermediate',
      calories: '400 kcal',
      exercises: [
        '5 min easy freestyle warm-up',
        '4 x 50m freestyle laps (30s rest)',
        '4 x 50m breaststroke or backstroke',
        '5 min relaxed cool-down swim',
      ],
    ),
    Workout(
      id: '04',
      title: 'Cycling',
      excerpt:
          'Excellent for building leg strength and stamina while improving heart health.',
      image: 'assets/images/cycle.png',
      category: 'Cardio',
      duration: '45 min',
      level: 'Intermediate',
      calories: '420 kcal',
      exercises: [
        '5 min light-resistance warm-up spin',
        '20 min moderate steady cadence',
        '15 min hill-climb resistance intervals',
        '5 min easy spin cool-down & quad stretch',
      ],
    ),
    Workout(
      id: '05',
      title: 'Hiking',
      excerpt:
          'Combines cardio and strength benefits with the added bonus of outdoor adventure.',
      image: 'assets/images/hike.png',
      category: 'Strength',
      duration: '60 min',
      level: 'Intermediate',
      calories: '450 kcal',
      exercises: [
        '10 min flat trail warm-up',
        '25 min uphill steady climb',
        '15 min ridge/descent control walk',
        '10 min cool-down & hip flexor stretch',
      ],
    ),
    Workout(
      id: '06',
      title: 'Dancing',
      excerpt:
          'Fun way to burn calories, improve coordination, and enhance mood through movement.',
      image: 'assets/images/dance.png',
      category: 'Flexibility',
      duration: '30 min',
      level: 'All Levels',
      calories: '280 kcal',
      exercises: [
        '5 min rhythm warm-up & shoulder rolls',
        '15 min dynamic cardio dance flow',
        '5 min core & balance movement sequence',
        '5 min full-body stretch & deep breathing',
      ],
    ),
    Workout(
      id: '07',
      title: 'Strength Training',
      excerpt:
          'Build lean muscle, boost metabolism, and improve overall functional strength.',
      image: 'assets/images/gym.png',
      category: 'Strength',
      duration: '40 min',
      level: 'Intermediate',
      calories: '340 kcal',
      exercises: [
        '5 min dynamic mobility warm-up',
        '3 x 12 squats & lunges',
        '3 x 10 push-ups & dumbbell rows',
        '3 x 30s plank & 5 min stretch',
      ],
    ),
  ];

  List<Workout> get execise {
    return [..._excercise];
  }
}
