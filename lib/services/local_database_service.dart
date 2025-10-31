import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/daily_activity.dart';
import '../models/workout.dart';

class LocalDatabaseService {
  static Database? _database;
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'fitness_tracker.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE activities (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            uid TEXT NOT NULL,
            date TEXT NOT NULL,
            steps INTEGER,
            totalCalories INTEGER,
            activeMinutes INTEGER,
            synced INTEGER DEFAULT 0,
            UNIQUE(uid, date)
          )
        ''');
        
        await db.execute('''
          CREATE TABLE workouts (
            id TEXT PRIMARY KEY,
            uid TEXT NOT NULL,
            date TEXT NOT NULL,
            type TEXT,
            duration INTEGER,
            calories INTEGER,
            notes TEXT,
            timestamp TEXT,
            synced INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  // Save activity locally
  Future<void> saveActivityLocally(String uid, DailyActivity activity) async {
    final db = await database;
    
    await db.insert(
      'activities',
      {
        'uid': uid,
        'date': activity.date,
        'steps': activity.steps,
        'totalCalories': activity.totalCalories,
        'activeMinutes': activity.activeMinutes,
        'synced': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    
    // Save workouts
    for (var workout in activity.workouts) {
      await db.insert(
        'workouts',
        {
          'id': workout.id,
          'uid': uid,
          'date': activity.date,
          'type': workout.type,
          'duration': workout.duration,
          'calories': workout.calories,
          'notes': workout.notes,
          'timestamp': workout.timestamp.toIso8601String(),
          'synced': 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // Get activity from local database
  Future<DailyActivity?> getActivityLocally(String uid, String date) async {
    final db = await database;
    
    final activityMaps = await db.query(
      'activities',
      where: 'uid = ? AND date = ?',
      whereArgs: [uid, date],
    );
    
    if (activityMaps.isEmpty) return null;
    
    final workoutMaps = await db.query(
      'workouts',
      where: 'uid = ? AND date = ?',
      whereArgs: [uid, date],
    );
    
    List<Workout> workouts = workoutMaps.map((map) {
      return Workout(
        id: map['id'] as String,
        type: map['type'] as String,
        duration: map['duration'] as int,
        calories: map['calories'] as int,
        notes: map['notes'] as String?,
        timestamp: DateTime.parse(map['timestamp'] as String),
      );
    }).toList();
    
    return DailyActivity(
      date: date,
      steps: activityMaps[0]['steps'] as int,
      workouts: workouts,
      totalCalories: activityMaps[0]['totalCalories'] as int,
      activeMinutes: activityMaps[0]['activeMinutes'] as int,
    );
  }

  // Get unsynced activities
  Future<List<Map<String, dynamic>>> getUnsyncedActivities(String uid) async {
    final db = await database;
    return await db.query(
      'activities',
      where: 'uid = ? AND synced = 0',
      whereArgs: [uid],
    );
  }

  // Mark activity as synced
  Future<void> markActivitySynced(String uid, String date) async {
    final db = await database;
    await db.update(
      'activities',
      {'synced': 1},
      where: 'uid = ? AND date = ?',
      whereArgs: [uid, date],
    );
    
    await db.update(
      'workouts',
      {'synced': 1},
      where: 'uid = ? AND date = ?',
      whereArgs: [uid, date],
    );
  }

  // Clear all local data
  Future<void> clearLocalData() async {
    final db = await database;
    await db.delete('activities');
    await db.delete('workouts');
  }
}
