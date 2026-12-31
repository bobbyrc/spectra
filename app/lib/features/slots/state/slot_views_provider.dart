import 'package:chameleon/chameleon.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/session/session_streams.dart';
import 'slot_cards_provider.dart';
import 'slot_view.dart';

part 'slot_views_provider.g.dart';

/// The eight slots, ready to render. Empty while nothing is connected —
/// `slotsProvider` yields `const []` in that case, so no screen has to
/// special-case "no session" a second time.
///
/// `.value` (never `valueOrNull`, which riverpod 3 does not have) because a
/// stream provider's first frame is `AsyncLoading` and an empty grid is the
/// right thing to show for that one frame.
///
/// The colour records are read the same way, but while they are reloading
/// (after a device switch) they are ignored: the value still in the provider
/// belongs to the previous device, and must not colour this one's slots.
@riverpod
List<SlotView> slotViews(Ref ref) {
  final List<Slot> slots = ref.watch(slotsProvider).value ?? const <Slot>[];
  final int? active = ref.watch(activeSlotProvider).value;
  final AsyncValue<Map<SlotSide, SlotCardRecord>> cards = ref.watch(
    slotCardsProvider,
  );
  final Map<SlotSide, SlotCardRecord> records = cards.isLoading
      ? const <SlotSide, SlotCardRecord>{}
      : (cards.value ?? const <SlotSide, SlotCardRecord>{});
  return buildSlotViews(slots, active, records);
}
