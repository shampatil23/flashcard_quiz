import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/workout.dart';
import 'package:intl/intl.dart';

class WorkoutTimerScreen extends StatefulWidget {
  const WorkoutTimerScreen({super.key});

  @override
  State<WorkoutTimerScreen> createState() => _WorkoutTimerScreenState();
}

class _WorkoutTimerScreenState extends State<WorkoutTimerScreen> {
  final _authService = AuthService();
  final _databaseService = DatabaseService();
  
  Timer? _timer;
  int _seconds = 0;
  bool _isRunning = false;
  String _selectedWorkoutType = 'Running';
  
  final List<String> _workoutTypes = [
    'Running',
    'Cycling',
    'Walking',
    'Gym',
    'Yoga',
    'Swimming',
    'Other',
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _seconds++);
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _seconds = 0;
      _isRunning = false;
    });
  }

  Future<void> _saveWorkout() async {
    if (_seconds < 60) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout must be at least 1 minute')),
      );
      return;
    }

    final uid = _authService.currentUser?.uid;
    if (uid == null) return;

    _pauseTimer();

    final minutes = _seconds ~/ 60;
    final estimatedCalories = _calculateCalories(minutes);

    final workout = Workout(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: _selectedWorkoutType,
      duration: minutes,
      calories: estimatedCalories,
      timestamp: DateTime.now(),
    );

    try {
      final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
      await _databaseService.addWorkout(uid, date, workout);

      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout saved successfully!')),
      );
      
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving workout: $e')),
      );
    }
  }

  int _calculateCalories(int minutes) {
    // Rough estimates per minute based on workout type
    final caloriesPerMinute = {
      'Running': 10,
      'Cycling': 8,
      'Walking': 5,
      'Gym': 7,
      'Yoga': 3,
      'Swimming': 9,
      'Other': 6,
    };
    
    return minutes * (caloriesPerMinute[_selectedWorkoutType] ?? 6);
  }

  String _formatTime(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Timer'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Workout Type Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Workout Type',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedWorkoutType,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      items: _workoutTypes.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: _isRunning ? null : (value) {
                        if (value != null) {
                          setState(() => _selectedWorkoutType = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Timer Display
            Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primaryContainer,
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  _formatTime(_seconds),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 56,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatItem(
                  'Duration',
                  '${_seconds ~/ 60} min',
                  Icons.timer_outlined,
                ),
                _buildStatItem(
                  'Est. Calories',
                  '${_calculateCalories(_seconds ~/ 60)} kcal',
                  Icons.local_fire_department,
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Control Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_isRunning) ...[
                  FloatingActionButton.extended(
                    onPressed: _seconds == 0 ? _startTimer : _resetTimer,
                    icon: Icon(_seconds == 0 ? Icons.play_arrow : Icons.refresh),
                    label: Text(_seconds == 0 ? 'Start' : 'Reset'),
                    heroTag: 'start_reset',
                  ),
                  if (_seconds > 0) ...[
                    const SizedBox(width: 16),
                    FloatingActionButton.extended(
                      onPressed: _saveWorkout,
                      icon: const Icon(Icons.save),
                      label: const Text('Save'),
                      backgroundColor: Colors.green,
                      heroTag: 'save',
                    ),
                  ],
                ] else ...[
                  FloatingActionButton.extended(
                    onPressed: _pauseTimer,
                    icon: const Icon(Icons.pause),
                    label: const Text('Pause'),
                    backgroundColor: Colors.orange,
                    heroTag: 'pause',
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
