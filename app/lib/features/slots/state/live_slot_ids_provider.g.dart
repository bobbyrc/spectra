// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_slot_ids_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The IDs the device emulates for its live slot, read from the device:
/// the HF UID and the LF id, as spaced upper-case hex. A side the live slot
/// does not have, or that the firmware will not answer for, is null.
///
/// It watches the active session, the active slot and the whole slot list,
/// so it re-reads when the list changes (the idle poll publishes only
/// changes, so not on every poll). A change that leaves the list the same,
/// such as reloading another card with the same type and name, needs an
/// explicit `ref.invalidate`. Each read is guarded on its own, so one refused
/// read does not hide the other, and a session that closes mid-read yields
/// null rather than an error. Errors are caught here because Riverpod would
/// otherwise retry the whole build.

@ProviderFor(liveSlotIds)
final liveSlotIdsProvider = LiveSlotIdsProvider._();

/// The IDs the device emulates for its live slot, read from the device:
/// the HF UID and the LF id, as spaced upper-case hex. A side the live slot
/// does not have, or that the firmware will not answer for, is null.
///
/// It watches the active session, the active slot and the whole slot list,
/// so it re-reads when the list changes (the idle poll publishes only
/// changes, so not on every poll). A change that leaves the list the same,
/// such as reloading another card with the same type and name, needs an
/// explicit `ref.invalidate`. Each read is guarded on its own, so one refused
/// read does not hide the other, and a session that closes mid-read yields
/// null rather than an error. Errors are caught here because Riverpod would
/// otherwise retry the whole build.

final class LiveSlotIdsProvider
    extends
        $FunctionalProvider<
          AsyncValue<({String? hf, String? lf})>,
          ({String? hf, String? lf}),
          FutureOr<({String? hf, String? lf})>
        >
    with
        $FutureModifier<({String? hf, String? lf})>,
        $FutureProvider<({String? hf, String? lf})> {
  /// The IDs the device emulates for its live slot, read from the device:
  /// the HF UID and the LF id, as spaced upper-case hex. A side the live slot
  /// does not have, or that the firmware will not answer for, is null.
  ///
  /// It watches the active session, the active slot and the whole slot list,
  /// so it re-reads when the list changes (the idle poll publishes only
  /// changes, so not on every poll). A change that leaves the list the same,
  /// such as reloading another card with the same type and name, needs an
  /// explicit `ref.invalidate`. Each read is guarded on its own, so one refused
  /// read does not hide the other, and a session that closes mid-read yields
  /// null rather than an error. Errors are caught here because Riverpod would
  /// otherwise retry the whole build.
  LiveSlotIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveSlotIdsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveSlotIdsHash();

  @$internal
  @override
  $FutureProviderElement<({String? hf, String? lf})> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<({String? hf, String? lf})> create(Ref ref) {
    return liveSlotIds(ref);
  }
}

String _$liveSlotIdsHash() => r'51f7a433b134b840c2399ee6d00b10f9b00a9c39';
