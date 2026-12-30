import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

void main() {
  testWidgets('two long dialog buttons wrap at 390 px without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      spectraHarness(
        child: Builder(
          builder: (context) => SpectraButton(
            label: 'Open',
            onPressed: () => SpectraDialog.show<void>(
              context: context,
              title: 'Reset the device',
              content: const Text('Body'),
              actions: (context) => <Widget>[
                SpectraButton(
                  label: 'Cancel and keep the current settings',
                  variant: SpectraButtonVariant.secondary,
                  onPressed: () {},
                ),
                SpectraButton(
                  label: 'Reset every setting on the device',
                  variant: SpectraButtonVariant.danger,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel and keep the current settings'), findsOneWidget);
    expect(find.text('Reset every setting on the device'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dialog content takes the body style in the text colour', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        child: Builder(
          builder: (context) => SpectraButton(
            label: 'Open',
            onPressed: () => SpectraDialog.show<void>(
              context: context,
              title: 'Title',
              content: const Text('Plain body'),
              actions: (context) => const <Widget>[],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final TextStyle style = DefaultTextStyle.of(
      tester.element(find.text('Plain body')),
    ).style;
    expect(style.color, SpectraColors.light.textPrimary);
    expect(style.fontFamily, SpectraTypography.body.fontFamily);
  });

  testWidgets('a snackbar text takes the theme style with no explicit style', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        child: Scaffold(
          body: Builder(
            builder: (context) => SpectraButton(
              label: 'Show',
              onPressed: () => ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Saved to device'))),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Show'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final TextStyle style = DefaultTextStyle.of(
      tester.element(find.text('Saved to device')),
    ).style;
    expect(style.color, SpectraColors.light.textPrimary);
    expect(style.fontFamily, SpectraTypography.body.fontFamily);
  });
}
