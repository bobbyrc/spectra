import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'tappable.dart';

/// A group title with one optional trailing action.
class SpectraSectionHeader extends StatelessWidget {
  const SpectraSectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// The minimum tap target for the action. Smaller than 48 on purpose: the
  /// header sits above a list, and the row beneath is the real target.
  static const double minTargetSize = 36;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: SpectraTypography.label.copyWith(
                color: theme.colors.textPrimary,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            SpectraTappable(
              onTap: onAction,
              semanticsLabel: actionLabel,
              borderRadius: BorderRadius.circular(SpectraSpacing.sm),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: minTargetSize),
                child: Center(
                  child: Text(
                    actionLabel!,
                    style: SpectraTypography.bodySmall.copyWith(
                      color: theme.colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
