class Workout {
  final String id;
  final String title;
  final String excerpt;
  final String image;
  final String category;
  final String duration;
  final String level;
  final String calories;
  final List<String> exercises;

  Workout({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.image,
    this.category = 'Cardio',
    this.duration = '30 min',
    this.level = 'All Levels',
    this.calories = '250 kcal',
    this.exercises = const [],
  });
}
