import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'color_scheme.dart';

/// The wallet redesign's type scale (spec, "Tokens"): Geist and Geist Mono,
/// bundled from `assets/google_fonts/`, with tabular figures on everywhere.
/// Weights above 600 are not used.
abstract final class SpectraTypography {
  static const String sansFamily = 'Geist';
  static const String monoFamily = 'Geist Mono';

  static const List<FontFeature> _figures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextStyle get display => GoogleFonts.geist(
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w500,
    fontFeatures: _figures,
  );

  static TextStyle get headline => GoogleFonts.geist(
    fontSize: 24,
    height: 32 / 24,
    letterSpacing: -0.24,
    fontWeight: FontWeight.w500,
    fontFeatures: _figures,
  );

  static TextStyle get title => GoogleFonts.geist(
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w500,
    fontFeatures: _figures,
  );

  static TextStyle get body => GoogleFonts.geist(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    fontFeatures: _figures,
  );

  static TextStyle get label => GoogleFonts.geist(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    fontFeatures: _figures,
  );

  /// The heaviest face in the app: card names and the brand. A getter of its
  /// own because each bundled weight is a separate font family, so
  /// `copyWith(fontWeight:)` on another style would keep that style's file.
  static TextStyle get strong => GoogleFonts.geist(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    fontFeatures: _figures,
  );

  static TextStyle get bodySmall => GoogleFonts.geist(
    fontSize: 13,
    height: 20 / 13,
    fontWeight: FontWeight.w400,
    fontFeatures: _figures,
  );

  /// The monospaced face for hex dumps, IDs and type lines.
  static TextStyle get mono => GoogleFonts.geistMono(
    fontSize: 12,
    height: 18 / 12,
    fontWeight: FontWeight.w400,
    fontFeatures: _figures,
  );

  /// Maps the scale onto `material_ui`'s [TextTheme] so `material_ui`
  /// components pick up our type without each one being restyled.
  ///
  /// All fifteen roles are filled, not just the seven the scale names: a role
  /// left null falls back to Material's Roboto defaults, and `material_ui`
  /// reads several of them internally, so a gap shows up as a stray typeface.
  static TextTheme textTheme(SpectraColorScheme colors) {
    final Color primary = colors.textPrimary;
    final Color secondary = colors.textSecondary;
    return TextTheme(
      displayLarge: display.copyWith(color: primary),
      displayMedium: display.copyWith(color: primary),
      displaySmall: display.copyWith(color: primary),
      headlineLarge: headline.copyWith(color: primary),
      headlineMedium: headline.copyWith(color: primary),
      headlineSmall: headline.copyWith(color: primary),
      titleLarge: title.copyWith(color: primary),
      titleMedium: title.copyWith(color: primary),
      titleSmall: label.copyWith(color: primary),
      bodyLarge: body.copyWith(color: primary),
      bodyMedium: body.copyWith(color: primary),
      bodySmall: bodySmall.copyWith(color: secondary),
      labelLarge: label.copyWith(color: primary),
      labelMedium: bodySmall.copyWith(color: secondary),
      labelSmall: bodySmall.copyWith(color: secondary),
    );
  }
}
