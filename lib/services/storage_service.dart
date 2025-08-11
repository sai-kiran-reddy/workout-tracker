import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../models/workout_template.dart';

class StorageService {
  /// Call this at *app startup* before runApp()
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register all Hive adapters BEFORE opening boxes
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(ExerciseAdapter());
    Hive.registerAdapter(WorkoutAdapter());
    Hive.registerAdapter(WorkoutTemplateAdapter());

    // Open all Hive boxes once, so no "box not found" error
    await Hive.openBox<User>('userBox');
    await Hive.openBox<Workout>('workoutsBox');
    await Hive.openBox<WorkoutTemplate>('templatesBox');
  }

  // ==============================
  // USER METHODS
  // ==============================
  static void saveUser(User user) =>
      Hive.box<User>('userBox').put('user', user);

  static void clearUser() => Hive.box<User>('userBox').clear();

  static User? getUser() => Hive.box<User>('userBox').get('user');

  // ==============================
  // WORKOUT METHODS
  // ==============================
  static List<Workout> getWorkouts() =>
      Hive.box<Workout>('workoutsBox').values.toList();

  static void addWorkout(Workout workout) =>
      Hive.box<Workout>('workoutsBox').add(workout);

  static void deleteWorkout(int index) =>
      Hive.box<Workout>('workoutsBox').deleteAt(index);

  // ==============================
  // TEMPLATE METHODS
  // ==============================
  static List<WorkoutTemplate> getTemplates() =>
      Hive.box<WorkoutTemplate>('templatesBox').values.toList();

  static void addTemplate(WorkoutTemplate template) =>
      Hive.box<WorkoutTemplate>('templatesBox').add(template);

  static void deleteTemplate(int index) =>
      Hive.box<WorkoutTemplate>('templatesBox').deleteAt(index);
}
