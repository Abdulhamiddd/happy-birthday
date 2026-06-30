class Exercise {
  final String id;
  final String nameEn;
  final String nameRu;
  final String descriptionEn;
  final String descriptionRu;
  final int durationSeconds;
  final int? sets;
  final int? reps;
  final int restSeconds;
  final int caloriesBurned;
  final String exerciseType; // 'warmup' | 'strength' | 'cardio' | 'stretch'

  const Exercise({
    required this.id,
    required this.nameEn,
    required this.nameRu,
    required this.descriptionEn,
    required this.descriptionRu,
    required this.durationSeconds,
    this.sets,
    this.reps,
    required this.restSeconds,
    required this.caloriesBurned,
    required this.exerciseType,
  });

  String name(String locale) => locale == 'ru' ? nameRu : nameEn;
  String description(String locale) =>
      locale == 'ru' ? descriptionRu : descriptionEn;
}

class WorkoutPlan {
  final List<Exercise> exercises;
  final int stepGoal;
  final int walkingMinutes;

  const WorkoutPlan({
    required this.exercises,
    required this.stepGoal,
    required this.walkingMinutes,
  });

  int get totalDuration =>
      exercises.fold(0, (sum, e) => sum + e.durationSeconds + e.restSeconds);
  int get totalCalories =>
      exercises.fold(0, (sum, e) => sum + e.caloriesBurned);
}
