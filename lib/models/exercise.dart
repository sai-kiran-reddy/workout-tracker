import 'package:hive/hive.dart';
part 'exercise.g.dart';

@HiveType(typeId: 2) // Unique typeId, not used by other models
class Exercise {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final List<int> reps;

  @HiveField(2)
  final List<double> weights;

  @HiveField(3)
  final List<int> durations; // in minutes

  @HiveField(4)
  final List<String> notes;

  Exercise({
    required this.name,
    required this.reps,
    required this.weights,
    required this.durations,
    required this.notes,
  });
}
