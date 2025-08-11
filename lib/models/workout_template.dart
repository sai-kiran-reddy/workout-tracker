import 'package:hive/hive.dart';
import 'exercise.dart';
part 'workout_template.g.dart';

@HiveType(typeId: 3)
class WorkoutTemplate {
  @HiveField(0)
  final String name;
  @HiveField(1)
  final String type;
  @HiveField(2)
  final List<Exercise> exercises;

  WorkoutTemplate({
    required this.name,
    required this.type,
    required this.exercises,
  });
}
