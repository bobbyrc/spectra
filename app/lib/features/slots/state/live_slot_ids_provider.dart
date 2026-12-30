import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/format/hex.dart';
import '../../../core/session/active_device.dart';
import '../../../core/session/active_session.dart';
import '../../../core/session/session_streams.dart';

part 'live_slot_ids_provider.g.dart';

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
@riverpod
Future<({String? hf, String? lf})> liveSlotIds(Ref ref) async {
  final ActiveSession? active = ref.watch(activeSessionProvider);
  final int? index = ref.watch(activeSlotProvider).value;
  final List<Slot> slots = ref.watch(slotsProvider).value ?? const <Slot>[];
  final Slot? live = slots.where((Slot s) => s.index == index).firstOrNull;
  final (TagType, TagType)? types = live == null
      ? null
      : (live.hfType, live.lfType);
  if (active == null || types == null) return (hf: null, lf: null);

  final emulator = active.session.emulator;
  final (TagType hfType, TagType lfType) = types;
  final String? hf = hfType == TagType.undefined
      ? null
      : await _guarded(() async {
          final Hf14aTag tag = await emulator.getAntiColl();
          return toHex(tag.uid, separator: ' ');
        });
  final String? lf = lfType == TagType.undefined
      ? null
      : await _guarded(
          () async => toHex(await emulator.getLfId(lfType), separator: ' '),
        );
  return (hf: hf, lf: lf);
}

/// The IDs a screen may show for the live slot: null while the read is
/// still running. `.value` keeps the previous slot's IDs through a reload, so
/// reading it straight would show them beside the new slot's name.
({String? hf, String? lf})? liveSlotIdsFor(
  AsyncValue<({String? hf, String? lf})> ids,
) => ids.isLoading ? null : ids.value;

Future<String?> _guarded(Future<String> Function() read) async {
  try {
    return await read();
  } on ChameleonException {
    return null;
  } on ArgumentError {
    return null;
  }
}
