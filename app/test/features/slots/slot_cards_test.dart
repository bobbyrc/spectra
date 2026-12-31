import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/app.dart';
import 'package:spectra/core/session/active_device.dart';
import 'package:spectra/data/data.dart';
import 'package:spectra/features/slots/slots.dart';
import 'package:spectra/features/slots/state/slot_editor_controller.dart';
import 'package:spectra/features/slots/state/slot_view.dart';

import '../../support/app_harness.dart';

const int _red = 0xFFAA0000;

SlotView _view(WidgetTester tester, int index) => readProvider(
  tester,
  slotViewsProvider,
).firstWhere((SlotView v) => v.index == index);

SlotCards _cards(WidgetTester tester) {
  keepAlive(tester, slotCardsProvider);
  return readProvider(tester, slotCardsProvider.notifier);
}

Map<SlotSide, SlotCardRecord> _records(WidgetTester tester) =>
    readProvider(tester, slotCardsProvider).requireValue;

/// Starts [pending], pumps the fake's replies through, then awaits it. See
/// `slot_editor_controller_test.dart`'s `_pump` for why a bare await hangs.
Future<void> _settle(WidgetTester tester, Future<void> pending) async {
  await pumpFrames(tester, count: 20, step: const Duration(milliseconds: 20));
  await pending;
  await pumpFrames(tester, count: 5, step: const Duration(milliseconds: 20));
}

/// Slot 0 starts as the fake's MIFARE Classic 1K, nicknamed 'Fake 1K'.
Future<void> _recordSlot0(WidgetTester tester, {int? color = _red}) => _settle(
  tester,
  _cards(tester)
      .record(0, type: TagType.mifare1k, nick: 'Fake 1K', color: color),
);

void main() {
  testWidgetsApp('a recorded load shows its colour on the slot', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);

    await _recordSlot0(tester);

    expect(_view(tester, 0).color, _red);
    expect(_view(tester, 1).color, isNull);
  });

  testWidgetsApp('a nickname changed on the device turns the slot grey', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);
    await _recordSlot0(tester);

    // Not through the editor, so the record is not told about it.
    final session = readProvider(tester, activeSessionProvider)!.session;
    await _settle(tester, session.slots.rename(0, Sense.hf, 'Changed'));

    expect(_view(tester, 0).color, isNull);
  });

  testWidgetsApp('renaming in Spectra keeps the colour', (tester) async {
    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);
    await _recordSlot0(tester);

    keepAlive(tester, slotEditorProvider(0));
    final SlotEditor editor = readProvider(
      tester,
      slotEditorProvider(0).notifier,
    );
    await _settle(tester, editor.rename(Sense.hf, 'Office'));

    expect(_view(tester, 0).slot.hfNick, 'Office');
    expect(_view(tester, 0).color, _red);
  });

  testWidgetsApp('a rename leaves a record for another nickname grey', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);
    // The record says 'Old', but the device has 'Fake 1K' on this slot.
    await _settle(
      tester,
      _cards(tester)
          .record(0, type: TagType.mifare1k, nick: 'Old', color: _red),
    );

    keepAlive(tester, slotEditorProvider(0));
    final SlotEditor editor = readProvider(
      tester,
      slotEditorProvider(0).notifier,
    );
    await _settle(tester, editor.rename(Sense.hf, 'Office'));

    expect(_view(tester, 0).slot.hfNick, 'Office');
    expect(_view(tester, 0).color, isNull);
    // The stored record itself is untouched, so it cannot match later.
    expect(_records(tester)[(slot: 0, sense: Sense.hf)]?.nick, 'Old');
  });

  testWidgetsApp('a rename leaves a record for another tag type grey', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);
    // The device's slot 0 is a MIFARE Classic 1K; the record is a 4K.
    await _settle(
      tester,
      _cards(tester)
          .record(0, type: TagType.mifare4k, nick: 'Fake 1K', color: _red),
    );

    keepAlive(tester, slotEditorProvider(0));
    final SlotEditor editor = readProvider(
      tester,
      slotEditorProvider(0).notifier,
    );
    await _settle(tester, editor.rename(Sense.hf, 'Office'));

    expect(_view(tester, 0).slot.hfNick, 'Office');
    expect(_view(tester, 0).color, isNull);
    expect(_records(tester)[(slot: 0, sense: Sense.hf)]?.nick, 'Fake 1K');
  });

  testWidgetsApp('recording with no colour removes the record', (tester) async {
    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);
    await _recordSlot0(tester);

    await _recordSlot0(tester, color: null);

    expect(_view(tester, 0).color, isNull);
  });

  testWidgetsApp('two devices do not share records', (tester) async {
    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);
    await _recordSlot0(tester);
    final DeviceIdentity device = readProvider(tester, activeDeviceProvider)!;

    readProvider(
      tester,
      activeDeviceProvider.notifier,
    ).select(const DeviceIdentity('some-other-chip'));
    await pumpFrames(tester);
    expect(readProvider(tester, slotCardsProvider).value, isEmpty);

    readProvider(tester, activeDeviceProvider.notifier).select(device);
    await pumpFrames(tester);
    expect(_view(tester, 0).color, _red);
  });

  testWidgetsApp('a stored record is read on connect', (tester) async {
    final FakeDevice device = FakeDevice();
    await tester.pumpWidget(testApp(transport: (_) => device));
    await _settle(
      tester,
      readProvider(tester, preferencesRepositoryProvider).write(
        'slotCards:${device.firmware.config.chipId}',
        '{"0.hf": {"type": "mifare1k", "nick": "Fake 1K", "color": $_red}}',
      ),
    );
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);
    await pumpFrames(tester);

    expect(_view(tester, 0).color, _red);
  });

  testWidgetsApp('unreadable stored JSON is ignored', (tester) async {
    final FakeDevice device = FakeDevice();
    await tester.pumpWidget(testApp(transport: (_) => device));
    await _settle(
      tester,
      readProvider(tester, preferencesRepositoryProvider).write(
        'slotCards:${device.firmware.config.chipId}',
        '{"0.hf": {"type": "mifare1k"',
      ),
    );
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);
    await pumpFrames(tester);

    expect(readProvider(tester, slotCardsProvider).value, isEmpty);
    expect(_view(tester, 0).color, isNull);
  });

  testWidgetsApp('an entry with an unknown tag type is ignored', (
    tester,
  ) async {
    final FakeDevice device = FakeDevice();
    await tester.pumpWidget(testApp(transport: (_) => device));
    await _settle(
      tester,
      readProvider(tester, preferencesRepositoryProvider).write(
        'slotCards:${device.firmware.config.chipId}',
        '{"0.hf": {"type": "no-such-type", "nick": "Fake 1K", "color": 1}}',
      ),
    );
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);
    await pumpFrames(tester);

    expect(readProvider(tester, slotCardsProvider).value, isEmpty);
  });

  testWidgetsApp('a rename whose editor closes mid-write keeps the colour', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(transport: (_) => FakeDevice()));
    await connectToEmulator(tester);
    keepAlive(tester, slotViewsProvider);
    await _recordSlot0(tester);

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(SpectraRoot)),
      listen: false,
    );
    final ProviderSubscription<Object?> listener = container.listen(
      slotEditorProvider(0),
      (_, _) {},
    );
    final Future<void> pending = container
        .read(slotEditorProvider(0).notifier)
        .rename(Sense.hf, 'Office');
    // The only listener goes while the write is on the wire.
    listener.close();
    await pumpFrames(tester, count: 20, step: const Duration(milliseconds: 20));
    await pending;
    await pumpFrames(tester, count: 5, step: const Duration(milliseconds: 20));

    expect(_view(tester, 0).slot.hfNick, 'Office');
    expect(_view(tester, 0).color, _red);
  });

  // The pure rule, without a session: HF is checked first, then LF, and a
  // side whose type or name no longer matches gets no colour.
  group('buildSlotViews', () {
    const SlotCardRecord hfRecord = SlotCardRecord(
      type: TagType.mifare1k,
      nick: 'Badge',
      color: _red,
    );
    const SlotCardRecord lfRecord = SlotCardRecord(
      type: TagType.em410x,
      nick: 'Fob',
      color: 0xFF00AA00,
    );

    Slot slot({
      TagType hf = TagType.undefined,
      String hfNick = '',
      TagType lf = TagType.undefined,
      String lfNick = '',
    }) => Slot(
      index: 0,
      hfType: hf,
      lfType: lf,
      hfEnabled: hf != TagType.undefined,
      lfEnabled: lf != TagType.undefined,
      hfNick: hfNick,
      lfNick: lfNick,
    );

    test('colours a side whose type and name still match', () {
      final List<SlotView> views = buildSlotViews(
        <Slot>[slot(hf: TagType.mifare1k, hfNick: 'Badge')],
        null,
        <SlotSide, SlotCardRecord>{(slot: 0, sense: Sense.hf): hfRecord},
      );
      expect(views.single.color, _red);
    });

    test('a changed nickname or type means no colour', () {
      final Map<SlotSide, SlotCardRecord> records = <SlotSide, SlotCardRecord>{
        (slot: 0, sense: Sense.hf): hfRecord,
      };
      expect(
        buildSlotViews(
          <Slot>[slot(hf: TagType.mifare1k, hfNick: 'Other')],
          null,
          records,
        ).single.color,
        isNull,
      );
      expect(
        buildSlotViews(
          <Slot>[slot(hf: TagType.mifare1k, hfNick: 'Badge')],
          null,
          records,
        ).single.color,
        _red,
      );
      expect(
        buildSlotViews(
          <Slot>[slot(hf: TagType.ntag215, hfNick: 'Badge')],
          null,
          records,
        ).single.color,
        isNull,
      );
    });

    test('the HF side wins, and LF is used when HF does not match', () {
      final Map<SlotSide, SlotCardRecord> records = <SlotSide, SlotCardRecord>{
        (slot: 0, sense: Sense.hf): hfRecord,
        (slot: 0, sense: Sense.lf): lfRecord,
      };
      expect(
        buildSlotViews(
          <Slot>[
            slot(
              hf: TagType.mifare1k,
              hfNick: 'Badge',
              lf: TagType.em410x,
              lfNick: 'Fob',
            ),
          ],
          null,
          records,
        ).single.color,
        _red,
      );
      expect(
        buildSlotViews(
          <Slot>[
            slot(
              hf: TagType.ntag215,
              hfNick: 'Badge',
              lf: TagType.em410x,
              lfNick: 'Fob',
            ),
          ],
          null,
          records,
        ).single.color,
        0xFF00AA00,
      );
    });
  });
}
