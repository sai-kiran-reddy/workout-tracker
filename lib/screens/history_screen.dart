import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/storage_service.dart';
import '../models/workout.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Workout> _workouts = [];

  @override
  void initState() {
    super.initState();
    _loadWorkouts();
  }

  void _loadWorkouts() {
    _workouts = StorageService.getWorkouts();
    setState(() {});
  }

  void _deleteWorkout(int index) {
    StorageService.deleteWorkout(index);
    _loadWorkouts();
  }

  Widget _buildExerciseDetails(BuildContext context, Workout workout) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: workout.exercises.map((ex) {
        String setsSummary = "";
        for (int i = 0; i < ex.reps.length; i++) {
          setsSummary += "Set ${i + 1}: ${ex.reps[i]}";

          // Show weight if applicable
          if (workout.type != "Cardio" &&
              ex.weights.length > i &&
              ex.weights[i] > 0) {
            setsSummary += " @ ${ex.weights[i]}kg";
          }

          // Duration
          if (ex.durations.length > i && ex.durations[i] > 0) {
            setsSummary += " (${ex.durations[i]} min)";
          }

          // Notes
          if (ex.notes.length > i && ex.notes[i].trim().isNotEmpty) {
            setsSummary += " - ${ex.notes[i]}";
          }

          setsSummary += "\n";
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            "${ex.name}:\n$setsSummary",
            style: textTheme.bodyMedium,
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    if (_workouts.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Workout History")),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/history.png', // your background image
              fit: BoxFit.cover,
            ),
            Center(
              child: Text(
                "No workouts logged yet.",
                style: textTheme.bodyMedium!.copyWith(
                  backgroundColor: Colors.white70,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Workout History")),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ==== Background image ====
          Image.asset(
            'assets/images/background.png', // make sure it is in assets & pubspec.yaml
            fit: BoxFit.cover,
          ),

          // ==== Workout list content ====
          ListView.builder(
            itemCount: _workouts.length,
            itemBuilder: (context, index) {
              final workout = _workouts[index];
              final formattedDate =
                  DateFormat('dd MMM yyyy').format(workout.date);

              return Dismissible(
                key:
                    ValueKey(workout.date.toIso8601String() + index.toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: colors.error,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) => _deleteWorkout(index),
                child: Card(
                  margin: const EdgeInsets.all(8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${workout.type} Workout - $formattedDate",
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        _buildExerciseDetails(context, workout),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
