import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra_ui/spectra_ui.dart';

/// The card drawn for one grid slot (`slotCard-<n>`), for asserting its
/// selection, colour or off state.
SpectraCardFace gridFace(WidgetTester tester, int number) =>
    tester.widget<SpectraCardFace>(
      find.descendant(
        of: find.byKey(Key('slotCard-$number')),
        matching: find.byType(SpectraCardFace),
      ),
    );

/// The card drawn in the open picker for one slot (`pickSlot-<n>`).
SpectraCardFace pickFace(WidgetTester tester, int number) =>
    tester.widget<SpectraCardFace>(
      find.descendant(
        of: find.byKey(Key('pickSlot-$number')),
        matching: find.byType(SpectraCardFace),
      ),
    );
