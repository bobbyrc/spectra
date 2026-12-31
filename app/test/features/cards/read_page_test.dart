import 'dart:typed_data';

import 'package:chameleon/chameleon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra/core/errors/problem_view.dart';
import 'package:spectra/features/cards/cards.dart';
import 'package:spectra/features/cards/ui/card_face_frame.dart';
import 'package:spectra/features/slots/slots.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../support/app_harness.dart';

FakeDevice deviceWithCard({bool present = true}) {
  final FakeFirmware firmware = FakeFirmware();
  if (present) {
    firmware.present(
      FakeMf1Card.classic1k(
        uid: Uint8List.fromList(<int>[0xDE, 0xAD, 0xBE, 0xEF]),
      ),
    );
  }
  return FakeDevice(firmware: firmware);
}

/// A 1K whose sector 5 has neither key, so four of its blocks cannot be
/// read: the partial dump the save sheet has to warn about (R33).
FakeDevice deviceWithPartlyLockedCard() {
  final FakeFirmware firmware = FakeFirmware();
  final FakeMf1Card card = FakeMf1Card.classic1k(
    uid: Uint8List.fromList(<int>[0xDE, 0xAD, 0xBE, 0xEF]),
  );
  card.keys.remove(FakeMf1Card.keyId(5, KeyType.a));
  card.keys.remove(FakeMf1Card.keyId(5, KeyType.b));
  firmware.present(card);
  return FakeDevice(firmware: firmware);
}

Future<void> openRead(
  WidgetTester tester,
  FakeDevice device, {
  Size size = const Size(1200, 1600),
}) async {
  useDesktopSurface(tester, size: size);
  await pumpTestApp(tester, transport: (_) => device);
  await connectToEmulator(tester);
  await tester.tap(find.text('Cards').last);
  await pumpFrames(tester, count: 10);
  await tester.tap(find.text('Read a card'));
  await pumpFrames(tester, count: 10);
}

void main() {
  testWidgetsApp('the idle screen offers an HF and an LF scan', (tester) async {
    await openRead(tester, deviceWithCard());
    expect(find.byType(ReadPage), findsOneWidget);
    expect(find.text('Scan high frequency'), findsOneWidget);
    expect(find.text('Scan low frequency'), findsOneWidget);
    expect(find.byType(SpectraProgressIndicator), findsNothing);
  });

  testWidgetsApp('a successful read shows the card and offers a save', (
    tester,
  ) async {
    await openRead(tester, deviceWithCard());
    await tester.tap(find.text('Scan high frequency'));
    await pumpFrames(tester, count: 40);

    // The face and the Type row both name the product, and the UID is spaced.
    expect(find.text('MIFARE Classic 1K'), findsNWidgets(2));
    expect(find.text('DE AD BE EF'), findsNWidgets(2));
    expect(find.textContaining('mifare1k'), findsNothing);
    expect(find.text('Save to library'), findsOneWidget);
    expect(find.text('Read again'), findsOneWidget);
    expect(
      find.byType(SpectraProgressIndicator),
      findsNothing,
      reason: 'the read is over',
    );
  });

  testWidgetsApp(
    'the result face fills a phone and is 304 px on a wide window',
    (tester) async {
      await openRead(tester, deviceWithCard(), size: const Size(390, 844));
      await tester.tap(find.text('Scan high frequency'));
      await pumpFrames(tester, count: 40);
      final Finder face = find.descendant(
        of: find.byType(CardFaceFrame),
        matching: find.byType(SpectraCardFace),
      );
      expect(
        tester.getSize(face).width,
        tester.getSize(find.byType(CardFaceFrame)).width,
      );
      expect(tester.getSize(face).width, greaterThan(304));
    },
  );

  testWidgetsApp('the result face is 304 px on an 800 px window', (
    tester,
  ) async {
    await openRead(tester, deviceWithCard(), size: const Size(800, 600));
    await tester.tap(find.text('Scan high frequency'));
    await pumpFrames(tester, count: 40);
    final Finder face = find.descendant(
      of: find.byType(CardFaceFrame),
      matching: find.byType(SpectraCardFace),
    );
    expect(tester.getSize(face).width, 304);
  });

  testWidgetsApp('the key row keeps its Change button 6 px inside the row', (
    tester,
  ) async {
    await openRead(tester, deviceWithCard());
    expect(
      find.ancestor(
        of: find.widgetWithText(SpectraButton, 'Change'),
        matching: find.byWidgetPredicate(
          (Widget w) =>
              w is Padding &&
              w.padding == const EdgeInsets.symmetric(vertical: 6),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgetsApp('the save sheet warns that a partial dump is zero-filled', (
    tester,
  ) async {
    await openRead(tester, deviceWithPartlyLockedCard());
    await tester.tap(find.text('Scan high frequency'));
    await pumpFrames(tester, count: 60);

    expect(
      find.text(
        '4 of 64 blocks could be read. Sectors with no known key are blank.',
      ),
      findsNothing,
      reason: 'the result summary counts what was read, not what was not',
    );

    await tester.tap(find.text('Save to library'));
    await pumpFrames(tester);

    expect(
      find.descendant(
        of: find.byType(SpectraBottomSheet),
        matching: find.text(
          '4 blocks could not be read. They are saved as zeros.',
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.byWidgetPredicate(
        (Widget w) => w is SpectraIcon && w.glyph == SpectraGlyph.close,
      ),
    );
    await pumpFrames(tester);
  });

  testWidgetsApp('a complete dump gets no partial warning in the save sheet', (
    tester,
  ) async {
    await openRead(tester, deviceWithCard());
    await tester.tap(find.text('Scan high frequency'));
    await pumpFrames(tester, count: 60);
    await tester.tap(find.text('Save to library'));
    await pumpFrames(tester);

    expect(find.textContaining('could not be read'), findsNothing);
    await tester.tap(
      find.byWidgetPredicate(
        (Widget w) => w is SpectraIcon && w.glyph == SpectraGlyph.close,
      ),
    );
    await pumpFrames(tester);
  });

  testWidgetsApp('an empty field shows the catalog message', (tester) async {
    await openRead(tester, deviceWithCard(present: false));
    await tester.tap(find.text('Scan high frequency'));
    await pumpFrames(tester, count: 30);

    expect(find.byType(ProblemView), findsOneWidget);
    expect(
      find.textContaining('No high-frequency card was found'),
      findsOneWidget,
    );

    await tester.tap(find.text('Try again'));
    await pumpFrames(tester, count: 5);
    expect(find.byType(ProblemView), findsNothing);
  });

  testWidgetsApp('a running dump shows progress and a cancel', (tester) async {
    final FakeDevice device = deviceWithCard();
    device.latency = const Duration(milliseconds: 5);
    await openRead(tester, device);

    await tester.tap(find.text('Scan high frequency'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(SpectraProgressIndicator), findsOneWidget);

    await pumpFrames(tester, count: 60);
    expect(find.byType(SpectraProgressIndicator), findsNothing);
  });

  group('quick emulate', () {
    testWidgetsApp('emulates a just-read card in one step', (tester) async {
      useDesktopSurface(tester);
      // No transport override: the production factory gives the emulated
      // device its scripted cards (`core/emulator/demo_cards.dart`).
      await pumpTestApp(tester);
      await connectToEmulator(tester);
      keepAlive(tester, slotViewsProvider);
      await tester.tap(find.text('Cards').last);
      await pumpFrames(tester);
      await tester.tap(find.text('Read a card'));
      await pumpFrames(tester);
      await tester.tap(find.text('Scan high frequency'));
      await pumpFrames(tester, count: 40);

      await tester.tap(find.text('Emulate this card'));
      await pumpFrames(tester);
      await tester.tap(pickerSlot(2));
      await pumpFrames(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(SpectraBottomSheet),
          matching: find.text('Load'),
        ),
      );
      await pumpFrames(tester, count: 30);
      await tester.tap(
        find.descendant(
          of: find.byType(SpectraBottomSheet),
          matching: find.text('Close'),
        ),
      );
      await pumpFrames(tester);

      final List<SlotView> views = readProvider(tester, slotViewsProvider);
      expect(views[1].slot.hfType, TagType.mifare1k);
      expect(views[1].slot.hfEnabled, isTrue);
      expect(views[1].isActive, isTrue);
    });
  });
}
