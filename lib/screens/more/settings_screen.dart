import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../main.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const List<_ThemeOption> _themeOptions = [
    _ThemeOption(mode: ThemeMode.system, label: 'System', icon: Icons.phone_android_outlined),
    _ThemeOption(mode: ThemeMode.light, label: 'Light', icon: Icons.light_mode_outlined),
    _ThemeOption(mode: ThemeMode.dark, label: 'Dark', icon: Icons.dark_mode_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeMode = context.watch<ThemeModeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Appearance', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Theme', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: _themeOptions
                        .map((o) => ButtonSegment<ThemeMode>(
                              value: o.mode,
                              icon: Icon(o.icon),
                              label: Text(o.label),
                            ))
                        .toList(),
                    selected: {themeMode.mode},
                    onSelectionChanged: (modes) {
                      if (modes.isNotEmpty) themeMode.setMode(modes.first);
                    },
                    showSelectedIcon: false,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Support', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.help_outline, color: colorScheme.primary),
                  title: const Text('Help Center'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                ListTile(
                  leading: Icon(Icons.chat_outlined, color: colorScheme.primary),
                  title: const Text('Contact Us'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'Aariva v1.0.0',
              style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeOption {
  final ThemeMode mode;
  final String label;
  final IconData icon;
  const _ThemeOption({required this.mode, required this.label, required this.icon});
}
