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
      return await compute(_parse, (raw, DateTime.now()));
    } on FormatException catch (error) {
      throw DashboardLoadException('Bad dashboard data: ${error.message}');
    }
  }
}

DashboardData _parse((String, DateTime) input) {
  final (raw, now) = input;
  final json = jsonDecode(raw);
  if (json is! Map<String, Object?>) {
    throw const FormatException('Expected a JSON object at the root');
  }
  final data = DashboardDto.fromJson(json).toDomain();
  return _anchorToNow(data, now);
}

// The seed data has fixed dates. Shift them so the newest item is about an
// hour old, otherwise "Today" would never show up.
DashboardData _anchorToNow(DashboardData data, DateTime now) {
  if (data.activity.isEmpty) return data;
  final newest = data.activity.first.occurredAt;
  final shift = now.subtract(const Duration(hours: 1)).difference(newest);
  return DashboardData(
    customer: data.customer,
    balance: data.balance,
    card: data.card,
    activity: [
      for (final a in data.activity)
        Activity(
          id: a.id,
          title: a.title,
          kind: a.kind,
          amount: a.amount,
          status: a.status,
          occurredAt: a.occurredAt.add(shift),
        ),
    ],
  );
}
