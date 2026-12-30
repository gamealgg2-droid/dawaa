import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final settings = state.settings;
    final strings = state.strings;

    return Scaffold(
      appBar: AppBar(title: Text(strings.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  secondary: const Icon(
                    Icons.volume_up_rounded,
                    color: AppTheme.primaryBlue,
                    size: 28,
                  ),
                  title: Text(
                    strings.soundSetting,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(strings.soundSubtitle),
                  value: settings.soundEnabled,
                  activeColor: AppTheme.calmGreen,
                  onChanged: (val) => state.updateSettings(
                    settings.copyWith(soundEnabled: val),
                  ),
                ),
                const Divider(height: 1, indent: 18, endIndent: 18),
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  secondary: const Icon(
                    Icons.vibration_rounded,
                    color: AppTheme.primaryBlue,
                    size: 28,
                  ),
                  title: Text(
                    strings.vibrationSetting,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(strings.vibrationSubtitle),
                  value: settings.vibrationEnabled,
                  activeColor: AppTheme.calmGreen,
                  onChanged: (val) => state.updateSettings(
                    settings.copyWith(vibrationEnabled: val),
                  ),
                ),
                const Divider(height: 1, indent: 18, endIndent: 18),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  leading: const Icon(
                    Icons.language_rounded,
                    color: AppTheme.primaryBlue,
                    size: 28,
                  ),
                  title: Text(
                    strings.languageSetting,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'ar', label: Text('العربية')),
                      ButtonSegment(value: 'en', label: Text('EN')),
                    ],
                    selected: {settings.languageCode},
                    onSelectionChanged: (sel) {
                      state.updateSettings(
                        settings.copyWith(languageCode: sel.first),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Test Notification Button
          ElevatedButton.icon(
            onPressed: () async {
              await state.sendTestNotification();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(strings.testNotificationSent)),
                );
              }
            },
            icon: const Icon(Icons.notifications_active_rounded, size: 24),
            label: Text(strings.testNotification),
          ),
          const SizedBox(height: 20),

          // Helpful info cards
          _InfoBanner(
            icon: Icons.repeat_rounded,
            text: strings.repeatInfo,
          ),
          const SizedBox(height: 12),
          _InfoBanner(
            icon: Icons.offline_pin_rounded,
            text: strings.offlineInfo,
          ),
        ],
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoBanner({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlueLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryBlue, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppTheme.primaryBlueDark,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
