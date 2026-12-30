import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../state/slot_view.dart';
import '../state/slot_views_provider.dart';

/// The eight slot colours as one row of lights, with the live slot at full
/// strength. Only an EMPTY slot is dark. A filled slot keeps its colour when
/// it is switched off (the light shows it dimmed), and a filled slot whose
/// colour the app does not know is grey.
class DeviceSlotLights extends ConsumerWidget {
  const DeviceSlotLights({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<SlotView> views = ref.watch(slotViewsProvider);

    final List<Color?> colors = <Color?>[
      for (final view in views)
        view.isEmpty
            ? null
            : view.color == null
            ? SpectraCardFace.unknownColor
            : Color(view.color!),
    ];
    // Pad the first frame (no views yet) so the row never changes width.
    while (colors.length < 8) {
      colors.add(null);
    }
    final int live = views.indexWhere((view) => view.isActive);

    return SpectraSlotLights(
      colors: colors,
      live: live < 0 ? null : live,
      semanticsLabel: live < 0
          ? l10n.slotsNoneLive
          : l10n.slotsLights(live + 1),
    );
  }
}
