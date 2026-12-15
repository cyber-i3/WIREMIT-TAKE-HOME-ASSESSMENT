import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wm_ui/wm_ui.dart';

import '../domain/models.dart';

import '../features/account/account_status_cubit.dart';
import '../features/dashboard/dashboard_cubit.dart';
import '../features/identity/identity_flow_cubit.dart';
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
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(dependencies.store)),
          BlocProvider(create: (_) => AccountStatusCubit(dependencies.store)),
          // App level, so the dashboard, activity and card screens share it.
          BlocProvider(
            create: (_) => DashboardCubit(
              dependencies.dashboardRepository,
              dependencies.store,
            )..load(started: dependencies.firstDashboardLoad),
          ),
          // App level, so screens 4 to 6 share the captures.
          BlocProvider(
            create: (context) => IdentityFlowCubit(
              store: dependencies.imageStore,
              repository: dependencies.identityRepository,
              onSubmitted: () => context.read<AccountStatusCubit>().setIdentity(
                IdentityStatus.inReview,
              ),
            ),
          ),
        ],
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
