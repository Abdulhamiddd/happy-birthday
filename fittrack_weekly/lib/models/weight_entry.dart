class WeightEntry {
  final int? id;
  final DateTime date;
  final double weight;

  const WeightEntry({
    this.id,
    required this.date,
    required this.weight,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date.toIso8601String(),
        'weight': weight,
      };

  factory WeightEntry.fromMap(Map<String, dynamic> map) => WeightEntry(
        id: map['id'] as int?,
        date: DateTime.parse(map['date'] as String),
        weight: (map['weight'] as num).toDouble(),
      );
}

class DailyChecklist {
  final int? id;
  final DateTime date;
  final bool mealsFollowed;
  final bool exerciseDone;
  final int waterGlasses;
  final double sleepHours;

  const DailyChecklist({
    this.id,
    required this.date,
    required this.mealsFollowed,
    required this.exerciseDone,
    required this.waterGlasses,
    required this.sleepHours,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date.toIso8601String().substring(0, 10),
        'mealsFollowed': mealsFollowed ? 1 : 0,
        'exerciseDone': exerciseDone ? 1 : 0,
        'waterGlasses': waterGlasses,
        'sleepHours': sleepHours,
      };

  factory DailyChecklist.fromMap(Map<String, dynamic> map) => DailyChecklist(
        id: map['id'] as int?,
        date: DateTime.parse(map['date'] as String),
        mealsFollowed: (map['mealsFollowed'] as int) == 1,
        exerciseDone: (map['exerciseDone'] as int) == 1,
        waterGlasses: map['waterGlasses'] as int,
        sleepHours: (map['sleepHours'] as num).toDouble(),
      );

  DailyChecklist copyWith({
    int? id,
    DateTime? date,
    bool? mealsFollowed,
    bool? exerciseDone,
    int? waterGlasses,
    double? sleepHours,
  }) =>
      DailyChecklist(
        id: id ?? this.id,
        date: date ?? this.date,
        mealsFollowed: mealsFollowed ?? this.mealsFollowed,
        exerciseDone: exerciseDone ?? this.exerciseDone,
        waterGlasses: waterGlasses ?? this.waterGlasses,
        sleepHours: sleepHours ?? this.sleepHours,
      );
}
