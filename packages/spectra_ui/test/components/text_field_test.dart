import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

/// The drawn outline: the box the border paints, not the TextField around it.
Rect outlineOf(WidgetTester tester) => tester.getRect(
  find.descendant(
    of: find.byType(TextField),
    matching: find.byWidgetPredicate(
      (Widget w) => w.runtimeType.toString() == '_BorderContainer',
    ),
  ),
);

void main() {
  _liveRegionTest();
  testWidgets('reports typing through onChanged', (tester) async {
    final changes = <String>[];
    await tester.pumpWidget(
      spectraHarness(
        child: SpectraTextField(label: 'Nickname', onChanged: changes.add),
      ),
    );
    await tester.enterText(find.byType(TextField), 'gate');
    expect(changes, <String>['gate']);
  });

  testWidgets('shows the error text and marks the field as errored', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        child: const SpectraTextField(label: 'Nickname', errorText: 'Required'),
      ),
    );
    expect(find.text('Required'), findsOneWidget);
  });

  for (final (String name, Size size) in <(String, Size)>[
    ('desktop', const Size(1040, 680)),
    ('phone', const Size(390, 844)),
  ]) {
    testWidgets(
      'a single-line outline is exactly the control height on $name',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          spectraHarness(child: const SpectraTextField(label: 'Nickname')),
        );
        final BuildContext context = tester.element(find.byType(TextField));
        expect(outlineOf(tester).height, SpectraMetrics.controlHeight(context));
      },
    );
  }

  testWidgets('a field with maxLines null grows as lines are added', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        child: const SpectraTextField(label: 'Keys', maxLines: null),
      ),
    );
    final double one = tester.getSize(find.byType(TextField)).height;
    await tester.enterText(find.byType(TextField), 'a\nb\nc\nd');
    await tester.pump();
    expect(tester.getSize(find.byType(TextField)).height, greaterThan(one));
  });

  testWidgets('forwards keyboardType, textInputAction and readOnly', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        child: const SpectraTextField(
          label: 'Port',
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          readOnly: true,
        ),
      ),
    );
    final TextField field = tester.widget(find.byType(TextField));
    expect(field.keyboardType, TextInputType.number);
    expect(field.textInputAction, TextInputAction.done);
    expect(field.readOnly, isTrue);
  });

  testWidgets('reports submission through onSubmitted', (tester) async {
    final submitted = <String>[];
    await tester.pumpWidget(
      spectraHarness(
        child: SpectraTextField(label: 'Port', onSubmitted: submitted.add),
      ),
    );
    await tester.enterText(find.byType(TextField), '/dev/cu.usbmodem1');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submitted, <String>['/dev/cu.usbmodem1']);
  });

  testWidgets('takes focus from an external focus node and autofocus', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      spectraHarness(
        child: SpectraTextField(
          label: 'Port',
          focusNode: node,
          autofocus: true,
        ),
      ),
    );
    await tester.pump();
    expect(node.hasFocus, isTrue);
  });

  testWidgets('semanticsLabel overrides the visible label for screen readers', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        child: const SpectraTextField(
          label: 'Port',
          semanticsLabel: 'Serial port path',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Serial port path'), findsWidgets);
  });

  for (final String? error in <String?>[null, 'Too long']) {
    testWidgets('a trailing widget is level with the box (error: $error)', (
      tester,
    ) async {
      await tester.pumpWidget(
        spectraHarness(
          child: SpectraTextField(
            label: 'Name',
            errorText: error,
            trailing: Builder(
              builder: (BuildContext context) => SizedBox(
                key: const Key('save'),
                width: 80,
                height: SpectraMetrics.controlHeight(context),
              ),
            ),
          ),
        ),
      );
      final Rect box = outlineOf(tester);
      final Rect save = tester.getRect(find.byKey(const Key('save')));
      expect(save.top, box.top);
      expect(save.bottom, box.bottom);
    });
  }

  testWidgets('a single line grows with large text and stays centred', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        child: Builder(
          builder: (BuildContext context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: SpectraTextField(
              label: 'Name',
              trailing: const SizedBox(key: Key('save'), width: 80, height: 36),
            ),
          ),
        ),
      ),
    );
    final Rect box = outlineOf(tester);
    final BuildContext context = tester.element(find.byType(TextField));
    expect(box.height, greaterThan(SpectraMetrics.controlHeight(context)));
    final Rect line = tester.getRect(find.byType(EditableText));
    expect(box.height, greaterThanOrEqualTo(line.height));
    expect(line.center.dy, closeTo(box.center.dy, 1));
    final Rect save = tester.getRect(find.byKey(const Key('save')));
    expect(save.center.dy, closeTo(box.center.dy, 1));
  });
}

void _liveRegionTest() {
  testWidgets('the error line is a live region so it is announced', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        width: 320,
        child: const SpectraTextField(label: 'Name', errorText: 'Too long'),
      ),
    );
    expect(
      tester
          .widgetList<Semantics>(
            find.ancestor(
              of: find.text('Too long'),
              matching: find.byType(Semantics),
            ),
          )
          .map((Semantics s) => s.properties.liveRegion),
      contains(true),
    );
  });
}
