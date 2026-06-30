import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/exercise.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key});

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  bool _workoutDone = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final provider = context.watch<AppProvider>();
    final workout = provider.workoutPlan;
    final checklist = provider.todayChecklist;
    final locale = provider.locale;

    _workoutDone = checklist?.exerciseDone ?? false;

    if (workout == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.exercise_title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.exercise_title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Workout status
          if (_workoutDone)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white, size: 32),
                  const SizedBox(width: 12),
                  Text(l.exercise_completed,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            )
          else ...[
            _StatsRow(
              workout: workout,
              l: l,
            ),
          ],

          const SizedBox(height: 16),

          // Step goal card
          _StepGoalCard(workout: workout, l: l),
          const SizedBox(height: 12),

          // Movement breaks card
          _MovementBreaksCard(l: l),
          const SizedBox(height: 16),

          // Exercise list
          Text(l.exercise_workout,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          ...workout.exercises.map((exercise) => _ExerciseCard(
                exercise: exercise,
                locale: locale,
                l: l,
              )),

          const SizedBox(height: 24),

          // Complete workout button
          if (!_workoutDone)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  provider.toggleExerciseDone();
                  setState(() => _workoutDone = true);
                },
                icon: const Icon(Icons.done_all),
                label: Text(l.exercise_complete),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final WorkoutPlan workout;
  final AppLocalizations l;

  const _StatsRow({required this.workout, required this.l});

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    return '${m}min';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.timer_outlined,
            label: l.exercise_duration,
            value: _formatDuration(workout.totalDuration),
            color: Colors.blue.shade400,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            icon: Icons.local_fire_department_outlined,
            label: 'Calories',
            value: '~${workout.totalCalories}',
            color: Colors.orange.shade400,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            icon: Icons.fitness_center,
            label: 'Exercises',
            value: '${workout.exercises.length}',
            color: const Color(0xFF4CAF50),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: color)),
            Text(label,
                style:
                    const TextStyle(fontSize: 11, color: Colors.grey),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _StepGoalCard extends StatelessWidget {
  final WorkoutPlan workout;
  final AppLocalizations l;

  const _StepGoalCard({required this.workout, required this.l});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.directions_walk, color: Colors.blue.shade600, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.exercise_steps,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    '${workout.stepGoal.toString().replaceAllMapped(
                          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                          (m) => '${m[1]},',
                        )} steps',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade600),
                  ),
                  Text(
                    l.exercise_walkingMin(workout.walkingMinutes),
                    style: TextStyle(
                        fontSize: 13, color: Colors.blue.shade400),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MovementBreaksCard extends StatelessWidget {
  final AppLocalizations l;

  const _MovementBreaksCard({required this.l});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.self_improvement, color: Colors.orange.shade700, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.exercise_movement,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    l.exercise_movementDesc,
                    style: TextStyle(
                        fontSize: 13, color: Colors.orange.shade700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final String locale;
  final AppLocalizations l;

  const _ExerciseCard({
    required this.exercise,
    required this.locale,
    required this.l,
  });

  Color get _typeColor {
    switch (exercise.exerciseType) {
      case 'warmup':
        return Colors.orange.shade400;
      case 'strength':
        return const Color(0xFF4CAF50);
      case 'cardio':
        return Colors.red.shade400;
      case 'stretch':
        return Colors.blue.shade400;
      default:
        return Colors.grey;
    }
  }

  String _typeLabel(String locale) {
    switch (exercise.exerciseType) {
      case 'warmup':
        return locale == 'ru' ? 'Разминка' : 'Warm-up';
      case 'strength':
        return locale == 'ru' ? 'Сила' : 'Strength';
      case 'cardio':
        return locale == 'ru' ? 'Кардио' : 'Cardio';
      case 'stretch':
        return locale == 'ru' ? 'Растяжка' : 'Stretch';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _typeColor.withValues(alpha: 0.15),
          child: Icon(
            exercise.exerciseType == 'warmup'
                ? Icons.directions_run
                : exercise.exerciseType == 'stretch'
                    ? Icons.self_improvement
                    : Icons.fitness_center,
            color: _typeColor,
            size: 20,
          ),
        ),
        title: Text(exercise.name(locale),
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(exercise.description(locale),
            maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _typeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_typeLabel(locale),
                  style: TextStyle(
                      fontSize: 11,
                      color: _typeColor,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 4),
            if (exercise.sets != null && exercise.reps != null)
              Text('${exercise.sets}×${exercise.reps}',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.bold))
            else if (exercise.durationSeconds > 0)
              Text('${exercise.durationSeconds}${l.exercise_seconds}',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
        onTap: () => _showExerciseDetail(context),
      ),
    );
  }

  void _showExerciseDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(exercise.name(locale),
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(exercise.description(locale),
                style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              children: [
                if (exercise.sets != null)
                  _DetailChip(
                      label: l.exercise_sets,
                      value: '${exercise.sets}'),
                if (exercise.reps != null)
                  _DetailChip(
                      label: l.exercise_reps,
                      value: '${exercise.reps}'),
                if (exercise.durationSeconds > 0)
                  _DetailChip(
                      label: l.exercise_duration,
                      value: '${exercise.durationSeconds}s'),
                _DetailChip(
                    label: l.exercise_rest,
                    value: '${exercise.restSeconds}${l.exercise_seconds}'),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final String label;
  final String value;

  const _DetailChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text('$label: $value',
          style: const TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: const Color(0xFF4CAF50).withValues(alpha: 0.1),
    );
  }
}
