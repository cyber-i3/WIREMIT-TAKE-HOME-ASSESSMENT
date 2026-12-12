import 'package:flutter/material.dart';

import '../features/settings/settings_screen.dart';
import 'placeholder_screen.dart';

/// Route names for flows A and B. Kept as constants so screens never
/// hard-code strings.
abstract final class AppRoutes {
  static const dashboard = '/';
  static const cardDetails = '/card';
  static const walletConfirm = '/wallet/confirm';
  static const walletAdded = '/wallet/added';
  static const identityDocument = '/identity/document';
  static const identityLiveness = '/identity/liveness';
  static const identityLivenessFailed = '/identity/liveness-failed';
  static const identityReview = '/identity/review';
  static const identitySubmitted = '/identity/submitted';
  static const settings = '/settings';
  static const gallery = '/gallery';
}

/// Plain Navigator 1.0 routing: the app has two short linear flows, so a
/// routing package would add a dependency without adding much.
Route<void> onGenerateRoute(RouteSettings settings) {
  final Widget page = switch (settings.name) {
    AppRoutes.settings => const SettingsScreen(),
    _ => PlaceholderScreen(title: settings.name ?? 'Unknown'),
  };
  return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
}
