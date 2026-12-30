import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';

/// The one glyph set the interface draws (spec, "Tokens": hand-drawn, 1.5
/// stroke at 18 px, round caps). Material's icon font is not used.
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

/// A decorative glyph in the text colour. Screen readers skip it; the
/// control that holds it carries the label.
class SpectraIcon extends StatelessWidget {
  const SpectraIcon(this.glyph, {this.size = 18, this.color, super.key});

  final SpectraGlyph glyph;
  final double size;

  /// Null falls back to the ambient [IconTheme] colour, then `textPrimary`.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color ink =
        color ??
        IconTheme.of(context).color ??
        SpectraTheme.of(context).colors.textPrimary;
    // Center with factors of 1 keeps the glyph at its own size under tight
    // constraints (a 44 px box), as Material's Icon does.
    return ExcludeSemantics(
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: CustomPaint(
          size: Size.square(size),
          painter: _GlyphPainter(glyph, ink),
        ),
      ),
    );
  }
}

/// Paints on a 24-unit grid scaled to the box. The stroke is 2 grid units,
/// which is 1.5 px at 18 px, so it thins and thickens with the icon.
class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color);

  final SpectraGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    canvas.drawPath(_pathFor(glyph), paint);
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}

Path _pathFor(SpectraGlyph glyph) {
  final Path p = Path();
  void line(double x1, double y1, double x2, double y2) {
    p.moveTo(x1, y1);
    p.lineTo(x2, y2);
  }

  // A zero-length stroke with round caps paints a dot.
  void dot(double x, double y) => line(x, y, x + 0.01, y);
  void rect(double x, double y, double w, double h, double r) => p.addRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
  );
  void poly(List<Offset> points, {bool close = false}) {
    p.moveTo(points.first.dx, points.first.dy);
    for (final Offset o in points.skip(1)) {
      p.lineTo(o.dx, o.dy);
    }
    if (close) p.close();
  }

  void circle(double cx, double cy, double r) =>
      p.addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));

  switch (glyph) {
    case SpectraGlyph.device:
      rect(5, 4, 14, 16, 4);
      line(9, 8, 15, 8);
      dot(12, 16);
    case SpectraGlyph.slots:
      rect(4, 4, 6.5, 6.5, 1.5);
      rect(13.5, 4, 6.5, 6.5, 1.5);
      rect(4, 13.5, 6.5, 6.5, 1.5);
      rect(13.5, 13.5, 6.5, 6.5, 1.5);
    case SpectraGlyph.cards:
      rect(3, 5.5, 18, 13, 2.5);
      line(3, 10, 21, 10);
    case SpectraGlyph.tools:
      p.moveTo(14.5, 6.5);
      p.arcToPoint(
        const Offset(9.5, 11.5),
        radius: const Radius.circular(4),
        clockwise: false,
      );
      p.lineTo(4, 17);
      p.lineTo(7, 20);
      p.lineTo(12.5, 14.5);
      p.arcToPoint(
        const Offset(17.5, 9.5),
        radius: const Radius.circular(4),
        clockwise: false,
      );
      p.lineTo(15, 12);
      p.lineTo(12, 9);
      p.close();
    case SpectraGlyph.settings:
      line(4, 8, 13, 8);
      line(17, 8, 20, 8);
      line(4, 16, 7, 16);
      line(11, 16, 20, 16);
      circle(15, 8, 2);
      circle(9, 16, 2);
    case SpectraGlyph.search:
      circle(11, 11, 6);
      line(20, 20, 15.5, 15.5);
    case SpectraGlyph.close:
      line(6, 6, 18, 18);
      line(18, 6, 6, 18);
    case SpectraGlyph.back:
      poly(const <Offset>[Offset(15, 6), Offset(9, 12), Offset(15, 18)]);
    case SpectraGlyph.chevronRight:
      poly(const <Offset>[Offset(9, 6), Offset(15, 12), Offset(9, 18)]);
    case SpectraGlyph.chevronDown:
      poly(const <Offset>[Offset(6, 9), Offset(12, 15), Offset(18, 9)]);
    case SpectraGlyph.chevronUp:
      poly(const <Offset>[Offset(6, 15), Offset(12, 9), Offset(18, 15)]);
    case SpectraGlyph.check:
      poly(const <Offset>[Offset(5, 12.5), Offset(9.5, 17), Offset(19, 7.5)]);
    case SpectraGlyph.key:
      circle(8.5, 15.5, 3.5);
      line(11, 13, 20, 4);
      line(16, 8, 18.5, 10.5);
      line(13.5, 10.5, 15.5, 12.5);
    case SpectraGlyph.lock:
      rect(5, 11, 14, 10, 2);
      p.moveTo(8, 11);
      p.lineTo(8, 8);
      p.arcToPoint(
        const Offset(16, 8),
        radius: const Radius.circular(4),
        clockwise: true,
      );
      p.lineTo(16, 11);
    case SpectraGlyph.trash:
      line(4, 7, 20, 7);
      poly(const <Offset>[
        Offset(6, 7),
        Offset(7, 19),
        Offset(17, 19),
        Offset(18, 7),
      ]);
      poly(const <Offset>[
        Offset(9.5, 7),
        Offset(9.5, 4.5),
        Offset(14.5, 4.5),
        Offset(14.5, 7),
      ]);
    case SpectraGlyph.edit:
      poly(const <Offset>[
        Offset(4, 20),
        Offset(5, 15.5),
        Offset(15.5, 5),
        Offset(19, 8.5),
        Offset(8.5, 19),
      ], close: true);
    case SpectraGlyph.log:
      line(5, 6, 19, 6);
      line(5, 12, 19, 12);
      line(5, 18, 13, 18);
    case SpectraGlyph.update:
      line(12, 4, 12, 15);
      poly(const <Offset>[Offset(7.5, 11), Offset(12, 15.5), Offset(16.5, 11)]);
      poly(const <Offset>[
        Offset(5, 15),
        Offset(5, 19),
        Offset(19, 19),
        Offset(19, 15),
      ]);
    case SpectraGlyph.export:
      line(12, 15, 12, 4);
      poly(const <Offset>[Offset(7.5, 8.5), Offset(12, 4), Offset(16.5, 8.5)]);
      poly(const <Offset>[
        Offset(5, 15),
        Offset(5, 19),
        Offset(19, 19),
        Offset(19, 15),
      ]);
    case SpectraGlyph.document:
      poly(const <Offset>[
        Offset(6, 3),
        Offset(14, 3),
        Offset(18, 7),
        Offset(18, 21),
        Offset(6, 21),
      ], close: true);
      line(9, 12, 15, 12);
      line(9, 16, 15, 16);
    case SpectraGlyph.warning:
      poly(const <Offset>[
        Offset(12, 4),
        Offset(21, 19),
        Offset(3, 19),
      ], close: true);
      line(12, 10, 12, 14);
      dot(12, 17);
    case SpectraGlyph.sort:
      line(7, 4, 7, 20);
      poly(const <Offset>[
        Offset(3.5, 16.5),
        Offset(7, 20),
        Offset(10.5, 16.5),
      ]);
      line(17, 20, 17, 4);
      poly(const <Offset>[Offset(13.5, 7.5), Offset(17, 4), Offset(20.5, 7.5)]);
  }
  return p;
}
