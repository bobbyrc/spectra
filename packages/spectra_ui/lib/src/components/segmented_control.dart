import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/color_scheme.dart';
import '../tokens/typography.dart';
import 'tappable.dart';

/// A row of mutually exclusive segments on a raised track (spec, "Layout":
/// the folder filter). When the segments are wider than the space, the row
/// scrolls sideways instead of overflowing.
class SpectraSegmentedControl<T> extends StatelessWidget {
  const SpectraSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  /// Each value with its visible label.
  final List<(T, String)> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final (T value, String label) in segments)
                _Segment(
                  label: label,
                  selected: value == selected,
                  onTap: () => onChanged(value),
                  colors: colors,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.colors,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final SpectraColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return SpectraTappable(
      onTap: onTap,
      semanticsLabel: label,
      selected: selected,
      borderRadius: BorderRadius.circular(6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? colors.surface : null,
          border: selected ? Border.all(color: colors.border) : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Text(
            label,
            maxLines: 1,
            style: SpectraTypography.bodySmall.copyWith(
              color: selected ? colors.textPrimary : colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
