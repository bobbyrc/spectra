import 'package:chameleon/chameleon.dart';

import 'slot_cards_provider.dart';

/// One slot as the UI sees it: the SDK's [Slot] plus the facts that live
/// outside it, and the display decisions made once so no widget makes
/// them twice.
final class SlotView {
  const SlotView({required this.slot, required this.isActive, this.color});

  final Slot slot;

  /// True for the slot the device is emulating right now
  /// (`DeviceSession.activeSlot`).
  final bool isActive;

  /// The card colour Spectra recorded when it loaded this side, or null when
  /// the device has changed since (see [SlotCardRecord]). Null shows grey.
  final int? color;

  int get index => slot.index;

  /// The device labels its slots 1..8; the wire indexes them 0..7.
  int get number => slot.index + 1;

  bool get hasHf => slot.hfType != TagType.undefined;

  bool get hasLf => slot.lfType != TagType.undefined;

  bool get isEmpty => !hasHf && !hasLf;

  bool get isEnabled => slot.hfEnabled || slot.lfEnabled;

  /// One name per slot in list contexts: the HF nickname if there is one,
  /// otherwise the LF one, otherwise nothing (the tile then shows its own
  /// "empty" placeholder).
  String? get nickname {
    if (slot.hfNick.isNotEmpty) return slot.hfNick;
    if (slot.lfNick.isNotEmpty) return slot.lfNick;
    return null;
  }

  /// The types actually set on this slot, HF first.
  List<TagType> get presentTypes => <TagType>[
    if (hasHf) slot.hfType,
    if (hasLf) slot.lfType,
  ];
}

/// Pairs each slot with whether it is the active one, and with the colour
/// recorded for it. Pure, so the rules are tested without a session.
///
/// A record counts only while the device still reports the same type and
/// nickname on that side; HF is checked first, then LF.
List<SlotView> buildSlotViews(
  List<Slot> slots,
  int? activeIndex, [
  Map<SlotSide, SlotCardRecord> records = const <SlotSide, SlotCardRecord>{},
]) => <SlotView>[
  for (final Slot slot in slots)
    SlotView(
      slot: slot,
      isActive: slot.index == activeIndex,
      color: _colourFor(slot, records),
    ),
];

int? _colourFor(Slot slot, Map<SlotSide, SlotCardRecord> records) {
  final SlotCardRecord? hf = records[(slot: slot.index, sense: Sense.hf)];
  if (hf != null && hf.type == slot.hfType && hf.nick == slot.hfNick) {
    return hf.color;
  }
  final SlotCardRecord? lf = records[(slot: slot.index, sense: Sense.lf)];
  if (lf != null && lf.type == slot.lfType && lf.nick == slot.lfNick) {
    return lf.color;
  }
  return null;
}
