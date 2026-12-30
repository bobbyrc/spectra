import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/routing/device_footer.dart';
import 'package:spectra/features/slots/slots.dart';
import 'package:spectra/l10n/app_localizations.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../support/app_harness.dart';

/// Wraps [child] the way the app root does: localisations and the Spectra
/// theme, with no shell around it.
Widget _wrap(Widget child, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, page) => SpectraTheme(
          colors: SpectraColors.light,
          brightness: Brightness.light,
          child: page!,
        ),
        home: Scaffold(body: child),
      ),
    );

SlotView _view(
  int index, {
  TagType hf = TagType.undefined,
  bool enabled = false,
  int? color,
  bool active = false,
}) => SlotView(
  slot: Slot(
    index: index,
    hfType: hf,
    lfType: TagType.undefined,
    hfEnabled: enabled,
    lfEnabled: false,
  ),
  isActive: active,
  color: color,
);

void main() {
  testWidgetsApp('the footer shows the model, the status and eight lights', (
    tester,
  ) async {
    await pumpTestApp(tester, transport: (_) => FakeDevice());
    await connectToEmulator(tester);

    final Finder footer = find.byType(DeviceFooter);
    expect(footer, findsOneWidget);
    expect(
      find.descendant(of: footer, matching: find.textContaining('Ultra')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: footer, matching: find.byType(Text)),
      findsWidgets,
      reason: 'the status line is under the model name',
    );
    expect(
      find.descendant(of: footer, matching: find.byType(SpectraSlotLights)),
      findsOneWidget,
    );
  });

  testWidgets('the footer is empty with no session', (tester) async {
    await tester.pumpWidget(
      _wrap(const DeviceFooter(), overrides: appOverrides()),
    );
    await tester.pump();

    expect(find.byType(SpectraSlotLights), findsNothing);
    expect(find.text('Ultra'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lights: only empty slots are dark, off keeps its colour', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const DeviceSlotLights(),
        overrides: <Override>[
          slotViewsProvider.overrideWithValue(<SlotView>[
            _view(
              0,
              hf: TagType.em410x,
              enabled: true,
              color: 0xFFFF0000,
              active: true,
            ),
            _view(1),
            _view(2, hf: TagType.em410x, enabled: false, color: 0xFF00FF00),
            _view(3, hf: TagType.em410x, enabled: true),
          ]),
        ],
      ),
    );
    await tester.pump();

    final SpectraSlotLights lights = tester.widget<SpectraSlotLights>(
      find.byType(SpectraSlotLights),
    );
    expect(lights.colors, hasLength(8), reason: 'always eight slots');
    expect(lights.colors[0], const Color(0xFFFF0000));
    expect(lights.colors[1], isNull, reason: 'empty');
    expect(
      lights.colors[2],
      const Color(0xFF00FF00),
      reason: 'a switched-off slot keeps its colour, dimmed by the light',
    );
    expect(lights.colors[3], SpectraCardFace.unknownColor);
    expect(lights.colors[4], isNull, reason: 'padded before the first frame');
    expect(lights.live, 0);
  });

  testWidgets('lights: no live slot shows no live light', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const DeviceSlotLights(),
        overrides: <Override>[slotViewsProvider.overrideWithValue(const [])],
      ),
    );
    await tester.pump();

    final SpectraSlotLights lights = tester.widget<SpectraSlotLights>(
      find.byType(SpectraSlotLights),
    );
    expect(lights.colors, hasLength(8));
    expect(lights.live, isNull);
  });
}
