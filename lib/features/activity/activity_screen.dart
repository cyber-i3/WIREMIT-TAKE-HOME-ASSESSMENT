import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wm_ui/wm_ui.dart';

import '../dashboard/dashboard_cubit.dart';
import 'activity_row.dart';

/// All 1,000 activity items.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DashboardCubit>().state;
    final activity = state.data?.activity;
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const WmScreenTitle('Activity')),
      body: switch (activity) {
        null when state.status == LoadStatus.failure => Center(
          child: Padding(
            padding: const EdgeInsets.all(WmSpacing.screen),
            child: WmButton(
              label: 'Try again',
              onPressed: context.read<DashboardCubit>().load,
            ),
          ),
        ),
        null => ListView(
          padding: const EdgeInsets.all(WmSpacing.screen),
          children: [
            for (var i = 0; i < 8; i++) ...[
              const WmSkeleton(height: 48),
              const SizedBox(height: WmSpacing.md),
            ],
          ],
        ),
        final items => RefreshIndicator(
          onRefresh: context.read<DashboardCubit>().refresh,
          // builder only builds the rows on screen, so 1,000 items scroll
          // as smoothly as 10.
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) =>
                ActivityRow(activity: items[index], now: now),
          ),
        ),
      },
    );
  }
}
