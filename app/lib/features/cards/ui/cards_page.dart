import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/errors/problem_view.dart';
import '../../../core/routing/routes.dart';
import '../../../data/data.dart';
import '../../../l10n/app_localizations.dart';
import '../state/cards_filter.dart';
import '../state/saved_cards_provider.dart';
import 'card_import_sheet.dart';
import 'card_panel.dart';
import 'card_text.dart';
import 'saved_card_face.dart';

/// Wide enough for the grid and the 288 px detail panel side by side.
const double _wideBreakpoint = 800;

/// The folder control's share of the search row, at most.
const double _folderMaxFraction = 0.5;

/// The card library (spec 7.7 step 4): search, folder filter, sort, and the
/// read entry point. Layout only — the filtering rule is [filterCards].
///
/// From 800 px the grid sits beside a panel for the selected card. Below it,
/// a tap opens the card's own page instead.
class CardsPage extends ConsumerStatefulWidget {
  const CardsPage({super.key});

  @override
  ConsumerState<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends ConsumerState<CardsPage> {
  /// The card the wide layout's panel shows. Null until the user picks one;
  /// [_selectedIn] then falls back to the first card, and to the first again
  /// if the picked card is deleted or filtered out.
  String? _selectedId;

  SavedCard? _selectedIn(List<SavedCard> cards) {
    if (cards.isEmpty) return null;
    for (final SavedCard card in cards) {
      if (card.id == _selectedId) return card;
    }
    return cards.first;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<SavedCard>> library = ref.watch(savedCardsProvider);
    // R32: a database failure is not an empty library. Falling back to
    // `.value ?? []` renders the "No cards yet" invitation over a stream
    // that is broken, so the user is told to read a card instead of being
    // told storage failed — and their cards look deleted.
    final List<SavedCard> all = library.value ?? const <SavedCard>[];
    final CardsFilter filter = ref.watch(cardsFilterStateProvider);
    final CardsFilterState filterState = ref.read(
      cardsFilterStateProvider.notifier,
    );
    final List<SavedCard> shown = filterCards(all, filter);
    final List<String> folders = foldersOf(all);
    final SavedCard? selected = _selectedIn(shown);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= _wideBreakpoint;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: SpectraPage(
                title: l10n.navCards,
                maxContentWidth: double.infinity,
                actions: <Widget>[
                  SpectraButton(
                    label: l10n.cardsImport,
                    variant: SpectraButtonVariant.secondary,
                    onPressed: () => _import(context),
                  ),
                  SpectraButton(
                    label: l10n.cardsReadAction,
                    onPressed: () =>
                        GoRouter.of(context).go(AppRoutes.cardRead),
                  ),
                ],
                children: <Widget>[
                  _FilterRow(
                    search: SpectraSearchField(
                      label: l10n.cardsSearch,
                      onChanged: filterState.setQuery,
                    ),
                    folderSegments: <(String?, String)>[
                      (null, l10n.cardsAllFolders),
                      for (final String folder in folders) (folder, folder),
                    ],
                    folder: filter.folder,
                    onFolder: filterState.setFolder,
                  ),
                  const SizedBox(height: 20),
                  if (library.hasError)
                    ProblemView(
                      error: library.error!,
                      variant: SpectraButtonVariant.secondary,
                      onAction: () => ref.invalidate(savedCardsProvider),
                    )
                  else if (all.isEmpty)
                    _Notice(text: l10n.cardsEmpty)
                  else if (shown.isEmpty)
                    _Notice(text: l10n.cardsNoMatches)
                  else
                    _Grid(
                      cards: shown,
                      selectedId: wide ? selected?.id : null,
                      onTap: (SavedCard card) {
                        if (wide) {
                          setState(() => _selectedId = card.id);
                        } else {
                          GoRouter.of(context).go(AppRoutes.card(card.id));
                        }
                      },
                    ),
                  if (shown.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 16),
                    _SortCaption(
                      count: shown.length,
                      sort: filter.sort,
                      onTap: () => filterState.setSort(
                        filter.sort == CardsSort.recent
                            ? CardsSort.name
                            : CardsSort.recent,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (wide && selected != null)
              SizedBox(width: 288, child: CardPanel(card: selected)),
          ],
        );
      },
    );
  }

  /// Opens the import sheet and, on a successful import, tells the user how
  /// many cards landed (`cardsImported`, spec 7.3). The sheet itself shows
  /// its own failures inline, so a null result here is just a dismissal —
  /// nothing to report.
  Future<void> _import(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    // Read before the await: the page may be gone when the import ends.
    final TextStyle style = cardBodyStyle(context);
    final int? count = await showCardImportSheet(context);
    if (count == null) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.cardsImported(count), style: style)),
    );
  }
}

/// Search and folder control: one row when the page is 480 px or wider, the
/// folder control at most half of it and scrolling inside itself; stacked
/// below that. No folders means no folder control at all.
class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.search,
    required this.folderSegments,
    required this.folder,
    required this.onFolder,
  });

  final Widget search;
  final List<(String?, String)> folderSegments;
  final String? folder;
  final ValueChanged<String?> onFolder;

  @override
  Widget build(BuildContext context) {
    final Widget? folders = folderSegments.length <= 1
        ? null
        : SpectraSegmentedControl<String?>(
            segments: folderSegments,
            selected: folder,
            onChanged: onFolder,
          );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (folders == null) return search;
        final double natural = _segmentsWidth(context, folderSegments);
        if (constraints.maxWidth < 480) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              search,
              const SizedBox(height: 12),
              // Hugs its segments; past the width it scrolls inside itself.
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _hugged(folders, natural, constraints.maxWidth),
              ),
            ],
          );
        }
        return Row(
          children: <Widget>[
            Expanded(child: search),
            const SizedBox(width: 12),
            _hugged(
              folders,
              natural,
              constraints.maxWidth * _folderMaxFraction,
            ),
          ],
        );
      },
    );
  }

  /// Sizes [child] to its natural width, capped at [available]. The kit's
  /// segmented control fills whatever width it is given, so the width is
  /// measured here: the segments' own labels plus the control's padding.
  static Widget _hugged(Widget child, double natural, double available) =>
      SizedBox(width: math.min(natural, available), child: child);

  static double _segmentsWidth(
    BuildContext context,
    List<(String?, String)> segments,
  ) {
    // Each segment's padding (12 a side); the track's 3 a side is added once below.
    const double chrome = 24;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    double width = 6;
    for (final (String?, String) segment in segments) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: segment.$2, style: SpectraTypography.bodySmall),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      width += painter.width.ceilToDouble() + chrome;
      painter.dispose();
    }
    return width;
  }
}

/// The grid of cards. It does not scroll on its own: the page does.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.cards,
    required this.selectedId,
    required this.onTap,
  });

  final List<SavedCard> cards;

  /// The card to ring in wide layouts; null in narrow ones.
  final String? selectedId;
  final ValueChanged<SavedCard> onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: SpectraCardFace.aspectRatio,
      ),
      itemCount: cards.length,
      itemBuilder: (BuildContext context, int index) {
        final SavedCard card = cards[index];
        return SavedCardFace(
          key: Key('card-${card.id}'),
          card: card,
          selected: card.id == selectedId,
          onTap: () => onTap(card),
        );
      },
    );
  }
}

/// The count under the grid, which is also the sort control: tapping it
/// switches between most recent and name.
class _SortCaption extends StatelessWidget {
  const _SortCaption({
    required this.count,
    required this.sort,
    required this.onTap,
  });

  final int count;
  final CardsSort sort;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String text = sort == CardsSort.recent
        ? l10n.cardsCountRecent(count)
        : l10n.cardsCountName(count);
    return Semantics(
      hint: l10n.cardsSortHint,
      child: SpectraTappable(
        onTap: onTap,
        semanticsLabel: text,
        child: Text(
          text,
          style: SpectraTypography.bodySmall.copyWith(
            color: SpectraTheme.of(context).colors.textMuted,
          ),
        ),
      ),
    );
  }
}

/// The empty and no-match messages: plain text on the page, never a card.
class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: SpectraTypography.body.copyWith(
        color: SpectraTheme.of(context).colors.textSecondary,
      ),
    );
  }
}
