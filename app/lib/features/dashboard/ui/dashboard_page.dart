import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/session/active_device.dart';
import '../../../core/session/device_status.dart';
import '../../../core/session/session_streams.dart';
import '../../../core/session/sessions.dart';
import '../../../l10n/app_localizations.dart';
import '../../slots/slots.dart';
import 'limited_dashboard.dart';

/// Spec 7.7 step 1: what the device is, how it is doing, and how to let go
/// of it. Layout only.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ConnectionState status = ref.watch(connectionStatusProvider);

    Future<void> disconnect() async {
      final identity = ref.read(activeDeviceProvider);
      ref.read(activeDeviceProvider.notifier).select(null);
      if (identity != null) {
        await ref.read(sessionsProvider.notifier).disconnect(identity);
      }
    }

    final DeviceInfo? info = ref.watch(deviceInfoProvider).value;
    final BatteryInfo? battery = ref.watch(batteryProvider).value;
    final DeviceMode? mode = ref.watch(modeProvider).value;
    final int? slot = ref.watch(activeSlotProvider).value;
    final TransportKind? kind = ref.watch(activeSessionProvider)?.device.kind;
    final String title = deviceModelName(l10n, info, fallback: l10n.navDevice);
    final String subtitle = deviceStatusLine(
      l10n,
      kind: kind,
      battery: battery,
    );
    final String unknown = l10n.dashboardUnknown;

    if (status is SessionLimited) {
      return LimitedDashboard(
        state: status,
        title: title,
        subtitle: subtitle,
        onDisconnect: disconnect,
      );
    }

    return SpectraPage(
      title: title,
      subtitle: subtitle,
      children: <Widget>[
        if (status is! SessionReady) ...<Widget>[
          // SpectraPage stretches its children, so the chip is aligned back
          // to its own width.
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: SpectraStatusChip.connection(
              SpectraConnectionStatus.connecting,
            ),
          ),
          const SizedBox(height: SpectraSpacing.md),
        ],
        const DeviceSlotLights(),
        const SizedBox(height: SpectraSpacing.xl),
        SpectraGroup(
          children: <Widget>[
            SpectraListTile(
              title: l10n.dashboardMode,
              value: switch (mode) {
                DeviceMode.reader => l10n.dashboardModeReader,
                DeviceMode.emulator => l10n.dashboardModeEmulator,
                null => unknown,
              },
            ),
            SpectraListTile(
              title: l10n.dashboardActiveSlot,
              value: slot == null ? unknown : '${slot + 1}',
            ),
            SpectraListTile(
              title: l10n.dashboardFirmware,
              value: info?.version.label ?? unknown,
            ),
          ],
        ),
        SpectraDisclosure(
          summary: Text(l10n.commonDetails),
          detail: SpectraFieldList(
            fields: <SpectraField>[
              SpectraField(
                l10n.dashboardGitVersion,
                null,
                mono: info?.gitVersion ?? unknown,
              ),
              SpectraField(
                l10n.dashboardChipId,
                null,
                mono: info?.identity?.chipId ?? unknown,
              ),
              SpectraField(
                l10n.dashboardBleAddress,
                null,
                mono: info?.bleAddress ?? unknown,
              ),
            ],
          ),
        ),
        const SizedBox(height: SpectraSpacing.xl),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SpectraButton(
            label: l10n.dashboardDisconnect,
            variant: SpectraButtonVariant.secondary,
            onPressed: disconnect,
          ),
        ),
      ],
    );
  }
}
