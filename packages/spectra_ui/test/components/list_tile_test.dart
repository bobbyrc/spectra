
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

  testWidgets('a row with a switch is 48 high, as one without is', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 400,
        height: 200,
        child: Column(
          children: <Widget>[
            const SpectraListTile(title: 'Plain'),
            SpectraListTile(
              title: 'Switched',
              trailing: Switch(value: true, onChanged: (_) {}),
            ),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byType(SpectraListTile).at(0)).height, 48);
    expect(tester.getSize(find.byType(SpectraListTile).at(1)).height, 48);
    final Size toggle = tester.getSize(find.byType(Switch));
    expect(toggle.height, greaterThanOrEqualTo(24));
    expect(toggle.width, greaterThanOrEqualTo(24));
  });

  testWidgets('a short value is not cut at 350 px', (tester) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 350,
        height: 100,
        child: const SizedBox(
          width: 350,
          child: SpectraListTile(
            title: 'Tag type',
            value: 'MIFARE Classic 1K',
            trailing: SpectraIcon(SpectraGlyph.chevronRight),
          ),
        ),
      ),
    );
    final RenderParagraph value = tester.renderObject(
      find.text('MIFARE Classic 1K'),
    );
    expect(value.didExceedMaxLines, isFalse);
    expect(tester.getRect(find.text('Tag type')).width, greaterThan(0));
  });

  testWidgets('a long value takes 60% and the title keeps 40% of the row', (
    tester,
  ) async {
    const String long =
        'A very long value that cannot possibly fit on one line at this width';
    await tester.pumpWidget(
      spectraHarness(
        width: 350,
        height: 100,
        child: const SizedBox(
          width: 350,
          child: SpectraListTile(title: 'Tag type', value: long),
        ),
      ),
    );
    final Rect row = tester.getRect(find.byType(SpectraListTile));
    // The row's inner width is the row less the 16 px side padding.
    final double inner = row.width - 32;
    expect(
      tester.getRect(find.text(long)).width,
      closeTo(0.6 * inner - SpectraSpacing.md, 1),
    );
    // The title's own slot, not its text, keeps at least 40% of the row.
    final Rect slot = tester.getRect(
      find
          .ancestor(of: find.text('Tag type'), matching: find.byType(Expanded))
          .first,
    );
    expect(slot.width, greaterThanOrEqualTo(0.4 * inner));
  });

  testWidgets('values in two rows end on the same right edge', (tester) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 350,
        height: 200,
        child: const SizedBox(
          width: 350,
          child: Column(
            children: <Widget>[
              SpectraListTile(title: 'Mode', value: 'Emulator'),
              SpectraListTile(title: 'Theme', value: 'Match the system'),
            ],
          ),
        ),
      ),
    );
    final Rect row = tester.getRect(find.byType(SpectraListTile).at(0));
    expect(tester.getRect(find.text('Emulator')).right, row.right - 16);
    expect(tester.getRect(find.text('Match the system')).right, row.right - 16);
  });
}
