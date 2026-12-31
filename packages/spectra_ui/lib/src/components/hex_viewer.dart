import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../l10n/spectra_ui_localizations.dart';
import '../theme/spectra_theme.dart';
import '../tokens/color_scheme.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'hex_highlight.dart';
import 'tappable.dart';

/// A monospaced hex dump: a row label column (the offset by default), grouped
/// bytes, ASCII gutter and highlight ranges that tint the byte text. Takes
/// plain bytes, never a dump model.
///
/// Rows are built eagerly into a `Column`, so a caller holding a very large
/// dump should page it into smaller `SpectraHexViewer` instances rather than
/// passing megabytes of `bytes` to a single viewer.
class SpectraHexViewer extends StatelessWidget {
  const SpectraHexViewer({
    required this.bytes,
    this.bytesPerRow = 16,
    this.groupSize = 4,
    this.highlights = const <SpectraHexHighlight>[],
    this.showAscii = true,
    this.rowLabel,
    this.selectedRow,
    this.onRowTap,
    super.key,
  });

  final Uint8List bytes;
  final int bytesPerRow;
  final int groupSize;

  /// Byte ranges to tint. When two entries cover the same byte, the first
  /// one in this list wins; later entries covering that byte are not shown.
  final List<SpectraHexHighlight> highlights;
  final bool showAscii;

  /// Text for each row's label column. Null prints the row's hex offset.
  final String Function(int row)? rowLabel;

  /// Row index drawn with a selected fill.
  final int? selectedRow;

  /// Makes each row a button; the row label is its semantics label.
  final ValueChanged<int>? onRowTap;

  SpectraHexHighlight? _highlightFor(int index) {
    for (final SpectraHexHighlight h in highlights) {
      if (h.contains(index)) return h;
    }
    return null;
  }

  String _labelFor(int row) =>
      rowLabel?.call(row) ??
      (row * bytesPerRow).toRadixString(16).toUpperCase().padLeft(8, '0');

  static String _ascii(Uint8List row) {
    final StringBuffer buffer = StringBuffer();
    for (final int b in row) {
      buffer.write(b >= 0x20 && b <= 0x7E ? String.fromCharCode(b) : '.');
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final SpectraUiLocalizations l10n = SpectraUiLocalizations.of(context);
    // Rows sit 20 high with no gap between them, so the 12 px face is set on
    // a 20 px line here rather than the token's 18.
    final TextStyle mono = SpectraTypography.mono.copyWith(
      color: theme.colors.textPrimary,
      height: 20 / 12,
    );

    if (bytes.isEmpty) {
      return Text(
        l10n.hexViewerEmpty,
        style: SpectraTypography.body.copyWith(
          color: theme.colors.textSecondary,
        ),
      );
    }

    final int rowCount = (bytes.length + bytesPerRow - 1) ~/ bytesPerRow;
    final List<String> labels = <String>[
      for (int row = 0; row < rowCount; row++) _labelFor(row),
    ];
    // Every label is monospaced, so the longest one sets the column width.
    final String longest = labels.reduce(
      (String a, String b) => b.length > a.length ? b : a,
    );
    final double labelWidth = _measure(context, longest, mono);
    return Semantics(
      label: l10n.hexViewerSummary(bytes.length),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (int row = 0; row < rowCount; row++)
              _buildRow(
                context,
                row,
                labels[row],
                labelWidth,
                mono,
                theme.colors,
              ),
          ],
        ),
      ),
    );
  }

  static double _measure(BuildContext context, String text, TextStyle style) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final double width = painter.width;
    painter.dispose();
    return width;
  }

  Widget _buildRow(
    BuildContext context,
    int row,
    String label,
    double labelWidth,
    TextStyle mono,
    SpectraColorScheme colors,
  ) {
    final int start = row * bytesPerRow;
    final int rowLength = (bytes.length - start).clamp(0, bytesPerRow);
    final Uint8List slice = Uint8List.sublistView(
      bytes,
      start,
      start + rowLength,
    );
    final List<Widget> cells = <Widget>[];
    // Iterate the full row width, not just the bytes present, so a short
    // final row still reserves the same width as a full row and the ASCII
    // gutter after it lines up column-for-column with the rows above it.
    for (int i = 0; i < bytesPerRow; i++) {
      if (i > 0) {
        final bool groupBreak = i % groupSize == 0;
        cells.add(
          Text(groupBreak ? '  ' : ' ', style: mono), // l10n-exempt: layout gap
        );
      }
      if (i >= rowLength) {
        cells.add(
          Text('  ', style: mono), // l10n-exempt: padding for a short row
        );
        continue;
      }
      final SpectraHexHighlight? highlight = _highlightFor(start + i);
      final Widget cell = Text(
        slice[i].toRadixString(16).toUpperCase().padLeft(2, '0'),
        style: highlight == null ? mono : mono.copyWith(color: highlight.color),
      );
      cells.add(
        highlight?.label == null
            ? cell
            : Semantics(label: highlight!.label, child: cell),
      );
    }
    // What a screen reader hears for the row: its label, the distinct
    // highlight labels in byte order, then the bytes themselves.
    final List<String> spoken = <String>[label];
    for (int i = 0; i < rowLength; i++) {
      final String? highlightLabel = _highlightFor(start + i)?.label;
      if (highlightLabel != null && !spoken.contains(highlightLabel)) {
        spoken.add(highlightLabel);
      }
    }
    spoken.add(
      slice
          .map((int b) => b.toRadixString(16).toUpperCase().padLeft(2, '0'))
          .join(' '),
    );

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: row == selectedRow ? colors.surfaceRaised : null,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: labelWidth + SpectraSpacing.md,
            child: Text(label, style: mono.copyWith(color: colors.textMuted)),
          ),
          Row(mainAxisSize: MainAxisSize.min, children: cells),
          if (showAscii) ...<Widget>[
            const SizedBox(width: SpectraSpacing.lg),
            Text(_ascii(slice), style: mono.copyWith(color: colors.textMuted)),
          ],
        ],
      ),
    );
    if (onRowTap != null) {
      content = SpectraTappable(
        semanticsLabel: spoken.join(', '),
        borderRadius: BorderRadius.circular(6),
        onTap: () => onRowTap!(row),
        child: content,
      );
    }
    // Container and selected follow the nav rows: the flag sits on the node
    // that wraps the tappable row, not on the button inside it.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      selected: selectedRow == null ? null : row == selectedRow,
      child: content,
    );
  }
}
