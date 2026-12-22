import 'package:flutter/widgets.dart';
import 'package:workout/model/workoutactivity.dart';

class WorkoutActivityProvider with ChangeNotifier {
  final List<Workoutactivity> _activityData = [
    Workoutactivity(
      title: 'Morning Park Run',
      distance: 4.2,
      date: DateTime.now(),
      step: 5420,
      bpm: 132,
      timeRange: '6:30 AM - 7:05 AM',
    ),
    Workoutactivity(
      title: 'Commute Walk',
      distance: 2.6,
      date: DateTime.now(),
      step: 3372,
      bpm: 96,
      timeRange: '8:15 AM - 8:45 AM',
    ),
    Workoutactivity(
      title: 'Evening Trail Walk',
      distance: 3.5,
      date: DateTime.now().subtract(const Duration(days: 3)),
      step: 4650,
      bpm: 104,
      timeRange: '5:45 PM - 6:30 PM',
    ),
    Workoutactivity(
      title: 'Riverside Jog',
      distance: 5.1,
      date: DateTime.now().subtract(const Duration(days: 9)),
      step: 6400,
      bpm: 138,
      timeRange: '7:00 AM - 7:42 AM',
    ),
    Workoutactivity(
      title: 'Weekend Hike',
      distance: 7.4,
      date: DateTime.now().subtract(const Duration(days: 18)),
      step: 9800,
      bpm: 124,
      timeRange: '9:00 AM - 10:45 AM',
    ),
  ];

  List<Workoutactivity> get activity {
    return [..._activityData];
  }

  void addActivity(Workoutactivity newActivity) {
    _activityData.insert(0, newActivity);
    notifyListeners();
  }
}
