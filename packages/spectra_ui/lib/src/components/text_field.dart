import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/color_scheme.dart';
import '../tokens/metrics.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// A labelled input over `material_ui`'s [TextField], single-line by
/// default.
///
/// The label sits above the field, always visible, so it never floats or
/// vanishes once the user types. The outline is decorative, so the visible
/// label is what identifies the field. Screen readers hear [semanticsLabel]
/// if given, otherwise [label]; the visible label itself is excluded from
/// semantics so the field is announced once.
///
/// [maxLines] defaults to 1, [TextField]'s own default. A single-line
/// [TextField] denies the newline character outright, which silently glues a
/// multi-line paste into one line; pass a larger [maxLines] (or null, to grow
/// without bound) for a field that has to accept one item per line.
class SpectraTextField extends StatelessWidget {
  const SpectraTextField({
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.onChanged,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
    this.readOnly = false,
    this.semanticsLabel,
    this.maxLines = 1,
    this.minLines,
    this.trailing,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;

  /// Shown under the field, in danger colour; the outline turns danger too.
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;

  /// How many lines tall the field grows. 1 (the default) keeps the
  /// single-line behavior every existing caller relies on; null lets the
  /// field grow without bound, for a paste of arbitrary length.
  final int? maxLines;

  /// The field's minimum height in lines, when [maxLines] allows more than
  /// one. Null keeps [TextField]'s own default.
  final int? minLines;

  /// Shows the value but takes no edits; unlike `enabled: false` it stays
  /// focusable and selectable.
  final bool readOnly;

  /// Overrides what a screen reader announces for the field. Null keeps the
  /// visible [label].
  final String? semanticsLabel;

  /// Drawn beside the input box, level with it (for a Save button); the error
  /// line stays under the whole row.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final SpectraColorScheme colors = theme.colors;
    final BorderRadius radius = BorderRadius.circular(
      SpectraMetrics.controlRadius,
    );
    // borderStrong, not border: the outline is what makes the box read as a
    // field. A danger outline marks the error without relying on colour alone,
    // because the error text sits under the field.
    final double bodyLine =
        SpectraTypography.body.fontSize! * SpectraTypography.body.height!;
    final Color outline = errorText == null
        ? colors.borderStrong
        : colors.danger;
    final TextField field = TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      obscureText: obscureText,
      enabled: enabled,
      readOnly: readOnly,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      focusNode: focusNode,
      autofocus: autofocus,
      maxLines: maxLines,
      minLines: minLines,
      cursorColor: colors.accent,
      style: SpectraTypography.body.copyWith(color: colors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: SpectraTypography.body.copyWith(color: colors.textMuted),
        filled: true,
        fillColor: colors.surface,
        // The control height is a minimum: the box grows with large text, and
        // the text stays centred in it.
        isDense: true,
        constraints: BoxConstraints(
          minHeight: SpectraMetrics.controlHeight(context),
        ),
        // The outline wraps the text plus this padding, so one line of unscaled
        // body text plus the padding is exactly the control height. Large text
        // then grows the box by itself.
        contentPadding: EdgeInsets.symmetric(
          horizontal: SpectraSpacing.md,
          vertical: maxLines == 1
              ? (SpectraMetrics.controlHeight(context) - bodyLine) / 2
              : 10,
        ),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(
            color: errorText == null ? colors.accent : colors.danger,
            width: 2,
          ),
        ),
      ),
    );
    final Widget input = Semantics(
      label: semanticsLabel ?? label,
      child: field,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ExcludeSemantics(
          child: Text(
            label,
            style: SpectraTypography.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        if (trailing == null)
          input
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(child: input),
              const SizedBox(width: SpectraSpacing.sm),
              trailing!,
            ],
          ),
        if (errorText != null) ...<Widget>[
          const SizedBox(height: 6),
          // Live, so a screen reader announces the error when it appears.
          Semantics(
            liveRegion: true,
            child: Text(
              errorText!,
              style: SpectraTypography.bodySmall.copyWith(color: colors.danger),
            ),
          ),
        ],
      ],
    );
  }
}
