import 'dart:typed_data';

import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/session/active_device.dart';
import 'package:spectra/features/cards/state/load_to_slot_controller.dart';
import 'package:spectra/features/slots/slots.dart';

import '../../support/app_harness.dart';
import '../cards/card_fixtures.dart';

/// The read is async, so the provider must be listened to before the pumps
/// that let the fake answer; reading it later would only see the loading
/// state of a provider nothing was watching.
({String? hf, String? lf})? _ids(WidgetTester tester) =>
    readProvider(tester, liveSlotIdsProvider).value;

void main() {
  testWidgetsApp('reloading another card with the same name shows its UID', (
    tester,
  ) async {
    useDesktopSurface(tester);
    await pumpTestApp(tester, transport: (_) => FakeDevice());
    await connectToEmulator(tester);
    keepAlive(tester, liveSlotIdsProvider);
    keepAlive(tester, slotLoaderProvider);
    await pumpFrames(tester);
    final SlotLoader loader = readProvider(tester, slotLoaderProvider.notifier);

    Future<void> load(Uint8List uid) async {
      final Future<void> pending = loader.load(
        slotIndex: 2,
        type: TagType.mifare1k,
        bytes: classic1kFilled(uid: uid),
        name: 'Office badge',
        fallbackLabel: 'MIFARE Classic 1K',
      );
      await pumpFrames(tester, count: 30);
      await pending;
      await pumpFrames(tester, count: 20);
    }

    await load(Uint8List.fromList(<int>[1, 2, 3, 4]));
    expect(_ids(tester)?.hf, '01 02 03 04');

    await load(Uint8List.fromList(<int>[9, 8, 7, 6]));
    expect(_ids(tester)?.hf, '09 08 07 06');
  });

  testWidgetsApp('the live slot reports its HF UID and LF id', (tester) async {
    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    keepAlive(tester, liveSlotIdsProvider);
    await pumpFrames(tester, count: 20);

    final ids = _ids(tester);
    expect(ids?.hf, 'DE AD BE EF');
    expect(ids?.lf, isNotNull);
  });

  testWidgetsApp('firmware that refuses the ID read gives no ID', (
    tester,
  ) async {
    // Dropping the anti-collision read from the fake's capabilities makes it
    // answer NOT_IMPLEMENTED, the way older firmware does.
    final Set<int> capabilities = FakeFirmwareConfig.defaultCapabilities(
      DeviceModel.ultra,
    )..remove(4018);
    await tester.pumpWidget(
      testApp(
        transport: (_) => FakeDevice(
          firmware: FakeFirmware(
            FakeFirmwareConfig(capabilities: capabilities),
          ),
        ),
      ),
    );
    await connectToEmulator(tester);
    keepAlive(tester, liveSlotIdsProvider);
    await pumpFrames(tester, count: 20);

    final ids = _ids(tester);
    expect(ids, isNotNull);
    expect(ids?.hf, isNull);
  });

  testWidgetsApp('no session gives no IDs and no error', (tester) async {
    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    keepAlive(tester, liveSlotIdsProvider);
    await pumpFrames(tester, count: 20);

    readProvider(tester, activeDeviceProvider.notifier).select(null);
    await pumpFrames(tester, count: 20);

    final ids = _ids(tester);
    expect(ids?.hf, isNull);
    expect(ids?.lf, isNull);
    expect(
      readProvider(tester, liveSlotIdsProvider),
      isA<AsyncData<dynamic>>(),
    );
  });
}
