import 'package:flutter/widgets.dart';
import 'package:spectra_ui/spectra_ui.dart';

/// One row of a long list drawn on the same surface a `SpectraGroup` gives,
/// so the list can be built a row at a time (each row is its own lazy child)
/// and still read as one group.
///
/// Every row draws its side edges and a bottom line: the last row's line
/// closes the group, the others are the hairlines between rows. The first row
/// also draws a top line. The first and last rows round their outer corners;
/// every visible side has the same colour, which a rounded border needs.
class GroupRow extends StatelessWidget {
  const GroupRow({
    required this.child,
    required this.first,
    required this.last,
    required this.height,
    this.padding = const EdgeInsets.symmetric(horizontal: SpectraSpacing.lg),
    super.key,
  });

  final Widget child;
  final bool first;
  final bool last;
  final double height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final BorderSide side = BorderSide(color: theme.colors.border);
    const double radius = SpectraMetrics.groupRadius;
    return Container(
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: theme.colors.surface,
        border: Border(
          left: side,
          right: side,
          top: first ? side : BorderSide.none,
          bottom: side,
        ),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(first ? radius : 0),
          bottom: Radius.circular(last ? radius : 0),
        ),
      ),
      child: child,
    );
  }
}
