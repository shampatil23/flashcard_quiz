import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/user_profile.dart';
import '../../models/daily_activity.dart';
import '../activity/add_activity_screen.dart';
import '../workout/workout_timer_screen.dart';
import '../diet/diet_tab.dart';
import '../guidance/fitness_guidance_screen.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/progress_ring.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  final _authService = AuthService();
  final _databaseService = DatabaseService();
  String _todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return const Center(child: Text('Not logged in'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Implement notifications
            },
          ),
        ],
      ),
      body: StreamBuilder<UserProfile?>(
        stream: _databaseService.streamUserProfile(uid),
        builder: (context, profileSnapshot) {
          if (!profileSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final profile = profileSnapshot.data!;

          return StreamBuilder<DailyActivity?>(
            stream: _databaseService.streamDailyActivity(uid, _todayDate),
            builder: (context, activitySnapshot) {
              final activity = activitySnapshot.data;
              final steps = activity?.steps ?? 0;
              final calories = activity?.totalCalories ?? 0;
              final workouts = activity?.workouts.length ?? 0;
              final activeMinutes = activity?.activeMinutes ?? 0;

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
                      // Greeting
                      Text(
                        'Hello, ${profile.name}! 👋',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        DateFormat('EEEE, MMMM d').format(DateTime.now()),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Progress Ring
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOutCubic,
                        tween: Tween(begin: 0.0, end: 1.0),
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: Opacity(
                              opacity: value,
                              child: child,
                            ),
                          );
                        },
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Text(
                                  'Today\'s Progress',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                ProgressRing(
                                  current: steps,
                                  goal: profile.dailyStepsGoal,
                                  label: 'Steps',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Stats Grid
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 1.5,
                        children: [
                          StatCard(
                            icon: Icons.local_fire_department,
                            title: 'Calories',
                            value: calories.toString(),
                            unit: 'kcal',
                            color: Colors.orange,
                            progress: calories / profile.dailyCaloriesGoal,
                          ),
                          StatCard(
                            icon: Icons.fitness_center,
                            title: 'Workouts',
                            value: workouts.toString(),
                            unit: 'sessions',
                            color: Colors.blue,
                          ),
                          StatCard(
                            icon: Icons.timer,
                            title: 'Active Time',
                            value: activeMinutes.toString(),
                            unit: 'min',
                            color: Colors.green,
                          ),
                          StatCard(
                            icon: Icons.directions_walk,
                            title: 'Steps',
                            value: steps.toString(),
                            unit: 'steps',
                            color: Colors.purple,
                            progress: steps / profile.dailyStepsGoal,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 7-Day Chart
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '7-Day Activity',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              FutureBuilder<List<DailyActivity>>(
                                future: _databaseService.getActivitiesInRange(
                                  uid,
                                  DateTime.now().subtract(const Duration(days: 6)),
                                  DateTime.now(),
                                ),
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) {
                                    return const SizedBox(
                                      height: 200,
                                      child: Center(child: CircularProgressIndicator()),
                                    );
                                  }

                                  return SizedBox(
                                    height: 200,
                                    child: _buildWeeklyChart(snapshot.data!),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Quick Actions
                      Text(
                        'Quick Actions',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildAnimatedActionCard(
                              context,
                              icon: Icons.timer,
                              label: 'Start Workout',
                              delay: 0,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const WorkoutTimerScreen()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildAnimatedActionCard(
                              context,
                              icon: Icons.restaurant_menu,
                              label: 'Track Diet',
                              delay: 100,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const DietTab()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildAnimatedActionCard(
                              context,
                              icon: Icons.lightbulb_outline,
                              label: 'Guidance',
                              delay: 200,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const FitnessGuidanceScreen()),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Recent Workouts
                      if (activity != null && activity.workouts.isNotEmpty) ...[
                        Text(
                          'Today\'s Workouts',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...activity.workouts.map((workout) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                              child: Icon(
                                _getWorkoutIcon(workout.type),
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            title: Text(workout.type),
                            subtitle: Text('${workout.duration} min • ${workout.calories} kcal'),
                            trailing: Text(
                              DateFormat('HH:mm').format(workout.timestamp),
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ),
                        )),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddActivityScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Activity'),
      ),
    );
  }

  Widget _buildWeeklyChart(List<DailyActivity> activities) {
    final now = DateTime.now();
    final last7Days = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
    
    final Map<String, int> activityMap = {
      for (var activity in activities) activity.date: activity.totalCalories
    };

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: activities.isEmpty ? 100 : activities.map((a) => a.totalCalories).reduce((a, b) => a > b ? a : b).toDouble() * 1.2,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < 7) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      DateFormat('E').format(last7Days[value.toInt()]),
                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(7, (i) {
          final date = DateFormat('yyyy-MM-dd').format(last7Days[i]);
          final calories = activityMap[date] ?? 0;
          
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: calories.toDouble(),
                color: Theme.of(context).colorScheme.primary,
                width: 16,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ],
          );
        }),
      ),
    );
  }

  IconData _getWorkoutIcon(String type) {
    switch (type.toLowerCase()) {
      case 'running':
        return Icons.directions_run;
      case 'cycling':
        return Icons.directions_bike;
      case 'yoga':
        return Icons.self_improvement;
      case 'walking':
        return Icons.directions_walk;
      case 'swimming':
        return Icons.pool;
      case 'gym':
        return Icons.fitness_center;
      default:
        return Icons.sports;
    }
  }

  Widget _buildAnimatedActionCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int delay,
    required VoidCallback onTap,
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600 + delay),
      curve: Curves.easeOutBack,
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Card(
        elevation: 2,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                  Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.1),
                ],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 28,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
