class UserProfile {
  final String uid;
  final String name;
  final int age;
  final double weight;
  final int dailyStepsGoal;
  final int dailyCaloriesGoal;
  final String? photoUrl;

  UserProfile({
    required this.uid,
    required this.name,
    required this.age,
    required this.weight,
    required this.dailyStepsGoal,
    required this.dailyCaloriesGoal,
    this.photoUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'age': age,
      'weight': weight,
      'dailyStepsGoal': dailyStepsGoal,
      'dailyCaloriesGoal': dailyCaloriesGoal,
      'photoUrl': photoUrl,
    };
  }

  factory UserProfile.fromJson(Map<dynamic, dynamic> json, String uid) {
    return UserProfile(
      uid: uid,
      name: json['name'] ?? '',
      age: json['age'] ?? 0,
      weight: (json['weight'] ?? 0).toDouble(),
      dailyStepsGoal: json['dailyStepsGoal'] ?? 10000,
      dailyCaloriesGoal: json['dailyCaloriesGoal'] ?? 2000,
      photoUrl: json['photoUrl'],
    );
  }

  UserProfile copyWith({
    String? name,
    int? age,
    double? weight,
    int? dailyStepsGoal,
    int? dailyCaloriesGoal,
    String? photoUrl,
  }) {
    return UserProfile(
      uid: uid,
      name: name ?? this.name,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      dailyStepsGoal: dailyStepsGoal ?? this.dailyStepsGoal,
      dailyCaloriesGoal: dailyCaloriesGoal ?? this.dailyCaloriesGoal,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
