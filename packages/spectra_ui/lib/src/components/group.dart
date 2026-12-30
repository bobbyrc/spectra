import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/metrics.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// A titled surface card of rows, separated by hairlines inset 16 from each
/// side. The rows' hover wash is clipped to the card's rounded corners.
class SpectraGroup extends StatelessWidget {
  const SpectraGroup({
    required this.children,
    this.title,
    this.action,
    this.footnote,
    this.bottomGap = SpectraSpacing.xl,
    super.key,
  });

  final List<Widget> children;
  final String? title;
  final Widget? action;
  final String? footnote;

  /// Space below the group. Pass 0 when the group ends a sheet, so the sheet's
  /// own bottom padding is the only gap.
  final double bottomGap;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final BorderRadius radius = BorderRadius.circular(
      SpectraMetrics.groupRadius,
    );
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SpectraSpacing.lg),
            child: SizedBox(
              height: 1,
              child: ColoredBox(color: theme.colors.border),
            ),
          ),
        );
      }
      rows.add(children[i]);
    }
    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      title!,
                      style: SpectraTypography.label.copyWith(
                        color: theme.colors.textPrimary,
                      ),
                    ),
                  ),
                  ?action,
                ],
              ),
            ),
          // A Container clips its child inside the border, so an opaque row
          // fill cannot paint over the group's outline.
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: theme.colors.surface,
              border: Border.all(color: theme.colors.border),
              borderRadius: radius,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          ),
          if (footnote != null)
            Padding(
              padding: const EdgeInsets.only(top: SpectraSpacing.sm),
              child: Text(
                footnote!,
                style: SpectraTypography.bodySmall.copyWith(
                  color: theme.colors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
