import 'package:flutter/widgets.dart';

import '../theme/spectra_theme.dart';

/// The glyphs of the hand-drawn icon set. Names, not Material codepoints.
enum SpectraGlyph {
  device,
  slots,
  cards,
  tools,
  settings,
  search,
  close,
  back,
  chevronRight,
  chevronDown,
  chevronUp,
  check,
  key,
  lock,
  trash,
  edit,
  log,
  update,
  export,
  document,
  warning,
  sort,
}

/// One glyph at [size], in [color] or the inherited icon or text colour.
/// Decorative: it carries no semantics of its own.
///
/// Placeholder painter: the real drawings replace this file at merge.
class SpectraIcon extends StatelessWidget {
  const SpectraIcon(this.glyph, {this.size = 18, this.color, super.key});

  final SpectraGlyph glyph;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color resolved =
        color ??
        IconTheme.of(context).color ??
        SpectraTheme.of(context).colors.textPrimary;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _PlaceholderPainter(resolved)),
      ),
    );
  }
}

class _PlaceholderPainter extends CustomPainter {
  _PlaceholderPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 * size.width / 24;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(size.width / 6),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_PlaceholderPainter oldDelegate) =>
      oldDelegate.color != color;
}
