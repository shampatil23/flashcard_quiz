import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/user_profile.dart';
import '../auth/login_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final _authService = AuthService();
  final _databaseService = DatabaseService();

  Future<void> _editProfile(UserProfile profile) async {
    final result = await showDialog<UserProfile>(
      context: context,
      builder: (context) => _EditProfileDialog(profile: profile),
    );

    if (result != null) {
      try {
        await _databaseService.updateUserProfile(result);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update profile: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _authService.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return const Center(child: Text('Not logged in'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: StreamBuilder<UserProfile?>(
        stream: _databaseService.streamUserProfile(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('Profile not found'));
          }

          final profile = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile header
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  profile.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _authService.currentUser?.email ?? '',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 24),

                // Profile info card
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.cake),
                        title: const Text('Age'),
                        trailing: Text('${profile.age} years'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.monitor_weight),
                        title: const Text('Weight'),
                        trailing: Text('${profile.weight} kg'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Goals card
                Card(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Text(
                              'Daily Goals',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.directions_walk),
                        title: const Text('Steps Goal'),
                        trailing: Text('${profile.dailyStepsGoal} steps'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.local_fire_department),
                        title: const Text('Calories Goal'),
                        trailing: Text('${profile.dailyCaloriesGoal} kcal'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Edit profile button
                ElevatedButton.icon(
                  onPressed: () => _editProfile(profile),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Profile'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
                const SizedBox(height: 8),

                // Sign out button
                OutlinedButton.icon(
                  onPressed: _signOut,
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign Out'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
                const SizedBox(height: 24),

                // App info
                Text(
                  'FitTrack v1.0.0',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final UserProfile profile;

  const _EditProfileDialog({required this.profile});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _weightController;
  late final TextEditingController _stepsGoalController;
  late final TextEditingController _caloriesGoalController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _ageController = TextEditingController(text: widget.profile.age.toString());
    _weightController = TextEditingController(text: widget.profile.weight.toString());
    _stepsGoalController = TextEditingController(text: widget.profile.dailyStepsGoal.toString());
    _caloriesGoalController = TextEditingController(text: widget.profile.dailyCaloriesGoal.toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _stepsGoalController.dispose();
    _caloriesGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(labelText: 'Age'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  final age = int.tryParse(value ?? '');
                  return age == null || age < 1 ? 'Invalid age' : null;
                },
              ),
              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  final weight = double.tryParse(value ?? '');
                  return weight == null || weight < 1 ? 'Invalid weight' : null;
                },
              ),
              TextFormField(
                controller: _stepsGoalController,
                decoration: const InputDecoration(labelText: 'Daily Steps Goal'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  final steps = int.tryParse(value ?? '');
                  return steps == null || steps < 1 ? 'Invalid goal' : null;
                },
              ),
              TextFormField(
                controller: _caloriesGoalController,
                decoration: const InputDecoration(labelText: 'Daily Calories Goal'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  final calories = int.tryParse(value ?? '');
                  return calories == null || calories < 1 ? 'Invalid goal' : null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final updatedProfile = widget.profile.copyWith(
                name: _nameController.text,
                age: int.parse(_ageController.text),
                weight: double.parse(_weightController.text),
                dailyStepsGoal: int.parse(_stepsGoalController.text),
                dailyCaloriesGoal: int.parse(_caloriesGoalController.text),
              );
              Navigator.of(context).pop(updatedProfile);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
