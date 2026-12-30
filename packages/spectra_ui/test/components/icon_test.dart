import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

void main() {
  testWidgets('every glyph paints without error at 18 and 48 px', (
    tester,
  ) async {
    expect(SpectraGlyph.values, hasLength(22));
    for (final SpectraGlyph glyph in SpectraGlyph.values) {
      for (final double size in <double>[18, 48]) {
        await tester.pumpWidget(
          spectraHarness(child: SpectraIcon(glyph, size: size)),
        );
        expect(tester.takeException(), isNull, reason: '$glyph at $size');
      }
    }
  });

  testWidgets('the glyph is decorative: no semantics node', (tester) async {
    await tester.pumpWidget(
      spectraHarness(child: const SpectraIcon(SpectraGlyph.close)),
    );
    expect(
      find.descendant(
        of: find.byType(SpectraIcon),
        matching: find.byType(Semantics),
      ),
      findsNothing,
    );
  });

  testWidgets('the painter repaints when the glyph or colour changes', (
    tester,
  ) async {
    CustomPaint paintOf(SpectraIcon icon) => tester.widget<CustomPaint>(
      find.descendant(
        of: find.byWidget(icon),
        matching: find.byType(CustomPaint),
      ),
    );

    const SpectraIcon a = SpectraIcon(
      SpectraGlyph.check,
      color: Color(0xFF000000),
    );
    await tester.pumpWidget(spectraHarness(child: a));
    final CustomPainter first = paintOf(a).painter!;
    expect(first.shouldRepaint(first), isFalse);

    const SpectraIcon b = SpectraIcon(
      SpectraGlyph.close,
      color: Color(0xFF000000),
    );
    await tester.pumpWidget(spectraHarness(child: b));
    expect(paintOf(b).painter!.shouldRepaint(first), isTrue);

    const SpectraIcon c = SpectraIcon(
      SpectraGlyph.check,
      color: Color(0xFFFFFFFF),
    );
    await tester.pumpWidget(spectraHarness(child: c));
    expect(paintOf(c).painter!.shouldRepaint(first), isTrue);
  });
}
