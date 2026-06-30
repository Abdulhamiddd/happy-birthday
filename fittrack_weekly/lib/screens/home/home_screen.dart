import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting(AppLocalizations l) {
    final hour = DateTime.now().hour;
    if (hour < 12) return l.home_greeting_morning;
    if (hour < 18) return l.home_greeting_afternoon;
    return l.home_greeting_evening;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final provider = context.watch<AppProvider>();
    final profile = provider.profile;
    final checklist = provider.todayChecklist;
    final plan = provider.todayMealPlan;

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final caloriesConsumed = plan != null ? plan.totalCalories : 0;
    final caloriesRemaining =
        profile.dailyCalorieTarget - caloriesConsumed;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(_greeting(l)),
        actions: [
          IconButton(
            icon: const Icon(Icons.scale_outlined),
            onPressed: () => _showLogWeightDialog(context, l, provider),
            tooltip: l.progress_logWeight,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.initialize(),
        child: ListView(
          children: [
            // Calorie ring card
            _CalorieCard(
              consumed: caloriesConsumed,
              remaining: caloriesRemaining,
              target: profile.dailyCalorieTarget,
              l: l,
              protein: plan?.totalProtein ?? 0,
              carbs: plan?.totalCarbs ?? 0,
              fat: plan?.totalFat ?? 0,
              proteinTarget: profile.dailyProteinTarget,
              carbsTarget: profile.dailyCarbsTarget,
              fatTarget: profile.dailyFatTarget,
            ),

            // Water tracker card
            _WaterCard(
              glasses: checklist?.waterGlasses ?? 0,
              onAdd: () => provider.addWaterGlass(),
              l: l,
            ),

            // Today's meals preview
            if (plan != null) ...[
              _MealPreviewCard(plan: plan, l: l, locale: provider.locale),
            ],

            // Daily checklist
            _ChecklistCard(
              checklist: checklist,
              onToggleMeals: () => provider.toggleMealsFollowed(),
              onToggleExercise: () => provider.toggleExerciseDone(),
              l: l,
            ),

            // Sleep recommendation
            _SleepCard(
              wakeTime: profile.wakeTime,
              sleepTime: profile.sleepTime,
              l: l,
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showLogWeightDialog(
      BuildContext context, AppLocalizations l, AppProvider provider) {
    final ctrl = TextEditingController(
      text: provider.profile?.currentWeight.toString() ?? '',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.progress_logWeight),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l.progress_enterWeight),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          ElevatedButton(
            onPressed: () {
              final w = double.tryParse(ctrl.text);
              if (w != null) {
                provider.logWeight(w);
                Navigator.pop(ctx);
              }
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}

class _CalorieCard extends StatelessWidget {
  final int consumed;
  final int remaining;
  final int target;
  final int protein;
  final int carbs;
  final int fat;
  final int proteinTarget;
  final int carbsTarget;
  final int fatTarget;
  final AppLocalizations l;

  const _CalorieCard({
    required this.consumed,
    required this.remaining,
    required this.target,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.proteinTarget,
    required this.carbsTarget,
    required this.fatTarget,
    required this.l,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target > 0 ? (consumed / target).clamp(0.0, 1.0) : 0.0;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.home_calories,
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text(
                        '$consumed',
                        style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32)),
                      ),
                      Text(l.home_consumed,
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 12)),
                    ],
                  ),
                ),
                SizedBox(
                  width: 80,
                  height: 80,
                  child: Stack(
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: const AlwaysStoppedAnimation(
                            Color(0xFF4CAF50)),
                      ),
                      Center(
                        child: Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      remaining > 0 ? '$remaining' : '0',
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: remaining > 0
                              ? Colors.orange.shade700
                              : Colors.red.shade400),
                    ),
                    Text(l.home_remaining,
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 12)),
                    Text('/ $target',
                        style: TextStyle(
                            color: Colors.grey.shade400, fontSize: 11)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _MacroPill(
                    label: l.meals_protein,
                    value: protein,
                    target: proteinTarget,
                    color: Colors.blue.shade400),
                const SizedBox(width: 8),
                _MacroPill(
                    label: l.meals_carbs,
                    value: carbs,
                    target: carbsTarget,
                    color: Colors.orange.shade400),
                const SizedBox(width: 8),
                _MacroPill(
                    label: l.meals_fat,
                    value: fat,
                    target: fatTarget,
                    color: Colors.red.shade300),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroPill extends StatelessWidget {
  final String label;
  final int value;
  final int target;
  final Color color;

  const _MacroPill(
      {required this.label,
      required this.value,
      required this.target,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = target > 0 ? (value / target).clamp(0.0, 1.0) : 0.0;
    return Expanded(
      child: Column(
        children: [
          Text('${value}g',
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14, color: color)),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: pct,
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _WaterCard extends StatelessWidget {
  final int glasses;
  final VoidCallback onAdd;
  final AppLocalizations l;

  const _WaterCard(
      {required this.glasses, required this.onAdd, required this.l});

  @override
  Widget build(BuildContext context) {
    const goal = 8;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.water_drop, color: Color(0xFF2196F3), size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.home_water,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Row(
                    children: List.generate(goal, (i) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 3),
                        child: Icon(
                          i < glasses
                              ? Icons.water_drop
                              : Icons.water_drop_outlined,
                          color: i < glasses
                              ? const Color(0xFF2196F3)
                              : Colors.grey.shade300,
                          size: 20,
                        ),
                      );
                    }),
                  ),
                  Text(
                    '$glasses / $goal ${l.home_glasses}',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: glasses < goal ? onAdd : null,
              icon: const Icon(Icons.add_circle, color: Color(0xFF2196F3)),
              iconSize: 36,
              tooltip: l.home_addWater,
            ),
          ],
        ),
      ),
    );
  }
}

class _MealPreviewCard extends StatelessWidget {
  final dynamic plan;
  final AppLocalizations l;
  final String locale;

  const _MealPreviewCard(
      {required this.plan, required this.l, required this.locale});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.restaurant_menu,
                    color: Color(0xFF4CAF50), size: 20),
                const SizedBox(width: 8),
                Text(l.meals_today,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const Divider(),
            _MealRow(
                icon: Icons.wb_sunny_outlined,
                label: l.meals_breakfast,
                name: plan.breakfast.name(locale),
                calories: plan.breakfast.calories),
            _MealRow(
                icon: Icons.lunch_dining_outlined,
                label: l.meals_lunch,
                name: plan.lunch.name(locale),
                calories: plan.lunch.calories),
            _MealRow(
                icon: Icons.dinner_dining_outlined,
                label: l.meals_dinner,
                name: plan.dinner.name(locale),
                calories: plan.dinner.calories),
            _MealRow(
                icon: Icons.apple_outlined,
                label: l.meals_snack,
                name: plan.snack.name(locale),
                calories: plan.snack.calories),
          ],
        ),
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String name;
  final int calories;

  const _MealRow(
      {required this.icon,
      required this.label,
      required this.name,
      required this.calories});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade500),
          const SizedBox(width: 8),
          Text('$label: ',
              style: TextStyle(
                  fontSize: 13, color: Colors.grey.shade600)),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text('${calories}kcal',
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500)),
        ],
      ),
    );
  }
}

class _ChecklistCard extends StatelessWidget {
  final dynamic checklist;
  final VoidCallback onToggleMeals;
  final VoidCallback onToggleExercise;
  final AppLocalizations l;

  const _ChecklistCard({
    required this.checklist,
    required this.onToggleMeals,
    required this.onToggleExercise,
    required this.l,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.checklist, color: Color(0xFF4CAF50), size: 20),
                const SizedBox(width: 8),
                Text(l.home_checklist,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const Divider(),
            CheckboxListTile(
              dense: true,
              title: Text(l.home_meals_done),
              value: checklist?.mealsFollowed ?? false,
              activeColor: const Color(0xFF4CAF50),
              onChanged: (_) => onToggleMeals(),
            ),
            CheckboxListTile(
              dense: true,
              title: Text(l.home_exercise_done),
              value: checklist?.exerciseDone ?? false,
              activeColor: const Color(0xFF4CAF50),
              onChanged: (_) => onToggleExercise(),
            ),
            CheckboxListTile(
              dense: true,
              title: Text(l.home_water_done),
              value: (checklist?.waterGlasses ?? 0) >= 8,
              activeColor: const Color(0xFF2196F3),
              onChanged: null,
            ),
          ],
        ),
      ),
    );
  }
}

class _SleepCard extends StatelessWidget {
  final String wakeTime;
  final String sleepTime;
  final AppLocalizations l;

  const _SleepCard(
      {required this.wakeTime, required this.sleepTime, required this.l});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.bedtime_outlined,
                color: Color(0xFF7B1FA2), size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.home_sleep,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    '$sleepTime → $wakeTime',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF7B1FA2)),
                  ),
                  Text(
                    '${l.home_recommended}: 7-8h',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade600),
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
