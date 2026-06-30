import '../models/exercise.dart';

class ExerciseDatabase {
  static const List<Exercise> warmups = [
    Exercise(
      id: 'w1',
      nameEn: 'Neck Rolls',
      nameRu: 'Круговые движения шеей',
      descriptionEn: 'Gently roll your neck in circles to release tension.',
      descriptionRu: 'Медленно вращайте шеей по кругу для снятия напряжения.',
      durationSeconds: 30,
      restSeconds: 10,
      caloriesBurned: 2,
      exerciseType: 'warmup',
    ),
    Exercise(
      id: 'w2',
      nameEn: 'Arm Circles',
      nameRu: 'Круговые движения руками',
      descriptionEn: 'Extend arms and make circles forward then backward.',
      descriptionRu: 'Вытяните руки и делайте круговые движения вперёд, затем назад.',
      durationSeconds: 30,
      restSeconds: 10,
      caloriesBurned: 3,
      exerciseType: 'warmup',
    ),
    Exercise(
      id: 'w3',
      nameEn: 'Jumping Jacks',
      nameRu: 'Прыжки с разведением рук',
      descriptionEn: 'Jump with arms and legs spread out, then together.',
      descriptionRu: 'Прыгайте, разводя руки и ноги в стороны, затем сводя.',
      durationSeconds: 60,
      restSeconds: 15,
      caloriesBurned: 8,
      exerciseType: 'warmup',
    ),
  ];

  static const List<Exercise> beginnerExercises = [
    Exercise(
      id: 'e1',
      nameEn: 'Wall Push-Ups',
      nameRu: 'Отжимания от стены',
      descriptionEn:
          'Stand arm\'s length from wall, place hands flat. Bend elbows to bring chest toward wall, push back.',
      descriptionRu:
          'Встаньте на расстоянии вытянутой руки от стены, упритесь ладонями. Сгибайте локти, приближая грудь к стене, затем выпрямляйтесь.',
      durationSeconds: 0,
      sets: 3,
      reps: 10,
      restSeconds: 45,
      caloriesBurned: 15,
      exerciseType: 'strength',
    ),
    Exercise(
      id: 'e2',
      nameEn: 'Chair Squats',
      nameRu: 'Приседания со стулом',
      descriptionEn:
          'Stand in front of chair, feet shoulder-width apart. Lower yourself as if sitting, touch chair lightly, stand back up.',
      descriptionRu:
          'Встаньте перед стулом, ноги на ширине плеч. Медленно опуститесь, как будто садитесь, слегка коснитесь стула и встаньте.',
      durationSeconds: 0,
      sets: 3,
      reps: 12,
      restSeconds: 45,
      caloriesBurned: 20,
      exerciseType: 'strength',
    ),
    Exercise(
      id: 'e3',
      nameEn: 'Glute Bridges',
      nameRu: 'Ягодичный мостик',
      descriptionEn:
          'Lie on back, knees bent, feet flat. Push hips toward ceiling, squeeze glutes at top, lower slowly.',
      descriptionRu:
          'Лягте на спину, колени согнуты, стопы на полу. Поднимите таз к потолку, сожмите ягодицы вверху, медленно опустите.',
      durationSeconds: 0,
      sets: 3,
      reps: 15,
      restSeconds: 40,
      caloriesBurned: 18,
      exerciseType: 'strength',
    ),
    Exercise(
      id: 'e4',
      nameEn: 'Standing Calf Raises',
      nameRu: 'Подъёмы на носки стоя',
      descriptionEn:
          'Stand with feet hip-width apart. Rise up on toes, hold 1 second, lower slowly.',
      descriptionRu:
          'Встаньте, ноги на ширине бёдер. Поднимитесь на носки, задержитесь на 1 секунду, медленно опустите.',
      durationSeconds: 0,
      sets: 3,
      reps: 20,
      restSeconds: 30,
      caloriesBurned: 10,
      exerciseType: 'strength',
    ),
    Exercise(
      id: 'e5',
      nameEn: 'Plank',
      nameRu: 'Планка',
      descriptionEn:
          'Get into push-up position, lower to forearms. Keep body straight from head to heels. Hold.',
      descriptionRu:
          'Примите положение для отжиманий, опуститесь на предплечья. Держите тело прямым от головы до пят. Удерживайте.',
      durationSeconds: 30,
      sets: 3,
      restSeconds: 45,
      caloriesBurned: 12,
      exerciseType: 'strength',
    ),
    Exercise(
      id: 'e6',
      nameEn: 'Seated Leg Raises',
      nameRu: 'Подъёмы ног сидя',
      descriptionEn:
          'Sit on edge of chair, hold sides for support. Slowly raise both legs straight, hold 2 seconds, lower.',
      descriptionRu:
          'Сядьте на край стула, держитесь за бока. Медленно поднимите прямые ноги, задержитесь 2 секунды, опустите.',
      durationSeconds: 0,
      sets: 3,
      reps: 10,
      restSeconds: 40,
      caloriesBurned: 12,
      exerciseType: 'strength',
    ),
  ];

  static const List<Exercise> stretches = [
    Exercise(
      id: 'st1',
      nameEn: 'Standing Hamstring Stretch',
      nameRu: 'Растяжка задней поверхности бедра',
      descriptionEn:
          'Stand and extend one leg forward on a slightly raised surface. Keep back straight and lean forward gently.',
      descriptionRu:
          'Встаньте и вытяните одну ногу вперёд на небольшое возвышение. Держите спину прямо и мягко наклонитесь.',
      durationSeconds: 30,
      restSeconds: 10,
      caloriesBurned: 2,
      exerciseType: 'stretch',
    ),
    Exercise(
      id: 'st2',
      nameEn: 'Chest Opener',
      nameRu: 'Раскрытие грудной клетки',
      descriptionEn:
          'Clasp hands behind your back, straighten arms, and gently lift while opening chest.',
      descriptionRu:
          'Сцепите руки за спиной, выпрямите их и плавно поднимите, раскрывая грудную клетку.',
      durationSeconds: 30,
      restSeconds: 10,
      caloriesBurned: 2,
      exerciseType: 'stretch',
    ),
    Exercise(
      id: 'st3',
      nameEn: 'Seated Spinal Twist',
      nameRu: 'Скручивание позвоночника сидя',
      descriptionEn:
          'Sit in chair, twist upper body to one side, hold 20 seconds, switch sides.',
      descriptionRu:
          'Сядьте на стул, повернитесь верхней частью тела в одну сторону, задержитесь 20 секунд, смените сторону.',
      durationSeconds: 40,
      restSeconds: 10,
      caloriesBurned: 2,
      exerciseType: 'stretch',
    ),
  ];

  static WorkoutPlan generateWorkout({
    required String activityLevel,
    required String availableTime, // 'short' < 15min, 'medium' 15-25min
  }) {
    final exercises = <Exercise>[
      ...warmups,
      ...beginnerExercises,
      ...stretches,
    ];

    int stepGoal;
    int walkingMinutes;

    switch (activityLevel) {
      case 'sedentary':
        stepGoal = 6000;
        walkingMinutes = 20;
        break;
      case 'light':
        stepGoal = 8000;
        walkingMinutes = 30;
        break;
      case 'moderate':
        stepGoal = 10000;
        walkingMinutes = 40;
        break;
      case 'active':
        stepGoal = 12000;
        walkingMinutes = 50;
        break;
      default:
        stepGoal = 7000;
        walkingMinutes = 25;
    }

    return WorkoutPlan(
      exercises: exercises,
      stepGoal: stepGoal,
      walkingMinutes: walkingMinutes,
    );
  }
}
