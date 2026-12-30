import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/format/tag_labels.dart';
import '../../../core/routing/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../state/slot_view.dart';
import '../state/slot_views_provider.dart';

/// Spec 7.7 step 2: the grid of eight. Layout only — the state is
/// `slotViewsProvider` and every mutation lives in the detail screen.
class SlotsPage extends ConsumerWidget {
  const SlotsPage({super.key});

  /// Wide enough for a nickname plus two type labels, narrow enough that a
  /// phone gets one column and a desktop window gets three or four.
  static const double _tileMaxWidth = 320;
  static const double _tileHeight = 132;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<SlotView> views = ref.watch(slotViewsProvider);

    if (views.isEmpty) {
      return SpectraPage(
        title: l10n.navSlots,
        children: <Widget>[SpectraCard(child: Text(l10n.slotsEmpty))],
      );
    }

    // The grid cannot sit inside SpectraPage's own scroll view, so the title
    // is drawn here instead. Task 5 rebuilds this screen.
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SpectraSpacing.lg,
              SpectraSpacing.xl,
              SpectraSpacing.lg,
              0,
            ),
            child: Semantics(
              header: true,
              child: Text(
                l10n.navSlots,
                style: SpectraTypography.headline.copyWith(
                  color: SpectraTheme.of(context).colors.textPrimary,
                ),
              ),
            ),
          ),
          Expanded(child: _grid(context, l10n, views)),
        ],
      ),
    );
  }

  Widget _grid(
    BuildContext context,
    AppLocalizations l10n,
    List<SlotView> views,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.all(SpectraSpacing.lg),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: _tileMaxWidth,
        mainAxisExtent: _tileHeight,
        crossAxisSpacing: SpectraSpacing.md,
        mainAxisSpacing: SpectraSpacing.md,
      ),
      itemCount: views.length,
      itemBuilder: (BuildContext context, int i) {
        final SlotView view = views[i];
        return SpectraSlotTile(
          number: view.number,
          enabled: view.isEnabled,
          nickname: view.nickname,
          tagTypes: slotTypeLabels(view.presentTypes, l10n),
          active: view.isActive,
          onTap: () => GoRouter.of(context).go(AppRoutes.slot(view.index)),
        );
      },
    );
  }
}
