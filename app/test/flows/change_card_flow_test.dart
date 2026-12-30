import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra/core/errors/problem_view.dart';
import 'package:spectra/features/cards/cards.dart';
import 'package:spectra/features/cards/state/saved_cards_provider.dart'
    show cardColors;
import 'package:spectra/features/cards/ui/card_picker.dart';
import 'package:spectra/features/cards/ui/saved_card_face.dart';
import 'package:spectra/features/slots/slots.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/app_harness.dart';

Finder _inSheet(Finder matching) =>
    find.descendant(of: find.byType(SpectraBottomSheet), matching: matching);

/// The slot the emulated device has active, read from the same provider the
/// slot grid draws from.
SlotView _activeView(WidgetTester tester) => readProvider(
  tester,
  slotViewsProvider,
).firstWhere((SlotView view) => view.isActive);

/// Spec 7.7 step 5 from the Slots side: "Change card" on the live slot picks
/// a saved card and loads it there. Emulator mode, no hardware.
void main() {
  testWidgetsApp('Change card loads the picked card into the live slot', (
    tester,
  ) async {
    useDesktopSurface(tester);
    await pumpTestApp(tester);
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);
    keepAlive(tester, savedCardsProvider);

    // Save a card with a non-default colour (swatch 3, the red one).
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.tap(find.text('Cards').last);
    await pumpFrames(tester);
    await tester.tap(find.text('Read a card'));
    await pumpFrames(tester);
    await tester.tap(find.text('Scan high frequency'));
    await pumpFrames(tester, count: 40);
    await tester.tap(find.text('Save to library'));
    await pumpFrames(tester);
    await tester.enterText(
      _inSheet(find.widgetWithText(SpectraTextField, 'Name')),
      'Gym key',
    );
    await tester.tap(_inSheet(find.bySemanticsLabel('Colour 3')));
    await pumpFrames(tester);
    await tester.tap(_inSheet(find.text('Save')));
    await pumpFrames(tester, count: 20);
    semantics.dispose();
    final int red = cardColors[2];

    // Change card on the live slot.
    final int liveIndex = _activeView(tester).index;
    await openSlots(tester);
    await tester.ensureVisible(find.text('Change card'));
    await pumpFrames(tester);
    await tester.tap(find.text('Change card'));
    await pumpFrames(tester);
    await tester.tap(
      find.byWidgetPredicate(
        (Widget w) => w is SavedCardFace && w.card.name == 'Gym key',
      ),
    );
    await pumpFrames(tester);
    await tester.tap(_inSheet(find.text('Load')));
    await pumpFrames(tester, count: 40);
    await tester.tap(_inSheet(find.text('Close')));
    await pumpFrames(tester);

    final SlotView after = readProvider(tester, slotViewsProvider)[liveIndex];
    expect(after.nickname, 'Gym key');
    expect(after.color, red);
  });

  testWidgetsApp('dismissing the picker leaves the live slot unchanged', (
    tester,
  ) async {
    useDesktopSurface(tester);
    await pumpTestApp(tester);
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);
    keepAlive(tester, savedCardsProvider);

    // A card in the library, so the picker opens with something to pick.
    await tester.tap(find.text('Cards').last);
    await pumpFrames(tester);
    await tester.tap(find.text('Read a card'));
    await pumpFrames(tester);
    await tester.tap(find.text('Scan high frequency'));
    await pumpFrames(tester, count: 40);
    await tester.tap(find.text('Save to library'));
    await pumpFrames(tester);
    await tester.enterText(
      _inSheet(find.widgetWithText(SpectraTextField, 'Name')),
      'Office badge',
    );
    await tester.tap(_inSheet(find.text('Save')));
    await pumpFrames(tester, count: 20);

    final SlotView before = _activeView(tester);
    await openSlots(tester);
    await tester.ensureVisible(find.text('Change card'));
    await pumpFrames(tester);
    await tester.tap(find.text('Change card'));
    await pumpFrames(tester);
    expect(_inSheet(find.byType(CardPicker)), findsOneWidget);

    // Dismiss by tapping the scrim outside the dialog.
    await tester.tapAt(const Offset(5, 5));
    await pumpFrames(tester);

    expect(find.byType(CardPicker), findsNothing);
    expect(find.byType(ProblemView), findsNothing);
    final SlotView after = readProvider(
      tester,
      slotViewsProvider,
    )[before.index];
    expect(after.nickname, before.nickname);
    expect(after.color, before.color);
    expect(after.slot.hfNick, before.slot.hfNick);
  });
}
