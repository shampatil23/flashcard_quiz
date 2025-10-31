class WeeklySummary {
  final String weekStart; // YYYY-MM-DD format (Monday)
  final int totalSteps;
  final int totalCalories;
  final int totalWorkouts;
  final int totalActiveMinutes;

  WeeklySummary({
    required this.weekStart,
    required this.totalSteps,
    required this.totalCalories,
    required this.totalWorkouts,
    required this.totalActiveMinutes,
  });

  Map<String, dynamic> toJson() {
    return {
      'totalSteps': totalSteps,
      'totalCalories': totalCalories,
      'totalWorkouts': totalWorkouts,
      'totalActiveMinutes': totalActiveMinutes,
    };
  }

  factory WeeklySummary.fromJson(Map<dynamic, dynamic> json, String weekStart) {
    return WeeklySummary(
      weekStart: weekStart,
      totalSteps: json['totalSteps'] ?? 0,
      totalCalories: json['totalCalories'] ?? 0,
      totalWorkouts: json['totalWorkouts'] ?? 0,
      totalActiveMinutes: json['totalActiveMinutes'] ?? 0,
    );
  }
}
