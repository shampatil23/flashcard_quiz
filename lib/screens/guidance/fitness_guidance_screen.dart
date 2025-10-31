import 'package:flutter/material.dart';

class FitnessGuidanceScreen extends StatelessWidget {
  const FitnessGuidanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Guidance'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildGuidanceCard(
            context,
            'Workout Tips',
            Icons.fitness_center,
            Colors.blue,
            [
              'Warm up for 5-10 minutes before exercising',
              'Stay hydrated throughout your workout',
              'Focus on proper form over heavy weights',
              'Rest for 48 hours between strength training sessions',
              'Cool down and stretch after exercise',
              'Listen to your body and avoid overtraining',
            ],
          ),
          const SizedBox(height: 16),
          _buildGuidanceCard(
            context,
            'Nutrition Guidelines',
            Icons.restaurant_menu,
            Colors.green,
            [
              'Eat a balanced diet with all macronutrients',
              'Consume protein within 30 minutes post-workout',
              'Stay hydrated - drink 8-10 glasses of water daily',
              'Eat whole foods and minimize processed foods',
              'Plan your meals and track your calories',
              'Don\'t skip breakfast - it kickstarts metabolism',
            ],
          ),
          const SizedBox(height: 16),
          _buildGuidanceCard(
            context,
            'Weight Loss Tips',
            Icons.trending_down,
            Colors.orange,
            [
              'Create a calorie deficit of 500-750 calories/day',
              'Combine cardio and strength training',
              'Aim to lose 0.5-1 kg per week for sustainable results',
              'Track your food intake accurately',
              'Get 7-9 hours of quality sleep',
              'Manage stress levels - cortisol affects weight',
            ],
          ),
          const SizedBox(height: 16),
          _buildGuidanceCard(
            context,
            'Muscle Building',
            Icons.fitness_center,
            Colors.red,
            [
              'Eat in a slight calorie surplus (200-300 calories)',
              'Consume 1.6-2.2g of protein per kg body weight',
              'Progressive overload - gradually increase weights',
              'Focus on compound exercises (squats, deadlifts)',
              'Get adequate rest and recovery',
              'Be patient - muscle building takes time',
            ],
          ),
          const SizedBox(height: 16),
          _buildGuidanceCard(
            context,
            'Cardio Guidelines',
            Icons.directions_run,
            Colors.purple,
            [
              'Aim for 150 minutes of moderate cardio per week',
              'Mix steady-state and HIIT workouts',
              'Start slow and gradually increase intensity',
              'Use proper running/walking form',
              'Wear appropriate footwear',
              'Track your heart rate for optimal zones',
            ],
          ),
          const SizedBox(height: 16),
          _buildGuidanceCard(
            context,
            'Recovery & Rest',
            Icons.hotel,
            Colors.indigo,
            [
              'Sleep 7-9 hours per night for optimal recovery',
              'Take at least 1-2 rest days per week',
              'Use foam rolling and stretching',
              'Consider active recovery (light walking, yoga)',
              'Stay hydrated to aid muscle recovery',
              'Listen to your body - rest when needed',
            ],
          ),
          const SizedBox(height: 16),
          _buildWorkoutPlanCard(context),
          const SizedBox(height: 16),
          _buildBMICalculatorCard(context),
        ],
      ),
    );
  }

  Widget _buildGuidanceCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    List<String> tips,
  ) {
    return Card(
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: tips.map((tip) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle, color: color, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          tip,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutPlanCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Text(
                  'Sample Weekly Workout Plan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildWorkoutDay('Monday', 'Upper Body Strength', '45 min'),
            _buildWorkoutDay('Tuesday', 'Cardio (Running/Cycling)', '30 min'),
            _buildWorkoutDay('Wednesday', 'Lower Body Strength', '45 min'),
            _buildWorkoutDay('Thursday', 'Active Recovery (Yoga)', '30 min'),
            _buildWorkoutDay('Friday', 'Full Body Workout', '45 min'),
            _buildWorkoutDay('Saturday', 'HIIT Training', '30 min'),
            _buildWorkoutDay('Sunday', 'Rest Day', ''),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutDay(String day, String workout, String duration) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              day,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(workout)),
          if (duration.isNotEmpty)
            Text(
              duration,
              style: const TextStyle(color: Colors.grey),
            ),
        ],
      ),
    );
  }

  Widget _buildBMICalculatorCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calculate, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Text(
                  'BMI Reference',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildBMIRange('Underweight', '< 18.5', Colors.blue),
            _buildBMIRange('Normal weight', '18.5 - 24.9', Colors.green),
            _buildBMIRange('Overweight', '25 - 29.9', Colors.orange),
            _buildBMIRange('Obese', '≥ 30', Colors.red),
            const SizedBox(height: 12),
            const Text(
              'BMI = weight (kg) / height² (m²)',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBMIRange(String category, String range, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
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
          Expanded(child: Text(category)),
          Text(
            range,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
