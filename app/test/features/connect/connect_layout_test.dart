import 'package:chameleon/chameleon.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';

/// The connect screen at the window sizes the app opens at and the smallest
/// it may be shrunk to, with an emulated device and a bootloader in the list.
void main() {
  const List<Size> sizes = <Size>[
    Size(1040, 680),
    Size(390, 844),
    Size(320, 640),
  ];

  for (final Size size in sizes) {
    testWidgetsApp('the connect screen lays out at ${size.width.toInt()} by '
        '${size.height.toInt()}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpTestAppWithScanner(
        tester,
        const StaticScanner(<DiscoveredDevice>[
          FakeScanner.emulatedUltra,
          FakeScanner.emulatedBootloader,
        ]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);
      expect(find.text('Connect a device'), findsOneWidget);
      expect(find.text(FakeScanner.emulatedUltra.name), findsOneWidget);
      expect(find.text(FakeScanner.emulatedBootloader.name), findsOneWidget);
      expect(find.text('Recover'), findsOneWidget, reason: 'bootloader row');
    });
  }
}
