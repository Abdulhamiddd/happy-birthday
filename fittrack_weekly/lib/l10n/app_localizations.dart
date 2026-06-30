import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  // App
  String get appName;
  String get language;
  String get english;
  String get russian;

  // Onboarding
  String get onboarding_welcome;
  String get onboarding_subtitle;
  String get onboarding_start;
  String get onboarding_next;
  String get onboarding_back;
  String get onboarding_finish;

  // Profile
  String get profile_title;
  String get profile_currentWeight;
  String get profile_targetWeight;
  String get profile_height;
  String get profile_age;
  String get profile_gender;
  String get profile_male;
  String get profile_female;
  String get profile_activityLevel;
  String get profile_sedentary;
  String get profile_light;
  String get profile_moderate;
  String get profile_active;
  String get profile_wakeTime;
  String get profile_sleepTime;
  String get profile_workStart;
  String get profile_workEnd;

  // Home
  String get home_title;
  String get home_calories;
  String get home_remaining;
  String get home_consumed;
  String get home_water;
  String get home_glasses;
  String get home_addWater;
  String get home_exercise;
  String get home_sleep;
  String get home_recommended;
  String get home_checklist;
  String get home_meals_done;
  String get home_exercise_done;
  String get home_water_done;
  String get home_sleep_done;
  String get home_greeting_morning;
  String get home_greeting_afternoon;
  String get home_greeting_evening;
  String get home_daily_goal;
  String get home_steps_goal;

  // Meals
  String get meals_title;
  String get meals_breakfast;
  String get meals_lunch;
  String get meals_dinner;
  String get meals_snack;
  String get meals_calories;
  String get meals_protein;
  String get meals_carbs;
  String get meals_fat;
  String get meals_prepTime;
  String get meals_minutes;
  String get meals_ingredients;
  String get meals_instructions;
  String get meals_regenerate;
  String get meals_grocery;
  String get meals_weeklyPlan;
  String get meals_day_mon;
  String get meals_day_tue;
  String get meals_day_wed;
  String get meals_day_thu;
  String get meals_day_fri;
  String get meals_day_sat;
  String get meals_day_sun;
  String get meals_today;
  String get meals_generatePlan;
  String get meals_regeneratePlan;

  // Exercise
  String get exercise_title;
  String get exercise_workout;
  String get exercise_steps;
  String exercise_stepsToday(int count);
  String get exercise_duration;
  String get exercise_sets;
  String get exercise_reps;
  String get exercise_rest;
  String get exercise_seconds;
  String get exercise_movement;
  String get exercise_movementDesc;
  String get exercise_start;
  String get exercise_complete;
  String get exercise_completed;
  String get exercise_walking;
  String exercise_walkingMin(int min);

  // Progress
  String get progress_title;
  String get progress_weight;
  String get progress_logWeight;
  String progress_currentWeight(double kg);
  String progress_targetWeight(double kg);
  String progress_lost(double kg);
  String progress_toGo(double kg);
  String get progress_weeklyAdherence;
  String get progress_mealsFollowed;
  String get progress_exerciseDone;
  String get progress_waterIntake;
  String get progress_sleepConsistency;
  String get progress_enterWeight;
  String get progress_save;
  String get progress_noData;
  String get progress_weeklySummary;

  // Settings
  String get settings_title;
  String get settings_language;
  String get settings_profile;
  String get settings_notifications;
  String get settings_notif_meals;
  String get settings_notif_water;
  String get settings_notif_movement;
  String get settings_notif_sleep;
  String get settings_notif_exercise;
  String get settings_notif_weighin;
  String get settings_about;
  String get settings_version;

  // Notifications
  String get notif_breakfast_title;
  String get notif_breakfast_body;
  String get notif_lunch_title;
  String get notif_lunch_body;
  String get notif_dinner_title;
  String get notif_dinner_body;
  String get notif_snack_title;
  String get notif_snack_body;
  String get notif_water_title;
  String get notif_water_body;
  String get notif_movement_title;
  String get notif_movement_body;
  String get notif_sleep_title;
  String get notif_sleep_body;
  String get notif_exercise_title;
  String get notif_exercise_body;
  String get notif_weighin_title;
  String get notif_weighin_body;

  // Nav
  String get nav_home;
  String get nav_meals;
  String get nav_exercise;
  String get nav_progress;
  String get nav_settings;

  // Misc
  String get bmr_label;
  String get tdee_label;
  String get deficit_label;
  String get target_calories;
  String get macros_title;
  String get error_required;
  String get error_invalid_number;
  String get save;
  String get cancel;
  String get confirm;
  String get delete;
  String get edit;
  String get done;
  String get close;
  String get grams;
  String get kg;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(
        lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }
  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale".');
}
