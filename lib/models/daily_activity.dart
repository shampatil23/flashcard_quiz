import 'workout.dart';

class DailyActivity {
  final String date; // YYYY-MM-DD format
  final int steps;
  final List<Workout> workouts;
  final int totalCalories;
  final int activeMinutes;

  DailyActivity({
    required this.date,
    required this.steps,
    required this.workouts,
    required this.totalCalories,
    required this.activeMinutes,
  });

  Map<String, dynamic> toJson() {
    return {
      'steps': steps,
      'workouts': workouts.map((w) => w.toJson()).toList(),
      'totalCalories': totalCalories,
      'activeMinutes': activeMinutes,
    };
  }

  factory DailyActivity.fromJson(Map<dynamic, dynamic> json, String date) {
    List<Workout> workoutsList = [];
    if (json['workouts'] != null) {
      if (json['workouts'] is List) {
        workoutsList = (json['workouts'] as List)
            .map((w) => Workout.fromJson(w))
            .toList();
      } else if (json['workouts'] is Map) {
        workoutsList = (json['workouts'] as Map)
            .values
            .map((w) => Workout.fromJson(w))
            .toList();
      }
    }

    return DailyActivity(
      date: date,
      steps: json['steps'] ?? 0,
      workouts: workoutsList,
      totalCalories: json['totalCalories'] ?? 0,
      activeMinutes: json['activeMinutes'] ?? 0,
    );
  }

  DailyActivity copyWith({
    int? steps,
    List<Workout>? workouts,
    int? totalCalories,
    int? activeMinutes,
  }) {
    return DailyActivity(
      date: date,
      steps: steps ?? this.steps,
      workouts: workouts ?? this.workouts,
      totalCalories: totalCalories ?? this.totalCalories,
      activeMinutes: activeMinutes ?? this.activeMinutes,
    );
  }
}
