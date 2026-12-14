import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import '../activity/activity_screen.dart';
import '../../app/placeholder_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../settings/settings_screen.dart';

/// Bottom navigation from the wireframe: Home, Cards, Activity, Profile.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        // IndexedStack keeps each tab's scroll position.
        child: IndexedStack(
          index: _index,
          children: [
            DashboardScreen(
              onSeeAllActivity: () => _select(2),
              onOpenProfile: () => _select(3),
            ),
            const PlaceholderScreen(title: 'Your card'),
            const ActivityScreen(),
            const SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          for (final (glyph, label) in const [
            (WmIconGlyph.home, 'Home'),
            (WmIconGlyph.card, 'Cards'),
            (WmIconGlyph.list, 'Activity'),
            (WmIconGlyph.user, 'Profile'),
          ])
            NavigationDestination(
              icon: WmIcon(glyph, color: c.textSecondary),
              selectedIcon: WmIcon(glyph, color: c.textPrimary),
              label: label,
            ),
        ],
      ),
    );
  }
}
