import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

/// The explicit style for a line of body text on the Cards screens: the body
/// style in the primary colour, or the secondary one for hints and notes.
/// Text that names its style cannot drift from the type scale.
TextStyle cardBodyStyle(BuildContext context, {bool secondary = false}) {
  final SpectraColorScheme colors = SpectraTheme.of(context).colors;
  return SpectraTypography.body.copyWith(
    color: secondary ? colors.textSecondary : colors.textPrimary,
  );
}
