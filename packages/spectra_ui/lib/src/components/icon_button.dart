import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/metrics.dart';
import 'icon.dart';
import 'tappable.dart';

/// A glyph-only button. [label] is what a screen reader announces, since the
/// glyph itself is decorative. Null [onPressed] makes it inert.
class SpectraIconButton extends StatelessWidget {
  const SpectraIconButton({
    required this.glyph,
    required this.label,
    required this.onPressed,
    this.size,
    this.iconSize = 18,
    this.color,
    super.key,
  });

  final SpectraGlyph glyph;
  final String label;
  final VoidCallback? onPressed;

  /// The square hit area and focus ring. Null means touch size: 44 below the
  /// wide breakpoint, 32 from it up (spec, "Controls are 36 high").
  final double? size;
  final double iconSize;

  /// Defaults to `textSecondary`, the quiet colour of every chrome control.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final double dimension =
        size ??
        (MediaQuery.sizeOf(context).width >= SpectraMetrics.wideBreakpoint
            ? 32
            : 44);
    return SpectraTappable(
      onTap: onPressed,
      semanticsLabel: label,
      borderRadius: BorderRadius.circular(SpectraMetrics.controlRadius),
      child: SizedBox.square(
        dimension: dimension,
        child: Center(
          child: SpectraIcon(
            glyph,
            size: iconSize,
            color: color ?? theme.colors.textSecondary,
          ),
        ),
      ),
    );
  }
}
