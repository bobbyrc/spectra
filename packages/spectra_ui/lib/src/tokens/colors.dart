import 'package:flutter/widgets.dart' show Color;

import 'color_scheme.dart';

/// The two colour schemes of the wallet redesign (spec, "Tokens"). Hex values
/// are the spec's table; translucent roles are written as the spec states them.
abstract final class SpectraColors {
  static const SpectraColorScheme light = SpectraColorScheme(
    accent: Color(0xFF171717),
    onAccent: Color(0xFFFFFFFF),
    background: Color(0xFFFAFAFA),
    chrome: Color(0xFFF1F1F2),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFE6E6E8),
    border: Color(0x17171717), // #171717 at 9%
    borderStrong: Color(0x24171717), // #171717 at 14%
    textPrimary: Color(0xFF171717),
    textSecondary: Color(0xFF525252),
    textMuted: Color(0xFF6D6D72),
    success: Color(0xFF12804A),
    warning: Color(0xFF8A5A00),
    danger: Color(0xFFB3261E),
    connected: Color(0xFF12804A),
    scrim: Color(0x66000000),
  );

  static const SpectraColorScheme dark = SpectraColorScheme(
    accent: Color(0xFFEDEDED),
    onAccent: Color(0xFF141415),
    background: Color(0xFF141415),
    chrome: Color(0xFF0F0F10),
    surface: Color(0xFF19191B),
    surfaceRaised: Color(0xFF232325),
    border: Color(0x14EDEDED), // #EDEDED at 8%
    borderStrong: Color(0x1FEDEDED), // #EDEDED at 12%
    textPrimary: Color(0xFFEDEDED),
    textSecondary: Color(0xFFA1A1A6),
    textMuted: Color(0xFF85858B),
    success: Color(0xFF4CC38A),
    warning: Color(0xFFE0A93C),
    danger: Color(0xFFFF8A80),
    connected: Color(0xFF4CC38A),
    scrim: Color(0x99000000),
  );
}
