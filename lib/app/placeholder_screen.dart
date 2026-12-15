import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import 'routes.dart';

/// Temporary screen until the real ones are built.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: WmScreenTitle(title),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
          ),
        ],
      ),
      body: Center(child: Text('$title is coming soon')),
    );
  }
}
