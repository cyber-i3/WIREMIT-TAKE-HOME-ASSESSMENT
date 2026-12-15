import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/dependencies.dart';
import '../../app/routes.dart';
import '../dashboard/dashboard_cubit.dart';
import 'settings_cubit.dart';

/// Profile tab: appearance, the debug switches and the component gallery.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<SettingsCubit>().state;
    final flags = context.read<AppDependencies>().debugFlags;

    return Scaffold(
      appBar: AppBar(title: const WmScreenTitle('Profile')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: WmSpacing.lg),
        children: [
          const _Heading('Appearance'),
          RadioGroup<ThemeMode>(
            groupValue: themeMode,
            onChanged: (mode) {
              if (mode != null) {
                context.read<SettingsCubit>().setThemeMode(mode);
              }
            },
            child: const Column(
              children: [
                RadioListTile(
                  value: ThemeMode.system,
                  title: Text('Use device setting'),
                ),
                RadioListTile(value: ThemeMode.light, title: Text('Light')),
                RadioListTile(value: ThemeMode.dark, title: Text('Dark')),
              ],
            ),
          ),
          const SizedBox(height: WmSpacing.lg),
          const _Heading('Demo controls'),
          // ListenableBuilder rebuilds the switches when a flag changes.
          ListenableBuilder(
            listenable: flags,
            builder: (context, _) => Column(
              children: [
                SwitchListTile(
                  title: const Text('Make the dashboard fail to load'),
                  subtitle: const Text('Reloads the dashboard straight away'),
                  value: flags.failDashboard,
                  onChanged: (value) {
                    flags.failDashboard = value;
                    context.read<DashboardCubit>().load();
                  },
                ),
                SwitchListTile(
                  title: const Text('Make a liveness check fail'),
                  value: flags.failLiveness,
                  onChanged: (value) => flags.failLiveness = value,
                ),
                SwitchListTile(
                  title: const Text('Card not eligible for wallets'),
                  value: flags.cardNotEligible,
                  onChanged: (value) => flags.cardNotEligible = value,
                ),
              ],
            ),
          ),
          const SizedBox(height: WmSpacing.xl),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: WmSpacing.screen),
            child: WmButton(
              label: 'Component gallery',
              variant: WmButtonVariant.secondary,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.gallery),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WmSpacing.screen,
        WmSpacing.sm,
        WmSpacing.screen,
        WmSpacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}
