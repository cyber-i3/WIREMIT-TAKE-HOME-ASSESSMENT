import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/app/routes.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  Widget app() => MaterialApp(
    theme: WmTheme.light(),
    // Start on a plain page instead of the home shell, which needs the
    // app's cubits.
    initialRoute: '/start',
    onGenerateInitialRoutes: (name) => [
      onGenerateRoute(RouteSettings(name: name)),
    ],
    onGenerateRoute: onGenerateRoute,
  );

  Rect pageRect(WidgetTester tester) =>
      tester.getRect(find.byType(Scaffold).last);

  testWidgets('page transitions use the 200 ms motion token', (tester) async {
    final route = onGenerateRoute(const RouteSettings(name: '/next'));
    expect((route as PageRoute).transitionDuration, WmMotion.duration);
  });

  testWidgets('pages animate in normally', (tester) async {
    await tester.pumpWidget(app());
    final screen = pageRect(tester);

    // Completes when the page is popped, which these tests never do.
    unawaited(
      tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/next'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(pageRect(tester), isNot(screen));
  });

  testWidgets('with reduce motion on, pages appear without moving', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(app());
    final screen = pageRect(tester);

    // Completes when the page is popped, which these tests never do.
    unawaited(
      tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/next'),
    );
    await tester.pump();

    expect(pageRect(tester), screen);
  });
}
