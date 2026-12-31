import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/color_scheme.dart';
import '../tokens/metrics.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'icon.dart';

/// A search box with a leading magnifier. [label] is the placeholder and the
/// screen-reader name: the field has no visible label of its own, so the
/// icon and placeholder must identify it.
///
/// The outer box draws the outline, as [SpectraTextField] does: borderStrong
/// at rest, the accent at 2 px while focused. The inner [TextField] draws no
/// outline of its own.
class SpectraSearchField extends StatefulWidget {
  const SpectraSearchField({
    required this.label,
    this.onChanged,
    this.controller,
    super.key,
  });

  final String label;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;

  @override
  State<SpectraSearchField> createState() => _SpectraSearchFieldState();
}

class _SpectraSearchFieldState extends State<SpectraSearchField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus != _focused) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    final BorderSide side = _focused
        ? BorderSide(color: colors.accent, width: 2)
        : BorderSide(color: colors.borderStrong);
    // The focused stroke is 1 px wider; the padding gives that back so the
    // box keeps its size.
    final double inset = _focused ? 0 : 1;
    final Widget field = TextField(
      controller: widget.controller,
      focusNode: _focusNode,
      onChanged: widget.onChanged,
      style: SpectraTypography.body.copyWith(color: colors.textPrimary),
      decoration: InputDecoration(
        isCollapsed: true,
        contentPadding: EdgeInsets.zero,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        hintText: widget.label,
        hintStyle: SpectraTypography.body.copyWith(color: colors.textMuted),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        label: widget.label,
        textField: true,
        child: Container(
          constraints: BoxConstraints(
            minHeight: SpectraMetrics.controlHeight(context),
          ),
          padding: EdgeInsets.fromLTRB(
            SpectraSpacing.md - inset,
            inset,
            SpectraSpacing.md - inset,
            inset,
          ),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.fromBorderSide(side),
            borderRadius: BorderRadius.circular(SpectraMetrics.controlRadius),
          ),
          child: Row(
            children: <Widget>[
              SpectraIcon(SpectraGlyph.search, color: colors.textMuted),
              const SizedBox(width: SpectraSpacing.sm),
              Expanded(child: field),
            ],
          ),
        ),
      ),
    );
  }
}
