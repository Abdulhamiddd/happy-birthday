class UserProfile {
  final int? id;
  final double currentWeight;
  final double targetWeight;
  final double height;
  final int age;
  final String gender; // 'male' | 'female'
  final String activityLevel; // 'sedentary' | 'light' | 'moderate' | 'active'
  final String wakeTime; // HH:mm
  final String sleepTime; // HH:mm
  final String workStart; // HH:mm
  final String workEnd; // HH:mm
  final int dailyCalorieTarget;
  final int dailyProteinTarget;
  final int dailyCarbsTarget;
  final int dailyFatTarget;

  const UserProfile({
    this.id,
    required this.currentWeight,
    required this.targetWeight,
    required this.height,
    required this.age,
    required this.gender,
    required this.activityLevel,
    required this.wakeTime,
    required this.sleepTime,
    required this.workStart,
    required this.workEnd,
    required this.dailyCalorieTarget,
    required this.dailyProteinTarget,
    required this.dailyCarbsTarget,
    required this.dailyFatTarget,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'currentWeight': currentWeight,
        'targetWeight': targetWeight,
        'height': height,
        'age': age,
        'gender': gender,
        'activityLevel': activityLevel,
        'wakeTime': wakeTime,
        'sleepTime': sleepTime,
        'workStart': workStart,
        'workEnd': workEnd,
        'dailyCalorieTarget': dailyCalorieTarget,
        'dailyProteinTarget': dailyProteinTarget,
        'dailyCarbsTarget': dailyCarbsTarget,
        'dailyFatTarget': dailyFatTarget,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        id: map['id'] as int?,
        currentWeight: (map['currentWeight'] as num).toDouble(),
        targetWeight: (map['targetWeight'] as num).toDouble(),
        height: (map['height'] as num).toDouble(),
        age: map['age'] as int,
        gender: map['gender'] as String,
        activityLevel: map['activityLevel'] as String,
        wakeTime: map['wakeTime'] as String,
        sleepTime: map['sleepTime'] as String,
        workStart: map['workStart'] as String,
        workEnd: map['workEnd'] as String,
        dailyCalorieTarget: map['dailyCalorieTarget'] as int,
        dailyProteinTarget: map['dailyProteinTarget'] as int,
        dailyCarbsTarget: map['dailyCarbsTarget'] as int,
        dailyFatTarget: map['dailyFatTarget'] as int,
      );

  UserProfile copyWith({
    int? id,
    double? currentWeight,
    double? targetWeight,
    double? height,
    int? age,
    String? gender,
    String? activityLevel,
    String? wakeTime,
    String? sleepTime,
    String? workStart,
    String? workEnd,
    int? dailyCalorieTarget,
    int? dailyProteinTarget,
    int? dailyCarbsTarget,
    int? dailyFatTarget,
  }) =>
      UserProfile(
        id: id ?? this.id,
        currentWeight: currentWeight ?? this.currentWeight,
        targetWeight: targetWeight ?? this.targetWeight,
        height: height ?? this.height,
        age: age ?? this.age,
        gender: gender ?? this.gender,
        activityLevel: activityLevel ?? this.activityLevel,
        wakeTime: wakeTime ?? this.wakeTime,
        sleepTime: sleepTime ?? this.sleepTime,
        workStart: workStart ?? this.workStart,
        workEnd: workEnd ?? this.workEnd,
        dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
        dailyProteinTarget: dailyProteinTarget ?? this.dailyProteinTarget,
        dailyCarbsTarget: dailyCarbsTarget ?? this.dailyCarbsTarget,
        dailyFatTarget: dailyFatTarget ?? this.dailyFatTarget,
      );
}
