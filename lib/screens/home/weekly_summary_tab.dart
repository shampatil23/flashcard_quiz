import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/daily_activity.dart';

class WeeklySummaryTab extends StatefulWidget {
  const WeeklySummaryTab({super.key});

  @override
  State<WeeklySummaryTab> createState() => _WeeklySummaryTabState();
}

class _WeeklySummaryTabState extends State<WeeklySummaryTab> {
  final _authService = AuthService();
  final _databaseService = DatabaseService();
  DateTime _selectedWeekStart = _getWeekStart(DateTime.now());

  static DateTime _getWeekStart(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  void _previousWeek() {
    setState(() {
      _selectedWeekStart = _selectedWeekStart.subtract(const Duration(days: 7));
    });
  }

  void _nextWeek() {
    setState(() {
      _selectedWeekStart = _selectedWeekStart.add(const Duration(days: 7));
    });
  }

  @override
  Widget build(BuildContext context) {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return const Center(child: Text('Not logged in'));

    final weekEnd = _selectedWeekStart.add(const Duration(days: 6));
    final isCurrentWeek = _getWeekStart(DateTime.now()).isAtSameMomentAs(_selectedWeekStart);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Summary'),
      ),
      body: Column(
        children: [
          // Week selector
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _previousWeek,
                ),
                Text(
                  '${DateFormat('MMM d').format(_selectedWeekStart)} - ${DateFormat('MMM d, yyyy').format(weekEnd)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.chevron_right,
                    color: isCurrentWeek ? Colors.grey : null,
                  ),
                  onPressed: isCurrentWeek ? null : _nextWeek,
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: FutureBuilder<List<DailyActivity>>(
              future: _databaseService.getActivitiesInRange(
                uid,
                _selectedWeekStart,
                weekEnd,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final activities = snapshot.data ?? [];
                
                // Calculate totals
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

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary Cards
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 1.3,
                        children: [
                          _buildSummaryCard(
                            context,
                            'Total Steps',
                            totalSteps.toString(),
                            Icons.directions_walk,
                            Colors.purple,
                          ),
                          _buildSummaryCard(
                            context,
                            'Total Calories',
                            totalCalories.toString(),
                            Icons.local_fire_department,
                            Colors.orange,
                          ),
                          _buildSummaryCard(
                            context,
                            'Workouts',
                            totalWorkouts.toString(),
                            Icons.fitness_center,
                            Colors.blue,
                          ),
                          _buildSummaryCard(
                            context,
                            'Active Minutes',
                            totalActiveMinutes.toString(),
                            Icons.timer,
                            Colors.green,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Steps Chart
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily Steps',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 200,
                                child: _buildStepsChart(activities),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Calories Chart
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily Calories',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 200,
                                child: _buildCaloriesChart(activities),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 32),
            const Spacer(),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepsChart(List<DailyActivity> activities) {
    final weekDays = List.generate(7, (i) => _selectedWeekStart.add(Duration(days: i)));
    final Map<String, int> activityMap = {
      for (var activity in activities) activity.date: activity.steps
    };

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: activities.isEmpty ? 100 : activities.map((a) => a.steps).reduce((a, b) => a > b ? a : b).toDouble() * 1.2,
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
                      DateFormat('E').format(weekDays[value.toInt()]),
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
          final date = DateFormat('yyyy-MM-dd').format(weekDays[i]);
          final steps = activityMap[date] ?? 0;
          
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: steps.toDouble(),
                color: Colors.purple,
                width: 16,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildCaloriesChart(List<DailyActivity> activities) {
    final weekDays = List.generate(7, (i) => _selectedWeekStart.add(Duration(days: i)));
    final Map<String, int> activityMap = {
      for (var activity in activities) activity.date: activity.totalCalories
    };

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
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
                      DateFormat('E').format(weekDays[value.toInt()]),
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
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(7, (i) {
              final date = DateFormat('yyyy-MM-dd').format(weekDays[i]);
              final calories = activityMap[date] ?? 0;
              return FlSpot(i.toDouble(), calories.toDouble());
            }),
            isCurved: true,
            color: Colors.orange,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.orange.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }
}
