import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/food_item.dart';
import '../../data/food_database.dart';

class AddMealScreen extends StatefulWidget {
  final String category;

  const AddMealScreen({super.key, required this.category});

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final _authService = AuthService();
  final _databaseService = DatabaseService();
  final _searchController = TextEditingController();
  
  List<FoodItem> _filteredFoods = FoodDatabase.getAllFoods();
  FoodItem? _selectedFood;
  double _servings = 1.0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterFoods(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredFoods = FoodDatabase.getAllFoods();
      } else {
        _filteredFoods = FoodDatabase.searchFoods(query);
      }
    });
  }

  Future<void> _addMeal() async {
    if (_selectedFood == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a food item')),
      );
      return;
    }

    final uid = _authService.currentUser?.uid;
    if (uid == null) return;

    final meal = MealEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: uid,
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      foodItem: _selectedFood!.copyWith(category: widget.category),
      servings: _servings,
      timestamp: DateTime.now(),
    );

    try {
      await _databaseService.addMeal(uid, meal);
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal added successfully!')),
      );
      
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add ${widget.category.toUpperCase()}'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search foods...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: _filterFoods,
            ),
          ),

          // Food List
          Expanded(
            child: _selectedFood == null
                ? ListView.builder(
                    itemCount: _filteredFoods.length,
                    itemBuilder: (context, index) {
                      final food = _filteredFoods[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                            child: Icon(
                              Icons.restaurant,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          title: Text(food.name),
                          subtitle: Text(
                            '${food.calories} kcal • ${food.servingSize}\nP: ${food.protein}g C: ${food.carbs}g F: ${food.fats}g',
                          ),
                          isThreeLine: true,
                          onTap: () {
                            setState(() => _selectedFood = food);
                          },
                        ),
                      );
                    },
                  )
                : _buildServingsSelector(),
          ),
        ],
      ),
    );
  }

  Widget _buildServingsSelector() {
    final totalCalories = (_selectedFood!.calories * _servings).round();
    final totalProtein = _selectedFood!.protein * _servings;
    final totalCarbs = _selectedFood!.carbs * _servings;
    final totalFats = _selectedFood!.fats * _servings;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _selectedFood!.name,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() {
                            _selectedFood = null;
                            _servings = 1.0;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Per serving: ${_selectedFood!.servingSize}',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Servings Slider
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Number of Servings',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: _servings > 0.5
                            ? () => setState(() => _servings -= 0.5)
                            : null,
                      ),
                      Expanded(
                        child: Slider(
                          value: _servings,
                          min: 0.5,
                          max: 5.0,
                          divisions: 9,
                          label: _servings.toString(),
                          onChanged: (value) {
                            setState(() => _servings = value);
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: _servings < 5.0
                            ? () => setState(() => _servings += 0.5)
                            : null,
                      ),
                    ],
                  ),
                  Center(
                    child: Text(
                      _servings.toString(),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Nutrition Summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Nutrition',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildNutritionRow('Calories', '$totalCalories kcal', Colors.orange),
                  const Divider(),
                  _buildNutritionRow('Protein', '${totalProtein.toStringAsFixed(1)}g', Colors.red),
                  const Divider(),
                  _buildNutritionRow('Carbs', '${totalCarbs.toStringAsFixed(1)}g', Colors.blue),
                  const Divider(),
                  _buildNutritionRow('Fats', '${totalFats.toStringAsFixed(1)}g', Colors.amber),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Add Button
          ElevatedButton(
            onPressed: _addMeal,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Add to Diary'),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// Extension to copy FoodItem with category
extension FoodItemExtension on FoodItem {
  FoodItem copyWith({
    String? id,
    String? name,
    int? calories,
    double? protein,
    double? carbs,
    double? fats,
    String? servingSize,
    String? category,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
      servingSize: servingSize ?? this.servingSize,
      category: category ?? this.category,
    );
  }
}
