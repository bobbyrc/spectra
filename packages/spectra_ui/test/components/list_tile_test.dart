import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

void main() {
  testWidgets('a value ends at the row edge, before the trailing', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 400,
        height: 100,
        child: const SpectraListTile(title: 'Mode', value: 'Emulator'),
      ),
    );
    final Rect row = tester.getRect(find.byType(SpectraListTile));
    final Rect value = tester.getRect(find.text('Emulator'));
    expect(value.right, row.right - 16);
    expect(
      tester.getTopLeft(find.text('Mode')).dx,
      lessThan(value.left),
      reason: 'the title keeps the left side',
    );
  });
}
