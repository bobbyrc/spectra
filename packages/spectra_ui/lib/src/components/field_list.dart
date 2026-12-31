import 'package:material_ui/material_ui.dart';

import '../../l10n/spectra_ui_localizations.dart';
import '../theme/spectra_theme.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// One labelled value. [mono] is a second line in the monospaced face, such
/// as an ID under a frequency.
final class SpectraField {
  const SpectraField(this.label, this.value, {this.mono});

  final String label;
  final String? value;
  final String? mono;
}

/// Label and value rows (the mockup's `.kv` grid). A field with neither value
/// nor mono reads "Empty".
class SpectraFieldList extends StatelessWidget {
  const SpectraFieldList({
    required this.fields,
    this.labelWidth = 120,
    super.key,
  });

  final List<SpectraField> fields;
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final SpectraUiLocalizations l10n = SpectraUiLocalizations.of(context);
    final TextStyle mono = SpectraTypography.mono;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < fields.length; i++)
          Padding(
            padding: EdgeInsets.only(
              bottom: i == fields.length - 1 ? 0 : SpectraSpacing.sm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: labelWidth,
                  child: Text(
                    fields[i].label,
                    style: SpectraTypography.body.copyWith(
                      color: theme.colors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(width: SpectraSpacing.md),
                Expanded(child: _value(fields[i], l10n, theme, mono)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _value(
    SpectraField field,
    SpectraUiLocalizations l10n,
    SpectraTheme theme,
    TextStyle mono,
  ) {
    final String? value = field.value;
    final String? line = field.mono;
    if (value == null && line == null) {
      return Text(
        l10n.slotTileEmpty,
        style: SpectraTypography.body.copyWith(color: theme.colors.textMuted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (value != null)
          Text(
            value,
            style: SpectraTypography.body.copyWith(
              color: theme.colors.textPrimary,
            ),
          ),
        if (line != null)
          Text(
            line,
            // Alone on its row, the mono line sits on the label's 20 px line
            // so the two baselines match; under a value it keeps its 18 px.
            style: mono.copyWith(
              color: value == null
                  ? theme.colors.textPrimary
                  : theme.colors.textSecondary,
              height: value == null ? 20 / 12 : null,
            ),
          ),
      ],
    );
  }
}
