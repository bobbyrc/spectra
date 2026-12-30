import 'package:flutter_test/flutter_test.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

void main() {
  testWidgets('shows a value with its mono line under it', (tester) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 500,
        height: 300,
        child: const SpectraFieldList(
          fields: <SpectraField>[
            SpectraField('High frequency', 'MIFARE Classic 1K', mono: '4F2A'),
          ],
        ),
      ),
    );
    expect(find.text('High frequency'), findsOneWidget);
    expect(find.text('MIFARE Classic 1K'), findsOneWidget);
    expect(find.text('4F2A'), findsOneWidget);
  });

  testWidgets('a field with neither value nor mono reads Empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 500,
        height: 300,
        child: const SpectraFieldList(
          fields: <SpectraField>[SpectraField('Low frequency', null)],
        ),
      ),
    );
    expect(find.text('Empty'), findsOneWidget);
  });

  testWidgets('a mono-only field shows the mono line as its value', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 500,
        height: 300,
        child: const SpectraFieldList(
          fields: <SpectraField>[SpectraField('ID', null, mono: '4F2A')],
        ),
      ),
    );
    expect(find.text('4F2A'), findsOneWidget);
    expect(find.text('Empty'), findsNothing);
  });
}
