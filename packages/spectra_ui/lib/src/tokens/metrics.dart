import 'package:flutter/widgets.dart';

/// Sizes that are not spacing: the window breakpoint, corner radii and the
/// control height (spec, "Tokens" and "Layout").
abstract final class SpectraMetrics {
  /// From this logical width up the app is a desktop layout: a sidebar, and
  /// dialogs instead of bottom sheets.
  static const double wideBreakpoint = 760;

  static const double controlRadius = 9;
  static const double groupRadius = 14;
  static const double dialogRadius = 16;

  /// 36 high with a pointer, 44 for touch. A minimum, never a fixed height,
  /// so text at a large text scale can grow the control.
  static double controlHeight(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideBreakpoint ? 36 : 44;
}
