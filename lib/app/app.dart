import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wm_ui/wm_ui.dart';

import '../features/settings/settings_cubit.dart';
import 'dependencies.dart';
import 'routes.dart';

class WiremitApp extends StatelessWidget {
  const WiremitApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: dependencies,
      child: BlocProvider(
        create: (_) => SettingsCubit(dependencies.store),
        child: BlocBuilder<SettingsCubit, ThemeMode>(
          builder: (context, themeMode) => MaterialApp(
            title: 'Wiremit',
            debugShowCheckedModeBanner: false,
            themeMode: themeMode,
            theme: WmTheme.light(),
            darkTheme: WmTheme.dark(),
            initialRoute: AppRoutes.dashboard,
            onGenerateRoute: onGenerateRoute,
          ),
        ),
      ),
    );
  }
}
