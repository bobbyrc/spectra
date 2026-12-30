import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/typography.dart';

/// A full page with no app bar: a title row (optional [leading], subtitle and
/// [actions]) above a scrolling column of [children]. Each child is left
/// aligned and at most [maxContentWidth] wide, and fills that width, so a
/// group stretches to it. Pass `double.infinity` for no limit.
class SpectraPage extends StatelessWidget {
  const SpectraPage({
    required this.title,
    required this.children,
    this.subtitle,
    this.leading,
    this.actions = const <Widget>[],
    this.maxContentWidth = 640,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double horizontal = constraints.maxWidth < 480 ? 20 : 28;
        return SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 24),
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  if (leading != null) ...<Widget>[
                    leading!,
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Semantics(
                          container: true,
                          header: true,
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpectraTypography.headline.copyWith(
                              color: theme.colors.textPrimary,
                            ),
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
                  for (final Widget action in actions) ...<Widget>[
                    const SizedBox(width: 8),
                    action,
                  ],
                ],
              ),
              const SizedBox(height: 20),
              for (final Widget child in children)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxContentWidth),
                    child: SizedBox(width: double.infinity, child: child),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
