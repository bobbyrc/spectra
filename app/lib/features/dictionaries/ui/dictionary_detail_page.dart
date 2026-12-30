import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/errors/problem_view.dart';
import '../../../core/format/hex.dart';
import '../../../core/routing/routes.dart';
import '../../../core/routing/sub_page_scaffold.dart';
import '../../../core/widgets/group_row.dart';
import '../../../data/data.dart';
import '../../../l10n/app_localizations.dart';
import '../state/built_in_keys.dart';
import '../state/dictionaries_provider.dart';
import '../state/dictionary_codec.dart';
import 'dictionaries_page.dart';

/// One key list (spec 7.7 step 7). Layout only: every mutation goes through
/// [DictionaryLibrary], which writes the whole list back — a dictionary is
/// read and written whole (`tables.dart`).
///
/// Spec 8.5's one-public-type rule is relaxed here (Global Constraints):
/// the private key row and key form below are this screen and nothing else.
class DictionaryDetailPage extends ConsumerWidget {
  const DictionaryDetailPage({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<KeyDictionary> all =
        ref.watch(dictionariesProvider).value ?? const <KeyDictionary>[];
    final KeyDictionary? dictionary = all
        .where((KeyDictionary d) => d.id == id)
        .firstOrNull;
    if (dictionary == null) {
      // A route to a list that has since been deleted — including the
      // moment right after this screen's own Delete button lands.
      return SubPageScaffold(
        title: l10n.dictTitle,
        children: <Widget>[
          SpectraCard(
            child: Text(
              l10n.dictNotFound,
              style: SpectraTypography.body.copyWith(
                color: SpectraTheme.of(context).colors.textPrimary,
              ),
            ),
          ),
        ],
      );
    }

    final AsyncValue<void> write = ref.watch(dictionaryLibraryProvider);
    final bool busy = write.isLoading;
    final bool readOnly = isBuiltIn(dictionary);
    final DictionaryLibrary library = ref.read(
      dictionaryLibraryProvider.notifier,
    );

    final SpectraColorScheme colors = SpectraTheme.of(context).colors;

    return SubPageScaffold(
      // The list's name is the page title; no repeated name card below it.
      title: dictionaryDisplayName(dictionary, l10n),
      children: <Widget>[
        if (write.hasError)
          Padding(
            padding: const EdgeInsets.only(bottom: SpectraSpacing.md),
            child: ProblemView(
              error: write.error!,
              variant: SpectraButtonVariant.secondary,
              onAction: library.reset,
            ),
          ),
        if (readOnly)
          Padding(
            padding: const EdgeInsets.only(bottom: SpectraSpacing.md),
            child: Text(
              l10n.dictBuiltInNote,
              style: SpectraTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: SpectraSpacing.xl),
          child: Wrap(
            spacing: SpectraSpacing.sm,
            runSpacing: SpectraSpacing.sm,
            children: <Widget>[
              if (!readOnly)
                SpectraButton(
                  label: l10n.dictRename,
                  variant: SpectraButtonVariant.secondary,
                  onPressed: busy
                      ? null
                      : () => unawaited(
                          _rename(context, library, dictionary, l10n),
                        ),
                ),
              SpectraButton(
                label: l10n.dictDuplicate,
                variant: SpectraButtonVariant.secondary,
                onPressed: busy
                    ? null
                    : () => unawaited(
                        _duplicate(context, library, dictionary, l10n),
                      ),
              ),
              SpectraButton(
                label: l10n.dictExport,
                variant: SpectraButtonVariant.secondary,
                onPressed: busy
                    ? null
                    : () => unawaited(_export(context, dictionary, l10n)),
              ),
              if (!readOnly)
                SpectraButton(
                  label: l10n.dictDelete,
                  variant: SpectraButtonVariant.danger,
                  onPressed: busy
                      ? null
                      : () => unawaited(
                          _delete(context, library, dictionary, l10n),
                        ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: SpectraSpacing.sm),
          child: Text(
            l10n.dictKeysTitle,
            style: SpectraTypography.label.copyWith(color: colors.textPrimary),
          ),
        ),
        if (dictionary.keys.isEmpty)
          Text(
            l10n.dictNoKeys,
            style: SpectraTypography.body.copyWith(color: colors.textMuted),
          ),
        // A list can hold thousands of keys, so each row is its own page
        // child and the page builds only the rows on screen. The rows draw
        // the group's surface themselves (see [_KeyRow]).
        for (int i = 0; i < dictionary.keys.length; i++)
          _KeyRow(
            hex: toHex(dictionary.keys[i]),
            first: i == 0,
            last: i == dictionary.keys.length - 1,
            removable: !readOnly,
            onRemove: busy
                ? null
                : () => unawaited(
                    library.setKeys(
                      dictionary,
                      <Uint8List>[...dictionary.keys]..removeAt(i),
                    ),
                  ),
          ),
        if (!readOnly) ...<Widget>[
          const SizedBox(height: SpectraSpacing.xl),
          _KeyForm(dictionary: dictionary, busy: busy),
        ],
      ],
    );
  }

  Future<void> _rename(
    BuildContext context,
    DictionaryLibrary library,
    KeyDictionary dictionary,
    AppLocalizations l10n,
  ) async {
    final String? name = await showDictionaryNameSheet(
      context,
      title: l10n.dictRenameTitle,
      initialValue: dictionary.name,
    );
    if (name == null) return;
    await library.rename(dictionary, name);
  }

  Future<void> _duplicate(
    BuildContext context,
    DictionaryLibrary library,
    KeyDictionary dictionary,
    AppLocalizations l10n,
  ) async {
    final GoRouter router = GoRouter.of(context);
    final String? name = await showDictionaryNameSheet(
      context,
      title: l10n.dictDuplicateTitle,
      initialValue: l10n.dictDuplicateSuffix(
        dictionaryDisplayName(dictionary, l10n),
      ),
    );
    if (name == null) return;
    // Navigate to the copy: it is the only way this screen can show its
    // name, since the built-in list this ran from never changes id.
    final String? newId = await library.duplicate(dictionary, name);
    if (newId != null) router.go(AppRoutes.dictionary(newId));
  }

  Future<void> _export(
    BuildContext context,
    KeyDictionary dictionary,
    AppLocalizations l10n,
  ) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    // The `.dic` form, not the JSON one: a single list copied out is
    // overwhelmingly going into another tool, and every one of them reads
    // one key per line. `exportDictionariesJson` is what a whole-library
    // export would use.
    await Clipboard.setData(
      ClipboardData(text: exportDictionaryDic(dictionary)),
    );
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l10n.dictExported,
          style: SpectraTypography.body.copyWith(
            color: SpectraTheme.of(context).colors.textPrimary,
          ),
        ),
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    DictionaryLibrary library,
    KeyDictionary dictionary,
    AppLocalizations l10n,
  ) async {
    final GoRouter router = GoRouter.of(context);
    final bool? confirmed = await SpectraDialog.show<bool>(
      context: context,
      title: l10n.dictDeleteTitle,
      content: Text(
        l10n.dictDeleteBody,
        style: SpectraTypography.body.copyWith(
          color: SpectraTheme.of(context).colors.textPrimary,
        ),
      ),
      actions: (BuildContext context) => <Widget>[
        Flexible(
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: SpectraSpacing.sm,
            runSpacing: SpectraSpacing.sm,
            children: <Widget>[
              SpectraButton(
                label: l10n.commonCancel,
                variant: SpectraButtonVariant.secondary,
                onPressed: () => Navigator.of(context).pop(false),
              ),
              SpectraButton(
                label: l10n.dictDelete,
                variant: SpectraButtonVariant.danger,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      ],
    );
    if (confirmed != true) return;
    // Navigate away first, then remove — the `card_detail_page.dart`
    // `_confirmDelete` precedent, and for the same reason: `remove` sets
    // this dictionary's row gone, which this page would otherwise render
    // as "not found" for a frame before the route change lands. This means
    // navigation happens unconditionally, even when `remove` goes on to
    // fail: a failed delete has nowhere left to show a `ProblemView` once
    // the list screen is already on screen, same as cards.
    router.go(AppRoutes.dictionaries);
    await library.remove(dictionary.id);
  }
}

/// Adds one key. Validation is [parseMifareKey] plus a duplicate check —
/// a dictionary with the same key twice costs a wasted authentication
/// attempt on every sector.
class _KeyForm extends ConsumerStatefulWidget {
  const _KeyForm({required this.dictionary, required this.busy});

  final KeyDictionary dictionary;
  final bool busy;

  @override
  ConsumerState<_KeyForm> createState() => _KeyFormState();
}

class _KeyFormState extends ConsumerState<_KeyForm> {
  final TextEditingController _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Uint8List? key = parseMifareKey(_text.text);
    if (key == null) {
      setState(() => _error = l10n.dictKeyInvalid);
      return;
    }
    final String hex = toHex(key);
    if (widget.dictionary.keys.map<String>(toHex).contains(hex)) {
      setState(() => _error = l10n.dictKeyDuplicate);
      return;
    }
    setState(() => _error = null);
    await ref.read(dictionaryLibraryProvider.notifier).setKeys(
      widget.dictionary,
      <Uint8List>[...widget.dictionary.keys, key],
    );
    if (!mounted) return;
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // The error sits under the row, not inside the field: inside, it made the
    // field column taller and dropped the button below the input box.
    final SpectraTextField field = SpectraTextField(
      label: l10n.dictKeyLabel,
      hint: l10n.dictKeyHint,
      controller: _text,
    );
    final SpectraButton add = SpectraButton(
      label: l10n.dictAddKey,
      onPressed: widget.busy ? null : () => unawaited(_add()),
    );
    final Widget error = _error == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: SpectraSpacing.xs),
            child: Text(
              _error!,
              style: SpectraTypography.bodySmall.copyWith(
                color: SpectraTheme.of(context).colors.danger,
              ),
            ),
          );
    // Side by side when there is room; stacked on a narrow pane.
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < 340) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              field,
              error,
              const SizedBox(height: SpectraSpacing.md),
              add,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(child: field),
                const SizedBox(width: SpectraSpacing.md),
                add,
              ],
            ),
            error,
          ],
        );
      },
    );
  }
}

/// One key of a list: mono text with a remove button, on a [GroupRow] so a
/// long list is built one row at a time but reads as one group.
class _KeyRow extends StatelessWidget {
  const _KeyRow({
    required this.hex,
    required this.first,
    required this.last,
    required this.removable,
    required this.onRemove,
  });

  final String hex;
  final bool first;
  final bool last;

  /// False for the built-in list, which has no remove button at all.
  final bool removable;

  /// Null disables the remove button (while a write is in flight).
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GroupRow(
      first: first,
      last: last,
      height: 36,
      padding: const EdgeInsets.only(left: SpectraSpacing.lg, right: 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              hex,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SpectraTypography.mono.copyWith(
                color: theme.colors.textPrimary,
              ),
            ),
          ),
          if (removable)
            SpectraIconButton(
              glyph: SpectraGlyph.trash,
              label: l10n.dictRemoveKey,
              size: 36,
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}
