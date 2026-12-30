import 'package:material_ui/material_ui.dart';

import '../../l10n/spectra_ui_localizations.dart';
import '../theme/spectra_theme.dart';
import '../tokens/color_scheme.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'connection_status.dart';

/// A small labelled state chip, in a connection variant and a battery variant.
class SpectraStatusChip extends StatelessWidget {
  const SpectraStatusChip.connection(
    SpectraConnectionStatus this.status, {
    super.key,
  }) : percent = null,
       charging = false;

  const SpectraStatusChip.battery({
    required int this.percent,
    this.charging = false,
    super.key,
  }) : status = null,
       assert(
         percent >= 0 && percent <= 100,
         'percent must be a battery percentage between 0 and 100',
       );

  final SpectraConnectionStatus? status;
  final int? percent;
  final bool charging;

  /// At or below this percentage the battery chip turns danger-coloured;
  /// above it, success-coloured. The scale is deliberately binary — a middle
  /// "warning" band would compete with the connection chip's warning tint.
  static const int lowBatteryPercent = 15;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final SpectraUiLocalizations l10n = SpectraUiLocalizations.of(context);
    final SpectraColorScheme colors = theme.colors;

    // A connection chip gets a dot in its tint. The battery reading has no
    // dot: it is a quiet fact, and only a low level turns it danger-coloured.
    final (String label, Color tint, bool dot) = switch (status) {
      SpectraConnectionStatus.disconnected => (
        l10n.statusDisconnected,
        colors.textSecondary,
        true,
      ),
      SpectraConnectionStatus.connecting => (
        l10n.statusConnecting,
        colors.warning,
        true,
      ),
      SpectraConnectionStatus.connected => (
        l10n.statusConnected,
        colors.connected,
        true,
      ),
      SpectraConnectionStatus.limited => (
        l10n.statusLimited,
        colors.warning,
        true,
      ),
      SpectraConnectionStatus.updating => (
        l10n.statusUpdating,
        colors.accent,
        true,
      ),
      null => (
        charging ? l10n.batteryCharging(percent!) : l10n.batteryLevel(percent!),
        percent! <= lowBatteryPercent ? colors.danger : colors.textMuted,
        false,
      ),
    };

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (dot) ...<Widget>[
            DecoratedBox(
              decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
              child: const SizedBox(width: 8, height: 8),
            ),
            const SizedBox(width: SpectraSpacing.sm),
          ],
          Text(label, style: SpectraTypography.bodySmall.copyWith(color: tint)),
        ],
      ),
    );
  }
}
