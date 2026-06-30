import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_profile.dart';
import '../models/weight_entry.dart';

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();
  factory AppDatabase() => _instance;
  AppDatabase._internal();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'fittrack.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        currentWeight REAL NOT NULL,
        targetWeight REAL NOT NULL,
        height REAL NOT NULL,
        age INTEGER NOT NULL,
        gender TEXT NOT NULL,
        activityLevel TEXT NOT NULL,
        wakeTime TEXT NOT NULL,
        sleepTime TEXT NOT NULL,
        workStart TEXT NOT NULL,
        workEnd TEXT NOT NULL,
        dailyCalorieTarget INTEGER NOT NULL,
        dailyProteinTarget INTEGER NOT NULL,
        dailyCarbsTarget INTEGER NOT NULL,
        dailyFatTarget INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE weight_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        weight REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE daily_checklist (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL UNIQUE,
        mealsFollowed INTEGER NOT NULL DEFAULT 0,
        exerciseDone INTEGER NOT NULL DEFAULT 0,
        waterGlasses INTEGER NOT NULL DEFAULT 0,
        sleepHours REAL NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE meal_plan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        dayIndex INTEGER NOT NULL,
        weekStart TEXT NOT NULL,
        breakfastId TEXT NOT NULL,
        lunchId TEXT NOT NULL,
        dinnerId TEXT NOT NULL,
        snackId TEXT NOT NULL
      )
    ''');
  }

  // User Profile
  Future<UserProfile?> getUserProfile() async {
    final db = await database;
    final maps = await db.query('user_profile', limit: 1);
    if (maps.isEmpty) return null;
    return UserProfile.fromMap(maps.first);
  }

  Future<int> saveUserProfile(UserProfile profile) async {
    final db = await database;
    final existing = await db.query('user_profile', limit: 1);
    if (existing.isEmpty) {
      return db.insert('user_profile', profile.toMap());
    } else {
      await db.update(
        'user_profile',
        profile.toMap(),
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
      return existing.first['id'] as int;
    }
  }

  // Weight Entries
  Future<int> insertWeightEntry(WeightEntry entry) async {
    final db = await database;
    return db.insert('weight_entries', entry.toMap());
  }

  Future<List<WeightEntry>> getWeightEntries() async {
    final db = await database;
    final maps = await db.query('weight_entries', orderBy: 'date ASC');
    return maps.map(WeightEntry.fromMap).toList();
  }

  // Daily Checklist
  Future<DailyChecklist?> getChecklist(DateTime date) async {
    final db = await database;
    final dateStr = date.toIso8601String().substring(0, 10);
    final maps = await db.query(
      'daily_checklist',
      where: 'date = ?',
      whereArgs: [dateStr],
    );
    if (maps.isEmpty) return null;
    return DailyChecklist.fromMap(maps.first);
  }

  Future<void> saveChecklist(DailyChecklist checklist) async {
    final db = await database;
    await db.insert(
      'daily_checklist',
      checklist.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DailyChecklist>> getWeeklyChecklists(DateTime weekStart) async {
    final db = await database;
    final start = weekStart.toIso8601String().substring(0, 10);
    final end = weekStart
        .add(const Duration(days: 6))
        .toIso8601String()
        .substring(0, 10);
    final maps = await db.query(
      'daily_checklist',
      where: 'date >= ? AND date <= ?',
      whereArgs: [start, end],
    );
    return maps.map(DailyChecklist.fromMap).toList();
  }

  // Meal Plan storage
  Future<void> saveMealPlanDay({
    required int dayIndex,
    required String weekStart,
    required String breakfastId,
    required String lunchId,
    required String dinnerId,
    required String snackId,
  }) async {
    final db = await database;
    await db.insert(
      'meal_plan',
      {
        'dayIndex': dayIndex,
        'weekStart': weekStart,
        'breakfastId': breakfastId,
        'lunchId': lunchId,
        'dinnerId': dinnerId,
        'snackId': snackId,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getMealPlanForWeek(
      String weekStart) async {
    final db = await database;
    return db.query(
      'meal_plan',
      where: 'weekStart = ?',
      whereArgs: [weekStart],
      orderBy: 'dayIndex ASC',
    );
  }
}
