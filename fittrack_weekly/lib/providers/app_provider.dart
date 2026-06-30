import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/app_database.dart';
import '../models/user_profile.dart';
import '../models/meal.dart';
import '../models/weight_entry.dart';
import '../services/calorie_calculator.dart';
import '../services/meal_database.dart';
import '../services/exercise_database.dart';
import '../services/notification_service.dart';
import '../models/exercise.dart';

class AppProvider extends ChangeNotifier {
  final AppDatabase _db = AppDatabase();
  final _rng = Random();

  // State
  UserProfile? _profile;
  List<DayMealPlan> _weeklyMealPlan = [];
  WorkoutPlan? _workoutPlan;
  List<WeightEntry> _weightEntries = [];
  DailyChecklist? _todayChecklist;
  List<DailyChecklist> _weeklyChecklists = [];
  String _locale = 'en';
  NotificationConfig _notifConfig = const NotificationConfig();
  bool _isLoading = false;
  bool _profileSetupDone = false;

  // Getters
  UserProfile? get profile => _profile;
  List<DayMealPlan> get weeklyMealPlan => _weeklyMealPlan;
  WorkoutPlan? get workoutPlan => _workoutPlan;
  List<WeightEntry> get weightEntries => _weightEntries;
  DailyChecklist? get todayChecklist => _todayChecklist;
  List<DailyChecklist> get weeklyChecklists => _weeklyChecklists;
  String get locale => _locale;
  NotificationConfig get notifConfig => _notifConfig;
  bool get isLoading => _isLoading;
  bool get profileSetupDone => _profileSetupDone;

  DayMealPlan? get todayMealPlan {
    final dow = DateTime.now().weekday - 1; // 0=Mon
    if (_weeklyMealPlan.isEmpty) return null;
    try {
      return _weeklyMealPlan.firstWhere((p) => p.dayIndex == dow);
    } catch (_) {
      return _weeklyMealPlan.isNotEmpty ? _weeklyMealPlan.first : null;
    }
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    _locale = prefs.getString('locale') ?? 'en';
    _profileSetupDone = prefs.getBool('profileSetupDone') ?? false;

    // Load notification config
    _notifConfig = _loadNotifConfig(prefs);

    _profile = await _db.getUserProfile();
    if (_profile != null) {
      await _loadWeightEntries();
      await _loadTodayChecklist();
      await _loadWeeklyChecklists();
      await _loadOrGenerateMealPlan();
      _generateWorkout();
    }

    _isLoading = false;
    notifyListeners();
  }

  NotificationConfig _loadNotifConfig(SharedPreferences prefs) {
    return NotificationConfig(
      meals: prefs.getBool('notif_meals') ?? true,
      water: prefs.getBool('notif_water') ?? true,
      movement: prefs.getBool('notif_movement') ?? true,
      sleep: prefs.getBool('notif_sleep') ?? true,
      exercise: prefs.getBool('notif_exercise') ?? true,
      weighIn: prefs.getBool('notif_weighin') ?? true,
    );
  }

  Future<void> setLocale(String locale) async {
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', locale);
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile profile) async {
    final calories = CalorieCalculator.calculateTargetCalories(profile);
    final macros = CalorieCalculator.calculateMacros(calories);

    final updated = profile.copyWith(
      dailyCalorieTarget: calories,
      dailyProteinTarget: macros.protein,
      dailyCarbsTarget: macros.carbs,
      dailyFatTarget: macros.fat,
    );

    await _db.saveUserProfile(updated);
    _profile = updated;
    _profileSetupDone = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('profileSetupDone', true);

    await _loadOrGenerateMealPlan();
    _generateWorkout();

    // Schedule initial notifications
    _scheduleNotifications();

    notifyListeners();
  }

  void _generateWorkout() {
    if (_profile == null) return;
    _workoutPlan = ExerciseDatabase.generateWorkout(
      activityLevel: _profile!.activityLevel,
      availableTime: 'medium',
    );
  }

  Future<void> _loadOrGenerateMealPlan() async {
    final weekStart = _getWeekStart();
    final weekStartStr = weekStart.toIso8601String().substring(0, 10);

    final saved = await _db.getMealPlanForWeek(weekStartStr);
    if (saved.length == 7) {
      _weeklyMealPlan = _buildPlanFromDb(saved);
    } else {
      await _generateAndSaveMealPlan(weekStartStr);
    }
    notifyListeners();
  }

  Future<void> _generateAndSaveMealPlan(String weekStart) async {
    _weeklyMealPlan = [];
    for (int day = 0; day < 7; day++) {
      final plan = _generateDayPlan(day);
      _weeklyMealPlan.add(plan);
      await _db.saveMealPlanDay(
        dayIndex: day,
        weekStart: weekStart,
        breakfastId: plan.breakfast.id,
        lunchId: plan.lunch.id,
        dinnerId: plan.dinner.id,
        snackId: plan.snack.id,
      );
    }
  }

  DayMealPlan _generateDayPlan(int dayIndex) {
    final breakfasts = MealDatabase.breakfasts;
    final lunches = MealDatabase.lunches;
    final dinners = MealDatabase.dinners;
    final snacks = MealDatabase.snacks;

    return DayMealPlan(
      dayIndex: dayIndex,
      breakfast: breakfasts[_rng.nextInt(breakfasts.length)],
      lunch: lunches[_rng.nextInt(lunches.length)],
      dinner: dinners[_rng.nextInt(dinners.length)],
      snack: snacks[_rng.nextInt(snacks.length)],
    );
  }

  List<DayMealPlan> _buildPlanFromDb(List<Map<String, dynamic>> rows) {
    return rows.map((row) {
      final b = MealDatabase.findById(row['breakfastId'] as String)!;
      final l = MealDatabase.findById(row['lunchId'] as String)!;
      final d = MealDatabase.findById(row['dinnerId'] as String)!;
      final s = MealDatabase.findById(row['snackId'] as String)!;
      return DayMealPlan(
        dayIndex: row['dayIndex'] as int,
        breakfast: b,
        lunch: l,
        dinner: d,
        snack: s,
      );
    }).toList();
  }

  Future<void> regenerateMeal(int dayIndex, String mealType) async {
    final planIndex =
        _weeklyMealPlan.indexWhere((p) => p.dayIndex == dayIndex);
    if (planIndex == -1) return;

    final current = _weeklyMealPlan[planIndex];
    final options = MealDatabase.getByType(mealType);
    final newMeal = options[_rng.nextInt(options.length)];

    DayMealPlan updated;
    switch (mealType) {
      case 'breakfast':
        updated = DayMealPlan(
          dayIndex: dayIndex,
          breakfast: newMeal,
          lunch: current.lunch,
          dinner: current.dinner,
          snack: current.snack,
        );
        break;
      case 'lunch':
        updated = DayMealPlan(
          dayIndex: dayIndex,
          breakfast: current.breakfast,
          lunch: newMeal,
          dinner: current.dinner,
          snack: current.snack,
        );
        break;
      case 'dinner':
        updated = DayMealPlan(
          dayIndex: dayIndex,
          breakfast: current.breakfast,
          lunch: current.lunch,
          dinner: newMeal,
          snack: current.snack,
        );
        break;
      case 'snack':
        updated = DayMealPlan(
          dayIndex: dayIndex,
          breakfast: current.breakfast,
          lunch: current.lunch,
          dinner: current.dinner,
          snack: newMeal,
        );
        break;
      default:
        return;
    }

    _weeklyMealPlan[planIndex] = updated;

    final weekStart =
        _getWeekStart().toIso8601String().substring(0, 10);
    await _db.saveMealPlanDay(
      dayIndex: dayIndex,
      weekStart: weekStart,
      breakfastId: updated.breakfast.id,
      lunchId: updated.lunch.id,
      dinnerId: updated.dinner.id,
      snackId: updated.snack.id,
    );

    notifyListeners();
  }

  Future<void> regenerateFullPlan() async {
    final weekStart = _getWeekStart().toIso8601String().substring(0, 10);
    await _generateAndSaveMealPlan(weekStart);
    notifyListeners();
  }

  // Weight entries
  Future<void> _loadWeightEntries() async {
    _weightEntries = await _db.getWeightEntries();
  }

  Future<void> logWeight(double weight) async {
    final entry = WeightEntry(date: DateTime.now(), weight: weight);
    await _db.insertWeightEntry(entry);
    await _loadWeightEntries();

    // Update profile current weight
    if (_profile != null) {
      await _db.saveUserProfile(_profile!.copyWith(currentWeight: weight));
      _profile = _profile!.copyWith(currentWeight: weight);
    }
    notifyListeners();
  }

  // Daily checklist
  Future<void> _loadTodayChecklist() async {
    _todayChecklist = await _db.getChecklist(DateTime.now());
    _todayChecklist ??= DailyChecklist(
      date: DateTime.now(),
      mealsFollowed: false,
      exerciseDone: false,
      waterGlasses: 0,
      sleepHours: 0,
    );
  }

  Future<void> _loadWeeklyChecklists() async {
    _weeklyChecklists = await _db.getWeeklyChecklists(_getWeekStart());
  }

  Future<void> updateChecklist(DailyChecklist checklist) async {
    await _db.saveChecklist(checklist);
    _todayChecklist = checklist;
    await _loadWeeklyChecklists();
    notifyListeners();
  }

  Future<void> addWaterGlass() async {
    if (_todayChecklist == null) return;
    final updated = _todayChecklist!.copyWith(
      waterGlasses: _todayChecklist!.waterGlasses + 1,
    );
    await updateChecklist(updated);
  }

  Future<void> toggleMealsFollowed() async {
    if (_todayChecklist == null) return;
    final updated = _todayChecklist!.copyWith(
      mealsFollowed: !_todayChecklist!.mealsFollowed,
    );
    await updateChecklist(updated);
  }

  Future<void> toggleExerciseDone() async {
    if (_todayChecklist == null) return;
    final updated = _todayChecklist!.copyWith(
      exerciseDone: !_todayChecklist!.exerciseDone,
    );
    await updateChecklist(updated);
  }

  // Notification settings
  Future<void> updateNotifConfig(NotificationConfig config) async {
    _notifConfig = config;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_meals', config.meals);
    await prefs.setBool('notif_water', config.water);
    await prefs.setBool('notif_movement', config.movement);
    await prefs.setBool('notif_sleep', config.sleep);
    await prefs.setBool('notif_exercise', config.exercise);
    await prefs.setBool('notif_weighin', config.weighIn);
    _scheduleNotifications();
    notifyListeners();
  }

  void _scheduleNotifications() {
    if (_profile == null) return;

    final wakeparts = _profile!.wakeTime.split(':');
    final sleepParts = _profile!.sleepTime.split(':');
    final workStartParts = _profile!.workStart.split(':');

    NotificationService().scheduleAllNotifications(
      config: _notifConfig.copyWith(
        wakeHour: int.parse(wakeparts[0]),
        wakeMinute: int.parse(wakeparts[1]),
        sleepHour: int.parse(sleepParts[0]),
        sleepMinute: int.parse(sleepParts[1]),
        workStartHour: int.parse(workStartParts[0]),
        workStartMinute: int.parse(workStartParts[1]),
        breakfastHour: int.parse(wakeparts[0]) + 1,
        lunchHour: 13,
        dinnerHour: 19,
        snackHour: 16,
        exerciseHour: int.parse(wakeparts[0]) + 1,
        exerciseMinute: 0,
      ),
      isRussian: _locale == 'ru',
    );
  }

  // Weekly adherence calculations
  Map<String, double> getWeeklyAdherence() {
    if (_weeklyChecklists.isEmpty) {
      return {
        'meals': 0,
        'exercise': 0,
        'water': 0,
        'sleep': 0,
      };
    }

    final count = _weeklyChecklists.length;
    final meals =
        _weeklyChecklists.where((c) => c.mealsFollowed).length / count;
    final exercise =
        _weeklyChecklists.where((c) => c.exerciseDone).length / count;
    final water = _weeklyChecklists
            .map((c) => c.waterGlasses >= 8 ? 1 : c.waterGlasses / 8.0)
            .reduce((a, b) => a + b) /
        count;
    final sleep = _weeklyChecklists
            .map((c) => c.sleepHours >= 7 ? 1 : c.sleepHours / 7.0)
            .reduce((a, b) => a + b) /
        count;

    return {
      'meals': meals,
      'exercise': exercise,
      'water': water,
      'sleep': sleep,
    };
  }

  DateTime _getWeekStart() {
    final now = DateTime.now();
    final daysFromMonday = now.weekday - 1;
    return DateTime(now.year, now.month, now.day - daysFromMonday);
  }

  List<String> generateGroceryList() {
    final allIngredients = <String>{};
    for (final day in _weeklyMealPlan) {
      for (final meal in day.allMeals) {
        final ingredients = _locale == 'ru'
            ? meal.ingredientsRu
            : meal.ingredientsEn;
        allIngredients.addAll(ingredients);
      }
    }
    return allIngredients.toList()..sort();
  }
}
