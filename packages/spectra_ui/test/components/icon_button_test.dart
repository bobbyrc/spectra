import 'package:flutter_test/flutter_test.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

void main() {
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
