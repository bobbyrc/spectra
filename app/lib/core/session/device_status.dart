import 'package:chameleon/chameleon.dart';

import '../../l10n/app_localizations.dart';

/// The one line under the device name: how it is connected and, when the
/// device has reported one, its battery. Empty while nothing is connected.
String deviceStatusLine(
  AppLocalizations l10n, {
  required TransportKind? kind,
  required BatteryInfo? battery,
}) {
  final String? connection = switch (kind) {
    TransportKind.usb => l10n.connectKindUsb,
    TransportKind.ble => l10n.connectKindBle,
    TransportKind.fake => l10n.connectKindFake,
    null => null,
  };
  if (connection == null) return '';
  if (battery == null) return connection;
  return l10n.deviceStatusBattery(connection, battery.percent);
}

/// The model's display name, or [fallback] before the device has said what
/// it is.
String deviceModelName(
  AppLocalizations l10n,
  DeviceInfo? info, {
  required String fallback,
}) => switch (info?.model) {
  DeviceModel.ultra => l10n.dashboardModelUltra,
  DeviceModel.lite => l10n.dashboardModelLite,
  null => fallback,
};
