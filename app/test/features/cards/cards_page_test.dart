import 'dart:typed_data';

import 'package:chameleon/chameleon.dart';
import 'package:flutter/widgets.dart' show Size, Widget;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:spectra/app.dart';
import 'package:spectra/core/errors/problem_view.dart';
import 'package:spectra/core/routing/routes.dart';
import 'package:spectra/data/data.dart';
import 'package:spectra/data/memory/in_memory_repositories.dart';
import 'package:spectra/features/cards/state/saved_cards_provider.dart';
import 'package:spectra/features/cards/ui/saved_card_face.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../support/app_harness.dart';

/// Delegates everything but [watchAll], which fails while [broken] — for
/// exercising the library screens' error path (R32) and the retry that
/// re-subscribes. A count would be flaky: the screen's autoDispose stream
/// provider is built more than once as the shell settles.
/// The grid's face for [name]. The wide layout's panel shows the selected
/// card's face too, but without a key, so the key is what picks the grid.
Finder gridCard(String name) => find.byWidgetPredicate(
  (Widget w) => w is SavedCardFace && w.key != null && w.card.name == name,
);

/// Every grid face's name, in the order they are laid out.
List<String> gridNames(WidgetTester tester) => tester
    .widgetList<SavedCardFace>(
      find.byWidgetPredicate((Widget w) => w is SavedCardFace && w.key != null),
    )
    .map((SavedCardFace face) => face.card.name)
    .toList();

final class _BrokenStreamRepository implements SavedCardsRepository {
  _BrokenStreamRepository(this._delegate);
  final SavedCardsRepository _delegate;
  bool broken = true;

  @override
  Future<List<SavedCard>> all() => _delegate.all();

  @override
  Future<SavedCard?> byId(String id) => _delegate.byId(id);

  @override
  Future<void> save(SavedCard card) => _delegate.save(card);

  @override
  Future<void> delete(String id) => _delegate.delete(id);

  @override
  Stream<List<SavedCard>> watchAll() => broken
      ? Stream<List<SavedCard>>.error(const SessionNotReady('boom'))
      : _delegate.watchAll();
}

Future<CardLibrary> openLibrary(
  WidgetTester tester, {
  List<Override> extraOverrides = const <Override>[],
}) async {
  useDesktopSurface(tester);
  if (extraOverrides.isEmpty) {
    await pumpTestApp(tester, transport: (_) => FakeDevice());
  } else {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          ...appOverrides(transport: (_) => FakeDevice()),
          ...extraOverrides,
        ],
        child: const SpectraRoot(),
      ),
    );
  }
  await connectToEmulator(tester);
  keepAlive(tester, cardLibraryProvider);
  await tester.tap(find.text('Cards').last);
  await pumpFrames(tester);
  return readProvider(tester, cardLibraryProvider.notifier);
}

Future<void> seed(WidgetTester tester, CardLibrary library) async {
  for (final (String name, String? folder) in <(String, String?)>[
    ('Office badge', 'Work'),
    ('Gym', 'Personal'),
    ('Hotel key', null),
  ]) {
    final Future<String?> pending = library.add(
      name: name,
      type: TagType.mifare1k,
      bytes: Uint8List(64 * 16),
      folder: folder,
    );
    await tester.pump(const Duration(milliseconds: 20));
    await pending;
  }
  await pumpFrames(tester);
}

void main() {
  testWidgetsApp('a broken library stream shows the problem, not "no cards"', (
    tester,
  ) async {
    final _BrokenStreamRepository repo = _BrokenStreamRepository(
      InMemorySavedCardsRepository(),
    );
    await openLibrary(
      tester,
      extraOverrides: <Override>[
        savedCardsRepositoryProvider.overrideWithValue(repo),
      ],
    );
    expect(find.byType(ProblemView), findsOneWidget);
    expect(
      find.text('No cards yet. Read one, or import from another app.'),
      findsNothing,
    );
  });

  testWidgetsApp('the library error offers a retry that re-reads', (
    tester,
  ) async {
    final InMemorySavedCardsRepository inner = InMemorySavedCardsRepository();
    await inner.save(
      SavedCard(
        id: 'a',
        name: 'Office badge',
        tagType: 'mifare1k',
        bytes: Uint8List(64 * 16),
        updatedAt: DateTime.now().toUtc(),
      ),
    );
    final _BrokenStreamRepository repo = _BrokenStreamRepository(inner);
    await openLibrary(
      tester,
      extraOverrides: <Override>[
        savedCardsRepositoryProvider.overrideWithValue(repo),
      ],
    );
    expect(find.byType(ProblemView), findsOneWidget);

    repo.broken = false;
    await tester.tap(find.text('Try again'));
    await pumpFrames(tester);

    expect(find.byType(ProblemView), findsNothing);
    expect(gridCard('Office badge'), findsOneWidget);
  });

  testWidgetsApp('an empty library says so', (tester) async {
    await openLibrary(tester);
    expect(
      find.text('No cards yet. Read one, or import from another app.'),
      findsOneWidget,
    );
  });

  testWidgetsApp('saved cards are listed and searchable', (tester) async {
    final CardLibrary library = await openLibrary(tester);
    await seed(tester, library);

    expect(gridCard('Office badge'), findsOneWidget);
    expect(gridCard('Gym'), findsOneWidget);
    expect(gridCard('Hotel key'), findsOneWidget);

    await tester.enterText(find.byType(SpectraSearchField), 'gym');
    await pumpFrames(tester);
    expect(gridCard('Office badge'), findsNothing);
    expect(gridCard('Gym'), findsOneWidget);

    await tester.enterText(find.byType(SpectraSearchField), 'zzz');
    await pumpFrames(tester);
    expect(find.text('No cards match that search.'), findsOneWidget);
  });

  testWidgetsApp('a folderless card has no dangling separator', (tester) async {
    final CardLibrary library = await openLibrary(tester);
    await seed(tester, library);

    expect(find.text('MIFARE Classic 1K'), findsWidgets);
    expect(find.text('MIFARE Classic 1K · '), findsNothing);
  });

  testWidgetsApp('the folder filter narrows to the exact folder', (
    tester,
  ) async {
    final CardLibrary library = await openLibrary(tester);
    await seed(tester, library);

    await tester.tap(find.widgetWithText(SpectraTappable, 'Work'));
    await pumpFrames(tester);
    expect(gridCard('Office badge'), findsOneWidget);
    expect(gridCard('Gym'), findsNothing);
    expect(gridCard('Hotel key'), findsNothing);

    await tester.tap(find.widgetWithText(SpectraTappable, 'All'));
    await pumpFrames(tester);
    expect(gridCard('Office badge'), findsOneWidget);
    expect(gridCard('Gym'), findsOneWidget);
    expect(gridCard('Hotel key'), findsOneWidget);
  });

  testWidgetsApp('sorting by name orders the rows alphabetically', (
    tester,
  ) async {
    final CardLibrary library = await openLibrary(tester);
    await seed(tester, library);

    await tester.tap(find.textContaining('most recent first'));
    await pumpFrames(tester);

    expect(gridNames(tester), <String>['Gym', 'Hotel key', 'Office badge']);
  });

  testWidgetsApp('tapping a grid card moves the panel to it', (tester) async {
    final CardLibrary library = await openLibrary(tester);
    await seed(tester, library);

    // The first card is selected until the user picks one. Cards saved
    // together can tie on recency (Drift stores whole seconds), so take the
    // order from the grid rather than assuming which card comes first.
    Finder panelFace(String name) => find.byWidgetPredicate(
      (Widget w) => w is SavedCardFace && w.key == null && w.card.name == name,
    );
    final List<String> names = gridNames(tester);
    final String first = names.first;
    final String last = names.last;
    expect(panelFace(first), findsOneWidget);

    await tester.tap(gridCard(last));
    await pumpFrames(tester);
    expect(panelFace(last), findsOneWidget);
    expect(panelFace(first), findsNothing);
  });

  testWidgetsApp('the folder control hugs its segments on desktop', (
    tester,
  ) async {
    final CardLibrary library = await openLibrary(tester);
    await seed(tester, library);

    // The track is its segments plus 3 px of inset each side: nothing trails.
    final Finder track = find.byType(SpectraSegmentedControl<String?>);
    double content = 6;
    for (final String label in <String>['All', 'Personal', 'Work']) {
      content +=
          tester
              .getSize(find.descendant(of: track, matching: find.text(label)))
              .width +
          24;
    }
    expect(tester.getSize(track).width, closeTo(content, 4));
  });

  testWidgetsApp('six long folder names fit a 390 px phone', (tester) async {
    final CardLibrary library = await openLibrary(tester);
    for (int i = 0; i < 6; i++) {
      final Future<String?> pending = library.add(
        name: 'Card $i',
        type: TagType.mifare1k,
        bytes: Uint8List(64 * 16),
        folder: 'A very long folder name that keeps going $i',
      );
      await tester.pump(const Duration(milliseconds: 20));
      await pending;
    }
    // Narrow: the folder control stacks under the search and scrolls itself.
    tester.view.physicalSize = const Size(390, 844);
    await pumpFrames(tester);

    expect(find.byType(SpectraSegmentedControl<String?>), findsOneWidget);
    expect(gridCard('Card 0'), findsOneWidget);
  });

  testWidgetsApp('tapping a row navigates to the card route', (tester) async {
    final CardLibrary library = await openLibrary(tester);
    await seed(tester, library);

    // Below the wide breakpoint a tap opens the card; the desktop surface
    // would select it into the panel instead.
    tester.view.physicalSize = const Size(600, 1000);
    await pumpFrames(tester);
    final GoRouter router = GoRouter.of(tester.element(gridCard('Gym')));

    await tester.tap(gridCard('Gym'));
    await pumpFrames(tester);

    final String location = router.routerDelegate.currentConfiguration.uri
        .toString();
    expect(location, startsWith('${AppRoutes.cards}/'));
    expect(location, isNot(AppRoutes.cardRead));
  });

  testWidgetsApp('the read entry is still on the library screen', (
    tester,
  ) async {
    await openLibrary(tester);
    expect(find.text('Read a card'), findsOneWidget);
  });
}
