class Workout {
  final String id;
  final String type;
  final int duration; // in minutes
  final int calories;
  final String? notes;
  final DateTime timestamp;

  Workout({
    required this.id,
    required this.type,
    required this.duration,
    required this.calories,
    this.notes,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'duration': duration,
      'calories': calories,
      'notes': notes,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Workout.fromJson(Map<dynamic, dynamic> json) {
    return Workout(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      duration: json['duration'] ?? 0,
      calories: json['calories'] ?? 0,
      notes: json['notes'],
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }
}
