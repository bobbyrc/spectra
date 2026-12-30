import 'dart:async' show unawaited;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/format/hex.dart';
import '../../../l10n/app_localizations.dart';
import '../state/card_editor_controller.dart';
import 'card_text.dart';

/// The message for a chunk that cannot be applied, or null when [text] is a
/// valid hex run of exactly [chunkSize] bytes. Pure, so the rule is one
/// place and the widget only renders it.
///
/// [unit] is the lower-case name of the edit unit — [chunkUnit] — so the
/// length complaint says "bytes per page" on an Ultralight, matching the
/// field's own "Page" label instead of always saying "block".
String? chunkHexError(
  String text,
  int chunkSize,
  String unit,
  AppLocalizations l10n,
) {
  final Uint8List? bytes = parseHex(text);
  if (bytes == null) return l10n.cardsEditBadHex;
  if (bytes.length != chunkSize) {
    return l10n.cardsEditBadLength(chunkSize, unit);
  }
  return null;
}

/// The edit unit's name mid-sentence, for [chunkHexError]. The capitalised
/// field label is the switch just below, in `_CardHexEditorState`.
String chunkUnit(TagFamily family, AppLocalizations l10n) => switch (family) {
  TagFamily.ultralight => l10n.cardsEditChunkUnitPage,
  TagFamily.lf => l10n.cardsEditChunkUnitId,
  _ => l10n.cardsEditChunkUnitBlock,
};

/// Below this group width the hex view drops its ASCII column.
const double _asciiMinWidth = 620;

/// Below this width the index and value fields stack instead of sitting side
/// by side.
const double _fieldsSideBySideWidth = 420;

/// The card's dump, one block (or page, or id) per row, and the editor for
/// it (spec 7.7 step 4). Tapping a row fills the editor with that row.
///
/// Edits land in [CardEditor]'s working copy, not the database: "Apply"
/// changes the dump on screen, "Save changes" writes it. That split is what
/// makes an unsaved-changes guard meaningful, and it means a mistyped block
/// costs a Discard rather than a corrupted row.
class CardHexEditor extends ConsumerStatefulWidget {
  const CardHexEditor({
    required this.id,
    required this.state,
    this.highlights = const <SpectraHexHighlight>[],
    super.key,
  });

  final String id;
  final CardEditState state;

  /// Ranges the hex view tints, such as the MIFARE sector trailers.
  final List<SpectraHexHighlight> highlights;

  @override
  ConsumerState<CardHexEditor> createState() => _CardHexEditorState();
}

class _CardHexEditorState extends ConsumerState<CardHexEditor> {
  final TextEditingController _index = TextEditingController(text: '0');
  final TextEditingController _value = TextEditingController();
  String? _indexError;
  String? _valueError;
  int? _selectedRow;
  final GlobalKey _editorKey = GlobalKey();

  @override
  void dispose() {
    _index.dispose();
    _value.dispose();
    super.dispose();
  }

  String _chunkLabel(AppLocalizations l10n) =>
      switch (widget.state.tagType.family) {
        TagFamily.ultralight => l10n.cardsEditChunkLabelPage,
        TagFamily.lf => l10n.cardsEditChunkLabelId,
        _ => l10n.cardsEditChunkLabelBlock,
      };

  /// Fills the index and value fields from [row] and selects it. Clears the
  /// field errors, since the new values are the row's own. A short last row
  /// (a dump that is not a whole number of chunks) ends at the dump's end.
  void _selectRow(int row) {
    final CardEditState state = widget.state;
    final int size = state.chunkSize;
    final int start = row * size;
    final int end = math.min(start + size, state.bytes.length);
    setState(() {
      _selectedRow = row;
      _index.text = '$row';
      _value.text = toHex(state.bytes.sublist(start, end));
      _indexError = null;
      _valueError = null;
    });
    _bringEditorIntoView();
  }

  /// The editor sits above the dump, so a row tapped far down a long dump
  /// leaves it off the top of the page. Scroll it back in, and only then.
  void _bringEditorIntoView() {
    final BuildContext? editor = _editorKey.currentContext;
    if (editor == null || !editor.mounted) return;
    unawaited(
      Scrollable.ensureVisible(
        editor,
        duration: MediaQuery.disableAnimationsOf(editor)
            ? Duration.zero
            : SpectraMotion.fast,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ),
    );
  }

  void _apply(AppLocalizations l10n) {
    final int last = widget.state.chunkCount - 1;
    final int? index = int.tryParse(_index.text.trim());
    final String? indexError = index == null || index < 0 || index > last
        ? l10n.cardsEditBadIndex(last)
        : null;
    final String? valueError = chunkHexError(
      _value.text,
      widget.state.chunkSize,
      chunkUnit(widget.state.tagType.family, l10n),
      l10n,
    );
    setState(() {
      _indexError = indexError;
      _valueError = valueError;
    });
    if (indexError != null || valueError != null) return;
    ref
        .read(cardEditorProvider(widget.id).notifier)
        .replaceChunk(index!, parseHex(_value.text)!);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CardEditState state = widget.state;
    final bool loading = ref.watch(
      cardEditorProvider(widget.id)
          .select((AsyncValue<CardEditState?> v) => v.value?.busy ?? false),
    );
    final bool editable = state.chunkSize > 0;
    // A row is one chunk; an unknown format still needs a width to draw with.
    final int rowSize = editable ? state.chunkSize : 16;
    final int rows = (state.bytes.length + rowSize - 1) ~/ rowSize;
    final int labelWidth = math.max(2, '${rows - 1}'.length);

    final Widget editor = !editable
        ? SpectraGroup(
            title: l10n.cardsEditTitle,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.cardsEditNotEditable,
                  style: cardBodyStyle(context, secondary: true),
                ),
              ),
            ],
          )
        : KeyedSubtree(
            key: _editorKey,
            child: SpectraGroup(
              title: l10n.cardsEditTitle,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          final SpectraTextField index = SpectraTextField(
                            key: const Key('cardEditIndex'),
                            label: _chunkLabel(l10n),
                            controller: _index,
                            errorText: _indexError,
                            enabled: !loading,
                            keyboardType: TextInputType.number,
                          );
                          final SpectraTextField value = SpectraTextField(
                            key: const Key('cardEditValue'),
                            label: l10n.cardsEditValue,
                            controller: _value,
                            errorText: _valueError,
                            enabled: !loading,
                          );
                          final CardEditor notifier = ref.read(
                            cardEditorProvider(widget.id).notifier,
                          );
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              if (constraints.maxWidth >=
                                  _fieldsSideBySideWidth)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    SizedBox(width: 96, child: index),
                                    const SizedBox(width: 12),
                                    Expanded(child: value),
                                  ],
                                )
                              else ...<Widget>[
                                index,
                                const SizedBox(height: 12),
                                value,
                              ],
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: <Widget>[
                                  SpectraButton(
                                    label: l10n.cardsEditApply,
                                    variant: SpectraButtonVariant.secondary,
                                    onPressed: loading
                                        ? null
                                        : () => _apply(l10n),
                                  ),
                                ],
                              ),
                              if (state.dirty) ...<Widget>[
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: <Widget>[
                                    SpectraButton(
                                      label: l10n.cardsEditSave,
                                      onPressed: loading ? null : notifier.save,
                                    ),
                                    SpectraButton(
                                      label: l10n.cardsEditDiscard,
                                      variant: SpectraButtonVariant.danger,
                                      onPressed: loading
                                          ? null
                                          : notifier.discard,
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          );
                        },
                  ),
                ),
              ],
            ),
          );
    // The editor comes first, so a long dump does not push it out of reach.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        editor,
        _dataGroup(l10n, state, rowSize, labelWidth, rows),
      ],
    );
  }

  /// The dump's rows under a "Data" group. Tapping a row fills the editor
  /// above; a single-row dump (an EM410x id) has nothing to pick.
  Widget _dataGroup(
    AppLocalizations l10n,
    CardEditState state,
    int rowSize,
    int labelWidth,
    int rows,
  ) {
    return SpectraGroup(
      title: l10n.cardsFieldData,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SpectraHexViewer(
                bytes: state.bytes,
                bytesPerRow: rowSize,
                showAscii: constraints.maxWidth >= _asciiMinWidth,
                highlights: widget.highlights,
                rowLabel: (int row) => '$row'.padLeft(labelWidth, '0'),
                selectedRow: _selectedRow,
                onRowTap: state.chunkSize > 0 && rows > 1 ? _selectRow : null,
              );
            },
          ),
        ),
      ],
    );
  }
}
