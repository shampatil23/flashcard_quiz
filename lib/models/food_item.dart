class FoodItem {
  final String id;
  final String name;
  final int calories;
  final double protein; // grams
  final double carbs; // grams
  final double fats; // grams
  final String servingSize;
  final String category; // breakfast, lunch, dinner, snack

  FoodItem({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.servingSize,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'servingSize': servingSize,
      'category': category,
    };
  }

  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      calories: map['calories'] ?? 0,
      protein: (map['protein'] ?? 0).toDouble(),
      carbs: (map['carbs'] ?? 0).toDouble(),
      fats: (map['fats'] ?? 0).toDouble(),
      servingSize: map['servingSize'] ?? '',
      category: map['category'] ?? '',
    );
  }
}

class MealEntry {
  final String id;
  final String userId;
  final String date;
  final FoodItem foodItem;
  final double servings;
  final DateTime timestamp;

  MealEntry({
    required this.id,
    required this.userId,
    required this.date,
    required this.foodItem,
    required this.servings,
    required this.timestamp,
  });

  int get totalCalories => (foodItem.calories * servings).round();
  double get totalProtein => foodItem.protein * servings;
  double get totalCarbs => foodItem.carbs * servings;
  double get totalFats => foodItem.fats * servings;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'date': date,
      'foodItem': foodItem.toMap(),
      'servings': servings,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory MealEntry.fromMap(Map<String, dynamic> map) {
    return MealEntry(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      date: map['date'] ?? '',
      foodItem: FoodItem.fromMap(map['foodItem'] ?? {}),
      servings: (map['servings'] ?? 1).toDouble(),
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}
