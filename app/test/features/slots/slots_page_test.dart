import 'package:chameleon/chameleon.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import 'slot_faces.dart';

void main() {
  testWidgetsApp('the grid shows eight slots with the active one marked', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    await openSlots(tester);

    for (int n = 1; n <= 8; n++) {
      expect(find.byKey(Key('slotCard-$n')), findsOneWidget, reason: 'slot $n');
    }
    // Slot 1 is live and on: its card is selected, and it is named after
    // its type, with the device's ID on the hero.
    expect(gridFace(tester, 1).selected, isTrue);
    expect(gridFace(tester, 1).off, isFalse);
    expect(gridFace(tester, 2).selected, isFalse);
    // Slot 2 is empty on the fake: no card, just its number.
    expect(find.byKey(const Key('editSlot-2')), findsOneWidget);
    expect(find.text('Empty'), findsWidgets);
    expect(find.text('Fake 1K'), findsWidgets);
    expect(find.text('MIFARE Classic 1K'), findsWidgets);
    expect(find.text('EM410x'), findsWidgets);
  });
}
