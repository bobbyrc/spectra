import 'dart:convert';

import 'package:chameleon/chameleon.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/session/active_device.dart';
import '../../../data/data.dart';

part 'slot_cards_provider.g.dart';

/// One side of one slot: the wire index (0..7) and the sense (HF or LF).
typedef SlotSide = ({int slot, Sense sense});

/// What Spectra loaded into one side of one slot. The device stores no
/// colour, so Spectra keeps this itself, per device, and it only counts
/// while the device still reports the same [type] and [nick] (see
/// `buildSlotViews`).
final class SlotCardRecord {
  const SlotCardRecord({
    required this.type,
    required this.nick,
    required this.color,
  });

  final TagType type;
  final String nick;

  /// An ARGB colour, as `SavedCard.color` stores it.
  final int color;
}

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
@Riverpod(keepAlive: true)
class SlotCards extends _$SlotCards {
  Future<void> _queue = Future<void>.value();

  @override
  Future<Map<SlotSide, SlotCardRecord>> build() async {
    final DeviceIdentity? identity = ref.watch(activeDeviceProvider);
    if (identity == null) return const <SlotSide, SlotCardRecord>{};
    return _decode(
      await ref.watch(preferencesRepositoryProvider).read(_keyFor(identity)),
    );
  }

  /// Records what was loaded into [slot] on the side [type] belongs to.
  /// A null [color] removes the record (quick emulate and similar loads
  /// carry no colour).
  Future<void> record(
    int slot, {
    required TagType type,
    required String nick,
    required int? color,
  }) {
    final Sense sense = type.sense;
    if (sense == Sense.none) return Future<void>.value();
    return _update((Map<SlotSide, SlotCardRecord> map) {
      final SlotSide side = (slot: slot, sense: sense);
      if (color == null) {
        map.remove(side);
      } else {
        map[side] = SlotCardRecord(type: type, nick: nick, color: color);
      }
    });
  }

  /// Keeps a record in step with a rename made in Spectra. Without it the
  /// record's nickname stops matching and the slot goes grey. [type] and
  /// [from] are what the device reported before the rename: a record that
  /// does not describe that is left alone, or a later match would revive a
  /// colour for a different card.
  Future<void> renamed(
    int slot,
    Sense sense, {
    required TagType type,
    required String from,
    required String to,
  }) => _update((Map<SlotSide, SlotCardRecord> map) {
    final SlotSide side = (slot: slot, sense: sense);
    final SlotCardRecord? record = map[side];
    if (record == null || !recordMatches(record, type, from)) return;
    map[side] = SlotCardRecord(
      type: record.type,
      nick: to,
      color: record.color,
    );
  });

  Future<void> _update(void Function(Map<SlotSide, SlotCardRecord>) change) {
    final DeviceIdentity? identity = ref.read(activeDeviceProvider);
    if (identity == null) return Future<void>.value();
    final PreferencesRepository repository = ref.read(
      preferencesRepositoryProvider,
    );
    final String key = _keyFor(identity);

    // Cosmetic, so a failed write is dropped here; the queue carries on.
    final Future<void> run = _queue
        .then((_) async {
          final Map<SlotSide, SlotCardRecord> map = await _readKey(
            repository,
            key,
          );
          change(map);
          await _writeKey(repository, key, map);
          if (!ref.mounted) return;
          if (ref.read(activeDeviceProvider) == identity) {
            state = AsyncData<Map<SlotSide, SlotCardRecord>>(map);
          }
        })
        .catchError((Object _) {});
    _queue = run;
    return run;
  }
}

/// Whether [record] still describes a side the device reports as [type] and
/// [nick]. The one rule both the colour and a rename's update go by.
bool recordMatches(SlotCardRecord record, TagType type, String nick) =>
    record.type == type && record.nick == nick;

String _keyFor(DeviceIdentity identity) => 'slotCards:${identity.chipId}';

Future<Map<SlotSide, SlotCardRecord>> _readKey(
  PreferencesRepository repository,
  String key,
) async => _decode(await repository.read(key));

Future<void> _writeKey(
  PreferencesRepository repository,
  String key,
  Map<SlotSide, SlotCardRecord> map,
) => repository.write(key, _encode(map));

/// Reads the stored JSON. Anything unreadable, or any entry with an unknown
/// type or a missing field, is dropped rather than reported: a record is a
/// convenience, and a bad one must not stop the slots from showing.
Map<SlotSide, SlotCardRecord> _decode(String? raw) {
  final Map<SlotSide, SlotCardRecord> out = <SlotSide, SlotCardRecord>{};
  if (raw == null) return out;
  final Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } on FormatException {
    return out;
  }
  if (decoded is! Map<String, dynamic>) return out;
  for (final MapEntry<String, dynamic> entry in decoded.entries) {
    final List<String> parts = entry.key.split('.');
    if (parts.length != 2) continue;
    final int? slot = int.tryParse(parts[0]);
    final Sense? sense = switch (parts[1]) {
      'hf' => Sense.hf,
      'lf' => Sense.lf,
      _ => null,
    };
    final Object? value = entry.value;
    if (slot == null || sense == null || value is! Map<String, dynamic>) {
      continue;
    }
    final Object? typeName = value['type'];
    final Object? nick = value['nick'];
    final Object? color = value['color'];
    final TagType? type = TagType.values
        .where((TagType t) => t.name == typeName)
        .firstOrNull;
    if (type == null || nick is! String || color is! int) continue;
    out[(slot: slot, sense: sense)] = SlotCardRecord(
      type: type,
      nick: nick,
      color: color,
    );
  }
  return out;
}

String _encode(Map<SlotSide, SlotCardRecord> map) =>
    jsonEncode(<String, Object>{
      for (final MapEntry<SlotSide, SlotCardRecord> entry in map.entries)
        '${entry.key.slot}.${entry.key.sense.name}': <String, Object>{
          'type': entry.value.type.name,
          'nick': entry.value.nick,
          'color': entry.value.color,
        },
    });
