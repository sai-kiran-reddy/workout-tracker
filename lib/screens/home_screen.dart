import 'package:flutter/material.dart';
import 'log_workout_screen.dart';
import 'history_screen.dart';
import 'progress_screen.dart';
import 'templates_screen.dart';
import 'pin_entry_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Ask the user to confirm logout
  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out?'),
        content: const Text(
          'Are you sure you want to log out? You will need to re-enter your PIN to access the app again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // Navigate to PIN Entry screen without clearing stored PIN
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const PinEntryScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar remains unchanged
      appBar: AppBar(
        title: Text(
          'Workout Tracker',
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      // Wrap body in Stack to add background image
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image at the bottom
          Image.asset(
            'assets/images/home.png', // Make sure to add this image in your assets folder and pubspec.yaml
            fit: BoxFit.cover,
          ),
          // Main content scrollable list on top
          ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _buildCard(
                context,
                Icons.add_circle,
                "Log Workout",
                "Add a new workout entry",
                const LogWorkoutScreen(),
              ),
              _buildCard(
                context,
                Icons.history,
                "History",
                "See your past workouts",
                const HistoryScreen(),
              ),
              _buildCard(
                context,
                Icons.show_chart,
                "Progress Charts",
                "Visualize your improvement",
                const ProgressScreen(),
              ),
              _buildCard(
                context,
                Icons.fitness_center,
                "Workout Templates",
                "Create or select preset workouts",
                const TemplatesScreen(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Widget screen,
  ) {
    return Card(
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        leading:
            Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: Theme.of(context).textTheme.titleLarge),
        subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        ),
      ),
    );
  }
}
