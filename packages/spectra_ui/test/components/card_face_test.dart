import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

Widget _card(SpectraCardFace face, {double width = 240}) =>
    SizedBox(width: width, child: face);

void main() {
  testWidgets(
    'a 32-character name at 144 px and text scale 1.3 does not throw',
    (tester) async {
      const String name = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ abcdef';
      await tester.pumpWidget(
        spectraHarness(
          child: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: _card(
              const SpectraCardFace(
                name: name,
                type: 'MIFARE Classic 4K 7B long type name',
                id: 'ABCDEF0123456789',
                color: Color(0xFF0090FF),
                size: SpectraCardSize.small,
              ),
              width: 144,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text(name), findsOneWidget);
    },
  );

  testWidgets('name and type are each one Text widget with the exact string', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        child: _card(
          const SpectraCardFace(
            name: 'Office',
            type: 'NTAG215',
            id: 'A1B2',
            size: SpectraCardSize.large,
          ),
        ),
      ),
    );
    expect(find.text('Office'), findsOneWidget);
    expect(find.text('NTAG215'), findsOneWidget);
    expect(find.text('A1B2'), findsOneWidget);
  });

  testWidgets('the ID shows on medium and large only, never on small', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        child: _card(
          const SpectraCardFace(
            name: 'A',
            id: 'ID1',
            size: SpectraCardSize.small,
          ),
        ),
      ),
    );
    expect(find.text('ID1'), findsNothing);
    await tester.pumpWidget(
      spectraHarness(
        child: _card(
          const SpectraCardFace(
            name: 'A',
            id: 'ID1',
            size: SpectraCardSize.medium,
          ),
        ),
      ),
    );
    expect(find.text('ID1'), findsOneWidget);
  });

  testWidgets('an empty face shows "Empty" and no type', (tester) async {
    await tester.pumpWidget(
      spectraHarness(child: _card(const SpectraCardFace.empty(name: 'Slot 1'))),
    );
    expect(find.text('Empty'), findsOneWidget);
    expect(find.text('Slot 1'), findsNothing);
    expect(find.bySemanticsLabel('Slot 1, Empty'), findsOneWidget);
    expect(const SpectraCardFace.empty(name: 'x').isEmpty, isTrue);
    expect(const SpectraCardFace(name: 'x').isEmpty, isFalse);
  });

  testWidgets('off ignores the card colour', (tester) async {
    await tester.pumpWidget(
      spectraHarness(
        child: _card(
          const SpectraCardFace(
            name: 'Off',
            color: Color(0xFFE5484D),
            off: true,
          ),
        ),
      ),
    );
    final Iterable<BoxDecoration> decorations = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((DecoratedBox box) => box.decoration)
        .whereType<BoxDecoration>();
    expect(decorations.any((BoxDecoration d) => d.gradient != null), isFalse);
    expect(
      decorations.any(
        (BoxDecoration d) => d.color == SpectraColors.light.surfaceRaised,
      ),
      isTrue,
    );
  });

  testWidgets('selected changes no size: the outline sits outside the card', (
    tester,
  ) async {
    Size sizeOf() => tester.getSize(find.byType(SpectraCardFace).first);

    await tester.pumpWidget(
      spectraHarness(
        child: _card(const SpectraCardFace(name: 'A', selected: false)),
      ),
    );
    final Size unselected = sizeOf();
    await tester.pumpWidget(
      spectraHarness(
        child: _card(const SpectraCardFace(name: 'A', selected: true)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(sizeOf(), unselected);
  });

  testWidgets('the whole empty face is tappable, not just its text', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      spectraHarness(
        child: _card(
          SpectraCardFace.empty(name: 'Slot 2', onTap: () => taps++),
          width: 240,
        ),
      ),
    );
    final Rect box = tester.getRect(find.byType(SpectraCardFace).first);
    await tester.tapAt(Offset(box.right - 6, box.bottom - 6));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('a card without onTap has plain semantics and no button', (
    tester,
  ) async {
    await tester.pumpWidget(
      spectraHarness(
        child: _card(
          const SpectraCardFace(name: 'Plain', type: 'EM410x', id: 'AB'),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Plain, AB, EM410x'), findsOneWidget);
    expect(find.byType(SpectraTappable), findsNothing);
  });
}
