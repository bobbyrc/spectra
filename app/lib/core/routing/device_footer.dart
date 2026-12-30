import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../features/slots/slots.dart';
import '../../l10n/app_localizations.dart';
import '../session/active_device.dart';
import '../session/active_session.dart';
import '../session/device_status.dart';
import '../session/session_streams.dart';

/// The sidebar footer: the connected device's name, how it is connected, and
/// its eight slot lights. Nothing while no device is connected.
class DeviceFooter extends ConsumerWidget {
  const DeviceFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ActiveSession? active = ref.watch(activeSessionProvider);
    if (active == null) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SpectraTheme theme = SpectraTheme.of(context);
    final DeviceInfo? info = ref.watch(deviceInfoProvider).value;
    final BatteryInfo? battery = ref.watch(batteryProvider).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          deviceModelName(l10n, info, fallback: l10n.navDevice),
          style: SpectraTypography.label.copyWith(
            color: theme.colors.textPrimary,
          ),
        ),
        Text(
          deviceStatusLine(l10n, kind: active.device.kind, battery: battery),
          style: SpectraTypography.bodySmall.copyWith(
            color: theme.colors.textMuted,
          ),
        ),
        const SizedBox(height: SpectraSpacing.md),
        const DeviceSlotLights(),
      ],
    );
  }
}
