import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

Color _pillColor(WidgetTester tester, int index) {
  final DecoratedBox box = tester
      .widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(SpectraSlotLights),
          matching: find.byType(DecoratedBox),
        ),
      )
      .elementAt(index);
  return (box.decoration as BoxDecoration).color!;
}

void main() {
  const Color red = Color(0xFFE5484D);
  const Color blue = Color(0xFF0090FF);

  testWidgets('one pill per slot; the live pill is full colour', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        child: const SpectraSlotLights(
          colors: <Color?>[red, null, blue],
          live: 2,
          semanticsLabel: 'Active slot 3',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Active slot 3'), findsOneWidget);
    expect(_pillColor(tester, 0), red.withValues(alpha: 0.38));
    expect(_pillColor(tester, 2), blue);
    expect(_pillColor(tester, 1), SpectraColors.light.borderStrong);
  });

  testWidgets('a null live colour shows textMuted; no live shows all dimmed', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        child: const SpectraSlotLights(
          colors: <Color?>[null, red],
          live: 0,
          semanticsLabel: 'lights',
        ),
      ),
    );
    expect(_pillColor(tester, 0), SpectraColors.light.textMuted);
    expect(_pillColor(tester, 1), red.withValues(alpha: 0.38));

    await tester.pumpWidget(
      spectraHarness(
        child: const SpectraSlotLights(
          colors: <Color?>[red, blue],
          live: null,
          semanticsLabel: 'lights',
        ),
      ),
    );
    expect(_pillColor(tester, 0), red.withValues(alpha: 0.38));
    expect(_pillColor(tester, 1), blue.withValues(alpha: 0.38));
  });
}
