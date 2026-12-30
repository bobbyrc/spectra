import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/session/active_device.dart';
import 'package:spectra/features/slots/slots.dart';

import '../../support/app_harness.dart';

/// The read is async, so the provider must be listened to before the pumps
/// that let the fake answer; reading it later would only see the loading
/// state of a provider nothing was watching.
({String? hf, String? lf})? _ids(WidgetTester tester) =>
    readProvider(tester, liveSlotIdsProvider).value;

void main() {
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
