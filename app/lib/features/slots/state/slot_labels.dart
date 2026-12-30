import 'package:chameleon/chameleon.dart';

import '../../../l10n/app_localizations.dart';
import 'slot_view.dart';

/// The tag types the user may put in a slot, derived from the SDK's own
/// families rather than a hand-typed list.
///
/// `TagFamily.iso14443_4` and `TagFamily.seos` are excluded: the SDK has no
/// emulator support for them (`FakeFirmware._dispatch` answers the whole
/// `CommandRange.iso14443_4` range with NOT_IMPLEMENTED, and
/// `FakeFirmwareConfig.defaultCapabilities` advertises none of 6000-6005),
/// so offering them would be a type the app could set but never fill.
List<TagType> selectableTypes(Sense sense) => TagType.values
    .where(
      (TagType t) =>
          t != TagType.undefined &&
          switch (sense) {
            Sense.hf =>
              t.family == TagFamily.mifareClassic ||
                  t.family == TagFamily.ultralight,
            Sense.lf => t.family == TagFamily.lf,
            Sense.none => false,
          },
    )
    .toList(growable: false);

/// The one word a slot's card, caption and stack strip carry: live wins,
/// then off, then which frequencies are on. Shared so the page, the stack
/// and the picker never disagree about a slot.
String slotStateWord(SlotView view, AppLocalizations l10n) {
  if (view.isActive) return l10n.slotStateLive;
  final bool hfOn = view.hasHf && view.slot.hfEnabled;
  final bool lfOn = view.hasLf && view.slot.lfEnabled;
  if (!hfOn && !lfOn) return l10n.slotStateOff;
  if (hfOn && lfOn) return l10n.slotStateBoth;
  return hfOn ? l10n.slotStateHigh : l10n.slotStateLow;
}
