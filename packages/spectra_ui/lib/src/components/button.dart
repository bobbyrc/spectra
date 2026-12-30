import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/color_scheme.dart';
import '../tokens/metrics.dart';
import '../tokens/typography.dart';
import 'button_variant.dart';
import 'tappable.dart';

/// A Spectra button. Takes a plain label, never a device type.
///
/// It hugs its label, so in a `Row` it is only as wide as the text. In a
/// stretched `Column` the parent's width wins.
class SpectraButton extends StatelessWidget {
  const SpectraButton({
    required this.label,
    required this.onPressed,
    this.variant = SpectraButtonVariant.primary,
    this.busy = false,
    this.semanticsLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final SpectraButtonVariant variant;

  /// Shows a spinner in place of the label and ignores taps. The label stays
  /// laid out, so the button does not change width while busy.
  final bool busy;

  final String? semanticsLabel;

  /// The busy spinner is 16 px, centred on the label.
  static const double spinnerSize = 16;
  static const double spinnerStrokeWidth = 2;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final SpectraColorScheme colors = theme.colors;
    final bool enabled = onPressed != null && !busy;
    final (Color background, Color foreground) = switch (variant) {
      SpectraButtonVariant.primary => (colors.accent, colors.onAccent),
      SpectraButtonVariant.secondary => (
        colors.surfaceRaised,
        colors.textPrimary,
      ),
      SpectraButtonVariant.danger => (colors.surfaceRaised, colors.danger),
    };
    final Color fill = enabled ? background : colors.surfaceRaised;
    final Color text = enabled ? foreground : colors.textMuted;
    // Only the outlined variants draw an edge; the primary edge is its fill.
    final Color edge = variant == SpectraButtonVariant.primary
        ? fill
        : colors.border;
    final BorderRadius radius = BorderRadius.circular(
      SpectraMetrics.controlRadius,
    );

    return SpectraTappable(
      onTap: onPressed,
      enabled: enabled,
      semanticsLabel: semanticsLabel ?? label,
      excludeSemantics: semanticsLabel != null,
      borderRadius: radius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: edge),
          borderRadius: radius,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: SpectraMetrics.controlHeight(context),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Opacity(
                  opacity: busy ? 0 : 1,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpectraTypography.label.copyWith(color: text),
                  ),
                ),
                if (busy)
                  Positioned.fill(
                    child: Center(
                      child: SizedBox(
                        width: spinnerSize,
                        height: spinnerSize,
                        child: CircularProgressIndicator(
                          strokeWidth: spinnerStrokeWidth,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
