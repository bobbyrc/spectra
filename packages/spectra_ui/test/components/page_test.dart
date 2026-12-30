import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

void main() {
  testWidgets('shows the title as a header and the subtitle under it', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 600,
        height: 400,
        child: const SpectraPage(
          title: 'Device',
          subtitle: 'Chameleon Ultra',
          children: <Widget>[Text('Child')],
        ),
      ),
    );
    expect(find.text('Device'), findsOneWidget);
    expect(find.text('Chameleon Ultra'), findsOneWidget);
    expect(find.text('Child'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Device')),
      matchesSemantics(isHeader: true, label: 'Device'),
    );
  });

  testWidgets('children are capped at maxContentWidth and left aligned', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 900,
        height: 400,
        child: const SpectraPage(
          title: 'Device',
          maxContentWidth: 300,
          children: <Widget>[SizedBox(key: Key('child'), height: 20)],
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('child'))).width, 300);
    expect(
      tester.getTopLeft(find.byKey(const Key('child'))).dx,
      tester.getTopLeft(find.text('Device')).dx,
    );
  });

  testWidgets('children fill the width up to maxContentWidth', (tester) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      spectraHarness(
        child: const SpectraPage(
          title: 'Device',
          children: <Widget>[SizedBox(key: Key('child'), height: 20)],
        ),
      ),
    );
    // The harness takes 32 px and the page 20 px of padding on each side.
    expect(tester.getSize(find.byKey(const Key('child'))).width, 400 - 32 - 40);
  });

  testWidgets('the title row clears the top safe area on a phone', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 400,
        height: 500,
        child: Builder(
          builder: (BuildContext context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(padding: const EdgeInsets.only(top: 40)),
            child: const SpectraPage(
              title: 'Device',
              children: <Widget>[SizedBox(height: 20)],
            ),
          ),
        ),
      ),
    );
    // Harness padding 16, the safe area 40, the list's own padding 24.
    expect(
      tester.getTopLeft(find.text('Device')).dy,
      greaterThanOrEqualTo(16 + 40 + 24),
    );
  });

  testWidgets('actions sit at the right of the title row', (tester) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 600,
        height: 400,
        child: SpectraPage(
          title: 'Cards',
          actions: const <Widget>[SizedBox(key: Key('action'), width: 20)],
          children: const <Widget>[SizedBox(height: 20)],
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('action'))).dx,
      greaterThan(tester.getTopRight(find.text('Cards')).dx),
    );
  });

  testWidgets('a sub-page title row stays put while the content scrolls', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 600,
        height: 400,
        child: SpectraPage(
          title: 'Frame log',
          leading: const Text('Back', key: Key('back')),
          children: <Widget>[
            for (var i = 0; i < 60; i++)
              SizedBox(key: Key('row-$i'), height: 40),
          ],
        ),
      ),
    );
    await tester.drag(find.byKey(const Key('row-0')), const Offset(0, -800));
    await tester.pump();

    expect(find.byKey(const Key('row-0')).hitTestable(), findsNothing);
    expect(find.byKey(const Key('back')).hitTestable(), findsOneWidget);
    expect(find.text('Frame log'), findsOneWidget);
  });
}
