import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/user_profile.dart';
import '../../models/food_item.dart';
import 'add_meal_screen.dart';

class DietTab extends StatefulWidget {
  const DietTab({super.key});

  @override
  State<DietTab> createState() => _DietTabState();
}

class _DietTabState extends State<DietTab> {
  final _authService = AuthService();
  final _databaseService = DatabaseService();
  String _todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return const Center(child: Text('Not logged in'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diet & Nutrition'),
      ),
      body: StreamBuilder<UserProfile?>(
        stream: _databaseService.streamUserProfile(uid),
        builder: (context, profileSnapshot) {
          if (!profileSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final profile = profileSnapshot.data!;

          return StreamBuilder<List<MealEntry>>(
            stream: _databaseService.streamMeals(uid, _todayDate),
            builder: (context, mealsSnapshot) {
              final meals = mealsSnapshot.data ?? [];
              final totalCalories = meals.fold<int>(
                0,
                (sum, meal) => sum + meal.totalCalories,
              );
              final totalProtein = meals.fold<double>(
                0,
                (sum, meal) => sum + meal.totalProtein,
              );
              final totalCarbs = meals.fold<double>(
                0,
                (sum, meal) => sum + meal.totalCarbs,
              );
              final totalFats = meals.fold<double>(
                0,
                (sum, meal) => sum + meal.totalFats,
              );

              final caloriesRemaining = profile.dailyCaloriesGoal - totalCalories;

              return RefreshIndicator(
                onRefresh: () async {
                  setState(() {
                    _todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
                  });
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Calories Summary Card
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOutCubic,
                        tween: Tween(begin: 0.0, end: 1.0),
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: 0.8 + (0.2 * value),
                            child: Opacity(
                              opacity: value,
                              child: child,
                            ),
                          );
                        },
                        child: Card(
                          elevation: 4,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.orange.withValues(alpha: 0.1),
                                  Colors.orange.withValues(alpha: 0.05),
                                ],
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.local_fire_department, color: Colors.orange, size: 28),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Calories Today',
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      _buildCaloriesStat(
                                        context,
                                        'Consumed',
                                        totalCalories.toString(),
                                        Colors.orange,
                                      ),
                                      Container(
                                        width: 1,
                                        height: 50,
                                        color: Colors.grey.shade300,
                                      ),
                                      _buildCaloriesStat(
                                        context,
                                        'Remaining',
                                        caloriesRemaining.toString(),
                                        caloriesRemaining >= 0 ? Colors.green : Colors.red,
                                      ),
                                      Container(
                                        width: 1,
                                        height: 50,
                                        color: Colors.grey.shade300,
                                      ),
                                      _buildCaloriesStat(
                                        context,
                                        'Goal',
                                        profile.dailyCaloriesGoal.toString(),
                                        Colors.blue,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  TweenAnimationBuilder<double>(
                                    duration: const Duration(milliseconds: 1200),
                                    curve: Curves.easeInOut,
                                    tween: Tween(
                                      begin: 0.0,
                                      end: (totalCalories / profile.dailyCaloriesGoal).clamp(0.0, 1.0),
                                    ),
                                    builder: (context, value, child) {
                                      return LinearProgressIndicator(
                                        value: value,
                                        minHeight: 10,
                                        borderRadius: BorderRadius.circular(5),
                                        backgroundColor: Colors.grey.shade200,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Macros Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Macronutrients',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildMacroStat(
                                    context,
                                    'Protein',
                                    '${totalProtein.toStringAsFixed(1)}g',
                                    Colors.red,
                                  ),
                                  _buildMacroStat(
                                    context,
                                    'Carbs',
                                    '${totalCarbs.toStringAsFixed(1)}g',
                                    Colors.blue,
                                  ),
                                  _buildMacroStat(
                                    context,
                                    'Fats',
                                    '${totalFats.toStringAsFixed(1)}g',
                                    Colors.amber,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Meals by Category
                      ...['breakfast', 'lunch', 'dinner', 'snack'].map((category) {
                        final categoryMeals = meals.where((m) => m.foodItem.category == category).toList();
                        final categoryCalories = categoryMeals.fold<int>(0, (sum, m) => sum + m.totalCalories);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  category.toUpperCase(),
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                Text(
                                  '$categoryCalories kcal',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (categoryMeals.isEmpty)
                              Card(
                                child: ListTile(
                                  leading: Icon(Icons.add_circle_outline, color: Colors.grey.shade400),
                                  title: Text(
                                    'No $category logged yet',
                                    style: TextStyle(color: Colors.grey.shade600),
                                  ),
                                  onTap: () => _navigateToAddMeal(category),
                                ),
                              )
                            else
                              ...categoryMeals.map((meal) => Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: _getCategoryColor(category).withValues(alpha: 0.2),
                                    child: Icon(
                                      _getCategoryIcon(category),
                                      color: _getCategoryColor(category),
                                    ),
                                  ),
                                  title: Text(meal.foodItem.name),
                                  subtitle: Text(
                                    '${meal.servings}x ${meal.foodItem.servingSize} • P: ${meal.totalProtein.toStringAsFixed(1)}g C: ${meal.totalCarbs.toStringAsFixed(1)}g F: ${meal.totalFats.toStringAsFixed(1)}g',
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${meal.totalCalories}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                      const Text(
                                        'kcal',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                  onLongPress: () => _deleteMeal(uid, meal.id),
                                ),
                              )),
                            const SizedBox(height: 16),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 1500),
        curve: Curves.easeInOut,
        tween: Tween(begin: 1.0, end: 1.1),
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: child,
          );
        },
        onEnd: () {
          // This creates a continuous pulsing effect
          setState(() {});
        },
        child: FloatingActionButton.extended(
          onPressed: () => _navigateToAddMeal('breakfast'),
          icon: const Icon(Icons.add),
          label: const Text('Add Meal'),
          elevation: 6,
        ),
      ),
    );
  }

  Widget _buildCaloriesStat(BuildContext context, String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildMacroStat(BuildContext context, String label, String value, Color color) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.2),
          ),
          child: Center(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'breakfast':
        return Icons.free_breakfast;
      case 'lunch':
        return Icons.lunch_dining;
      case 'dinner':
        return Icons.dinner_dining;
      case 'snack':
        return Icons.cookie;
      default:
        return Icons.restaurant;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'breakfast':
        return Colors.orange;
      case 'lunch':
        return Colors.green;
      case 'dinner':
        return Colors.blue;
      case 'snack':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  void _navigateToAddMeal(String category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddMealScreen(category: category),
      ),
    );
  }

  Future<void> _deleteMeal(String uid, String mealId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Meal'),
        content: const Text('Are you sure you want to delete this meal entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _databaseService.deleteMeal(uid, _todayDate, mealId);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Meal deleted')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
