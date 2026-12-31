import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/color_scheme.dart';

/// One pill per slot, in slot order: the device's slot-colour strip (spec,
/// "Layout"). A null entry is an empty slot. The [live] index is the slot
/// the device is using: full colour. Other filled slots are dimmed to 38%.
class SpectraSlotLights extends StatelessWidget {
  const SpectraSlotLights({
    required this.colors,
    required this.live,
    required this.semanticsLabel,
    super.key,
  });

  final List<Color?> colors;

  /// The index into [colors] of the active slot, or null for none.
  final int? live;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final SpectraColorScheme scheme = SpectraTheme.of(context).colors;
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < colors.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 6),
            _Light(color: _fill(i, scheme)),
          ],
        ],
      ),
    );
  }

  /// A null colour on the live slot shows muted, so the live pill is never
  /// invisible; a null colour elsewhere shows the empty-light outline colour.
  Color _fill(int index, SpectraColorScheme scheme) {
    final Color? color = colors[index];
    if (color == null) {
      return index == live ? scheme.textMuted : scheme.borderStrong;
    }
    if (index == live) return color;
    return color.withValues(alpha: 0.38);
  }
}

class _Light extends StatelessWidget {
  const _Light({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
      child: const SizedBox(width: 14, height: 6),
    );
  }
}
