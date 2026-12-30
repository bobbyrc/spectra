import 'package:material_ui/material_ui.dart';

import '../components/icon.dart';
import '../tokens/color_scheme.dart';
import '../tokens/metrics.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// Builds `material_ui`'s [ThemeData] from Spectra tokens, so `material_ui`
/// components inherit our palette and type instead of a seeded default.
///
/// Every [ColorScheme] role `material_ui` reads is filled from a token: a
/// role left unset falls back to a Material default (outlines to `onSurface`,
/// `secondaryContainer` to a seeded lavender, `surfaceTint` to `primary`),
/// which shows up as an off-palette navigation indicator or a tinted app bar
/// on scroll. The sub-themes below cover the surfaces `material_ui` paints
/// itself — inputs, dialogs, sheets, the app bar — so a screen that uses a
/// stock `material_ui` widget still looks like Spectra.
///
/// This is deliberately not a bridge to the in-SDK `ThemeData`: Spike B found
/// nothing in the dependency set needs one.
ThemeData spectraThemeData(SpectraColorScheme colors, Brightness brightness) {
  final ColorScheme scheme = ColorScheme(
    brightness: brightness,
    primary: colors.accent,
    onPrimary: colors.onAccent,
    primaryContainer: colors.surfaceRaised,
    onPrimaryContainer: colors.textPrimary,
    secondary: colors.connected,
    onSecondary: colors.onAccent,
    secondaryContainer: colors.surfaceRaised,
    onSecondaryContainer: colors.textPrimary,
    tertiary: colors.connected,
    onTertiary: colors.onAccent,
    error: colors.danger,
    onError: colors.onAccent,
    errorContainer: colors.surfaceRaised,
    onErrorContainer: colors.danger,
    surface: colors.surface,
    onSurface: colors.textPrimary,
    surfaceDim: colors.background,
    surfaceBright: colors.surface,
    surfaceContainerLowest: colors.surface,
    surfaceContainerLow: colors.chrome,
    surfaceContainer: colors.surfaceRaised,
    surfaceContainerHigh: colors.surfaceRaised,
    surfaceContainerHighest: colors.surfaceRaised,
    onSurfaceVariant: colors.textSecondary,
    outline: colors.borderStrong,
    outlineVariant: colors.border,
    surfaceTint: colors.surface,
    scrim: colors.scrim,
    inverseSurface: colors.textPrimary,
    onInverseSurface: colors.surface,
    inversePrimary: colors.accent,
    shadow: colors.scrim,
  );
  final TextTheme textTheme = SpectraTypography.textTheme(colors);
  final BorderRadius radius = BorderRadius.circular(
    SpectraMetrics.controlRadius,
  );
  final OutlineInputBorder inputBorder = OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(color: colors.borderStrong),
  );
  final RoundedRectangleBorder dialogShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(SpectraMetrics.dialogRadius),
    side: BorderSide(color: colors.border),
  );
  return ThemeData(
    iconTheme: IconThemeData(color: colors.textPrimary),
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.background,
    canvasColor: colors.background,
    splashFactory: NoSplash.splashFactory,
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (BuildContext context) =>
          const SpectraIcon(SpectraGlyph.back),
    ),
    dividerColor: colors.border,
    textTheme: textTheme,
    dividerTheme: DividerThemeData(
      color: colors.border,
      space: 1,
      thickness: 1,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      foregroundColor: colors.textPrimary,
      surfaceTintColor: const Color(0x00000000),
      scrolledUnderElevation: 0,
      elevation: 0,
      titleTextStyle: textTheme.titleLarge,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.textPrimary,
        textStyle: SpectraTypography.label,
        shape: RoundedRectangleBorder(borderRadius: radius),
        padding: const EdgeInsets.symmetric(horizontal: SpectraSpacing.md),
      ),
    ),
    switchTheme: SwitchThemeData(
      // Shrink the switch's own 48 px tap box to the switch, so a row with a
      // switch is as tall as a plain row.
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
      thumbColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? colors.onAccent
            : colors.textMuted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? colors.accent
            : colors.surfaceRaised,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? colors.accent
            : colors.textMuted,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colors.surface,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colors.accent, width: 2),
      ),
      errorBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colors.danger),
      ),
      focusedErrorBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colors.danger, width: 2),
      ),
      disabledBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colors.border),
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
      hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textMuted),
      errorStyle: textTheme.bodySmall?.copyWith(color: colors.danger),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.surfaceRaised,
      contentTextStyle: textTheme.bodyMedium,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(6),
      ),
      textStyle: textTheme.bodySmall?.copyWith(color: colors.textPrimary),
      waitDuration: const Duration(milliseconds: 400),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.accent,
      linearTrackColor: colors.surfaceRaised,
      circularTrackColor: colors.surfaceRaised,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: const Color(0x00000000),
      barrierColor: colors.scrim,
      titleTextStyle: textTheme.titleMedium,
      contentTextStyle: textTheme.bodyMedium,
      shape: dialogShape,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: const Color(0x00000000),
      modalBarrierColor: colors.scrim,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SpectraMetrics.dialogRadius),
        ),
      ),
    ),
  );
}
