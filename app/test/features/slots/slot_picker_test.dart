import 'package:chameleon/chameleon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra/features/connect/connect.dart';
import 'package:spectra/features/slots/slots.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../support/app_harness.dart';
import 'slot_faces.dart';

void main() {
  testWidgetsApp('the picker resolves to the chosen wire index', (
    tester,
  ) async {
    useDesktopSurface(tester);

    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    await openSlots(tester);

    int? chosen;
    final BuildContext context = tester.element(find.byType(SlotsPage));
    final Future<int?> pending = showSlotPicker(context).then((int? i) {
      chosen = i;
      return i;
    });
    await pumpFrames(tester);

    expect(find.text('Choose a slot'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SpectraBottomSheet),
        matching: find.byType(SpectraCardFace),
      ),
      findsNWidgets(8),
    );

    await tester.tap(pickerSlot(5));
    await pumpFrames(tester);
    await pending;
    expect(chosen, 4, reason: 'the fifth tile in the sheet is wire index 4');
  });

  testWidgetsApp('dismissing the picker resolves to null', (tester) async {
    useDesktopSurface(tester);

    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    await openSlots(tester);

    final BuildContext context = tester.element(find.byType(SlotsPage));
    final Future<int?> pending = showSlotPicker(context);
    await pumpFrames(tester);
    await tester.tap(
      find.byWidgetPredicate(
        (Widget w) => w is SpectraIcon && w.glyph == SpectraGlyph.close,
      ),
    );
    await pumpFrames(tester);
    expect(await pending, isNull);
  });

  testWidgetsApp('isSelectable greys out the slots a caller cannot use', (
    tester,
  ) async {
    useDesktopSurface(tester);

    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    await openSlots(tester);

    final BuildContext context = tester.element(find.byType(SlotsPage));
    final Future<int?> pending = showSlotPicker(
      context,
      // Only the seeded slot 0 has an HF type.
      isSelectable: (SlotView v) => v.slot.hfType != TagType.undefined,
    );
    await pumpFrames(tester);

    expect(pickFace(tester, 1).onTap, isNotNull);
    expect(pickFace(tester, 2).onTap, isNull);

    await tester.tap(
      find.byWidgetPredicate(
        (Widget w) => w is SpectraIcon && w.glyph == SpectraGlyph.close,
      ),
    );
    await pumpFrames(tester);
    await pending;
  });

  testWidgetsApp(
    'showSlotPicker shows the empty-state copy with nothing connected',
    (tester) async {
      await pumpTestAppWithNoDevices(tester);
      await tester.pump();
      await tester.pump();

      final BuildContext context = tester.element(find.byType(ConnectPage));
      final Future<int?> pending = showSlotPicker(context);
      await pumpFrames(tester);

      expect(find.text('Connect a device to see its slots.'), findsOneWidget);

      await tester.tap(
        find.byWidgetPredicate(
          (Widget w) => w is SpectraIcon && w.glyph == SpectraGlyph.close,
        ),
      );
      await pumpFrames(tester);
      await pending;
    },
  );

  testWidgetsApp('an unselectable slot keeps the device\'s active marker', (
    tester,
  ) async {
    useDesktopSurface(tester);

    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    await openSlots(tester);

    final BuildContext context = tester.element(find.byType(SlotsPage));
    // Slot 0 is the device's active slot; this caller cannot use it.
    final Future<int?> pending = showSlotPicker(
      context,
      isSelectable: (SlotView v) => v.index != 0,
    );
    await pumpFrames(tester);

    final SpectraCardFace first = pickFace(tester, 1);
    expect(first.onTap, isNull, reason: 'not on offer to this caller');
    expect(first.selected, isTrue, reason: 'still the active slot');
    expect(first.off, isFalse);
    expect(
      find.descendant(
        of: find.byKey(const Key('pickSlot-1')),
        matching: find.text('Disabled'),
      ),
      findsNothing,
      reason: 'unselectable is this caller\'s restriction, not the slot\'s',
    );

    await tester.tap(
      find.byWidgetPredicate(
        (Widget w) => w is SpectraIcon && w.glyph == SpectraGlyph.close,
      ),
    );
    await pumpFrames(tester);
    await pending;
  });
}
