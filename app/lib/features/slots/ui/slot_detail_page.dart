import 'dart:async';

import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/errors/problem_view.dart';
import '../../../core/routing/sub_page_scaffold.dart';
import '../../../l10n/app_localizations.dart';
import '../state/live_slot_ids_provider.dart';
import '../state/slot_editor_controller.dart';
import '../state/slot_view.dart';
import '../state/slot_views_provider.dart';
import 'slot_card.dart';
import 'slot_sense_section.dart';

/// Spec 7.7 step 2's editor: everything one slot can be changed to. Layout
/// only; every mutation goes through `slotEditorProvider`.
class SlotDetailPage extends ConsumerWidget {
  const SlotDetailPage({required this.index, this.onChangeCard, super.key});

  /// The wire index, 0..7. `-1` when the route named something that is not
  /// an index at all.
  final int index;

  /// Null hides "Change card". The router wires it; see [ChangeCard].
  final ChangeCard? onChangeCard;

  /// Pane width from which the card sits beside the groups.
  static const double _wideBreakpoint = 620;
  static const double _cardColumnWidth = 304;
  static const double _groupsMaxWidth = 480;
  static const double _gutter = 28;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    final List<SlotView> views = ref.watch(slotViewsProvider);
    final SlotView? view = views
        .where((SlotView v) => v.index == index)
        .firstOrNull;

    if (view == null) {
      return SubPageScaffold(
        title: l10n.slotsTitle,
        children: <Widget>[
          SpectraGroup(
            children: <Widget>[SpectraListTile(title: l10n.slotNotFound)],
          ),
        ],
      );
    }

    final AsyncValue<void> editing = ref.watch(slotEditorProvider(index));
    final bool busy = editing.isLoading;
    final SlotEditor editor = ref.read(slotEditorProvider(index).notifier);
    // The IDs belong to the live slot only; any other slot shows none.
    final ({String? hf, String? lf})? ids = view.isActive
        ? ref.watch(liveSlotIdsProvider).value
        : null;
    final String? id = ids?.hf ?? ids?.lf;

    final Widget card = SlotCardFace(
      view: view,
      size: SpectraCardSize.large,
      id: id,
    );
    final List<Widget> actions = <Widget>[
      if (view.isActive)
        Row(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.connected,
                shape: BoxShape.circle,
              ),
              child: const SizedBox(width: 8, height: 8),
            ),
            const SizedBox(width: SpectraSpacing.sm),
            Text(
              l10n.slotStateLive,
              style: SpectraTypography.label.copyWith(color: colors.connected),
            ),
          ],
        )
      else
        SpectraButton(
          label: l10n.slotMakeActive,
          onPressed: busy ? null : () => unawaited(editor.makeActive()),
        ),
      if (onChangeCard != null)
        SpectraButton(
          label: l10n.slotChangeCard,
          variant: SpectraButtonVariant.secondary,
          onPressed: busy
              ? null
              : () => unawaited(onChangeCard!(context, view.index)),
        ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= _wideBreakpoint;
        final Widget groups = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SlotSenseSection(view: view, sense: Sense.hf, busy: busy),
            SlotSenseSection(view: view, sense: Sense.lf, busy: busy),
          ],
        );
        return SubPageScaffold(
          title: l10n.slotDetailTitle(view.number),
          maxContentWidth: wide ? double.infinity : 640,
          children: <Widget>[
            // A fixed 2 px line under the title while a change is saved, so
            // nothing shifts when it starts or ends.
            SizedBox(
              height: 2,
              child: busy
                  ? LinearProgressIndicator(
                      minHeight: 2,
                      color: colors.accent,
                      backgroundColor: colors.border,
                      semanticsLabel: l10n.slotSaving,
                    )
                  : null,
            ),
            const SizedBox(height: SpectraSpacing.md),
            if (editing.error case final Object problem) ...<Widget>[
              ProblemView(
                error: problem,
                variant: SpectraButtonVariant.secondary,
                onAction: () =>
                    ref.read(slotEditorProvider(index).notifier).reset(),
              ),
              const SizedBox(height: SpectraSpacing.lg),
            ],
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: _cardColumnWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        card,
                        const SizedBox(height: 18),
                        ..._stacked(actions, 8),
                      ],
                    ),
                  ),
                  const SizedBox(width: _gutter),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: _groupsMaxWidth,
                        ),
                        child: groups,
                      ),
                    ),
                  ),
                ],
              )
            else ...<Widget>[
              card,
              const SizedBox(height: 18),
              ..._stacked(actions, 8),
              const SizedBox(height: SpectraSpacing.xl),
              groups,
            ],
          ],
        );
      },
    );
  }

  /// [items] one under another with [gap] between them, and none after the
  /// last.
  static List<Widget> _stacked(List<Widget> items, double gap) => <Widget>[
    for (int i = 0; i < items.length; i++) ...<Widget>[
      if (i > 0) SizedBox(height: gap),
      items[i],
    ],
  ];
}
