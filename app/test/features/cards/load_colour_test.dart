import 'package:chameleon/chameleon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/cards/state/load_to_slot_controller.dart';
import 'package:spectra/features/slots/slots.dart';

import '../../support/app_harness.dart';
import 'card_fixtures.dart';

void main() {
  testWidgetsApp(
    'a load records its colour, and a load without one clears it',
    (tester) async {
      useDesktopSurface(tester);
      await pumpTestApp(tester, transport: (_) => FakeDevice());
      await connectToEmulator(tester);
      keepAlive(tester, slotLoaderProvider);
      keepAlive(tester, slotViewsProvider);
      await pumpFrames(tester);
      final SlotLoader loader = readProvider(
        tester,
        slotLoaderProvider.notifier,
      );

      Future<void> load(int? color) async {
        final Future<void> pending = loader.load(
          slotIndex: 2,
          type: TagType.mifare1k,
          bytes: classic1kFilled(),
          name: 'Office badge',
          fallbackLabel: 'MIFARE Classic 1K',
          color: color,
        );
        await pumpFrames(tester, count: 30);
        await pending;
        await pumpFrames(tester);
      }

      await load(0xFF334455);
      expect(readProvider(tester, slotViewsProvider)[2].color, 0xFF334455);

      await load(null);
      expect(readProvider(tester, slotViewsProvider)[2].color, isNull);
    },
  );
}
