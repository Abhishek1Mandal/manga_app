import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final pureBlack = ref.watch(pureBlackThemeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.phone_android)),
            ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
            ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
          ],
          selected: {mode},
          onSelectionChanged: (selection) {
            ref.read(themeModeProvider.notifier).state = selection.first;
            ref.read(pureBlackThemeProvider.notifier).state = false;
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Pure black dark theme'),
          subtitle: const Text('Use a black background on OLED displays.'),
          value: pureBlack,
          onChanged: (value) {
            ref.read(pureBlackThemeProvider.notifier).state = value;
            ref.read(themeModeProvider.notifier).state = value ? ThemeMode.dark : mode;
          },
        ),
        const Divider(height: 32),
        const ListTile(title: Text('Application'), subtitle: Text('Manga App migration foundation · Phase 1')),
        const ListTile(title: Text('About'), subtitle: Text('A cross-platform migration foundation. Original Kotatsu-Redo features are being ported incrementally.')),
      ]),
    );
  }
}
