import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

void main() {
  _sizeTests();
  testWidgets('tap calls onPressed and the label is the semantics name', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      spectraHarness(
        child: SpectraIconButton(
          glyph: SpectraGlyph.close,
          label: 'Close',
          onPressed: () => taps++,
        ),
      ),
    );
    expect(find.bySemanticsLabel('Close'), findsOneWidget);
    await tester.tap(find.byType(SpectraIconButton));
    expect(taps, 1);
  });

  testWidgets('a null onPressed makes the button inert', (tester) async {
    await tester.pumpWidget(
      spectraHarness(
        child: const SpectraIconButton(
          glyph: SpectraGlyph.trash,
          label: 'Delete',
          onPressed: null,
        ),
      ),
    );
    expect(find.bySemanticsLabel('Delete'), findsOneWidget);
    await tester.tap(find.byType(SpectraIconButton));
    expect(tester.takeException(), isNull);
  });
}

void _setScreen(WidgetTester tester, double width) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 800);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _sizeTests() {
  testWidgets('default size is 44 on a phone and 32 from the breakpoint up', (
    tester,
  ) async {
    for (final (double width, double expected) in <(double, double)>[
      (390, 44),
      (1040, 32),
    ]) {
      _setScreen(tester, width);
      await tester.pumpWidget(
        spectraHarness(
          child: SpectraIconButton(
            glyph: SpectraGlyph.close,
            label: 'Close',
            onPressed: () {},
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(SpectraIconButton)),
        Size(expected, expected),
        reason: 'width $width',
      );
    }
  });

  testWidgets('an explicit size wins over the breakpoint default', (
    tester,
  ) async {
    _setScreen(tester, 390);
    await tester.pumpWidget(
      spectraHarness(
        child: SpectraIconButton(
          glyph: SpectraGlyph.close,
          label: 'Close',
          size: 28,
          onPressed: () {},
        ),
      ),
    );
    expect(tester.getSize(find.byType(SpectraIconButton)), const Size(28, 28));
  });
}
