import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'home/home_screen.dart';
import 'meal_plan/meal_plan_screen.dart';
import 'exercise/exercise_screen.dart';
import 'progress/progress_screen.dart';
import 'settings/settings_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  static const _screens = [
    HomeScreen(),
    MealPlanScreen(),
    ExerciseScreen(),
    ProgressScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFF4CAF50).withValues(alpha: 0.2),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home, color: Color(0xFF4CAF50)),
            label: l.nav_home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.restaurant_menu_outlined),
            selectedIcon:
                const Icon(Icons.restaurant_menu, color: Color(0xFF4CAF50)),
            label: l.nav_meals,
          ),
          NavigationDestination(
            icon: const Icon(Icons.fitness_center_outlined),
            selectedIcon:
                const Icon(Icons.fitness_center, color: Color(0xFF4CAF50)),
            label: l.nav_exercise,
          ),
          NavigationDestination(
            icon: const Icon(Icons.trending_up_outlined),
            selectedIcon:
                const Icon(Icons.trending_up, color: Color(0xFF4CAF50)),
            label: l.nav_progress,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings, color: Color(0xFF4CAF50)),
            label: l.nav_settings,
          ),
        ],
      ),
    );
  }
}
