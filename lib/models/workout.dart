import 'package:hive/hive.dart';
import 'exercise.dart';
part 'workout.g.dart';

@HiveType(typeId: 1)
class Workout {
  @HiveField(0)
  final String type;

  @HiveField(1)
  final List<Exercise> exercises;

  @HiveField(2)
  final DateTime date;

  Workout({
    required this.type,
    required this.exercises,
    required this.date,
  });
}
