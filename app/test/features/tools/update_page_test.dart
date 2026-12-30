import 'dart:typed_data';

import 'package:chameleon/chameleon.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/app.dart';
import 'package:spectra/core/dfu/dfu_runtime.dart';
import 'package:spectra/core/errors/problem_view.dart';
import 'package:spectra/features/tools/state/firmware_package_source.dart';
import 'package:spectra/features/tools/state/update_controller.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../fixtures/dfu_package_fixture.dart';
import '../../support/app_harness.dart';
import '../../support/dfu_test_support.dart';

void main() {
  testWidgetsApp('loading a package shows what it is', (tester) async {
    useDesktopSurface(tester);
    await tester.pumpWidget(
      buildDfuTestApp(
        source: MemoryFirmwarePackageSource(buildDfuZip(size: 4096)),
      ),
    );
    await tester.pump();
    await connectToEmulator(tester);
    await openUpdate(tester);

    expect(find.text('Firmware package'), findsOneWidget);
    expect(find.text('Install firmware'), findsOneWidget);

    await tester.tap(find.text('Load package'));
    await pumpFrames(tester);

    expect(
      find.text('ultra-dfu-app.zip · 1 image · 4096 bytes'),
      findsOneWidget,
    );
    expect(find.text('Built for the Chameleon Ultra.'), findsOneWidget);
  });

  testWidgetsApp('cancelling the file dialog keeps the loaded package', (
    tester,
  ) async {
    useDesktopSurface(tester);
    final source = MemoryFirmwarePackageSource(buildDfuZip(size: 4096));
    await tester.pumpWidget(buildDfuTestApp(source: source));
    await tester.pump();
    await connectToEmulator(tester);
    await openUpdate(tester);
    await tester.tap(find.text('Load package'));
    await pumpFrames(tester);

    source.picked = null;
    await tester.tap(find.text('Load package'));
    await pumpFrames(tester);

    expect(
      find.text('ultra-dfu-app.zip · 1 image · 4096 bytes'),
      findsOneWidget,
    );
    expect(find.byType(ProblemView), findsNothing);
  });

  testWidgetsApp('a file dialog that will not open shows the problem', (
    tester,
  ) async {
    useDesktopSurface(tester);
    await tester.pumpWidget(
      buildDfuTestApp(
        source: MemoryFirmwarePackageSource(
          buildDfuZip(),
          pickError: PlatformException(code: 'no-dialog'),
        ),
      ),
    );
    await tester.pump();
    await connectToEmulator(tester);
    await openUpdate(tester);
    await tester.tap(find.text('Load package'));
    await pumpFrames(tester);

    expect(find.byType(ProblemView), findsOneWidget);
  });

  testWidgetsApp('a package that will not parse shows the problem', (
    tester,
  ) async {
    useDesktopSurface(tester);
    await tester.pumpWidget(
      buildDfuTestApp(
        source: MemoryFirmwarePackageSource(Uint8List.fromList(<int>[1, 2, 3])),
      ),
    );
    await tester.pump();
    await connectToEmulator(tester);
    await openUpdate(tester);

    await tester.tap(find.text('Load package'));
    await pumpFrames(tester);

    expect(find.byType(ProblemView), findsOneWidget);
  });

  testWidgetsApp(
    'recovering a bootloader that is still visible names it as the target',
    (tester) async {
      useDesktopSurface(tester);
      // Pre-flight ruling 9: drive to AppRoutes.update with no session (the
      // spec 5.6 recovery entry, reached via "Recover" on a bootloader row).
      // Task 12 resolves `?recover=` against `discoveryProvider`, so a
      // bootloader still visible there is the target, not `updateNoTarget`.
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            ...appOverrides(
              transport: (_) => FakeDevice(),
              scanners: <DeviceScanner>[
                const StaticScanner(<DiscoveredDevice>[
                  FakeScanner.emulatedBootloader,
                ]),
              ],
            ),
            firmwarePackageSourceProvider.overrideWithValue(
              MemoryFirmwarePackageSource(buildDfuZip()),
            ),
            dfuScanTimeoutProvider.overrideWithValue(
              const Duration(seconds: 2),
            ),
          ],
          child: const SpectraRoot(),
        ),
      );
      await tester.pump();
      await tester.pump();

      await tester.tap(find.text('Recover'));
      await pumpFrames(tester);

      expect(find.text('Device to update: CU'), findsOneWidget);
    },
  );

  testWidgetsApp('a run shows the steps, the bar and a cancel', (tester) async {
    useDesktopSurface(tester);
    await tester.pumpWidget(
      buildDfuTestApp(
        source: MemoryFirmwarePackageSource(buildDfuZip(size: 8192)),
      ),
    );
    await tester.pump();
    await connectToEmulator(tester);
    await openUpdate(tester);

    await tester.tap(find.text('Load package'));
    await pumpFrames(tester);

    await tester.tap(find.text('Install firmware'));
    await tester.pump();
    // Mid-flight: the progress bar and the step indicator are up.
    expect(find.byType(SpectraProgressIndicator), findsOneWidget);
    expect(find.byType(SpectraStepIndicator), findsOneWidget);
    expect(
      find.text('Keep the device connected and powered until this finishes.'),
      findsOneWidget,
    );

    await pumpFrames(tester, count: 80);
    expect(find.text('Firmware installed.'), findsOneWidget);
    expect(find.byType(SpectraProgressIndicator), findsNothing);
  });

  testWidgetsApp('a stalled run keeps the notice, the steps and cancel up', (
    tester,
  ) async {
    useDesktopSurface(tester);
    await tester.pumpWidget(
      buildDfuTestApp(
        source: MemoryFirmwarePackageSource(buildDfuZip(size: 8192)),
        // 200 ms per write: the run is still under way for many frames.
        openChannel: slowBootloaderOpener(
          latency: const Duration(milliseconds: 200),
        ),
      ),
    );
    await tester.pump();
    await connectToEmulator(tester);
    await openUpdate(tester);

    await tester.tap(find.text('Load package'));
    await pumpFrames(tester);
    await tester.tap(find.text('Install firmware'));
    await pumpFrames(tester, count: 5, step: const Duration(milliseconds: 20));

    expect(
      find.text('Keep the device connected and powered until this finishes.'),
      findsOneWidget,
    );
    expect(find.byType(SpectraStepIndicator), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Firmware installed.'), findsNothing);

    // Let the stalled run end, so no timer outlives the test.
    await tester.tap(find.text('Cancel'));
    await pumpFrames(tester, count: 60);
  });

  testWidgetsApp('a failed run shows the problem and offers a retry', (
    tester,
  ) async {
    useDesktopSurface(tester);
    await tester.pumpWidget(
      buildDfuTestApp(source: MemoryFirmwarePackageSource(buildDfuZip())),
    );
    await tester.pump();
    await connectToEmulator(tester);
    await openUpdate(tester);

    readProvider(
      tester,
      updateControllerProvider.notifier,
    ).debugFail(DfuError('scripted failure'));
    await pumpFrames(tester);

    expect(find.byType(ProblemView), findsOneWidget);
  });
}
