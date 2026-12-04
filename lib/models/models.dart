// ===== Exercise Model =====
enum MuscleTarget {
  upperAbs('Upper Abs'),
  lowerAbs('Lower Abs'),
  obliques('Obliques'),
  fullCore('Full Core'),
  cardio('Cardio');

  final String label;
  const MuscleTarget(this.label);
}

class Exercise {
  final String id;
  final String name;
  final String emoji;
  final MuscleTarget target;
  final int durationSeconds;
  final int caloriesBurned;
  final String description;
  final List<String> steps;
  final String tip;

  const Exercise({
    required this.id,
    required this.name,
    required this.emoji,
    required this.target,
    required this.durationSeconds,
    required this.caloriesBurned,
    required this.description,
    required this.steps,
    required this.tip,
  });
}

enum Difficulty { beginner, intermediate, advanced }

class Workout {
  final String id;
  final String name;
  final String emoji;
  final Difficulty difficulty;
  final String description;
  final int estimatedMinutes;
  final List<String> exerciseIds;
  final String? quickId;

  const Workout({
    required this.id,
    required this.name,
    required this.emoji,
    required this.difficulty,
    required this.description,
    required this.estimatedMinutes,
    required this.exerciseIds,
    this.quickId,
  });
}

class Measurement {
  final DateTime date;
  final double? waistInches;
  final double? weightLbs;

  Measurement({required this.date, this.waistInches, this.weightLbs});

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'waist': waistInches,
        'weight': weightLbs,
      };

  factory Measurement.fromJson(Map<String, dynamic> json) => Measurement(
        date: DateTime.parse(json['date']),
        waistInches: (json['waist'] as num?)?.toDouble(),
        weightLbs: (json['weight'] as num?)?.toDouble(),
      );
}

class Achievement {
  final String id;
  final String name;
  final String icon;
  final String description;
  final bool Function(ProgressData) condition;

  const Achievement({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.condition,
  });
}

class ProgressData {
  int totalWorkouts;
  int totalCalories;
  int totalMinutes;
  int bestStreak;
  int currentStreak;
  String? lastWorkoutDate;
  List<String> completedDates;
  List<Measurement> measurements;
  List<int> weeklyCalories; // Sun-Sat

  ProgressData({
    this.totalWorkouts = 0,
    this.totalCalories = 0,
    this.totalMinutes = 0,
    this.bestStreak = 0,
    this.currentStreak = 0,
    this.lastWorkoutDate,
    List<String>? completedDates,
    List<Measurement>? measurements,
    List<int>? weeklyCalories,
  })  : completedDates = completedDates ?? [],
        measurements = measurements ?? [],
        weeklyCalories = weeklyCalories ?? List.filled(7, 0);
}
