import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra/app.dart';
import 'package:spectra/core/errors/problem_view.dart';
import 'package:spectra/features/slots/state/slot_editor_controller.dart';

import '../../support/app_harness.dart';
import 'slot_faces.dart';

void main() {
  _tapCardTests();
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

void _moreFilled(FakeFirmware firmware) {
  firmware.slots[3]
    ..hfType = TagType.ntag215
    ..hfEnabled = true
    ..hfNick = 'Parcel locker';
}

void _tapCardTests() {
  testWidgetsApp('a filled, enabled card is made live on tap', (tester) async {
    useDesktopSurface(tester);
    final FakeFirmware firmware = FakeFirmware();
    _moreFilled(firmware);

    await tester.pumpWidget(
      testApp(transport: (_) => FakeDevice(firmware: firmware)),
    );
    await connectToEmulator(tester);
    await openSlots(tester);
    expect(gridFace(tester, 1).selected, isTrue);

    await tester.tap(find.byKey(const Key('slotCard-4')));
    await pumpFrames(tester, count: 20, step: const Duration(milliseconds: 50));

    expect(gridFace(tester, 4).selected, isTrue);
    expect(gridFace(tester, 1).selected, isFalse);
    expect(find.byType(BackButton), findsNothing, reason: 'stays on the grid');
  });

  testWidgetsApp('an empty card opens its editor and leaves the live slot', (
    tester,
  ) async {
    useDesktopSurface(tester);

    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    await openSlots(tester);

    await tester.tap(find.byKey(const Key('slotCard-2')));
    await pumpFrames(tester);

    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text('Slot 2'), findsWidgets);
    expect(find.text('Make live'), findsOneWidget);
  });

  testWidgetsApp('the pencil opens the editor without making the slot live', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final FakeFirmware firmware = FakeFirmware();
    _moreFilled(firmware);

    await tester.pumpWidget(
      testApp(transport: (_) => FakeDevice(firmware: firmware)),
    );
    await connectToEmulator(tester);
    await openSlots(tester);

    await tester.tap(find.byKey(const Key('editSlot-4')));
    await pumpFrames(tester);
    expect(find.text('Slot 4'), findsWidgets);

    await tester.tap(find.byType(BackButton));
    await pumpFrames(tester);
    expect(gridFace(tester, 1).selected, isTrue, reason: 'still live');
    expect(gridFace(tester, 4).selected, isFalse);
  });

  testWidgetsApp('a refused make-live shows the problem and keeps the marker', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final FakeFirmware firmware = FakeFirmware();
    _moreFilled(firmware);

    // The editor's make-live is replaced with one the device refuses. The
    // SDK absorbs a single refused write on its own, so the page-level
    // handling is driven here, not through the transport.
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          ...appOverrides(transport: (_) => FakeDevice(firmware: firmware)),
          slotEditorProvider(3).overrideWith(_RefusingEditor.new),
        ],
        child: const SpectraRoot(),
      ),
    );
    await connectToEmulator(tester);
    await openSlots(tester);

    await tester.tap(find.byKey(const Key('slotCard-4')));
    // Let the notifier's first build finish, or its data would overwrite the
    // failure set below.
    await tester.pump();
    // The device refused the make-live: the editor's failure, as `_run` sets it.
    readProvider(
      tester,
      slotEditorProvider(3).notifier,
    ).debugFail(const PortBusy('refused'));
    await pumpFrames(tester);

    expect(find.byType(ProblemView), findsOneWidget);
    expect(gridFace(tester, 1).selected, isTrue, reason: 'marker did not move');
    expect(gridFace(tester, 4).selected, isFalse);
  });
}

/// The editor with its make-live switched off, so the test decides how the
/// change ends (see the refused test).
class _RefusingEditor extends SlotEditor {
  @override
  Future<void> makeActive() async {}
}
