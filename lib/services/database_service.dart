import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import '../models/user_profile.dart';
import '../models/daily_activity.dart';
import '../models/workout.dart';
import '../models/weekly_summary.dart';
import '../models/food_item.dart';

class DatabaseService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  // User Profile Methods
  Future<void> createUserProfile(UserProfile profile) async {
    try {
      await _database.ref('Users/${profile.uid}/profile').set(profile.toJson());
    } catch (e) {
      throw 'Failed to create profile: ${e.toString()}';
    }
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    try {
      final snapshot = await _database.ref('Users/$uid/profile').get();
      if (snapshot.exists) {
        return UserProfile.fromJson(snapshot.value as Map, uid);
      }
      return null;
    } catch (e) {
      throw 'Failed to get profile: ${e.toString()}';
    }
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    try {
      await _database.ref('Users/${profile.uid}/profile').update(profile.toJson());
    } catch (e) {
      throw 'Failed to update profile: ${e.toString()}';
    }
  }

  Stream<UserProfile?> streamUserProfile(String uid) {
    return _database.ref('Users/$uid/profile').onValue.map((event) {
      if (event.snapshot.exists) {
        return UserProfile.fromJson(event.snapshot.value as Map, uid);
      }
      return null;
    });
  }

  // Daily Activity Methods
  Future<void> saveDailyActivity(String uid, DailyActivity activity) async {
    try {
      await _database
          .ref('Users/$uid/activities/${activity.date}')
          .set(activity.toJson());
    } catch (e) {
      throw 'Failed to save activity: ${e.toString()}';
    }
  }

  Future<DailyActivity?> getDailyActivity(String uid, String date) async {
    try {
      final snapshot = await _database.ref('Users/$uid/activities/$date').get();
      if (snapshot.exists) {
        return DailyActivity.fromJson(snapshot.value as Map, date);
      }
      return null;
    } catch (e) {
      throw 'Failed to get activity: ${e.toString()}';
    }
  }

  Stream<DailyActivity?> streamDailyActivity(String uid, String date) {
    return _database.ref('Users/$uid/activities/$date').onValue.map((event) {
      if (event.snapshot.exists) {
        return DailyActivity.fromJson(event.snapshot.value as Map, date);
      }
      return null;
    });
  }

  // Add workout to daily activity
  Future<void> addWorkout(String uid, String date, Workout workout) async {
    try {
      // Get current activity
      final activity = await getDailyActivity(uid, date);
      
      List<Workout> workouts = activity?.workouts ?? [];
      workouts.add(workout);
      
      int totalCalories = workouts.fold(0, (sum, w) => sum + w.calories);
      int activeMinutes = workouts.fold(0, (sum, w) => sum + w.duration);
      
      final updatedActivity = DailyActivity(
        date: date,
        steps: activity?.steps ?? 0,
        workouts: workouts,
        totalCalories: totalCalories,
        activeMinutes: activeMinutes,
      );
      
      await saveDailyActivity(uid, updatedActivity);
    } catch (e) {
      throw 'Failed to add workout: ${e.toString()}';
    }
  }

  // Delete workout
  Future<void> deleteWorkout(String uid, String date, String workoutId) async {
    try {
      final activity = await getDailyActivity(uid, date);
      if (activity == null) return;
      
      final workouts = activity.workouts.where((w) => w.id != workoutId).toList();
      
      int totalCalories = workouts.fold(0, (sum, w) => sum + w.calories);
      int activeMinutes = workouts.fold(0, (sum, w) => sum + w.duration);
      
      final updatedActivity = activity.copyWith(
        workouts: workouts,
        totalCalories: totalCalories,
        activeMinutes: activeMinutes,
      );
      
      await saveDailyActivity(uid, updatedActivity);
    } catch (e) {
      throw 'Failed to delete workout: ${e.toString()}';
    }
  }

  // Get activities for date range
  Future<List<DailyActivity>> getActivitiesInRange(
    String uid,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      List<DailyActivity> activities = [];
      
      for (DateTime date = startDate;
          date.isBefore(endDate) || date.isAtSameMomentAs(endDate);
          date = date.add(const Duration(days: 1))) {
        String dateStr = DateFormat('yyyy-MM-dd').format(date);
        final activity = await getDailyActivity(uid, dateStr);
        if (activity != null) {
          activities.add(activity);
        }
      }
      
      return activities;
    } catch (e) {
      throw 'Failed to get activities: ${e.toString()}';
    }
  }

  // Weekly Summary Methods
  Future<void> saveWeeklySummary(String uid, WeeklySummary summary) async {
    try {
      await _database
          .ref('Users/$uid/weeklySummary/${summary.weekStart}')
          .set(summary.toJson());
    } catch (e) {
      throw 'Failed to save weekly summary: ${e.toString()}';
    }
  }

  Future<WeeklySummary?> getWeeklySummary(String uid, String weekStart) async {
    try {
      final snapshot =
          await _database.ref('Users/$uid/weeklySummary/$weekStart').get();
      if (snapshot.exists) {
        return WeeklySummary.fromJson(snapshot.value as Map, weekStart);
      }
      return null;
    } catch (e) {
      throw 'Failed to get weekly summary: ${e.toString()}';
    }
  }

  // Calculate and save weekly summary
  Future<void> calculateWeeklySummary(String uid, DateTime weekStart) async {
    try {
      final weekEnd = weekStart.add(const Duration(days: 6));
      final activities = await getActivitiesInRange(uid, weekStart, weekEnd);
      
      int totalSteps = 0;
      int totalCalories = 0;
      int totalWorkouts = 0;
      int totalActiveMinutes = 0;
      
      for (var activity in activities) {
        totalSteps += activity.steps;
        totalCalories += activity.totalCalories;
        totalWorkouts += activity.workouts.length;
        totalActiveMinutes += activity.activeMinutes;
      }
      
      final summary = WeeklySummary(
        weekStart: DateFormat('yyyy-MM-dd').format(weekStart),
        totalSteps: totalSteps,
        totalCalories: totalCalories,
        totalWorkouts: totalWorkouts,
        totalActiveMinutes: totalActiveMinutes,
      );
      
      await saveWeeklySummary(uid, summary);
    } catch (e) {
      throw 'Failed to calculate weekly summary: ${e.toString()}';
    }
  }

  // Meal Methods
  Future<void> addMeal(String uid, MealEntry meal) async {
    try {
      await _database
          .ref('Users/$uid/meals/${meal.date}/${meal.id}')
          .set(meal.toMap());
    } catch (e) {
      throw 'Failed to add meal: ${e.toString()}';
    }
  }

  Future<List<MealEntry>> getMeals(String uid, String date) async {
    try {
      final snapshot = await _database.ref('Users/$uid/meals/$date').get();
      if (snapshot.exists) {
        final mealsMap = snapshot.value as Map;
        return mealsMap.entries
            .map((e) => MealEntry.fromMap(Map<String, dynamic>.from(e.value as Map)))
            .toList();
      }
      return [];
    } catch (e) {
      throw 'Failed to get meals: ${e.toString()}';
    }
  }

  Stream<List<MealEntry>> streamMeals(String uid, String date) {
    return _database.ref('Users/$uid/meals/$date').onValue.map((event) {
      if (event.snapshot.exists) {
        final mealsMap = event.snapshot.value as Map;
        return mealsMap.entries
            .map((e) => MealEntry.fromMap(Map<String, dynamic>.from(e.value as Map)))
            .toList();
      }
      return [];
    });
  }

  Future<void> deleteMeal(String uid, String date, String mealId) async {
    try {
      await _database.ref('Users/$uid/meals/$date/$mealId').remove();
    } catch (e) {
      throw 'Failed to delete meal: ${e.toString()}';
    }
  }
}
