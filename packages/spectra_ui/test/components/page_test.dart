import 'package:flutter/rendering.dart';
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

  testWidgets(
    'at 320 px the actions drop under a long title, which stays whole',
    (tester) async {
      _viewWidth(tester, 320);
      await tester.pumpWidget(
        spectraHarness(
          width: 320,
          height: 400,
          child: const SpectraPage(
            title: 'Key dictionaries',
            actions: <Widget>[
              SizedBox(key: Key('a1'), width: 100, height: 36),
              SizedBox(key: Key('a2'), width: 100, height: 36),
            ],
            children: <Widget>[SizedBox(height: 20)],
          ),
        ),
      );
      final RenderParagraph title = tester.renderObject<RenderParagraph>(
        find.text('Key dictionaries'),
      );
      expect(title.didExceedMaxLines, isFalse);
      expect(
        tester.getTopLeft(find.byKey(const Key('a1'))).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.text('Key dictionaries')).dy,
        ),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('at 1040 px the actions share the title row', (tester) async {
    _viewWidth(tester, 1040);
    await tester.pumpWidget(
      spectraHarness(
        width: 1040,
        height: 400,
        child: const SpectraPage(
          title: 'Cards',
          actions: <Widget>[
            SizedBox(key: Key('a1'), width: 100, height: 36),
            SizedBox(key: Key('a2'), width: 100, height: 36),
          ],
          children: <Widget>[SizedBox(key: Key('child'), height: 20)],
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('a1'))).dy,
      lessThan(tester.getBottomLeft(find.text('Cards')).dy),
    );
    // The header is capped at the content width, so the last action ends at
    // the content's right edge.
    expect(
      tester.getTopRight(find.byKey(const Key('a2'))).dx,
      tester.getTopRight(find.byKey(const Key('child'))).dx,
    );
  });

  testWidgets('at 390 px a back button, title and wrapped actions line up', (
    tester,
  ) async {
    _viewWidth(tester, 390);
    await tester.pumpWidget(
      spectraHarness(
        width: 390,
        height: 400,
        child: SpectraPage(
          title: 'Key dictionaries',
          leading: GestureDetector(
            key: const Key('back'),
            onTap: () {},
            behavior: HitTestBehavior.opaque,
            child: const SizedBox(width: 48, height: 48),
          ),
          actions: const <Widget>[
            SizedBox(key: Key('a1'), width: 150, height: 36),
            SizedBox(key: Key('a2'), width: 150, height: 36),
          ],
          children: const <Widget>[SizedBox(key: Key('child'), height: 20)],
        ),
      ),
    );
    // The actions have dropped under the title.
    expect(
      tester.getTopLeft(find.byKey(const Key('a1'))).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.text('Key dictionaries')).dy,
      ),
    );
    // The back arrow sits level with the title.
    expect(
      tester.getCenter(find.byKey(const Key('back'))).dy,
      tester.getCenter(find.text('Key dictionaries')).dy,
    );
    // The actions start at the content's left edge, where the glyph sits.
    expect(
      tester.getTopLeft(find.byKey(const Key('a1'))).dx,
      tester.getTopLeft(find.byKey(const Key('back'))).dx + 15,
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('a1'))).dx,
      tester.getTopLeft(find.byKey(const Key('child'))).dx,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a back button header ends its one action on the content edge at 390 '
    'and 1040 px',
    (tester) async {
      for (final width in <double>[390, 1040]) {
        _viewWidth(tester, width);
        await tester.pumpWidget(
          spectraHarness(
            width: width,
            height: 400,
            child: SpectraPage(
              title: 'Frame log',
              leading: GestureDetector(
                key: const Key('back'),
                onTap: () {},
                behavior: HitTestBehavior.opaque,
                child: const SizedBox(width: 48, height: 48),
              ),
              actions: const <Widget>[
                SizedBox(key: Key('a1'), width: 80, height: 36),
              ],
              children: const <Widget>[SizedBox(key: Key('child'), height: 20)],
            ),
          ),
        );
        expect(
          tester.getTopRight(find.byKey(const Key('a1'))).dx,
          tester.getTopRight(find.byKey(const Key('child'))).dx,
          reason: 'action at $width px',
        );
        expect(
          tester.getTopLeft(find.byKey(const Key('back'))).dx + 15,
          tester.getTopLeft(find.byKey(const Key('child'))).dx,
          reason: 'glyph at $width px',
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('a back button puts its glyph on the content edge', (
    tester,
  ) async {
    _viewWidth(tester, 600);
    await tester.pumpWidget(
      spectraHarness(
        width: 600,
        height: 400,
        child: SpectraPage(
          title: 'Frame log',
          leading: GestureDetector(
            key: Key('back'),
            onTap: () {},
            behavior: HitTestBehavior.opaque,
            child: SizedBox(width: 48, height: 48),
          ),
          children: <Widget>[SizedBox(key: Key('child'), height: 20)],
        ),
      ),
    );
    // The glyph is centred in the 48 px box: 15 px in from its left edge.
    expect(
      tester.getTopLeft(find.byKey(const Key('back'))).dx + 15,
      tester.getTopLeft(find.byKey(const Key('child'))).dx,
    );
  });

  testWidgets('text at 2.0 scale in 320 px builds without errors', (
    tester,
  ) async {
    _viewWidth(tester, 320);
    await tester.pumpWidget(
      spectraHarness(
        width: 320,
        height: 640,
        child: Builder(
          builder: (BuildContext context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: const SpectraPage(
              title: 'Key dictionaries',
              subtitle: 'A subtitle that wraps onto more than one line',
              actions: <Widget>[
                SizedBox(width: 120, height: 44),
                SizedBox(width: 120, height: 44),
              ],
              children: <Widget>[SizedBox(height: 20)],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}

/// The harness's `width` does not bound the page (the route fills the test
/// view), so set the view itself, as the other tests here do.
void _viewWidth(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
