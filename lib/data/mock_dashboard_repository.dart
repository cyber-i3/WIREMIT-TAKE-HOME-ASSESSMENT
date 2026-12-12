import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/debug/debug_flags.dart';
import '../domain/models.dart';
import '../domain/repositories.dart';
import 'dashboard_dto.dart';

/// Loads the dashboard from a JSON file bundled with the app, after a
/// simulated network delay. The debug flag makes it fail so the error state
/// can be shown.
class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({
    required this.bundle,
    required this.flags,
    this.delay = const Duration(milliseconds: 900),
    this.assetPath = 'assets/data/dashboard.json',
  });

  final AssetBundle bundle;
  final DebugFlags flags;
  final Duration delay;
  final String assetPath;

  @override
  Future<DashboardData> load() async {
    await Future<void>.delayed(delay);
    if (flags.failDashboard) {
      throw const DashboardLoadException('Simulated failure (debug switch)');
    }
    try {
      final raw = await bundle.loadString(assetPath, cache: false);
      // Decoding and mapping 1,000 items runs on a background isolate so it
      // cannot drop frames while the skeleton is animating.
      return await compute(_parse, raw);
    } on FormatException catch (error) {
      throw DashboardLoadException('Bad dashboard data: ${error.message}');
    }
  }
}

DashboardData _parse(String raw) {
  final json = jsonDecode(raw);
  if (json is! Map<String, Object?>) {
    throw const FormatException('Expected a JSON object at the root');
  }
  return DashboardDto.fromJson(json).toDomain();
}
