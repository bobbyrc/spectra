import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

Finder _separators() =>
    find.byWidgetPredicate((Widget w) => w is SizedBox && w.height == 1);

void main() {
  testWidgets('shows the title, action and footnote around the rows', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 600,
        height: 400,
        child: SpectraGroup(
          title: 'Dictionaries',
          action: const Text('Add'),
          footnote: 'Keys are stored on this Mac',
          children: const <Widget>[Text('Row A'), Text('Row B')],
        ),
      ),
    );
    expect(find.text('Dictionaries'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Keys are stored on this Mac'), findsOneWidget);
    expect(find.text('Row A'), findsOneWidget);
    expect(find.text('Row B'), findsOneWidget);
  });

  testWidgets('rows are separated by one hairline between each pair', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 600,
        height: 400,
        child: const SpectraGroup(
          children: <Widget>[Text('A'), Text('B'), Text('C')],
        ),
      ),
    );
    expect(_separators(), findsNWidgets(2));
  });

  testWidgets('the rows are clipped to the rounded card', (tester) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 600,
        height: 400,
        child: SpectraGroup(
          children: <Widget>[
            SpectraTappable(
              onTap: () {},
              semanticsLabel: 'Open',
              child: const SizedBox(height: 40, child: Text('Open row')),
            ),
          ],
        ),
      ),
    );
    expect(
      find.ancestor(
        of: find.text('Open row'),
        matching: find.byWidgetPredicate(
          (Widget w) => w is Container && w.clipBehavior == Clip.antiAlias,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a tappable row inside the group reports its tap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      spectraHarness(
        width: 600,
        height: 400,
        child: SpectraGroup(
          children: <Widget>[
            SpectraTappable(
              onTap: () => taps++,
              semanticsLabel: 'Open',
              child: const SizedBox(
                height: 40,
                width: 200,
                child: Text('Open row'),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Open row'));
    expect(taps, 1);
  });

  testWidgets('the first row sits 1 px inside the group outline', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 600,
        height: 400,
        child: const SpectraGroup(
          children: <Widget>[
            SizedBox(key: Key('first'), height: 40, child: Text('First')),
          ],
        ),
      ),
    );
    final Rect outline = tester.getRect(
      find.byWidgetPredicate(
        (Widget w) => w is Container && w.clipBehavior == Clip.antiAlias,
      ),
    );
    final Rect row = tester.getRect(find.byKey(const Key('first')));
    expect(row.left, outline.left + 1);
    expect(row.top, outline.top + 1);
    expect(row.right, outline.right - 1);
  });
}
