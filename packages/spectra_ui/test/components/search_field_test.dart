import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

void main() {
  testWidgets('typing reports the text and the label names the field', (
    tester,
  ) async {
    String? last;
    await tester.pumpWidget(
      spectraHarness(
        width: 280,
        child: SpectraSearchField(
          label: 'Search cards',
          onChanged: (String value) => last = value,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'mifare');
    expect(last, 'mifare');
  });

  testWidgets('the field is one text field node carrying the label', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      spectraHarness(
        width: 280,
        child: const SpectraSearchField(label: 'Search cards'),
      ),
    );
    final SemanticsNode node = tester.getSemantics(find.byType(TextField));
    expect(node.label, 'Search cards');
    expect(node.flagsCollection.isTextField, isTrue);
    handle.dispose();
  });

  testWidgets('focus draws the accent outline on the outer box, same size', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 280,
        child: const SpectraSearchField(label: 'Search cards'),
      ),
    );
    BoxDecoration outer() =>
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byType(SpectraSearchField),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    final Size before = tester.getSize(find.byType(SpectraSearchField));
    final Border rest = outer().border! as Border;
    expect(rest.top.width, 1);
    expect(rest.top.color, SpectraColors.light.borderStrong);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    final Border focused = outer().border! as Border;
    expect(focused.top.width, 2);
    expect(focused.top.color, SpectraColors.light.accent);
    expect(tester.getSize(find.byType(SpectraSearchField)), before);
  });
}
