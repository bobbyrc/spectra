import 'package:flutter/widgets.dart' show Color, Curves;
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra_ui/spectra_ui.dart';

/// The WCAG 2.1 relative-contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('SpectraColors', () {
    test('light scheme carries the spec hex for every role', () {
      final SpectraColorScheme s = SpectraColors.light;
      expect(s.accent, const Color(0xFF171717));
      expect(s.onAccent, const Color(0xFFFFFFFF));
      expect(s.background, const Color(0xFFFAFAFA));
      expect(s.chrome, const Color(0xFFF1F1F2));
      expect(s.surface, const Color(0xFFFFFFFF));
      expect(s.surfaceRaised, const Color(0xFFE6E6E8));
      expect(s.border, const Color(0x17171717));
      expect(s.borderStrong, const Color(0x24171717));
      expect(s.textPrimary, const Color(0xFF171717));
      expect(s.textSecondary, const Color(0xFF525252));
      expect(s.textMuted, const Color(0xFF6D6D72));
      expect(s.success, const Color(0xFF12804A));
      expect(s.warning, const Color(0xFF8A5A00));
      expect(s.danger, const Color(0xFFB3261E));
      expect(s.connected, const Color(0xFF12804A));
    });

    test('dark scheme carries the spec hex for every role', () {
      final SpectraColorScheme s = SpectraColors.dark;
      expect(s.accent, const Color(0xFFEDEDED));
      expect(s.onAccent, const Color(0xFF141415));
      expect(s.background, const Color(0xFF141415));
      expect(s.chrome, const Color(0xFF0F0F10));
      expect(s.surface, const Color(0xFF19191B));
      expect(s.surfaceRaised, const Color(0xFF232325));
      expect(s.border, const Color(0x14EDEDED));
      expect(s.borderStrong, const Color(0x1FEDEDED));
      expect(s.textPrimary, const Color(0xFFEDEDED));
      expect(s.textSecondary, const Color(0xFFA1A1A6));
      expect(s.textMuted, const Color(0xFF85858B));
      expect(s.success, const Color(0xFF4CC38A));
      expect(s.warning, const Color(0xFFE0A93C));
      expect(s.danger, const Color(0xFFFF8A80));
      expect(s.connected, const Color(0xFF4CC38A));
    });

    test('text clears WCAG AA (4.5:1) on background, chrome and surface', () {
      for (final SpectraColorScheme s in <SpectraColorScheme>[
        SpectraColors.light,
        SpectraColors.dark,
      ]) {
        for (final Color under in <Color>[s.background, s.chrome, s.surface]) {
          for (final Color text in <Color>[
            s.textPrimary,
            s.textSecondary,
            s.textMuted,
          ]) {
            expect(
              contrast(text, under),
              greaterThanOrEqualTo(4.5),
              reason: '$text on $under',
            );
          }
        }
      }
    });

    test('onAccent clears WCAG AA on accent', () {
      for (final SpectraColorScheme s in <SpectraColorScheme>[
        SpectraColors.light,
        SpectraColors.dark,
      ]) {
        expect(contrast(s.onAccent, s.accent), greaterThanOrEqualTo(4.5));
      }
    });
  });

  test('SpectraSpacing is a 4-point scale', () {
    expect(
      <double>[
        SpectraSpacing.xs,
        SpectraSpacing.sm,
        SpectraSpacing.md,
        SpectraSpacing.lg,
        SpectraSpacing.xl,
        SpectraSpacing.xxl,
      ],
      <double>[4, 8, 12, 16, 24, 32],
    );
  });

  test('SpectraMetrics holds the breakpoint and radii', () {
    expect(SpectraMetrics.wideBreakpoint, 760);
    expect(SpectraMetrics.controlRadius, 9);
    expect(SpectraMetrics.groupRadius, 14);
    expect(SpectraMetrics.dialogRadius, 16);
  });

  test('SpectraMotion has three durations and two curves', () {
    expect(SpectraMotion.fast, const Duration(milliseconds: 120));
    expect(SpectraMotion.medium, const Duration(milliseconds: 220));
    expect(SpectraMotion.slow, const Duration(milliseconds: 400));
    expect(SpectraMotion.standard, Curves.easeOutCubic);
    expect(SpectraMotion.emphasized, Curves.easeInOutCubic);
  });
}
