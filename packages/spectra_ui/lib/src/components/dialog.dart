import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/metrics.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// A Spectra modal dialog. [show] presents it and returns the popped value.
class SpectraDialog extends StatelessWidget {
  const SpectraDialog({
    required this.title,
    required this.content,
    required this.actions,
    super.key,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget content,
    required List<Widget> Function(BuildContext context) actions,
  }) {
    return showDialog<T>(
      context: context,
      builder: (BuildContext context) => SpectraDialog(
        title: title,
        content: content,
        actions: actions(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    return Dialog(
      backgroundColor: theme.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SpectraMetrics.dialogRadius),
        side: BorderSide(color: theme.colors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(SpectraSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                title,
                style: SpectraTypography.title.copyWith(
                  color: theme.colors.textPrimary,
                ),
              ),
              const SizedBox(height: SpectraSpacing.lg),
              // Long content scrolls inside the dialog rather than overflowing
              // it: `Flexible` lets the column give the content whatever height
              // is left once the title and the action row have taken theirs.
              Flexible(
                child: SingleChildScrollView(
                  child: DefaultTextStyle.merge(
                    style: SpectraTypography.body.copyWith(
                      color: theme.colors.textPrimary,
                    ),
                    child: content,
                  ),
                ),
              ),
              const SizedBox(height: SpectraSpacing.xl),
              // Wraps the buttons onto a second line when they do not fit
              // beside each other, right-aligned.
              OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: SpectraSpacing.sm,
                overflowSpacing: SpectraSpacing.sm,
                overflowAlignment: OverflowBarAlignment.end,
                children: actions,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
