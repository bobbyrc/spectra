import 'package:material_ui/material_ui.dart';

import '../../l10n/spectra_ui_localizations.dart';
import '../theme/spectra_theme.dart';
import '../tokens/color_scheme.dart';
import '../tokens/metrics.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'icon.dart';
import 'tappable.dart';

/// A titled modal sheet. [show] presents it and returns the popped value.
///
/// The top radius matches `spectraThemeData`'s `bottomSheetTheme`, so the
/// sheet's own surface and the route's clip agree. In a dialog the dialog's
/// own clip rounds the bottom corners.
class SpectraBottomSheet extends StatelessWidget {
  const SpectraBottomSheet({
    required this.title,
    required this.child,
    super.key,
  });

  final String title;
  final Widget child;

  /// The minimum tap target, per spec 6.2's 48px rule.
  static const double minTargetSize = 48;

  /// Presents the sheet: a centred 440 px dialog from the wide breakpoint up,
  /// a modal bottom sheet below it.
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required WidgetBuilder builder,
  }) {
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    if (MediaQuery.sizeOf(context).width >= SpectraMetrics.wideBreakpoint) {
      return showDialog<T>(
        context: context,
        builder: (BuildContext dialogContext) => Dialog(
          backgroundColor: colors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SpectraMetrics.dialogRadius),
            side: BorderSide(color: colors.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SpectraBottomSheet(
              title: title,
              child: builder(dialogContext),
            ),
          ),
        ),
      );
    }
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => Padding(
        // The sheet is not pushed up by the keyboard on its own.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SpectraBottomSheet(title: title, child: builder(sheetContext)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final SpectraUiLocalizations l10n = SpectraUiLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(SpectraMetrics.dialogRadius),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // The 48 px tap box puts the title's centre 36 px down, and the
            // painted glyph (15 px in from the box) lines up with the content's
            // right edge, 24 px in: the header's right padding is 24 - 15 = 9.
            Padding(
              padding: const EdgeInsets.fromLTRB(SpectraSpacing.xl, 12, 9, 0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      title,
                      style: SpectraTypography.title.copyWith(
                        color: theme.colors.textPrimary,
                      ),
                    ),
                  ),
                  SpectraTappable(
                    onTap: () => Navigator.of(context).maybePop(),
                    semanticsLabel: l10n.close,
                    borderRadius: BorderRadius.circular(SpectraSpacing.sm),
                    child: SizedBox(
                      width: minTargetSize,
                      height: minTargetSize,
                      child: SpectraIcon(
                        SpectraGlyph.close,
                        color: theme.colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: SpectraSpacing.sm),
            // Taller content scrolls inside the sheet instead of overflowing.
            Flexible(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  SpectraSpacing.xl,
                  0,
                  SpectraSpacing.xl,
                  SpectraSpacing.xl,
                ),
                child: SingleChildScrollView(child: child),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
