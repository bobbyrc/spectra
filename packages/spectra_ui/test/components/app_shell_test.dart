import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

const List<SpectraDestination> _destinations = <SpectraDestination>[
  SpectraDestination(label: 'Device', icon: SpectraGlyph.device),
  SpectraDestination(label: 'Slots', icon: SpectraGlyph.slots),
  SpectraDestination(label: 'Cards', icon: SpectraGlyph.cards),
];

Widget _shell({
  required int selectedIndex,
  required ValueChanged<int> onTap,
  Widget? footer,
}) {
  return SpectraAppShell(
    brand: 'Spectra',
    destinations: _destinations,
    selectedIndex: selectedIndex,
    onDestinationSelected: onTap,
    footer: footer,
    child: const Center(child: SpectraListTile(title: 'Body')),
  );
}

/// The harness pads the shell by 16 on each side, so the shell's own width is
/// the view width minus 32.
void _setShellWidth(WidgetTester tester, double shellWidth) {
  tester.view.physicalSize = Size(shellWidth + 32, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Finder _sidebar() => find.byWidgetPredicate(
  (Widget w) => w is SizedBox && w.width == SpectraAppShell.sidebarWidth,
);

void main() {
  testWidgets('under 760 logical pixels it shows a tab bar, no sidebar', (
    tester,
  ) async {
    _setShellWidth(tester, 759);
    await tester.pumpWidget(
      spectraHarness(child: _shell(selectedIndex: 0, onTap: (_) {})),
    );
    expect(_sidebar(), findsNothing);
    expect(find.byKey(const Key('nav-0')), findsOneWidget);
  });

  testWidgets('from 760 logical pixels it shows a sidebar', (tester) async {
    _setShellWidth(tester, 760);
    await tester.pumpWidget(
      spectraHarness(child: _shell(selectedIndex: 0, onTap: (_) {})),
    );
    expect(_sidebar(), findsOneWidget);
    expect(find.text('Spectra'), findsOneWidget);
  });

  testWidgets('the sidebar shows the footer under the destinations', (
    tester,
  ) async {
    _setShellWidth(tester, 900);
    await tester.pumpWidget(
      spectraHarness(
        child: _shell(
          selectedIndex: 0,
          onTap: (_) {},
          footer: const Text('USB, 82% battery'),
        ),
      ),
    );
    expect(find.text('USB, 82% battery'), findsOneWidget);
  });

  testWidgets('the selected destination is marked selected', (tester) async {
    _setShellWidth(tester, 900);
    await tester.pumpWidget(
      spectraHarness(child: _shell(selectedIndex: 1, onTap: (_) {})),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('nav-1'))),
      matchesSemantics(
        label: 'Slots',
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    // The selected flag sits on the item's wrapping node, above the button.
    expect(
      tester.getSemantics(find.byKey(const Key('nav-1'))).parent,
      matchesSemantics(isSelected: true, hasSelectedState: true),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('nav-0'))).parent,
      matchesSemantics(hasSelectedState: true),
    );
  });

  testWidgets('selecting a destination reports its index in both layouts', (
    tester,
  ) async {
    final taps = <int>[];
    _setShellWidth(tester, 700);
    await tester.pumpWidget(
      spectraHarness(child: _shell(selectedIndex: 0, onTap: taps.add)),
    );
    await tester.tap(find.byKey(const Key('nav-1')));
    expect(taps, <int>[1]);

    _setShellWidth(tester, 900);
    await tester.pumpWidget(
      spectraHarness(child: _shell(selectedIndex: 0, onTap: taps.add)),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('nav-2')));
    expect(taps, <int>[1, 2]);
  });

  testWidgets('the body is always present', (tester) async {
    await tester.pumpWidget(
      spectraHarness(child: _shell(selectedIndex: 0, onTap: (_) {})),
    );
    expect(find.text('Body'), findsOneWidget);
  });

  testWidgets('the sidebar keeps clear of the top safe area only', (
    tester,
  ) async {
    _setShellWidth(tester, 900);
    await tester.pumpWidget(
      spectraHarness(child: _shell(selectedIndex: 0, onTap: (_) {})),
    );
    final double brandBefore = tester.getTopLeft(find.text('Spectra')).dy;

    await tester.pumpWidget(
      spectraHarness(
        child: Builder(
          builder: (BuildContext context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(padding: const EdgeInsets.only(top: 24)),
            child: _shell(selectedIndex: 0, onTap: (_) {}),
          ),
        ),
      ),
    );
    expect(tester.getTopLeft(find.text('Spectra')).dy - brandBefore, 24);
    // The coloured sidebar box still starts at the top of the shell.
    final Finder chromeBox = find.byWidgetPredicate(
      (Widget w) =>
          w is DecoratedBox &&
          (w.decoration as BoxDecoration).color == SpectraColors.light.chrome,
    );
    expect(
      tester.getTopLeft(chromeBox.first).dy,
      tester.getTopLeft(find.byType(SpectraAppShell)).dy,
    );
  });

  testWidgets(
    'at 2.0 text scale the tab bar labels are shown whole at 390 px',
    (tester) async {
      _setShellWidth(tester, 390);
      const labels = <String>['Device', 'Slots', 'Cards', 'Tools', 'Settings'];
      await tester.pumpWidget(
        spectraHarness(
          child: Builder(
            builder: (BuildContext context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: SpectraAppShell(
                brand: 'Spectra',
                destinations: <SpectraDestination>[
                  for (final label in labels)
                    SpectraDestination(label: label, icon: SpectraGlyph.device),
                ],
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                child: const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
      for (final label in labels) {
        expect(
          tester
              .renderObject<RenderParagraph>(find.text(label))
              .didExceedMaxLines,
          isFalse,
          reason: '$label is cut',
        );
      }
    },
  );
}
