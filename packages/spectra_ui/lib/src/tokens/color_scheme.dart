import 'package:flutter/widgets.dart' show Color;

/// The colour roles resolved for one brightness (wallet redesign spec,
/// "Tokens"). Nothing in the kit reads a raw hex value directly.
final class SpectraColorScheme {
  const SpectraColorScheme({
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.chrome,
    required this.surface,
    required this.surfaceRaised,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.success,
    required this.warning,
    required this.danger,
    required this.connected,
    required this.scrim,
  });

  final Color accent;
  final Color onAccent;

  /// The page canvas.
  final Color background;

  /// The sidebar and the tab bar.
  final Color chrome;

  /// Cards, panels and inputs.
  final Color surface;

  /// Secondary buttons, the active nav row, the segmented track.
  final Color surfaceRaised;

  /// Decorative separators and container edges. Not guaranteed to clear the
  /// 3:1 non-text contrast bar; never use it to outline something tappable.
  final Color border;

  /// The outline of an interactive boundary (secondary button, text field,
  /// empty card). Stronger than [border]; the one that carries the affordance.
  final Color borderStrong;

  final Color textPrimary;
  final Color textSecondary;

  /// Hints, the battery label and other quiet text. Clears 4.5:1 on every
  /// surface, unlike the disabled grey it replaces.
  final Color textMuted;
  final Color success;
  final Color warning;
  final Color danger;

  /// The "live" colour of a connected device.
  final Color connected;
  final Color scrim;
}
