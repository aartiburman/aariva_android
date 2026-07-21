import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../services/content_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const List<_ThemeOption> _themeOptions = [
    _ThemeOption(mode: ThemeMode.system, label: 'System', icon: Icons.phone_android_outlined),
    _ThemeOption(mode: ThemeMode.light, label: 'Light', icon: Icons.light_mode_outlined),
    _ThemeOption(mode: ThemeMode.dark, label: 'Dark', icon: Icons.dark_mode_outlined),
  ];

  Future<void> _showContent(String title) async {
    showDialog(
      context: context,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    try {
      final data = title == 'Privacy Policy'
          ? await ContentService().getPrivacyPolicy()
          : title == 'Terms & Conditions'
              ? await ContentService().getTermsAndCondition()
              : await ContentService().getAboutUs();
      final Map? dataMap = data['data'] is Map ? data['data'] as Map : null;
      final content = dataMap?['content']?.toString() ?? dataMap?['description']?.toString() ?? data['content']?.toString() ?? data['description']?.toString() ?? '';
      if (!context.mounted) return;
      Navigator.of(context).pop();
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(child: Text(content, style: Theme.of(ctx).textTheme.bodyMedium)),
          actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close'))],
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load $title'), behavior: SnackBarBehavior.floating),
      );
    }
  }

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
          Text('Information', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.info_outline, color: colorScheme.primary),
                  title: const Text('About Us'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showContent('About Us'),
                ),
                Divider(height: 1, indent: 16, endIndent: 16, color: colorScheme.outlineVariant),
                ListTile(
                  leading: Icon(Icons.description_outlined, color: colorScheme.primary),
                  title: const Text('Terms & Conditions'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showContent('Terms & Conditions'),
                ),
                Divider(height: 1, indent: 16, endIndent: 16, color: colorScheme.outlineVariant),
                ListTile(
                  leading: Icon(Icons.privacy_tip_outlined, color: colorScheme.primary),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showContent('Privacy Policy'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                Text(
                  'Aariva v1.0.0',
                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Text(
                  'Made with ❤️',
                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant.withAlpha(150)),
                ),
              ],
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
