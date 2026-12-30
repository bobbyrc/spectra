import 'package:flutter/widgets.dart';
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
  _touchTests();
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

void _touchTests() {
  testWidgets('track is 44 on a phone and 36 wide, segments fill it', (
    tester,
  ) async {
    for (final (double width, double expected) in <(double, double)>[
      (390, 44),
      (1040, 36),
    ]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        spectraHarness(
          child: SpectraSegmentedControl<String>(
            segments: _six,
            selected: 'a',
            onChanged: (_) {},
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(SpectraSegmentedControl<String>)).height,
        expected,
        reason: 'width $width',
      );
      expect(
        tester.getSize(find.bySemanticsLabel('Archive')).height,
        expected - 6,
        reason: 'segment fills the track minus its 3 px inset',
      );
      expect(
        tester.getCenter(find.text('Archive')).dy,
        closeTo(tester.getCenter(find.bySemanticsLabel('Archive')).dy, 0.5),
        reason: 'label is centred in its segment',
      );
    }
  });
}
