import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/meal.dart';

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key});

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedDay = DateTime.now().weekday - 1; // 0=Mon

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this, initialIndex: _selectedDay);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _selectedDay = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<String> _dayLabels(AppLocalizations l) => [
        l.meals_day_mon,
        l.meals_day_tue,
        l.meals_day_wed,
        l.meals_day_thu,
        l.meals_day_fri,
        l.meals_day_sat,
        l.meals_day_sun,
      ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final provider = context.watch<AppProvider>();
    final days = _dayLabels(l);

    if (provider.weeklyMealPlan.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l.meals_title)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.restaurant_menu,
                  size: 64, color: Color(0xFF4CAF50)),
              const SizedBox(height: 16),
              Text(l.meals_generatePlan),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => provider.regenerateFullPlan(),
                child: Text(l.meals_generatePlan),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.meals_title),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => _showGroceryList(context, l, provider),
            tooltip: l.meals_grocery,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _confirmRegenerate(context, l, provider),
            tooltip: l.meals_regeneratePlan,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: days.map((d) => Tab(text: d.substring(0, 2))).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: List.generate(7, (dayIndex) {
          final plan = provider.weeklyMealPlan
              .where((p) => p.dayIndex == dayIndex)
              .toList();
          if (plan.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return _DayView(
            dayPlan: plan.first,
            locale: provider.locale,
            l: l,
            onRegenerate: (mealType) =>
                provider.regenerateMeal(dayIndex, mealType),
          );
        }),
      ),
    );
  }

  void _confirmRegenerate(
      BuildContext context, AppLocalizations l, AppProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.meals_regeneratePlan),
        content: const Text('This will create a new meal plan for the week.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              provider.regenerateFullPlan();
            },
            child: Text(l.confirm),
          ),
        ],
      ),
    );
  }

  void _showGroceryList(
      BuildContext context, AppLocalizations l, AppProvider provider) {
    final items = provider.generateGroceryList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.shopping_cart,
                      color: Color(0xFF4CAF50)),
                  const SizedBox(width: 8),
                  Text(l.meals_grocery,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.check_box_outline_blank,
                      color: Color(0xFF4CAF50)),
                  title: Text(items[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayView extends StatelessWidget {
  final DayMealPlan dayPlan;
  final String locale;
  final AppLocalizations l;
  final Future<void> Function(String) onRegenerate;

  const _DayView({
    required this.dayPlan,
    required this.locale,
    required this.l,
    required this.onRegenerate,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // Day totals
        Card(
          color: const Color(0xFF4CAF50),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _TotalChip(label: 'kcal', value: dayPlan.totalCalories.toString()),
                _TotalChip(label: l.meals_protein, value: '${dayPlan.totalProtein}g'),
                _TotalChip(label: l.meals_carbs, value: '${dayPlan.totalCarbs}g'),
                _TotalChip(label: l.meals_fat, value: '${dayPlan.totalFat}g'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        _MealCard(
          meal: dayPlan.breakfast,
          label: l.meals_breakfast,
          icon: Icons.wb_sunny_outlined,
          locale: locale,
          l: l,
          onRegenerate: () => onRegenerate('breakfast'),
        ),
        _MealCard(
          meal: dayPlan.lunch,
          label: l.meals_lunch,
          icon: Icons.lunch_dining_outlined,
          locale: locale,
          l: l,
          onRegenerate: () => onRegenerate('lunch'),
        ),
        _MealCard(
          meal: dayPlan.dinner,
          label: l.meals_dinner,
          icon: Icons.dinner_dining_outlined,
          locale: locale,
          l: l,
          onRegenerate: () => onRegenerate('dinner'),
        ),
        _MealCard(
          meal: dayPlan.snack,
          label: l.meals_snack,
          icon: Icons.apple_outlined,
          locale: locale,
          l: l,
          onRegenerate: () => onRegenerate('snack'),
        ),
      ],
    );
  }
}

class _TotalChip extends StatelessWidget {
  final String label;
  final String value;

  const _TotalChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  final Meal meal;
  final String label;
  final IconData icon;
  final String locale;
  final AppLocalizations l;
  final VoidCallback onRegenerate;

  const _MealCard({
    required this.meal,
    required this.label,
    required this.icon,
    required this.locale,
    required this.l,
    required this.onRegenerate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        leading: Icon(icon, color: const Color(0xFF4CAF50)),
        title: Text(label,
            style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500)),
        subtitle: Text(
          meal.name(locale),
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${meal.calories}kcal',
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500)),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Macros row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MacroItem(label: l.meals_protein, value: '${meal.protein}g',
                        color: Colors.blue.shade400),
                    _MacroItem(label: l.meals_carbs, value: '${meal.carbs}g',
                        color: Colors.orange.shade400),
                    _MacroItem(label: l.meals_fat, value: '${meal.fat}g',
                        color: Colors.red.shade300),
                    _MacroItem(
                        label: l.meals_prepTime,
                        value: '${meal.prepTime}${l.meals_minutes}',
                        color: Colors.grey.shade600),
                  ],
                ),
                const Divider(),

                // Ingredients
                Text(l.meals_ingredients,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                ...meal.ingredients(locale).map((ing) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          const Text('• ', style: TextStyle(color: Color(0xFF4CAF50))),
                          Expanded(child: Text(ing, style: const TextStyle(fontSize: 13))),
                        ],
                      ),
                    )),
                const Divider(),

                // Instructions
                Text(l.meals_instructions,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                ...meal.instructions(locale).asMap().entries.map((e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4CAF50),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${e.key + 1}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(e.value,
                                style: const TextStyle(fontSize: 13)),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 12),

                // Regenerate button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onRegenerate,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: Text(l.meals_regenerate),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF4CAF50),
                      side: const BorderSide(color: Color(0xFF4CAF50)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MacroItem(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: color)),
        Text(label,
            style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
