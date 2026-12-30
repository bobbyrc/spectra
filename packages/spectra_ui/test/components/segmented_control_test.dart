import 'package:flutter_test/flutter_test.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

const List<(String, String)> _six = <(String, String)>[
  ('a', 'All'),
  ('b', 'Folder one'),
  ('c', 'Folder two'),
  ('d', 'Archive'),
  ('e', 'Keys'),
  ('f', 'Misc folder'),
];

void main() {
  testWidgets('six segments in a 200 px box do not overflow', (tester) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 200,
        child: SpectraSegmentedControl<String>(
          segments: _six,
          selected: 'a',
          onChanged: (_) {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a segment reports its value', (tester) async {
    String? picked;
    await tester.pumpWidget(
      spectraHarness(
        width: 320,
        child: SpectraSegmentedControl<String>(
          segments: _six,
          selected: 'a',
          onChanged: (String value) => picked = value,
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Archive'));
    expect(picked, 'd');
  });

  testWidgets('the selected segment announces selected', (tester) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 320,
        child: SpectraSegmentedControl<String>(
          segments: _six,
          selected: 'b',
          onChanged: (_) {},
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Folder one')),
      matchesSemantics(
        label: 'Folder one',
        isButton: true,
        hasTapAction: true,
        hasSelectedState: true,
        isSelected: true,
        isFocusable: true,
        hasFocusAction: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
  });
}
