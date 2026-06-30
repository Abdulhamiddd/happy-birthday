import '../models/user_profile.dart';

class CalorieCalculator {
  static const Map<String, double> _activityMultipliers = {
    'sedentary': 1.2,
    'light': 1.375,
    'moderate': 1.55,
    'active': 1.725,
  };

  static double calculateBMR(UserProfile profile) {
    // Mifflin-St Jeor formula
    if (profile.gender == 'male') {
      return (10 * profile.currentWeight) +
          (6.25 * profile.height) -
          (5 * profile.age) +
          5;
    } else {
      return (10 * profile.currentWeight) +
          (6.25 * profile.height) -
          (5 * profile.age) -
          161;
    }
  }

  static double calculateTDEE(UserProfile profile) {
    final bmr = calculateBMR(profile);
    final multiplier = _activityMultipliers[profile.activityLevel] ?? 1.2;
    return bmr * multiplier;
  }

  static int calculateTargetCalories(UserProfile profile) {
    final tdee = calculateTDEE(profile);
    // Safe deficit: max 500 kcal/day
    final deficit = (profile.currentWeight - profile.targetWeight) > 0
        ? 500.0
        : 0.0;
    final target = tdee - deficit;
    // Never go below 1200 (women) or 1500 (men) kcal
    final minimum = profile.gender == 'male' ? 1500.0 : 1200.0;
    return target < minimum ? minimum.round() : target.round();
  }

  static MacroTargets calculateMacros(int calories) {
    // 30% protein, 40% carbs, 30% fat
    final proteinCalories = calories * 0.30;
    final carbsCalories = calories * 0.40;
    final fatCalories = calories * 0.30;

    return MacroTargets(
      protein: (proteinCalories / 4).round(), // 4 kcal/g
      carbs: (carbsCalories / 4).round(), // 4 kcal/g
      fat: (fatCalories / 9).round(), // 9 kcal/g
    );
  }

  static String recommendedSleepTime(String wakeTime, int targetHours) {
    final parts = wakeTime.split(':');
    final wakeHour = int.parse(parts[0]);
    final wakeMinute = int.parse(parts[1]);

    int sleepHour = wakeHour - targetHours;
    if (sleepHour < 0) sleepHour += 24;

    return '${sleepHour.toString().padLeft(2, '0')}:${wakeMinute.toString().padLeft(2, '0')}';
  }
}

class MacroTargets {
  final int protein;
  final int carbs;
  final int fat;

  const MacroTargets({
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}
