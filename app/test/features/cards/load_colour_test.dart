import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/app.dart';
import 'package:spectra/features/cards/state/load_to_slot_controller.dart';
import 'package:spectra/features/slots/slots.dart';

import '../../support/app_harness.dart';
import 'card_fixtures.dart';

void main() {
  testWidgetsApp(
    'a load whose sheet closes mid-write still records its colour',
    (tester) async {
      useDesktopSurface(tester);
      await pumpTestApp(tester, transport: (_) => FakeDevice());
      await connectToEmulator(tester);
      keepAlive(tester, slotViewsProvider);
      await pumpFrames(tester);

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(SpectraRoot)),
        listen: false,
      );
      final ProviderSubscription<Object?> listener = container.listen(
        slotLoaderProvider,
        (_, _) {},
      );
      final Future<void> pending = container
          .read(slotLoaderProvider.notifier)
          .load(
            slotIndex: 2,
            type: TagType.mifare1k,
            bytes: classic1kFilled(),
            name: 'Office badge',
            fallbackLabel: 'MIFARE Classic 1K',
            color: 0xFF334455,
          );
      // The sheet goes away while the device write is on the wire.
      listener.close();
      await pumpFrames(tester, count: 30);
      await pending;
      await pumpFrames(tester);

      expect(readProvider(tester, slotViewsProvider)[2].color, 0xFF334455);
    },
  );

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
