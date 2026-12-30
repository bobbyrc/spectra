import 'package:chameleon/chameleon.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/routing/sub_page_scaffold.dart';
import '../../../core/session/frame_log_provider.dart';
import '../../../core/widgets/group_row.dart';
import '../../../l10n/app_localizations.dart';

/// Spec 9: the ring buffer is always on, and viewing and exporting it are in
/// every build. Export is the clipboard — no share plugin, because a bug
/// report is pasted, not attached.
class FrameLogPage extends ConsumerWidget {
  const FrameLogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    // The 1 Hz poll (frame_log_provider.dart) emits a fresh List instance
    // every tick even when nothing was sent or received, so watching the
    // whole AsyncValue would rebuild this page once a second regardless.
    // Watching frameLogEntriesKey instead only rebuilds when the log
    // actually changed; the entries themselves are then read fresh,
    // cheaply, off the same tick.
    ref.watch(frameLogEntriesProvider.select(frameLogEntriesKey));
    final List<FrameLogEntry> entries =
        ref.read(frameLogEntriesProvider).value ?? const <FrameLogEntry>[];
    final List<FrameLogEntry> newestFirst = entries.reversed.toList();

    return SubPageScaffold(
      title: l10n.frameLogTitle,
      actions: <Widget>[
        SpectraButton(
          label: l10n.frameLogCopy,
          variant: SpectraButtonVariant.secondary,
          onPressed: entries.isEmpty
              ? null
              : () async {
                  final String text =
                      ref.read(frameLogProvider)?.export() ?? '';
                  await Clipboard.setData(ClipboardData(text: text));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n.frameLogCopied,
                        style: SpectraTypography.body.copyWith(
                          color: SpectraTheme.of(context).colors.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
        ),
      ],
      children: <Widget>[
        if (entries.isEmpty)
          Text(
            l10n.frameLogEmpty,
            style: SpectraTypography.body.copyWith(color: colors.textMuted),
          ),
        // One row per child so the page builds only the rows on screen.
        for (final (int i, FrameLogEntry entry) in newestFirst.indexed)
          _FrameLogRow(
            entry: entry,
            colors: colors,
            first: i == 0,
            last: i == newestFirst.length - 1,
          ),
      ],
    );
  }
}

/// One frame: the wire dump in mono, the local time on the right, on the same
/// group row as the key list. One line, so the wire text ellipsises.
class _FrameLogRow extends StatelessWidget {
  const _FrameLogRow({
    required this.entry,
    required this.colors,
    required this.first,
    required this.last,
  });

  final FrameLogEntry entry;
  final SpectraColorScheme colors;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    // The wire dump, not user-facing copy: it must match what
    // FrameLog.export() writes so what is on screen and what is pasted into
    // a bug report are the same shape.
    final String line = _line(entry); // l10n-exempt
    return Semantics(
      label: '$line, ${entry.at.toIso8601String()}', // l10n-exempt
      excludeSemantics: true,
      child: GroupRow(
        first: first,
        last: last,
        height: 28,
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                line,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpectraTypography.mono.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: SpectraSpacing.md),
            Text(
              _clock(entry.at),
              maxLines: 1,
              style: SpectraTypography.mono.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  static String _line(FrameLogEntry entry) {
    final String arrow = entry.direction == FrameDirection.sent ? '>' : '<';
    return '$arrow cmd=${entry.frame.command} '
        'status=0x${entry.frame.status.toRadixString(16)} '
        'len=${entry.frame.data.length}';
  }

  /// Local `HH:mm:ss.mmm`, the time a person reads against the device's
  /// behaviour. The full ISO timestamp is kept in the semantics label.
  static String _clock(DateTime at) {
    final DateTime t = at.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(t.hour)}:${two(t.minute)}:${two(t.second)}.'
        '${t.millisecond.toString().padLeft(3, '0')}';
  }
}

/// The key [FrameLogPage] selects on. Length alone is not enough: the ring
/// buffer (`FrameLog`, capacity 512) pins its length once full, and every
/// entry after that replaces the oldest one rather than growing the list —
/// so a full log would silently stop refreshing the page if length were the
/// only thing watched. Hashing the length together with the newest entry's
/// identity catches both a plain append (length changes) and a full-buffer
/// rotation (length is unchanged, but the newest entry is a new object).
///
/// `@visibleForTesting` so a plain unit test can check its equality
/// directly, without needing to observe a widget rebuild to prove it.
@visibleForTesting
int frameLogEntriesKey(AsyncValue<List<FrameLogEntry>> value) {
  final List<FrameLogEntry>? entries = value.value;
  if (entries == null || entries.isEmpty) return entries?.length ?? 0;
  return Object.hash(entries.length, entries.last);
}
