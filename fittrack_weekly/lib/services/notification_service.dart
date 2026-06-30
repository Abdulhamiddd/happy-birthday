import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  Future<void> requestPermissions() async {
    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
  }

  static const _channelId = 'fittrack_channel';
  static const _channelName = 'FitTrack Weekly';
  static const _channelDesc = 'Health reminders from FitTrack Weekly';

  AndroidNotificationDetails get _androidDetails =>
      const AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
      );

  NotificationDetails get _details =>
      NotificationDetails(android: _androidDetails);

  // Schedule daily notification at specific time
  Future<void> scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      _details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Schedule weekly notification (for weigh-in — Monday mornings)
  Future<void> scheduleWeeklyNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      _details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day,
        hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> cancelAll() => _plugin.cancelAll();

  Future<void> cancelById(int id) => _plugin.cancel(id);

  // Notification IDs
  static const int idBreakfast = 1;
  static const int idLunch = 2;
  static const int idDinner = 3;
  static const int idSnack = 4;
  static const int idWater1 = 10;
  static const int idWater2 = 11;
  static const int idWater3 = 12;
  static const int idWater4 = 13;
  static const int idWater5 = 14;
  static const int idWater6 = 15;
  static const int idMovement1 = 20;
  static const int idMovement2 = 21;
  static const int idMovement3 = 22;
  static const int idMovement4 = 23;
  static const int idSleep = 30;
  static const int idExercise = 40;
  static const int idWeighIn = 50;

  Future<void> scheduleAllNotifications({
    required NotificationConfig config,
    required bool isRussian,
  }) async {
    await cancelAll();

    // Meal notifications
    if (config.meals) {
      await scheduleDailyNotification(
        id: idBreakfast,
        title: isRussian ? 'Время завтрака!' : 'Breakfast Time!',
        body: isRussian
            ? 'Не пропускайте завтрак — он задаёт тон всему дню.'
            : 'Don\'t skip breakfast — it sets the tone for the day.',
        hour: config.breakfastHour,
        minute: config.breakfastMinute,
      );
      await scheduleDailyNotification(
        id: idLunch,
        title: isRussian ? 'Время обеда!' : 'Lunch Time!',
        body: isRussian
            ? 'Время подкрепиться. Придерживайтесь плана.'
            : 'Time to refuel. Stick to your meal plan.',
        hour: config.lunchHour,
        minute: config.lunchMinute,
      );
      await scheduleDailyNotification(
        id: idDinner,
        title: isRussian ? 'Время ужина!' : 'Dinner Time!',
        body: isRussian
            ? 'Наслаждайтесь здоровым ужином.'
            : 'Enjoy a healthy dinner.',
        hour: config.dinnerHour,
        minute: config.dinnerMinute,
      );
      await scheduleDailyNotification(
        id: idSnack,
        title: isRussian ? 'Время перекуса' : 'Snack Time',
        body: isRussian
            ? 'Время для здорового перекуса.'
            : 'Healthy snack time.',
        hour: config.snackHour,
        minute: config.snackMinute,
      );
    }

    // Water reminders — every 2 hours during waking hours
    if (config.water) {
      final waterTimes = [
        [config.wakeHour + 1, 0],
        [config.wakeHour + 3, 0],
        [config.wakeHour + 5, 0],
        [config.wakeHour + 7, 0],
        [config.wakeHour + 9, 0],
        [config.wakeHour + 11, 0],
      ];
      for (var i = 0; i < waterTimes.length; i++) {
        final h = waterTimes[i][0] % 24;
        await scheduleDailyNotification(
          id: idWater1 + i,
          title: isRussian ? 'Выпейте воды!' : 'Drink Water!',
          body: isRussian
              ? 'Оставайтесь гидратированы. Выпейте стакан воды.'
              : 'Stay hydrated. Time for a glass of water.',
          hour: h,
          minute: 0,
        );
      }
    }

    // Movement breaks every hour during work time
    if (config.movement) {
      final movementTimes = [
        [config.workStartHour + 1, 0],
        [config.workStartHour + 2, 0],
        [config.workStartHour + 3, 0],
        [config.workStartHour + 4, 0],
      ];
      for (var i = 0; i < movementTimes.length; i++) {
        final h = movementTimes[i][0] % 24;
        await scheduleDailyNotification(
          id: idMovement1 + i,
          title: isRussian ? 'Встаньте и разомнитесь!' : 'Move & Stretch!',
          body: isRussian
              ? 'Вы слишком долго сидите. Встаньте и потянитесь 2 минуты.'
              : 'You\'ve been sitting too long. Stand and stretch for 2 minutes.',
          hour: h,
          minute: 0,
        );
      }
    }

    // Bedtime reminder
    if (config.sleep) {
      int sleepH = config.sleepHour;
      int sleepM = config.sleepMinute - 30;
      if (sleepM < 0) {
        sleepM += 60;
        sleepH = (sleepH - 1 + 24) % 24;
      }
      await scheduleDailyNotification(
        id: idSleep,
        title: isRussian ? 'Скоро спать' : 'Bedtime Soon',
        body: isRussian
            ? 'До отбоя 30 минут. Начинайте готовиться.'
            : 'Bedtime in 30 minutes. Start winding down.',
        hour: sleepH,
        minute: sleepM,
      );
    }

    // Exercise reminder
    if (config.exercise) {
      await scheduleDailyNotification(
        id: idExercise,
        title: isRussian ? 'Время тренироваться!' : 'Time to Exercise!',
        body: isRussian
            ? 'Ваша тренировка ждёт. Всего 15-20 минут!'
            : 'Your daily workout is waiting. 15-20 minutes is all you need!',
        hour: config.exerciseHour,
        minute: config.exerciseMinute,
      );
    }

    // Weekly weigh-in (Monday morning)
    if (config.weighIn) {
      await scheduleWeeklyNotification(
        id: idWeighIn,
        title: isRussian ? 'Еженедельное взвешивание' : 'Weekly Weigh-in',
        body: isRussian
            ? 'Пора взвеситься. Отслеживайте прогресс!'
            : 'Time for your weekly weight check. Track your progress!',
        hour: config.wakeHour + 1,
        minute: 0,
      );
    }
  }
}

class NotificationConfig {
  final bool meals;
  final bool water;
  final bool movement;
  final bool sleep;
  final bool exercise;
  final bool weighIn;
  final int breakfastHour;
  final int breakfastMinute;
  final int lunchHour;
  final int lunchMinute;
  final int dinnerHour;
  final int dinnerMinute;
  final int snackHour;
  final int snackMinute;
  final int wakeHour;
  final int wakeMinute;
  final int sleepHour;
  final int sleepMinute;
  final int workStartHour;
  final int workStartMinute;
  final int exerciseHour;
  final int exerciseMinute;

  const NotificationConfig({
    this.meals = true,
    this.water = true,
    this.movement = true,
    this.sleep = true,
    this.exercise = true,
    this.weighIn = true,
    this.breakfastHour = 8,
    this.breakfastMinute = 0,
    this.lunchHour = 13,
    this.lunchMinute = 0,
    this.dinnerHour = 19,
    this.dinnerMinute = 0,
    this.snackHour = 16,
    this.snackMinute = 0,
    this.wakeHour = 7,
    this.wakeMinute = 0,
    this.sleepHour = 23,
    this.sleepMinute = 0,
    this.workStartHour = 9,
    this.workStartMinute = 0,
    this.exerciseHour = 7,
    this.exerciseMinute = 30,
  });

  NotificationConfig copyWith({
    bool? meals,
    bool? water,
    bool? movement,
    bool? sleep,
    bool? exercise,
    bool? weighIn,
    int? breakfastHour,
    int? breakfastMinute,
    int? lunchHour,
    int? lunchMinute,
    int? dinnerHour,
    int? dinnerMinute,
    int? snackHour,
    int? snackMinute,
    int? wakeHour,
    int? wakeMinute,
    int? sleepHour,
    int? sleepMinute,
    int? workStartHour,
    int? workStartMinute,
    int? exerciseHour,
    int? exerciseMinute,
  }) =>
      NotificationConfig(
        meals: meals ?? this.meals,
        water: water ?? this.water,
        movement: movement ?? this.movement,
        sleep: sleep ?? this.sleep,
        exercise: exercise ?? this.exercise,
        weighIn: weighIn ?? this.weighIn,
        breakfastHour: breakfastHour ?? this.breakfastHour,
        breakfastMinute: breakfastMinute ?? this.breakfastMinute,
        lunchHour: lunchHour ?? this.lunchHour,
        lunchMinute: lunchMinute ?? this.lunchMinute,
        dinnerHour: dinnerHour ?? this.dinnerHour,
        dinnerMinute: dinnerMinute ?? this.dinnerMinute,
        snackHour: snackHour ?? this.snackHour,
        snackMinute: snackMinute ?? this.snackMinute,
        wakeHour: wakeHour ?? this.wakeHour,
        wakeMinute: wakeMinute ?? this.wakeMinute,
        sleepHour: sleepHour ?? this.sleepHour,
        sleepMinute: sleepMinute ?? this.sleepMinute,
        workStartHour: workStartHour ?? this.workStartHour,
        workStartMinute: workStartMinute ?? this.workStartMinute,
        exerciseHour: exerciseHour ?? this.exerciseHour,
        exerciseMinute: exerciseMinute ?? this.exerciseMinute,
      );
}
