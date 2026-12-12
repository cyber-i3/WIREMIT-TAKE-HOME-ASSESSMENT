import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/debug/debug_flags.dart';
import '../domain/models.dart';
import '../domain/repositories.dart';
import 'dashboard_dto.dart';

/// Reads the bundled JSON after a fake network delay.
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
      // Parse off the UI thread (1,000 items).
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
