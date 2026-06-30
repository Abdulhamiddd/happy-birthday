import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final provider = context.watch<AppProvider>();
    final profile = provider.profile;

    return Scaffold(
      appBar: AppBar(title: Text(l.settings_title)),
      body: ListView(
        children: [
          // Language section
          _SectionHeader(title: l.settings_language),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'en',
                  label: Text(l.english),
                  icon: const Text('🇬🇧'),
                ),
                ButtonSegment(
                  value: 'ru',
                  label: Text(l.russian),
                  icon: const Text('🇷🇺'),
                ),
              ],
              selected: {provider.locale},
              onSelectionChanged: (s) => provider.setLocale(s.first),
            ),
          ),

          const Divider(),

          // Profile section
          _SectionHeader(title: l.settings_profile),
          if (profile != null) ...[
            _ProfileTile(
                icon: Icons.monitor_weight,
                label: l.profile_currentWeight,
                value: '${profile.currentWeight} kg'),
            _ProfileTile(
                icon: Icons.flag,
                label: l.profile_targetWeight,
                value: '${profile.targetWeight} kg'),
            _ProfileTile(
                icon: Icons.height,
                label: l.profile_height,
                value: '${profile.height} cm'),
            _ProfileTile(
                icon: Icons.cake,
                label: l.profile_age,
                value: '${profile.age}'),
            _ProfileTile(
              icon: Icons.person,
              label: l.profile_gender,
              value: profile.gender == 'male'
                  ? l.profile_male
                  : l.profile_female,
            ),
            _ProfileTile(
              icon: Icons.directions_run,
              label: l.profile_activityLevel,
              value: _activityLabel(profile.activityLevel, l),
            ),
            _ProfileTile(
                icon: Icons.wb_sunny,
                label: l.profile_wakeTime,
                value: profile.wakeTime),
            _ProfileTile(
                icon: Icons.bedtime,
                label: l.profile_sleepTime,
                value: profile.sleepTime),

            ListTile(
              leading:
                  const Icon(Icons.edit, color: Color(0xFF4CAF50)),
              title: Text(l.settings_profile),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showEditProfile(context, provider, l),
            ),
          ],

          const Divider(),

          // Notifications section
          _SectionHeader(title: l.settings_notifications),
          _NotifToggle(
            label: l.settings_notif_meals,
            icon: Icons.restaurant,
            value: provider.notifConfig.meals,
            onChanged: (v) => provider.updateNotifConfig(
              provider.notifConfig.copyWith(meals: v),
            ),
          ),
          _NotifToggle(
            label: l.settings_notif_water,
            icon: Icons.water_drop,
            value: provider.notifConfig.water,
            onChanged: (v) => provider.updateNotifConfig(
              provider.notifConfig.copyWith(water: v),
            ),
          ),
          _NotifToggle(
            label: l.settings_notif_movement,
            icon: Icons.self_improvement,
            value: provider.notifConfig.movement,
            onChanged: (v) => provider.updateNotifConfig(
              provider.notifConfig.copyWith(movement: v),
            ),
          ),
          _NotifToggle(
            label: l.settings_notif_sleep,
            icon: Icons.bedtime,
            value: provider.notifConfig.sleep,
            onChanged: (v) => provider.updateNotifConfig(
              provider.notifConfig.copyWith(sleep: v),
            ),
          ),
          _NotifToggle(
            label: l.settings_notif_exercise,
            icon: Icons.fitness_center,
            value: provider.notifConfig.exercise,
            onChanged: (v) => provider.updateNotifConfig(
              provider.notifConfig.copyWith(exercise: v),
            ),
          ),
          _NotifToggle(
            label: l.settings_notif_weighin,
            icon: Icons.monitor_weight,
            value: provider.notifConfig.weighIn,
            onChanged: (v) => provider.updateNotifConfig(
              provider.notifConfig.copyWith(weighIn: v),
            ),
          ),

          const Divider(),

          // About
          _SectionHeader(title: l.settings_about),
          ListTile(
            leading:
                const Icon(Icons.info_outline, color: Color(0xFF4CAF50)),
            title: const Text('FitTrack Weekly'),
            subtitle: Text(l.settings_version),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _activityLabel(String level, AppLocalizations l) {
    switch (level) {
      case 'sedentary':
        return l.profile_sedentary;
      case 'light':
        return l.profile_light;
      case 'moderate':
        return l.profile_moderate;
      case 'active':
        return l.profile_active;
      default:
        return level;
    }
  }

  void _showEditProfile(
      BuildContext context, AppProvider provider, AppLocalizations l) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: const _EditProfileScreen(),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade500,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: const Color(0xFF4CAF50), size: 20),
      title: Text(label,
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
      trailing: Text(value,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
    );
  }
}

class _NotifToggle extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotifToggle({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon, color: const Color(0xFF4CAF50)),
      title: Text(label),
      value: value,
      activeColor: const Color(0xFF4CAF50),
      onChanged: onChanged,
    );
  }
}

class _EditProfileScreen extends StatefulWidget {
  const _EditProfileScreen();

  @override
  State<_EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<_EditProfileScreen> {
  late TextEditingController _weightCtrl;
  late TextEditingController _targetCtrl;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppProvider>().profile;
    _weightCtrl = TextEditingController(
        text: profile?.currentWeight.toString() ?? '');
    _targetCtrl = TextEditingController(
        text: profile?.targetWeight.toString() ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final provider = context.read<AppProvider>();
    final profile = provider.profile;

    return Scaffold(
      appBar: AppBar(title: Text(l.settings_profile)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _weightCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l.profile_currentWeight),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _targetCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l.profile_targetWeight),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final w = double.tryParse(_weightCtrl.text);
                  final t = double.tryParse(_targetCtrl.text);
                  if (w != null && t != null && profile != null) {
                    await provider.saveProfile(
                        profile.copyWith(
                          currentWeight: w,
                          targetWeight: t,
                        ));
                    if (context.mounted) Navigator.pop(context);
                  }
                },
                child: Text(l.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
