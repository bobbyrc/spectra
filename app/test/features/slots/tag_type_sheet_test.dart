import 'dart:ui' show Tristate;

import 'package:chameleon/chameleon.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';

void main() {
  testWidgetsApp('the sheet marks the current tag type as selected', (
    tester,
  ) async {
    useDesktopSurface(tester);

    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    await openSlots(tester);
    await openSlot(tester, 1);
    await tester.tap(find.text('Tag type').first);
    await pumpFrames(tester);

    final SemanticsHandle semantics = tester.ensureSemantics();
    // The row's label is a child node; the row's own node carries the flag.
    bool selectedOn(String label) =>
        tester
            .getSemantics(find.text(label).last)
            .parent!
            .getSemanticsData()
            .flagsCollection
            .isSelected ==
        Tristate.isTrue;

    // Slot 1 holds MIFARE Classic 1K; another type in the list is not chosen.
    expect(selectedOn('MIFARE Classic 1K'), isTrue);
    expect(selectedOn('EM410x'), isFalse);
    semantics.dispose();
  });
}
