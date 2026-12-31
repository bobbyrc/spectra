import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'tappable.dart';

/// One row of a list: title, optional subtitle, optional leading and trailing.
class SpectraListTile extends StatelessWidget {
  const SpectraListTile({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.value,
    this.onTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;

  /// A short value shown right-aligned before [trailing], such as the current
  /// choice of a setting. One line; it ellipsises before it pushes the title.
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final Widget row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SpectraSpacing.lg),
        // The value takes its natural width up to 60% of the row (less the gap),
        // and the title keeps the rest; a long value ellipsises before it squeezes
        // the title.
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) => Row(
            children: <Widget>[
              if (leading != null) ...<Widget>[
                IconTheme(
                  data: IconThemeData(
                    color: theme.colors.textSecondary,
                    size: 18,
                  ),
                  child: leading!,
                ),
                const SizedBox(width: SpectraSpacing.md),
              ],
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: SpectraTypography.body.copyWith(
                          color: theme.colors.textPrimary,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: SpectraTypography.bodySmall.copyWith(
                            color: theme.colors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (value != null) ...<Widget>[
                const SizedBox(width: SpectraSpacing.md),
                Flexible(
                  flex: 0,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: c.maxWidth * 0.6 - SpectraSpacing.md,
                    ),
                    child: Text(
                      value!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: SpectraTypography.body.copyWith(
                        color: theme.colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
              if (trailing != null) ...<Widget>[
                const SizedBox(width: SpectraSpacing.md),
                IconTheme(
                  data: IconThemeData(
                    color: theme.colors.textSecondary,
                    size: 18,
                  ),
                  child: trailing!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (onTap == null) return row;
    return SpectraTappable(
      onTap: onTap,
      semanticsLabel: subtitle == null ? title : '$title, $subtitle',
      child: row,
    );
  }
}
