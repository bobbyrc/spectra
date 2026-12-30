import 'package:chameleon/chameleon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/session/device_status.dart';
import 'package:spectra/l10n/app_localizations.dart';
import 'package:spectra/l10n/app_localizations_en.dart';

void main() {
  final AppLocalizations l10n = AppLocalizationsEn();

  test('the status line names the connection and the battery', () {
    expect(
      deviceStatusLine(
        l10n,
        kind: TransportKind.usb,
        battery: const BatteryInfo(millivolts: 3900, percent: 80),
      ),
      'USB, 80% battery',
    );
    expect(
      deviceStatusLine(l10n, kind: TransportKind.ble, battery: null),
      'Bluetooth',
    );
  });

  test('the status line is empty while nothing is connected', () {
    expect(deviceStatusLine(l10n, kind: null, battery: null), isEmpty);
  });

  test('the model name falls back until the device has reported one', () {
    expect(deviceModelName(l10n, null, fallback: 'Chameleon'), 'Chameleon');
  });
}
