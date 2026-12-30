import 'package:chameleon/chameleon.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra/app.dart';
import 'package:spectra/features/slots/slots.dart';
import 'package:spectra/features/slots/ui/slot_card.dart';
import 'package:spectra/l10n/app_localizations.dart';
import 'package:spectra_ui/spectra_ui.dart';

Future<void> _mount(WidgetTester tester, List<Widget> faces) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: SpectraApp(
        routerConfig: GoRouter(
          routes: <RouteBase>[
            GoRoute(
              path: '/',
              builder: (_, _) => Scaffold(body: Column(children: faces)),
            ),
          ],
        ),
        extraDelegates: const <LocalizationsDelegate<Object?>>[
          AppLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pump();
}

SlotView _view({
  required int index,
  TagType hf = TagType.undefined,
  String hfNick = '',
  TagType lf = TagType.undefined,
  String lfNick = '',
}) => SlotView(
  slot: Slot(
    index: index,
    hfType: hf,
    lfType: lf,
    hfEnabled: hf != TagType.undefined,
    lfEnabled: lf != TagType.undefined,
    hfNick: hfNick,
    lfNick: lfNick,
  ),
  isActive: false,
);

/// The semantics label of the one card drawn for [number], read from the
/// semantics tree the way a screen reader does.
String _announced(WidgetTester tester, int number) =>
    tester.getSemantics(find.bySemanticsLabel(RegExp('^Slot $number, '))).label;

void main() {
  testWidgets('a named slot with HF and LF announces both types', (
    tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await _mount(tester, <Widget>[
      SlotCardFace(
        view: _view(
          index: 0,
          hf: TagType.mifare1k,
          hfNick: 'Gate',
          lf: TagType.em410x,
          lfNick: 'Gate',
        ),
        size: SpectraCardSize.large,
      ),
    ]);

    final String label = _announced(tester, 1);
    expect(label, contains('Gate, MIFARE Classic 1K, EM410x'));
    semantics.dispose();
  });

  testWidgets('the live slot announces its ID on a large card', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await _mount(tester, <Widget>[
      SlotCardFace(
        view: _view(index: 1, hf: TagType.mifare1k, hfNick: 'Office badge'),
        size: SpectraCardSize.large,
        id: 'DE AD BE EF',
      ),
    ]);

    expect(
      _announced(tester, 2),
      contains('Office badge, MIFARE Classic 1K, DE AD BE EF'),
    );
    semantics.dispose();
  });

  testWidgets('an unnamed slot says its type once', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await _mount(tester, <Widget>[
      SlotCardFace(
        view: _view(index: 2, hf: TagType.mifare1k),
        size: SpectraCardSize.large,
      ),
    ]);

    final String label = _announced(tester, 3);
    expect(RegExp('MIFARE Classic 1K').allMatches(label), hasLength(1));
    semantics.dispose();
  });

  testWidgets('an empty slot is announced as a slot, not as an edit', (
    tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await _mount(tester, <Widget>[
      SlotCardFace(view: _view(index: 3), size: SpectraCardSize.large),
    ]);

    expect(_announced(tester, 4), 'Slot 4, empty');
    expect(find.bySemanticsLabel('Edit slot 4'), findsNothing);
    semantics.dispose();
  });
}
