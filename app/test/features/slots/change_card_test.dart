import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra/features/slots/slots.dart';
import 'package:spectra/l10n/app_localizations.dart';
import 'package:spectra_ui/spectra_ui.dart';

/// Slot 1 is live and filled; the rest are empty. The page is mounted with
/// fixed data, so it does not depend on a device.
List<SlotView> _views() => <SlotView>[
  for (int i = 0; i < 8; i++)
    SlotView(
      slot: Slot(
        index: i,
        hfType: i == 0 ? TagType.mifare1k : TagType.undefined,
        lfType: TagType.undefined,
        hfEnabled: i == 0,
        lfEnabled: false,
        hfNick: i == 0 ? 'Office badge' : '',
        lfNick: '',
      ),
      isActive: i == 0,
    ),
];

Future<void> _mount(WidgetTester tester, Widget Function() page) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        slotViewsProvider.overrideWith((Ref ref) => _views()),
        liveSlotIdsProvider.overrideWith(
          (Ref ref) async => (hf: null, lf: null),
        ),
      ],
      child: SpectraApp(
        routerConfig: GoRouter(
          // The app's shell supplies a Scaffold; the switches and fields need a
          // Material ancestor.
          routes: <RouteBase>[
            GoRoute(
              path: '/',
              builder: (_, _) => Scaffold(body: page()),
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
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('the grid shows Change card for the live slot when it is given', (
    tester,
  ) async {
    int? changed;
    await _mount(
      tester,
      () => SlotsPage(
        onChangeCard: (BuildContext context, int slot) async => changed = slot,
      ),
    );

    expect(find.text('Change card'), findsOneWidget);
    await tester.tap(find.text('Change card'));
    await tester.pump();
    expect(changed, 0, reason: 'the live slot, wire index 0');
  });

  testWidgets('the grid hides Change card when no callback is given', (
    tester,
  ) async {
    await _mount(tester, () => const SlotsPage());

    expect(find.text('Change card'), findsNothing);
    expect(find.text('Edit slot'), findsOneWidget);
  });

  testWidgets('the editor shows Change card only when it is given', (
    tester,
  ) async {
    int? changed;
    await _mount(
      tester,
      () => SlotDetailPage(
        index: 0,
        onChangeCard: (BuildContext context, int slot) async => changed = slot,
      ),
    );
    expect(find.text('Change card'), findsOneWidget);
    await tester.tap(find.text('Change card'));
    await tester.pump();
    expect(changed, 0);
  });

  testWidgets('the editor hides Change card when no callback is given', (
    tester,
  ) async {
    await _mount(tester, () => const SlotDetailPage(index: 0));

    expect(find.text('Change card'), findsNothing);
  });
}
