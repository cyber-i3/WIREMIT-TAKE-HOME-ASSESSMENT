import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import '../features/card/card_details_screen.dart';
import '../features/gallery/gallery_screen.dart';
import '../features/home/home_shell.dart';
import '../features/identity/document_screen.dart';
import '../features/identity/liveness_screen.dart';
import '../features/identity/review_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/wallet/wallet_flow_screen.dart';
import 'placeholder_screen.dart';

abstract final class AppRoutes {
  static const dashboard = '/';
  static const cardDetails = '/card';
  static const walletConfirm = '/wallet/confirm';
  static const identityDocument = '/identity/document';
  static const identityLiveness = '/identity/liveness';
  static const identityReview = '/identity/review';
  static const identitySubmitted = '/identity/submitted';
  static const settings = '/settings';
  static const gallery = '/gallery';
}

// Two short linear flows, so plain Navigator routes are enough.
Route<void> onGenerateRoute(RouteSettings settings) {
  final Widget page = switch (settings.name) {
    AppRoutes.dashboard => const HomeShell(),
    AppRoutes.cardDetails => const CardDetailsScreen(),
    AppRoutes.walletConfirm => const WalletFlowScreen(),
    AppRoutes.identityDocument => const DocumentScreen(),
    AppRoutes.identityLiveness => const LivenessScreen(),
    AppRoutes.identityReview => const ReviewScreen(),
    AppRoutes.identitySubmitted => const SubmittedScreen(),
    AppRoutes.settings => const SettingsScreen(),
    AppRoutes.gallery => const GalleryScreen(),
    _ => PlaceholderScreen(title: settings.name ?? 'Unknown'),
  };
  return _WmPageRoute(builder: (_) => page, settings: settings);
}

/// Standard page transition, but at the 200 ms motion token instead of
/// Material's 300 ms, and no animation when reduce motion is on.
class _WmPageRoute extends MaterialPageRoute<void> {
  _WmPageRoute({required super.builder, super.settings});

  @override
  Duration get transitionDuration => WmMotion.duration;

  @override
  Duration get reverseTransitionDuration => WmMotion.duration;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
