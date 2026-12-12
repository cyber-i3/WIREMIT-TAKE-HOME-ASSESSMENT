import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wm_ui/wm_ui.dart';

import 'settings_cubit.dart';

/// Appearance override and, later, the debug switches for the mocks.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<SettingsCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.screen,
          vertical: WmSpacing.lg,
        ),
        children: [
          Semantics(
            header: true,
            child: Text(
              'Appearance',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: WmSpacing.sm),
          RadioGroup<ThemeMode>(
            groupValue: themeMode,
            onChanged: (mode) {
              if (mode != null) context.read<SettingsCubit>().setThemeMode(mode);
            },
            child: const Column(
              children: [
                RadioListTile(value: ThemeMode.system, title: Text('Use device setting')),
                RadioListTile(value: ThemeMode.light, title: Text('Light')),
                RadioListTile(value: ThemeMode.dark, title: Text('Dark')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
