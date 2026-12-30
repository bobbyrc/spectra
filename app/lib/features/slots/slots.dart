/// The Slots feature's public API (spec 8.3): its screens, and the slot
/// picker other features call to ask "which slot?".
///
/// Nothing else in the app may import `features/slots/…` directly. The
/// picker's contract is on [showSlotPicker]. Everything is behind a `show`
/// clause: the surface another feature may build against is exactly the
/// picker, the slot it resolves to, and the list the picker draws from —
/// how a tag type is spelled is core's `format/tag_labels.dart`, not this
/// feature's to hand out (R28).
///
/// The firmware's nickname limit travels with the picker: a feature that
/// loads a card into a slot has to name that slot, and it must apply the
/// same 32-byte rule the slot editor applies (Phase 7).
library;

export 'state/live_slot_ids_provider.dart' show liveSlotIdsProvider;
export 'state/slot_cards_provider.dart'
    show SlotCardRecord, SlotCards, SlotSide, slotCardsProvider;
export 'state/slot_nickname.dart' show slotNicknameMaxBytes;
export 'state/slot_view.dart' show SlotView;
export 'state/slot_views_provider.dart' show slotViewsProvider;
// The router composes every feature from its barrel (`core/routing/
// app_sections.dart`); these two are that entry, not a cross-feature API.
export 'ui/device_slot_lights.dart' show DeviceSlotLights;
export 'ui/slot_card.dart' show ChangeCard;
export 'ui/slot_detail_page.dart' show SlotDetailPage;
export 'ui/slot_picker.dart' show showSlotPicker;
export 'ui/slots_page.dart' show SlotsPage;
