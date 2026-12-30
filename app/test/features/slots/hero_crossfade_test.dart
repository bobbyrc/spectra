import 'package:chameleon/chameleon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;

import '../../support/app_harness.dart';

/// Slot 4 (index 3) is filled and enabled, so a tap on it makes it live.
FakeFirmware _firmwareWithSlot4() {
  final FakeFirmware firmware = FakeFirmware();
  firmware.slots[3]
    ..hfType = TagType.ntag215
    ..hfEnabled = true
    ..hfNick = 'Parcel locker';
  return firmware;
}

void main() {
  testWidgetsApp(
    'the outgoing hero fades while only the incoming one is read',
    (tester) async {
      useDesktopSurface(tester);
      await tester.pumpWidget(
        testApp(transport: (_) => FakeDevice(firmware: _firmwareWithSlot4())),
      );
      await connectToEmulator(tester);
      await openSlots(tester);
      expect(find.byKey(const ValueKey<int>(0)), findsOneWidget);

      await tester.tap(find.byKey(const Key('slotCard-4')));
      // Step until the switcher swaps the hero, then read it half-way through
      // the medium duration (220 ms / 2 = 110 ms).
      for (
        int i = 0;
        i < 200 && find.byKey(const ValueKey<int>(3)).evaluate().isEmpty;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(find.byKey(const ValueKey<int>(3)), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 110));

      expect(
        find.byKey(const ValueKey<int>(0)),
        findsOneWidget,
        reason: 'outgoing hero still fading',
      );
      expect(
        find.byKey(const ValueKey<int>(3)),
        findsOneWidget,
        reason: 'incoming hero',
      );
      // Only the incoming hero is in the semantics tree and reachable by tap.
      expect(
        find.ancestor(
          of: find.byKey(const ValueKey<int>(0)),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
      expect(
        find.ancestor(
          of: find.byKey(const ValueKey<int>(3)),
          matching: find.byType(ExcludeSemantics),
        ),
        findsNothing,
      );

      await pumpFrames(
        tester,
        count: 20,
        step: const Duration(milliseconds: 50),
      );
      expect(find.byKey(const ValueKey<int>(0)), findsNothing);
      expect(find.byKey(const ValueKey<int>(3)), findsOneWidget);
    },
  );

  testWidgetsApp('with reduced motion the hero changes at once', (
    tester,
  ) async {
    useDesktopSurface(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(
      testApp(transport: (_) => FakeDevice(firmware: _firmwareWithSlot4())),
    );
    await connectToEmulator(tester);
    await openSlots(tester);

    await tester.tap(find.byKey(const Key('slotCard-4')));
    for (
      int i = 0;
      i < 200 && find.byKey(const ValueKey<int>(3)).evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    // On the swap frame itself, with no fade left to wait for.
    expect(find.byKey(const ValueKey<int>(0)), findsNothing);
    expect(find.byKey(const ValueKey<int>(3)), findsOneWidget);
  });
}
