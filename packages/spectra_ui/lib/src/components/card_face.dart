import 'package:material_ui/material_ui.dart';

import '../../l10n/spectra_ui_localizations.dart';
import '../theme/spectra_theme.dart';
import '../tokens/color_scheme.dart';
import '../tokens/motion.dart';
import '../tokens/typography.dart';
import 'tappable.dart';

/// Which coil pattern the card carries: a high-frequency (13.56 MHz) card has
/// five nested rounded rectangles, a low-frequency one seven circles. A card
/// with both is drawn [high].
enum SpectraCoil { high, low, none }

/// The four card sizes of the wallet grid (spec, "The card face").
enum SpectraCardSize { small, medium, large, stack }

/// A slot's card as a coloured plate: name, optional ID and type, and the
/// coil motif. Off and empty are the other two faces.
///
/// The face always keeps [aspectRatio], so a caller sizes it by width alone.
/// Selection draws an outline outside the card's bounds, so it never changes
/// the layout.
class SpectraCardFace extends StatelessWidget {
  const SpectraCardFace({
    required this.name,
    this.color,
    this.coil = SpectraCoil.none,
    this.type,
    this.id,
    this.off = false,
    this.size = SpectraCardSize.small,
    this.selected = false,
    this.onTap,
    this.semanticsLabel,
    super.key,
  }) : _empty = false;

  /// A slot with no card. Shows "Empty" in place of the name, and the name
  /// is only announced, through the default semantics label.
  const SpectraCardFace.empty({
    required this.name,
    this.size = SpectraCardSize.small,
    this.selected = false,
    this.onTap,
    this.semanticsLabel,
    super.key,
  }) : _empty = true,
       color = null,
       coil = SpectraCoil.none,
       type = null,
       id = null,
       off = false;

  /// The space a stack face keeps clear on its right for the pencil button
  /// (44 px on phones, placed 4 px in from the edge), so a long name stops
  /// before the button and its glyph.
  static const double stackTrailingInset = 44;

  /// The colour used when a card has none.
  static const Color unknownColor = Color(0xFF8C8C99);

  static const double aspectRatio = 1.586;

  /// The ink on a coloured face, fixed across both schemes (spec, "The card
  /// face": #0D0E10).
  static const Color ink = Color(0xFF0D0E10);

  /// The ink for a coloured, enabled face: [ink] or white, whichever has the
  /// higher contrast with [color], so a dark imported colour stays readable.
  static Color inkOn(Color color) {
    final double l = color.computeLuminance();
    final double inkL = ink.computeLuminance();
    final double inkContrast =
        ((l > inkL ? l : inkL) + 0.05) / ((l > inkL ? inkL : l) + 0.05);
    final double whiteContrast = 1.05 / (l + 0.05);
    return inkContrast >= whiteContrast ? ink : const Color(0xFFFFFFFF);
  }

  final String name;

  /// Null uses [unknownColor]. Ignored when [off].
  final Color? color;
  final SpectraCoil coil;

  /// The type line, for example "MIFARE Classic 1K". Mono, bottom left.
  final String? type;

  /// The ID line. Shown on medium and large cards only.
  final String? id;
  final bool off;
  final SpectraCardSize size;
  final bool selected;

  /// Makes the whole card a tap target, including the empty face.
  final VoidCallback? onTap;

  /// Replaces the default label, which is name, ID and type joined with
  /// ", " (or name and "Empty" for an empty face).
  final String? semanticsLabel;

  final bool _empty;

  bool get isEmpty => _empty;

  @override
  Widget build(BuildContext context) {
    final SpectraColorScheme c = SpectraTheme.of(context).colors;
    final _CardMetrics m = _CardMetrics.of(size);
    final BorderRadius radius = BorderRadius.circular(m.radius);
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);

    final Widget plate = AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            ..._surface(c, m, radius),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                m.paddingHorizontal,
                m.paddingVertical,
                // A stack face's name stops short of the pencil button on its right.
                size == SpectraCardSize.stack
                    ? stackTrailingInset
                    : m.paddingHorizontal,
                m.paddingVertical,
              ),
              child: _text(context, c, m, scaler),
            ),
          ],
        ),
      ),
    );

    final String label = semanticsLabel ?? _defaultLabel(context);
    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : SpectraMotion.fast;

    final Widget card = Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        plate,
        // 3 px gap plus a 2 px stroke, drawn outside the card so it adds no
        // layout space.
        Positioned(
          left: -5,
          top: -5,
          right: -5,
          bottom: -5,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: selected ? 1 : 0,
              duration: duration,
              curve: SpectraMotion.standard,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: c.textPrimary, width: 2),
                  borderRadius: BorderRadius.circular(m.radius + 5),
                ),
              ),
            ),
          ),
        ),
      ],
    );

    if (onTap != null) {
      return SpectraTappable(
        onTap: onTap,
        semanticsLabel: label,
        selected: selected ? true : null,
        borderRadius: radius,
        child: card,
      );
    }
    return Semantics(
      label: label,
      excludeSemantics: true,
      selected: selected ? true : null,
      child: card,
    );
  }

  String _defaultLabel(BuildContext context) {
    if (_empty) {
      return '$name, ${SpectraUiLocalizations.of(context).slotTileEmpty}';
    }
    return <String?>[name, id, type].whereType<String>().join(', ');
  }

  List<Widget> _surface(
    SpectraColorScheme c,
    _CardMetrics m,
    BorderRadius radius,
  ) {
    if (_empty) {
      return <Widget>[
        Positioned.fill(
          child: CustomPaint(
            painter: _DashedRoundedRectPainter(c.borderStrong, m.radius),
          ),
        ),
      ];
    }
    final Color base = color ?? unknownColor;
    final Color coilColor = off
        ? c.textPrimary.withValues(alpha: 0.12)
        : SpectraCardFace.inkOn(base).withValues(alpha: 0.17);
    return <Widget>[
      DecoratedBox(
        decoration: off
            ? BoxDecoration(
                color: c.surfaceRaised,
                border: Border.all(color: c.borderStrong),
                borderRadius: radius,
              )
            : BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: const Alignment(-0.36, -1),
                  end: const Alignment(0.36, 1),
                  colors: <Color>[
                    Color.lerp(base, const Color(0xFFFFFFFF), 0.08)!,
                    Color.lerp(base, const Color(0xFF000000), 0.10)!,
                  ],
                ),
              ),
      ),
      Positioned.fill(
        child: CustomPaint(
          painter: _CoilPainter(
            coil: coil,
            color: coilColor,
            compact: size == SpectraCardSize.small,
          ),
        ),
      ),
      if (!off)
        Positioned.fill(
          child: CustomPaint(painter: _HighlightPainter(m.radius)),
        ),
    ];
  }

  Widget _text(
    BuildContext context,
    SpectraColorScheme c,
    _CardMetrics m,
    TextScaler scaler,
  ) {
    if (_empty) {
      return Align(
        alignment: AlignmentDirectional.topStart,
        child: Text(
          SpectraUiLocalizations.of(context).slotTileEmpty,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textScaler: scaler,
          style: SpectraTypography.body.copyWith(
            fontSize: m.nameSize,
            height: 1.25,
            color: c.textMuted,
          ),
        ),
      );
    }
    final Color ink = off
        ? c.textSecondary
        : SpectraCardFace.inkOn(color ?? SpectraCardFace.unknownColor);
    final Color monoInk = ink.withValues(alpha: 0.82);
    final bool showId = id != null && size != SpectraCardSize.small;
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textScaler: scaler,
          style: _nameStyle(m, ink),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (showId)
              Text(
                id!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: scaler,
                style: _monoStyle(m, monoInk),
              ),
            if (type != null)
              Text(
                type!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: scaler,
                style: _monoStyle(m, monoInk),
              ),
          ],
        ),
      ],
    );
  }

  TextStyle _nameStyle(_CardMetrics m, Color ink) => SpectraTypography.strong
      .copyWith(fontSize: m.nameSize, height: 1.25, color: ink);

  TextStyle _monoStyle(_CardMetrics m, Color ink) => SpectraTypography.mono
      .copyWith(fontSize: m.monoSize, height: 1.4, color: ink);
}

/// The per-size numbers from spec "The card face".
final class _CardMetrics {
  const _CardMetrics({
    required this.paddingHorizontal,
    required this.paddingVertical,
    required this.radius,
    required this.nameSize,
    required this.monoSize,
  });

  factory _CardMetrics.of(SpectraCardSize size) => switch (size) {
    SpectraCardSize.small => const _CardMetrics(
      paddingHorizontal: 11,
      paddingVertical: 11,
      radius: 12,
      nameSize: 13,
      monoSize: 10.5,
    ),
    SpectraCardSize.medium => const _CardMetrics(
      paddingHorizontal: 16,
      paddingVertical: 16,
      radius: 14,
      nameSize: 17,
      monoSize: 12,
    ),
    SpectraCardSize.large => const _CardMetrics(
      paddingHorizontal: 18,
      paddingVertical: 18,
      radius: 16,
      nameSize: 20,
      monoSize: 13,
    ),
    SpectraCardSize.stack => const _CardMetrics(
      paddingHorizontal: 16,
      paddingVertical: 14,
      radius: 16,
      nameSize: 15,
      monoSize: 12,
    ),
  };

  final double paddingHorizontal;
  final double paddingVertical;
  final double radius;
  final double nameSize;
  final double monoSize;
}

/// The coil on a 160 by 126 grid, scaled to the card width and centred
/// vertically. The card's clip trims the parts that run past its edges.
class _CoilPainter extends CustomPainter {
  const _CoilPainter({
    required this.coil,
    required this.color,
    required this.compact,
  });

  final SpectraCoil coil;
  final Color color;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    if (coil == SpectraCoil.none) return;
    final double s = size.width / 160;
    canvas.translate(0, (size.height - 126 * s) / 2);
    canvas.scale(s);
    if (compact) canvas.translate(0, -4); // keeps clear of the type line
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    switch (coil) {
      case SpectraCoil.high:
        for (int i = 0; i < 5; i++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                96 + 4.0 * i,
                32 + 4.0 * i,
                56 - 8.0 * i,
                62 - 8.0 * i,
              ),
              Radius.circular(10 - i.toDouble()),
            ),
            paint,
          );
        }
      case SpectraCoil.low:
        for (int i = 0; i < 7; i++) {
          canvas.drawCircle(const Offset(124, 63), 31 - 4.0 * i, paint);
        }
      case SpectraCoil.none:
        break;
    }
  }

  @override
  bool shouldRepaint(_CoilPainter oldDelegate) =>
      oldDelegate.coil != coil ||
      oldDelegate.color != color ||
      oldDelegate.compact != compact;
}

/// The 1 px light line along the top edge, following the corners.
class _HighlightPainter extends CustomPainter {
  const _HighlightPainter(this.radius);

  final double radius;

  // The card minus itself shifted down 1 px: only the top edge survives, and
  // it thins out around the corners (CSS inset 0 1px 0 rgba(255,255,255,.28)).
  @override
  void paint(Canvas canvas, Size size) {
    final Path card = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        card,
        card.shift(const Offset(0, 1)),
      ),
      Paint()..color = const Color(0x47FFFFFF),
    );
  }

  @override
  bool shouldRepaint(_HighlightPainter oldDelegate) =>
      oldDelegate.radius != radius;
}

/// The empty face's dashed outline: 4 px dashes, 3 px gaps, 1.5 px stroke.
class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter(this.color, this.radius);

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75),
          Radius.circular(radius),
        ),
      );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = distance + 4 < metric.length
            ? distance + 4
            : metric.length;
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 7;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRoundedRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
