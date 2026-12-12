import 'package:flutter/material.dart';

import '../features/gallery/gallery_screen.dart';
import '../features/settings/settings_screen.dart';
import 'placeholder_screen.dart';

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

// Two short linear flows, so plain Navigator routes are enough.
Route<void> onGenerateRoute(RouteSettings settings) {
  final Widget page = switch (settings.name) {
    AppRoutes.settings => const SettingsScreen(),
    AppRoutes.gallery => const GalleryScreen(),
    _ => PlaceholderScreen(title: settings.name ?? 'Unknown'),
  };
  return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
}
