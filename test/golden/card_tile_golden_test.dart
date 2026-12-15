import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

import '../test_support.dart';

void main() {
  setUpAll(loadPoppins);

  Widget tile(ThemeData theme) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    home: Scaffold(
      // Unbounded height, like the list the tile sits in on the card screen.
      body: UnconstrainedBox(
        child: RepaintBoundary(
          key: const Key('golden'),
          child: Container(
            width: 360,
            padding: const EdgeInsets.all(WmSpacing.lg),
            color: theme.scaffoldBackgroundColor,
            child: const WmCardTile(
              number: '•••• •••• •••• 4417',
              expiry: '08/29',
              holderName: 'RUDO MOYO',
              semanticLabel: 'Wiremit Visa card ending 4417',
              badge: 'In Google Wallet',
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('card tile, light', (tester) async {
    await tester.pumpWidget(tile(WmTheme.light()));
    await expectLater(
      find.byKey(const Key('golden')),
      matchesGoldenFile('goldens/card_tile_light.png'),
    );
  });

  testWidgets('card tile, dark', (tester) async {
    await tester.pumpWidget(tile(WmTheme.dark()));
    await expectLater(
      find.byKey(const Key('golden')),
      matchesGoldenFile('goldens/card_tile_dark.png'),
    );
  });
}
