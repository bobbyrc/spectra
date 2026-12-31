import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/format/tag_labels.dart';
import '../../../l10n/app_localizations.dart';
import '../state/slot_labels.dart';
import '../state/slot_view.dart';

/// Opens the card picker for one slot, then the load sheet. Supplied by the
/// router (or by a test); the Slots screens never import the cards feature.
typedef ChangeCard = Future<void> Function(BuildContext context, int slotIndex);

/// What a slot is called: its nickname, else its type, else "Empty".
String slotName(SlotView view, AppLocalizations l10n) =>
    view.nickname ??
    (view.isEmpty
        ? l10n.slotTypeEmpty
        : tagTypeLabel(view.presentTypes.first, l10n));

/// One slot drawn as a card: its name (nickname, else the type), colour,
/// coil and state, from [view]. Layout only; the state is in [view].
class SlotCardFace extends ConsumerWidget {
  const SlotCardFace({
    required this.view,
    this.size = SpectraCardSize.small,
    this.id,
    this.selected = false,
    this.onTap,
    this.namePrefix,
    super.key,
  });

  final SlotView view;
  final SpectraCardSize size;

  /// The live slot's ID, shown on large and medium faces only. Null hides it.
  final String? id;
  final bool selected;
  final VoidCallback? onTap;

  /// Put in front of the name, such as "2  " on a stack strip.
  final String? namePrefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (view.isEmpty) {
      return SpectraCardFace.empty(
        name: l10n.slotTypeEmpty,
        size: size,
        selected: selected,
        onTap: onTap,
        semanticsLabel: l10n.slotEmptySemantics(view.number),
      );
    }
    final String name = slotName(view, l10n);
    final TagType type = view.hasHf ? view.slot.hfType : view.slot.lfType;
    final String shown = namePrefix == null ? name : '$namePrefix$name';
    // The semantics label replaces the card's own text, so it has to carry
    // what the card shows: each type not already named, and the ID if drawn.
    final String announced = <String>[
      name,
      for (final TagType t in view.presentTypes)
        if (tagTypeLabel(t, l10n) != name) tagTypeLabel(t, l10n),
      if (id != null && size != SpectraCardSize.small) id!,
    ].join(', ');
    return SpectraCardFace(
      name: shown,
      color: view.color == null ? null : Color(view.color!),
      coil: view.hasHf ? SpectraCoil.high : SpectraCoil.low,
      type: tagTypeLabel(type, l10n),
      id: id,
      off: !view.isEnabled,
      size: size,
      selected: selected,
      onTap: onTap,
      semanticsLabel: l10n.slotCardSemantics(
        view.number,
        announced,
        slotStateWord(view, l10n),
      ),
    );
  }
}

/// The line under a card: the slot's number, its state word, and an optional
/// trailing action. An empty slot shows only its number.
class SlotCaption extends StatelessWidget {
  const SlotCaption({required this.view, this.trailing, super.key});

  final SlotView view;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    return SizedBox(
      height: 28,
      child: Row(
        children: <Widget>[
          Text(
            // l10n-exempt: a slot number, not language
            '${view.number}',
            style: SpectraTypography.bodySmall.copyWith(
              color: colors.textPrimary,
            ),
          ),
          if (view.isEmpty)
            const Spacer()
          else ...<Widget>[
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                slotStateWord(view, l10n),
                overflow: TextOverflow.ellipsis,
                style: SpectraTypography.bodySmall.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ),
          ],
          ?trailing,
        ],
      ),
    );
  }
}
