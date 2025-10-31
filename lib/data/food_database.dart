import '../models/food_item.dart';

class FoodDatabase {
  static final List<FoodItem> _foods = [
    // Breakfast Items
    FoodItem(
      id: '1',
      name: 'Oatmeal',
      calories: 150,
      protein: 5,
      carbs: 27,
      fats: 3,
      servingSize: '1 cup',
      category: 'breakfast',
    ),
    FoodItem(
      id: '2',
      name: 'Scrambled Eggs',
      calories: 140,
      protein: 12,
      carbs: 2,
      fats: 10,
      servingSize: '2 eggs',
      category: 'breakfast',
    ),
    FoodItem(
      id: '3',
      name: 'Whole Wheat Toast',
      calories: 80,
      protein: 4,
      carbs: 14,
      fats: 1,
      servingSize: '1 slice',
      category: 'breakfast',
    ),
    FoodItem(
      id: '4',
      name: 'Greek Yogurt',
      calories: 100,
      protein: 17,
      carbs: 6,
      fats: 0,
      servingSize: '170g',
      category: 'breakfast',
    ),
    FoodItem(
      id: '5',
      name: 'Banana',
      calories: 105,
      protein: 1,
      carbs: 27,
      fats: 0,
      servingSize: '1 medium',
      category: 'breakfast',
    ),
    FoodItem(
      id: '6',
      name: 'Avocado Toast',
      calories: 250,
      protein: 6,
      carbs: 20,
      fats: 18,
      servingSize: '1 slice',
      category: 'breakfast',
    ),

    // Lunch Items
    FoodItem(
      id: '7',
      name: 'Grilled Chicken Breast',
      calories: 165,
      protein: 31,
      carbs: 0,
      fats: 4,
      servingSize: '100g',
      category: 'lunch',
    ),
    FoodItem(
      id: '8',
      name: 'Brown Rice',
      calories: 215,
      protein: 5,
      carbs: 45,
      fats: 2,
      servingSize: '1 cup',
      category: 'lunch',
    ),
    FoodItem(
      id: '9',
      name: 'Caesar Salad',
      calories: 180,
      protein: 8,
      carbs: 12,
      fats: 12,
      servingSize: '1 bowl',
      category: 'lunch',
    ),
    FoodItem(
      id: '10',
      name: 'Tuna Sandwich',
      calories: 350,
      protein: 25,
      carbs: 40,
      fats: 10,
      servingSize: '1 sandwich',
      category: 'lunch',
    ),
    FoodItem(
      id: '11',
      name: 'Vegetable Soup',
      calories: 120,
      protein: 4,
      carbs: 20,
      fats: 3,
      servingSize: '1 bowl',
      category: 'lunch',
    ),
    FoodItem(
      id: '12',
      name: 'Quinoa Bowl',
      calories: 220,
      protein: 8,
      carbs: 39,
      fats: 4,
      servingSize: '1 cup',
      category: 'lunch',
    ),

    // Dinner Items
    FoodItem(
      id: '13',
      name: 'Grilled Salmon',
      calories: 206,
      protein: 22,
      carbs: 0,
      fats: 13,
      servingSize: '100g',
      category: 'dinner',
    ),
    FoodItem(
      id: '14',
      name: 'Sweet Potato',
      calories: 180,
      protein: 4,
      carbs: 41,
      fats: 0,
      servingSize: '1 medium',
      category: 'dinner',
    ),
    FoodItem(
      id: '15',
      name: 'Steak',
      calories: 271,
      protein: 26,
      carbs: 0,
      fats: 19,
      servingSize: '100g',
      category: 'dinner',
    ),
    FoodItem(
      id: '16',
      name: 'Pasta with Tomato Sauce',
      calories: 350,
      protein: 12,
      carbs: 65,
      fats: 5,
      servingSize: '1 plate',
      category: 'dinner',
    ),
    FoodItem(
      id: '17',
      name: 'Grilled Vegetables',
      calories: 80,
      protein: 3,
      carbs: 15,
      fats: 2,
      servingSize: '1 cup',
      category: 'dinner',
    ),
    FoodItem(
      id: '18',
      name: 'Chicken Curry with Rice',
      calories: 450,
      protein: 30,
      carbs: 55,
      fats: 12,
      servingSize: '1 plate',
      category: 'dinner',
    ),

    // Snacks
    FoodItem(
      id: '19',
      name: 'Apple',
      calories: 95,
      protein: 0,
      carbs: 25,
      fats: 0,
      servingSize: '1 medium',
      category: 'snack',
    ),
    FoodItem(
      id: '20',
      name: 'Almonds',
      calories: 160,
      protein: 6,
      carbs: 6,
      fats: 14,
      servingSize: '28g (23 nuts)',
      category: 'snack',
    ),
    FoodItem(
      id: '21',
      name: 'Protein Bar',
      calories: 200,
      protein: 20,
      carbs: 22,
      fats: 6,
      servingSize: '1 bar',
      category: 'snack',
    ),
    FoodItem(
      id: '22',
      name: 'Mixed Berries',
      calories: 70,
      protein: 1,
      carbs: 17,
      fats: 0,
      servingSize: '1 cup',
      category: 'snack',
    ),
    FoodItem(
      id: '23',
      name: 'Hummus with Carrots',
      calories: 120,
      protein: 4,
      carbs: 14,
      fats: 6,
      servingSize: '1 serving',
      category: 'snack',
    ),
    FoodItem(
      id: '24',
      name: 'Peanut Butter',
      calories: 190,
      protein: 8,
      carbs: 7,
      fats: 16,
      servingSize: '2 tbsp',
      category: 'snack',
    ),
    FoodItem(
      id: '25',
      name: 'Dark Chocolate',
      calories: 170,
      protein: 2,
      carbs: 13,
      fats: 12,
      servingSize: '30g',
      category: 'snack',
    ),

    // Additional Common Foods
    FoodItem(
      id: '26',
      name: 'White Rice',
      calories: 205,
      protein: 4,
      carbs: 45,
      fats: 0,
      servingSize: '1 cup',
      category: 'lunch',
    ),
    FoodItem(
      id: '27',
      name: 'Broccoli',
      calories: 55,
      protein: 4,
      carbs: 11,
      fats: 1,
      servingSize: '1 cup',
      category: 'dinner',
    ),
    FoodItem(
      id: '28',
      name: 'Orange Juice',
      calories: 110,
      protein: 2,
      carbs: 26,
      fats: 0,
      servingSize: '1 cup',
      category: 'breakfast',
    ),
    FoodItem(
      id: '29',
      name: 'Protein Shake',
      calories: 150,
      protein: 25,
      carbs: 10,
      fats: 2,
      servingSize: '1 scoop',
      category: 'snack',
    ),
    FoodItem(
      id: '30',
      name: 'Pizza Slice',
      calories: 285,
      protein: 12,
      carbs: 36,
      fats: 10,
      servingSize: '1 slice',
      category: 'dinner',
    ),
  ];

  static List<FoodItem> getAllFoods() {
    return List.from(_foods);
  }

  static List<FoodItem> searchFoods(String query) {
    final lowerQuery = query.toLowerCase();
    return _foods.where((food) {
      return food.name.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  static List<FoodItem> getFoodsByCategory(String category) {
    return _foods.where((food) => food.category == category).toList();
  }

  static FoodItem? getFoodById(String id) {
    try {
      return _foods.firstWhere((food) => food.id == id);
    } catch (e) {
      return null;
    }
  }
}
