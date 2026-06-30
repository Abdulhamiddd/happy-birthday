import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/user_profile.dart';
import '../../services/calorie_calculator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  // Form values
  final _weightCtrl = TextEditingController(text: '75');
  final _targetWeightCtrl = TextEditingController(text: '65');
  final _heightCtrl = TextEditingController(text: '170');
  final _ageCtrl = TextEditingController(text: '22');
  String _gender = 'male';
  String _activityLevel = 'sedentary';
  TimeOfDay _wakeTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _sleepTime = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay _workStart = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _workEnd = const TimeOfDay(hour: 17, minute: 0);

  String _timeStr(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime(BuildContext context, TimeOfDay initial,
      void Function(TimeOfDay) onPicked) async {
    final picked =
        await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      setState(() => onPicked(picked));
    }
  }

  Future<void> _finish(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final l = AppLocalizations.of(context)!;

    final weight = double.tryParse(_weightCtrl.text);
    final targetWeight = double.tryParse(_targetWeightCtrl.text);
    final height = double.tryParse(_heightCtrl.text);
    final age = int.tryParse(_ageCtrl.text);

    if (weight == null || targetWeight == null || height == null || age == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.error_invalid_number)),
      );
      return;
    }

    final profile = UserProfile(
      currentWeight: weight,
      targetWeight: targetWeight,
      height: height,
      age: age,
      gender: _gender,
      activityLevel: _activityLevel,
      wakeTime: _timeStr(_wakeTime),
      sleepTime: _timeStr(_sleepTime),
      workStart: _timeStr(_workStart),
      workEnd: _timeStr(_workEnd),
      dailyCalorieTarget: 2000,
      dailyProteinTarget: 150,
      dailyCarbsTarget: 200,
      dailyFatTarget: 67,
    );

    await provider.saveProfile(profile);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final provider = context.watch<AppProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Language toggle
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('EN')),
                      ButtonSegment(value: 'ru', label: Text('RU')),
                    ],
                    selected: {provider.locale},
                    onSelectionChanged: (s) =>
                        provider.setLocale(s.first),
                  ),
                ],
              ),
            ),

            // Progress indicator
            LinearProgressIndicator(
              value: (_currentPage + 1) / 4,
              backgroundColor: Colors.grey.shade200,
              color: const Color(0xFF4CAF50),
            ),

            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _WelcomePage(
                    onNext: () {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                      setState(() => _currentPage = 1);
                    },
                    l: l,
                  ),
                  _BodyInfoPage(
                    weightCtrl: _weightCtrl,
                    targetWeightCtrl: _targetWeightCtrl,
                    heightCtrl: _heightCtrl,
                    ageCtrl: _ageCtrl,
                    gender: _gender,
                    onGenderChanged: (g) => setState(() => _gender = g),
                    activityLevel: _activityLevel,
                    onActivityChanged: (a) =>
                        setState(() => _activityLevel = a),
                    onBack: () {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                      setState(() => _currentPage = 0);
                    },
                    onNext: () {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                      setState(() => _currentPage = 2);
                    },
                    l: l,
                  ),
                  _SchedulePage(
                    wakeTime: _wakeTime,
                    sleepTime: _sleepTime,
                    workStart: _workStart,
                    workEnd: _workEnd,
                    onPickWake: () =>
                        _pickTime(context, _wakeTime, (t) => _wakeTime = t),
                    onPickSleep: () =>
                        _pickTime(context, _sleepTime, (t) => _sleepTime = t),
                    onPickWorkStart: () =>
                        _pickTime(context, _workStart, (t) => _workStart = t),
                    onPickWorkEnd: () =>
                        _pickTime(context, _workEnd, (t) => _workEnd = t),
                    onBack: () {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                      setState(() => _currentPage = 1);
                    },
                    onNext: () {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                      setState(() => _currentPage = 3);
                    },
                    l: l,
                  ),
                  _SummaryPage(
                    weightCtrl: _weightCtrl,
                    targetWeightCtrl: _targetWeightCtrl,
                    heightCtrl: _heightCtrl,
                    ageCtrl: _ageCtrl,
                    gender: _gender,
                    activityLevel: _activityLevel,
                    onBack: () {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                      setState(() => _currentPage = 2);
                    },
                    onFinish: () => _finish(context),
                    l: l,
                    locale: provider.locale,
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

class _WelcomePage extends StatelessWidget {
  final VoidCallback onNext;
  final AppLocalizations l;

  const _WelcomePage({required this.onNext, required this.l});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.monitor_weight_outlined,
              size: 64,
              color: Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            l.onboarding_welcome,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D32),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            l.onboarding_subtitle,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onNext,
              child: Text(l.onboarding_start),
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyInfoPage extends StatelessWidget {
  final TextEditingController weightCtrl;
  final TextEditingController targetWeightCtrl;
  final TextEditingController heightCtrl;
  final TextEditingController ageCtrl;
  final String gender;
  final void Function(String) onGenderChanged;
  final String activityLevel;
  final void Function(String) onActivityChanged;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final AppLocalizations l;

  const _BodyInfoPage({
    required this.weightCtrl,
    required this.targetWeightCtrl,
    required this.heightCtrl,
    required this.ageCtrl,
    required this.gender,
    required this.onGenderChanged,
    required this.activityLevel,
    required this.onActivityChanged,
    required this.onBack,
    required this.onNext,
    required this.l,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.profile_title,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),

          _buildField(l.profile_currentWeight, weightCtrl),
          const SizedBox(height: 16),
          _buildField(l.profile_targetWeight, targetWeightCtrl),
          const SizedBox(height: 16),
          _buildField(l.profile_height, heightCtrl),
          const SizedBox(height: 16),
          _buildField(l.profile_age, ageCtrl, isInt: true),
          const SizedBox(height: 20),

          Text(l.profile_gender,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'male', label: Text(l.profile_male)),
              ButtonSegment(value: 'female', label: Text(l.profile_female)),
            ],
            selected: {gender},
            onSelectionChanged: (s) => onGenderChanged(s.first),
          ),
          const SizedBox(height: 20),

          Text(l.profile_activityLevel,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          _ActivitySelector(
            value: activityLevel,
            onChanged: onActivityChanged,
            l: l,
          ),
          const SizedBox(height: 32),

          Row(
            children: [
              OutlinedButton(onPressed: onBack, child: Text(l.onboarding_back)),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                    onPressed: onNext, child: Text(l.onboarding_next)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl,
      {bool isInt = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: isInt
          ? TextInputType.number
          : const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
    );
  }
}

class _ActivitySelector extends StatelessWidget {
  final String value;
  final void Function(String) onChanged;
  final AppLocalizations l;

  const _ActivitySelector(
      {required this.value,
      required this.onChanged,
      required this.l});

  @override
  Widget build(BuildContext context) {
    final options = [
      ('sedentary', l.profile_sedentary),
      ('light', l.profile_light),
      ('moderate', l.profile_moderate),
      ('active', l.profile_active),
    ];

    return Column(
      children: options.map((opt) {
        return RadioListTile<String>(
          dense: true,
          title: Text(opt.$2, style: const TextStyle(fontSize: 14)),
          value: opt.$1,
          groupValue: value,
          activeColor: const Color(0xFF4CAF50),
          onChanged: (v) => onChanged(v!),
        );
      }).toList(),
    );
  }
}

class _SchedulePage extends StatelessWidget {
  final TimeOfDay wakeTime;
  final TimeOfDay sleepTime;
  final TimeOfDay workStart;
  final TimeOfDay workEnd;
  final VoidCallback onPickWake;
  final VoidCallback onPickSleep;
  final VoidCallback onPickWorkStart;
  final VoidCallback onPickWorkEnd;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final AppLocalizations l;

  const _SchedulePage({
    required this.wakeTime,
    required this.sleepTime,
    required this.workStart,
    required this.workEnd,
    required this.onPickWake,
    required this.onPickSleep,
    required this.onPickWorkStart,
    required this.onPickWorkEnd,
    required this.onBack,
    required this.onNext,
    required this.l,
  });

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.profile_wakeTime.split(' ').first,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),

          _TimeRow(
            label: l.profile_wakeTime,
            value: _fmt(wakeTime),
            onTap: onPickWake,
          ),
          _TimeRow(
            label: l.profile_sleepTime,
            value: _fmt(sleepTime),
            onTap: onPickSleep,
          ),
          _TimeRow(
            label: l.profile_workStart,
            value: _fmt(workStart),
            onTap: onPickWorkStart,
          ),
          _TimeRow(
            label: l.profile_workEnd,
            value: _fmt(workEnd),
            onTap: onPickWorkEnd,
          ),

          const Spacer(),

          Row(
            children: [
              OutlinedButton(onPressed: onBack, child: Text(l.onboarding_back)),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                    onPressed: onNext, child: Text(l.onboarding_next)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _TimeRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4CAF50))),
          const SizedBox(width: 8),
          const Icon(Icons.access_time, color: Color(0xFF4CAF50)),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _SummaryPage extends StatelessWidget {
  final TextEditingController weightCtrl;
  final TextEditingController targetWeightCtrl;
  final TextEditingController heightCtrl;
  final TextEditingController ageCtrl;
  final String gender;
  final String activityLevel;
  final VoidCallback onBack;
  final VoidCallback onFinish;
  final AppLocalizations l;
  final String locale;

  const _SummaryPage({
    required this.weightCtrl,
    required this.targetWeightCtrl,
    required this.heightCtrl,
    required this.ageCtrl,
    required this.gender,
    required this.activityLevel,
    required this.onBack,
    required this.onFinish,
    required this.l,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    final weight = double.tryParse(weightCtrl.text) ?? 75;
    final targetWeight = double.tryParse(targetWeightCtrl.text) ?? 65;
    final height = double.tryParse(heightCtrl.text) ?? 170;
    final age = int.tryParse(ageCtrl.text) ?? 22;

    final tempProfile = UserProfile(
      currentWeight: weight,
      targetWeight: targetWeight,
      height: height,
      age: age,
      gender: gender,
      activityLevel: activityLevel,
      wakeTime: '07:00',
      sleepTime: '23:00',
      workStart: '09:00',
      workEnd: '17:00',
      dailyCalorieTarget: 0,
      dailyProteinTarget: 0,
      dailyCarbsTarget: 0,
      dailyFatTarget: 0,
    );

    final calories = CalorieCalculator.calculateTargetCalories(tempProfile);
    final bmr = CalorieCalculator.calculateBMR(tempProfile).round();
    final tdee = CalorieCalculator.calculateTDEE(tempProfile).round();
    final macros = CalorieCalculator.calculateMacros(calories);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '✓ Ready!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          _StatCard(label: l.bmr_label, value: '$bmr kcal'),
          _StatCard(label: l.tdee_label, value: '$tdee kcal'),
          _StatCard(label: l.target_calories, value: '$calories kcal',
              highlight: true),
          const SizedBox(height: 16),

          Text(l.macros_title,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _MacroChip(
                    label: l.meals_protein,
                    value: '${macros.protein}g',
                    color: Colors.blue.shade400),
              ),
              Expanded(
                child: _MacroChip(
                    label: l.meals_carbs,
                    value: '${macros.carbs}g',
                    color: Colors.orange.shade400),
              ),
              Expanded(
                child: _MacroChip(
                    label: l.meals_fat,
                    value: '${macros.fat}g',
                    color: Colors.red.shade300),
              ),
            ],
          ),

          const SizedBox(height: 32),
          Row(
            children: [
              OutlinedButton(onPressed: onBack, child: Text(l.onboarding_back)),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                    onPressed: onFinish,
                    child: Text(l.onboarding_finish)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StatCard(
      {required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: highlight ? const Color(0xFF4CAF50) : null,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    color: highlight ? Colors.white : null,
                    fontWeight: FontWeight.w500)),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: highlight ? Colors.white : const Color(0xFF4CAF50))),
          ],
        ),
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MacroChip(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 18, color: color)),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
