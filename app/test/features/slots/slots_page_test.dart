import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra/core/errors/problem_view.dart';
import 'package:spectra/features/slots/state/slot_editor_controller.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../support/app_harness.dart';
import 'slot_faces.dart';

void main() {
  _tapCardTests();
  _phoneStripTests();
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

  testWidgetsApp('a second make-live is ignored while the first is in flight', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final FakeFirmware firmware = FakeFirmware();
    _moreFilled(firmware);
    firmware.slots[4]
      ..hfType = TagType.ntag215
      ..hfEnabled = true
      ..hfNick = 'Second';
    final FakeDevice device = FakeDevice(firmware: firmware);

    await tester.pumpWidget(testApp(transport: (_) => device));
    await connectToEmulator(tester);
    await openSlots(tester);

    device.stallWrites();
    await tester.tap(find.byKey(const Key('slotCard-4')));
    await tester.pump();
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byKey(const Key('slotCard-4'))),
    );
    expect(container.read(slotEditorProvider(3)).isLoading, isTrue);

    final int writesBefore = device.writes.length;
    await tester.tap(find.byKey(const Key('slotCard-5')));
    await tester.pump();
    expect(
      device.writes.length,
      writesBefore,
      reason: 'second tap sent nothing',
    );

    device.releaseWrites();
    await pumpFrames(tester, count: 20, step: const Duration(milliseconds: 50));
  });

  testWidgetsApp('a refused make-live shows the problem and keeps the marker', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final FakeFirmware firmware = FakeFirmware();
    _moreFilled(firmware);
    final FakeDevice device = FakeDevice(firmware: firmware);

    await tester.pumpWidget(testApp(transport: (_) => device));
    await connectToEmulator(tester);
    await openSlots(tester);

    // The device refuses the next write, which is SET_ACTIVE_SLOT.
    device.failNextWrite();
    await tester.tap(find.byKey(const Key('slotCard-4')));
    await pumpFrames(tester, count: 20, step: const Duration(milliseconds: 50));

    expect(find.byType(ProblemView), findsOneWidget);
    expect(gridFace(tester, 1).selected, isTrue, reason: 'marker did not move');
    expect(gridFace(tester, 4).selected, isFalse);
  });
}

void _phoneStripTests() {
  testWidgetsApp(
    'on a phone the pencil clears a long name and taps 44 square',
    (tester) async {
      useDesktopSurface(tester, size: const Size(390, 844));
      const String nick = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ abcdef';
      final FakeFirmware firmware = FakeFirmware();
      _moreFilled(firmware);
      firmware.slots[3].hfNick = nick;
      final FakeDevice device = FakeDevice(firmware: firmware);

      await tester.pumpWidget(testApp(transport: (_) => device));
      await connectToEmulator(tester);
      await openSlots(tester);

      final Finder pencil = find.byKey(const Key('editSlot-4'));
      expect(tester.getSize(pencil), const Size(44, 44));
      final Rect glyph = tester.getRect(
        find.descendant(of: pencil, matching: find.byType(SpectraIcon)),
      );
      final Rect name = tester.getRect(find.textContaining(nick));
      expect(
        name.right,
        lessThan(glyph.left),
        reason: 'name ends before glyph',
      );

      // Tapping the strip beside the pencil makes the slot live...
      await tester.tapAt(name.centerLeft + const Offset(4, 0));
      await pumpFrames(
        tester,
        count: 20,
        step: const Duration(milliseconds: 50),
      );
      expect(firmware.activeSlot, 3);

      // ...and the pencil itself still opens that slot's editor.
      await openSlot(tester, 4);
      expect(find.text('Slot 4'), findsWidgets);
    },
  );
}
