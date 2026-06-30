class Meal {
  final String id;
  final String nameEn;
  final String nameRu;
  final List<String> ingredientsEn;
  final List<String> ingredientsRu;
  final List<String> instructionsEn;
  final List<String> instructionsRu;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final int prepTime; // minutes
  final String mealType; // 'breakfast' | 'lunch' | 'dinner' | 'snack'

  const Meal({
    required this.id,
    required this.nameEn,
    required this.nameRu,
    required this.ingredientsEn,
    required this.ingredientsRu,
    required this.instructionsEn,
    required this.instructionsRu,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.prepTime,
    required this.mealType,
  });

  String name(String locale) => locale == 'ru' ? nameRu : nameEn;
  List<String> ingredients(String locale) =>
      locale == 'ru' ? ingredientsRu : ingredientsEn;
  List<String> instructions(String locale) =>
      locale == 'ru' ? instructionsRu : instructionsEn;

  Map<String, dynamic> toMap() => {
        'id': id,
        'nameEn': nameEn,
        'nameRu': nameRu,
        'ingredientsEn': ingredientsEn.join('|'),
        'ingredientsRu': ingredientsRu.join('|'),
        'instructionsEn': instructionsEn.join('||'),
        'instructionsRu': instructionsRu.join('||'),
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'prepTime': prepTime,
        'mealType': mealType,
      };

  factory Meal.fromMap(Map<String, dynamic> map) => Meal(
        id: map['id'] as String,
        nameEn: map['nameEn'] as String,
        nameRu: map['nameRu'] as String,
        ingredientsEn: (map['ingredientsEn'] as String).split('|'),
        ingredientsRu: (map['ingredientsRu'] as String).split('|'),
        instructionsEn: (map['instructionsEn'] as String).split('||'),
        instructionsRu: (map['instructionsRu'] as String).split('||'),
        calories: map['calories'] as int,
        protein: map['protein'] as int,
        carbs: map['carbs'] as int,
        fat: map['fat'] as int,
        prepTime: map['prepTime'] as int,
        mealType: map['mealType'] as String,
      );
}

class DayMealPlan {
  final int dayIndex; // 0 = Monday
  final Meal breakfast;
  final Meal lunch;
  final Meal dinner;
  final Meal snack;

  const DayMealPlan({
    required this.dayIndex,
    required this.breakfast,
    required this.lunch,
    required this.dinner,
    required this.snack,
  });

  int get totalCalories =>
      breakfast.calories + lunch.calories + dinner.calories + snack.calories;
  int get totalProtein =>
      breakfast.protein + lunch.protein + dinner.protein + snack.protein;
  int get totalCarbs =>
      breakfast.carbs + lunch.carbs + dinner.carbs + snack.carbs;
  int get totalFat => breakfast.fat + lunch.fat + dinner.fat + snack.fat;

  List<Meal> get allMeals => [breakfast, lunch, dinner, snack];
}
