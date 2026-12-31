import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../state/slot_view.dart';
import '../state/slot_views_provider.dart';
import 'slot_card.dart';

/// **The Slots feature's public API** (spec 8.3). Asks the user which of the
/// device's eight slots to use, and resolves to that slot's **wire index**
/// (0..7) — the same number `SlotsFacade` takes — or null if the sheet was
/// dismissed.
///
/// Contract for the features that call it (Phase 6 "save to slot", Phase 7
/// "load to slot"):
///
/// - Import it as `package:spectra/features/slots/slots.dart`. Never reach
///   into `features/slots/ui/…` or `features/slots/state/…` (spec 8.4).
/// - The returned index is a wire index, not a display number. Pass it
///   straight to `session.slots`; add one only when showing it to a person.
/// - It resolves to null on dismissal, and callers must handle that: it is
///   the normal way out of the sheet, not an error.
/// - [isSelectable] filters what may be chosen — an unselectable slot is
///   still shown, and still reads exactly as the device has it (enabled,
///   active), but it cannot be tapped, so the user can see why a slot is
///   not on offer. Pass, say, `(v) => v.slot.hfType.family ==
///   TagFamily.mifareClassic` to restrict a MIFARE Classic write target.
/// - The sheet shows the device's own state: the live slot is marked, and
///   nothing else is chosen on the caller's behalf. A caller that needs its
///   own selection has to add it here first.
/// - With nothing connected the sheet shows the empty state and can only be
///   dismissed; it never opens a session of its own.
/// - It changes nothing on the device. Choosing a slot is a choice, not a
///   write — the caller does the write.
Future<int?> showSlotPicker(
  BuildContext context, {
  bool Function(SlotView slot)? isSelectable,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return SpectraBottomSheet.show<int>(
    context: context,
    title: l10n.slotPickerTitle,
    builder: (BuildContext context) => SlotPicker(isSelectable: isSelectable),
  );
}

/// The picker's body, for a caller that wants it inline rather than modal.
/// Pops the enclosing route with the chosen wire index.
class SlotPicker extends ConsumerWidget {
  const SlotPicker({this.isSelectable, super.key});

  final bool Function(SlotView slot)? isSelectable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<SlotView> views = ref.watch(slotViewsProvider);
    if (views.isEmpty) {
      return SpectraGroup(
        bottomGap: 0,
        children: <Widget>[SpectraListTile(title: l10n.slotsEmpty)],
      );
    }

    // Two columns. A slot the caller cannot use is still drawn, as the device
    // has it, but faded and not tappable: the user sees why it is not offered.
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < views.length; i += 2) {
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: _cell(context, views[i])),
            const SizedBox(width: SpectraSpacing.md),
            Expanded(
              child: i + 1 < views.length
                  ? _cell(context, views[i + 1])
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.6,
      ),
      child: SingleChildScrollView(
        // The selection ring is drawn just outside a card; the inset keeps it
        // inside the scroll area, where it would otherwise be clipped.
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Column(children: <Widget>[...rows]),
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, SlotView view) {
    final bool selectable = isSelectable?.call(view) ?? true;
    return Opacity(
      opacity: selectable ? 1 : 0.4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SlotCardFace(
            key: Key('pickSlot-${view.number}'),
            view: view,
            selected: view.isActive,
            onTap: selectable
                ? () => Navigator.of(context).pop(view.index)
                : null,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 12),
            child: SlotCaption(view: view),
          ),
        ],
      ),
    );
  }
}
