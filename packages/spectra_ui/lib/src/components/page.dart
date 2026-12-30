import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/typography.dart';

/// A full page with no app bar: a title row (optional [leading], subtitle and
/// [actions]) above a scrolling column of [children]. Each child is left
/// aligned and at most [maxContentWidth] wide, and fills that width, so a
/// group stretches to it. Pass `double.infinity` for no limit.
///
/// With a [leading] (a sub-page's back button), the title row stays pinned
/// above the scrolling content, so the way back is never scrolled out of
/// reach.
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

  /// How far the back button's glyph sits inside its 48 px box: (48 - 18) / 2.
  /// The header moves left by this much so the glyph lines up with the
  /// content's left edge, and gains the same amount on the right so the
  /// actions still end at that edge.
  static const double _backGlyphInset = 15;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double horizontal = constraints.maxWidth < 480 ? 20 : 28;
        final double inset = leading == null ? 0 : _backGlyphInset;
        // The same width the children get, plus the back button's inset.
        final double headerWidth =
            math.min(maxContentWidth, constraints.maxWidth - 2 * horizontal) +
            inset;
        // Align loosens the constraints the list gives, so the fixed width is
        // not stretched to the list's full width.
        final Widget titleRow = Align(
          alignment: AlignmentDirectional.centerStart,
          child: Transform.translate(
            offset: Offset(-inset, 0),
            child: SizedBox(width: headerWidth, child: _header(theme)),
          ),
        );

        Widget content(Widget child) => Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContentWidth),
            child: SizedBox(width: double.infinity, child: child),
          ),
        );

        if (leading != null) {
          // Pinned header: only the content scrolls, so the way back is never
          // scrolled out of reach. ListView keeps the children lazy.
          return SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.fromLTRB(horizontal, 24, horizontal, 20),
                  child: titleRow,
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 24),
                    children: <Widget>[
                      for (final Widget child in children) content(child),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 24),
            children: <Widget>[
              titleRow,
              const SizedBox(height: 20),
              for (final Widget child in children) content(child),
            ],
          ),
        );
      },
    );
  }

  Widget _header(SpectraTheme theme) {
    final Widget titleColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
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
    );
    final Widget titleWithBack = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        ?leading,
        Flexible(child: titleColumn),
      ],
    );
    if (actions.isEmpty) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          ?leading,
          Expanded(child: titleColumn),
        ],
      );
    }
    // Actions sit beside the title when both fit at their natural width, and
    // drop under it otherwise, so a long title is never cut by its buttons.
    // When they drop, they start at the content's left edge: the back button's
    // glyph is inset, so the actions take the same inset.
    final double actionsInset = leading == null ? 0 : _backGlyphInset;
    return OverflowBar(
      alignment: MainAxisAlignment.spaceBetween,
      spacing: 12,
      overflowSpacing: 12,
      overflowAlignment: OverflowBarAlignment.start,
      children: <Widget>[
        titleWithBack,
        Padding(
          padding: EdgeInsets.only(left: actionsInset),
          // A Wrap, not a Row: buttons too wide for one line break onto another.
          child: Wrap(spacing: 8, runSpacing: 8, children: actions),
        ),
      ],
    );
  }
}
