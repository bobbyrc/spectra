import 'package:chameleon/chameleon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import 'support.dart';

/// The Phase 5 gate on a real engine: edit and save a slot in emulator
/// mode. No hardware is touched, and none is needed.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('edit and save a slot on the emulator', (tester) async {
    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await tester.pump();

    Future<void> settle([int frames = 20]) => pumpFrames(tester, count: frames);

    await tester.tap(find.text(FakeScanner.emulatedUltra.name));
    await settle(30);
    expect(find.byType(SpectraAppShell), findsOneWidget);

    await tester.tap(find.text('Slots').last);
    await settle();
    for (int n = 1; n <= 8; n++) {
      expect(find.byKey(Key('slotCard-$n')), findsOneWidget, reason: 'slot $n');
    }

    await tester.tap(find.byKey(const Key('editSlot-3')));
    await settle();

    await tester.enterText(find.byType(SpectraTextField).first, 'Front door');
    await tester.pump();
    await tester.tap(find.text('Save name').first);
    await settle();

    await tester.tap(find.text('Make live'));
    await settle();

    await tester.tap(find.byType(BackButton));
    await settle();

    expect(find.text('Front door'), findsWidgets);
    expect(
      tester
          .widget<SpectraCardFace>(
            find.descendant(
              of: find.byKey(const Key('slotCard-3')),
              matching: find.byType(SpectraCardFace),
            ),
          )
          .selected,
      isTrue,
    );
  });
}
