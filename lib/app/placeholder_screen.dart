import 'package:flutter/material.dart';

import 'routes.dart';

/// Temporary stand-in for screens that are not built yet, so navigation can
/// be wired end to end from day one.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
          ),
        ],
      ),
      body: Center(child: Text('$title is coming soon')),
    );
  }
}
