import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

/// Opens a [SpectraBottomSheet] from a button and reports what came up.
Future<void> _openSheet(WidgetTester tester) async {
  await tester.pumpWidget(
    spectraHarness(
      child: Builder(
        builder: (BuildContext context) => SpectraButton(
          label: 'Open',
          onPressed: () => SpectraBottomSheet.show<void>(
            context: context,
            title: 'Change card',
            builder: (BuildContext context) => const Text('Body'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pump();
  await tester.pump(SpectraMotion.slow);
}

void main() {
  testWidgets(
    'the close glyph lines up with the content edge, and the title sits 36 px down',
    (tester) async {
      tester.view.physicalSize = const Size(400, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        spectraHarness(
          child: const Align(
            alignment: Alignment.bottomCenter,
            child: SpectraBottomSheet(
              title: 'Change card',
              child: SizedBox(key: ValueKey<String>('body'), height: 40),
            ),
          ),
        ),
      );
      final Rect sheet = tester.getRect(find.byType(SpectraBottomSheet));
      // The painted 18 px glyph, not the 48 px tap box that holds it.
      final Rect glyph = tester.getRect(
        find.descendant(
          of: find.byType(SpectraIcon),
          matching: find.byType(CustomPaint),
        ),
      );
      final Rect body = tester.getRect(
        find.byKey(const ValueKey<String>('body')),
      );
      final Rect title = tester.getRect(find.text('Change card'));
      expect(glyph.right, body.right);
      expect(title.center.dy - sheet.top, 36);
      expect(sheet.bottom - body.bottom, 24);
    },
  );

  testWidgets('from the wide breakpoint the sheet is a centred dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1040, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await _openSheet(tester);
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Body'), findsOneWidget);
  });

  testWidgets('below the wide breakpoint the sheet is a bottom sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await _openSheet(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
  });

  testWidgets('a button grows with text scale and never clips', (tester) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 320,
        child: Builder(
          builder: (BuildContext context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: const SpectraButton(
              label: 'A very long label that has to ellipsise',
              onPressed: null,
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(SpectraButton)).height,
      greaterThanOrEqualTo(36),
    );
  });

  testWidgets(
    'the field label sits above the field and is not announced twice',
    (tester) async {
      await tester.pumpWidget(
        spectraHarness(
          width: 320,
          child: const SpectraTextField(
            label: 'Port',
            keyboardType: TextInputType.number,
          ),
        ),
      );
      final Offset labelAt = tester.getTopLeft(find.text('Port'));
      final Offset fieldAt = tester.getTopLeft(find.byType(TextField));
      expect(labelAt.dy, lessThan(fieldAt.dy));
      expect(find.bySemanticsLabel('Port'), findsOneWidget);
    },
  );
}
