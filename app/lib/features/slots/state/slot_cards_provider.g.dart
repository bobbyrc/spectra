// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_cards_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The colour records for the active device, held in the preferences table
/// under one key per device (`slotCards:<chip id>`).
///
/// Every write re-reads the stored value before it changes it, and writes
/// run one after another, so two records made in quick succession cannot
/// lose each other. A write that finishes after the device has changed still
/// lands under the key it started with, and only updates the state when that
/// device is still the active one.
///
/// Saving is cosmetic: a failed write is swallowed, and the slot simply shows
/// grey on the next read. It must never turn a verified load into an error.

@ProviderFor(SlotCards)
final slotCardsProvider = SlotCardsProvider._();

/// The colour records for the active device, held in the preferences table
/// under one key per device (`slotCards:<chip id>`).
///
/// Every write re-reads the stored value before it changes it, and writes
/// run one after another, so two records made in quick succession cannot
/// lose each other. A write that finishes after the device has changed still
/// lands under the key it started with, and only updates the state when that
/// device is still the active one.
///
/// Saving is cosmetic: a failed write is swallowed, and the slot simply shows
/// grey on the next read. It must never turn a verified load into an error.
final class SlotCardsProvider
    extends $AsyncNotifierProvider<SlotCards, Map<SlotSide, SlotCardRecord>> {
  /// The colour records for the active device, held in the preferences table
  /// under one key per device (`slotCards:<chip id>`).
  ///
  /// Every write re-reads the stored value before it changes it, and writes
  /// run one after another, so two records made in quick succession cannot
  /// lose each other. A write that finishes after the device has changed still
  /// lands under the key it started with, and only updates the state when that
  /// device is still the active one.
  ///
  /// Saving is cosmetic: a failed write is swallowed, and the slot simply shows
  /// grey on the next read. It must never turn a verified load into an error.
  SlotCardsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'slotCardsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$slotCardsHash();

  @$internal
  @override
  SlotCards create() => SlotCards();
}

String _$slotCardsHash() => r'e6be46096dcf184a6f9fd3fc1491ef4196823b87';

/// The colour records for the active device, held in the preferences table
/// under one key per device (`slotCards:<chip id>`).
///
/// Every write re-reads the stored value before it changes it, and writes
/// run one after another, so two records made in quick succession cannot
/// lose each other. A write that finishes after the device has changed still
/// lands under the key it started with, and only updates the state when that
/// device is still the active one.
///
/// Saving is cosmetic: a failed write is swallowed, and the slot simply shows
/// grey on the next read. It must never turn a verified load into an error.

abstract class _$SlotCards
    extends $AsyncNotifier<Map<SlotSide, SlotCardRecord>> {
  FutureOr<Map<SlotSide, SlotCardRecord>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Map<SlotSide, SlotCardRecord>>,
              Map<SlotSide, SlotCardRecord>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Map<SlotSide, SlotCardRecord>>,
                Map<SlotSide, SlotCardRecord>
              >,
              AsyncValue<Map<SlotSide, SlotCardRecord>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
