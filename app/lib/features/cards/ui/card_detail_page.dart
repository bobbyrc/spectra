import 'dart:async';

import 'package:chameleon/chameleon.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/errors/problem_view.dart';
import '../../../core/errors/warning_callout.dart';
import '../../../core/format/tag_labels.dart';
import '../../../core/routing/routes.dart';
import '../../../core/routing/sub_page_scaffold.dart';
import '../../../data/data.dart';
import '../../../l10n/app_localizations.dart';
import '../state/card_codec.dart';
import '../state/card_editor_controller.dart';
import '../state/card_import.dart';
import 'card_actions.dart';
import 'card_face_frame.dart';
import 'card_hex_editor.dart';
import 'card_text.dart';
import 'save_card_sheet.dart';
import 'saved_card_face.dart';

/// The sector trailers of a MIFARE Classic, so the keys and access bits are
/// visible at a glance in the hex viewer. Empty for every other family:
/// Ultralight and EM410x have no trailer.
///
/// Spec 8.5's one-public-type rule is knowingly relaxed for this file
/// (Phase 6 ruling 17): this function and [CardDetailPage] are one
/// cohesive concern — the detail screen and the highlight it draws over its
/// own hex viewer — and splitting them would add a file without adding
/// clarity.
List<SpectraHexHighlight> trailerHighlights(
  TagType type,
  Color color, {
  String? label,
}) {
  if (type.family != TagFamily.mifareClassic) {
    return const <SpectraHexHighlight>[];
  }
  final int blockSize = chunkSizeFor(type);
  return <SpectraHexHighlight>[
    for (int sector = 0; sector < MifareGeometry.sectorCount(type); sector++)
      SpectraHexHighlight(
        start: MifareGeometry.trailerOf(sector) * blockSize,
        length: blockSize,
        color: color,
        label: label,
      ),
  ];
}

/// Spec 7.7 step 4: one saved card, its fields and its dump. Layout only —
/// every decision is in [CardEditor].
///
/// Task 7 landed the read-only half: fields, the hex viewer with the sector
/// trailers marked, validation problems, and delete. Task 8 adds editing
/// ([CardHexEditor], wired to [CardEditor.replaceChunk]/`save`/`discard`)
/// and an unsaved-changes [PopScope] guard on the way out; Task 10 adds
/// import/export actions here.
///
/// Phase 6 ruling 18: [PopScope]'s `canPop` only intercepts the back
/// gesture/button on this route. Leaving through the nav rail calls
/// `GoRouter.go` directly, which is not a pop, so switching tabs with
/// unsaved edits bypasses the guard entirely and the edits are silently
/// abandoned. The brief accepts this gap for v1 — closing it needs a
/// router-wide "confirm navigation" hook that does not exist yet.
class CardDetailPage extends ConsumerWidget {
  const CardDetailPage({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<CardEditState?> async = ref.watch(cardEditorProvider(id));
    final CardEditor editor = ref.read(cardEditorProvider(id).notifier);

    // `save`/`discard`/`deleteCard` keep `state` an `AsyncData` throughout
    // (see `CardEditState.busy`), so the page keeps showing the card and
    // only disables its controls, rather than blanking to a spinner and
    // resetting the title.
    final CardEditState? value = async.hasValue ? async.value : null;
    final Widget body = switch (async) {
      _ when value != null => _Detail(
        id: id,
        state: value,
        loading: value.busy,
        onDelete: () => _confirmDelete(context, ref, editor),
        onEditDetails: () => _editDetails(context, ref, editor),
        onLoadToSlot: () => loadCardToSlot(
          context,
          type: value.tagType,
          bytes: value.bytes,
          name: value.card.name,
          color: value.card.color,
        ),
        onWriteToCard: () => writeCard(
          context,
          type: value.tagType,
          bytes: value.bytes,
          name: value.card.name,
        ),
        // The retry runs the operation that failed, not always `save`
        // (R-2): retrying a failed discard by saving would write the very
        // bytes the user was throwing away.
        onRetry: () => unawaited(switch (value.failedOp) {
          CardEditOp.discard => editor.discard(),
          CardEditOp.delete => _deleteAndLeave(context, ref, editor),
          CardEditOp.refresh => editor.refreshDetails(),
          CardEditOp.save || null => editor.save(),
        }),
      ),
      AsyncError<CardEditState?>(:final Object error) => ProblemView(
        error: error,
        variant: SpectraButtonVariant.secondary,
        onAction: () => unawaited(editor.discard()),
      ),
      // A deleted card's page is already leaving (its route is no longer
      // current), and its exit animation still builds this branch: an empty
      // box there, not the notice, so "not found" never flashes after a
      // delete.
      _ when async.hasValue =>
        (ModalRoute.of(context)?.isCurrent ?? true)
            ? SpectraCard(
                child: Text(
                  l10n.cardsDetailNotFound,
                  style: cardBodyStyle(context, secondary: true),
                ),
              )
            : const SizedBox.shrink(),
      _ => const Center(child: CircularProgressIndicator()),
    };

    final bool dirty = async.value?.dirty ?? false;
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop || !dirty) return;
        final bool? leave = await SpectraDialog.show<bool>(
          context: context,
          title: l10n.cardsEditUnsavedTitle,
          content: Text(
            l10n.cardsEditUnsavedBody,
            style: cardBodyStyle(context),
          ),
          actions: (BuildContext context) => <Widget>[
            SpectraButton(
              label: l10n.commonCancel,
              variant: SpectraButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            SpectraButton(
              label: l10n.cardsEditDiscard,
              variant: SpectraButtonVariant.danger,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
        if (leave == true && context.mounted) {
          GoRouter.of(context).go(AppRoutes.cards);
        }
      },
      child: SubPageScaffold(
        title: async.value?.card.name ?? l10n.cardsTitle,
        maxContentWidth: double.infinity,
        children: <Widget>[body],
      ),
    );
  }

  /// Opens the save sheet's form on the stored row (R34).
  ///
  /// The row is re-read first, and the sheet merges the new name, folder
  /// and colour onto exactly that row: the sheet never sees bytes older
  /// than the library's, so a details edit can never revert a hex edit
  /// that was saved a moment earlier. It is re-read again afterwards, so
  /// the title, the tile and a later "Save changes" carry the new details
  /// — a refresh, not a reload, because a reload would throw away unsaved
  /// hex edits.
  Future<void> _editDetails(
    BuildContext context,
    WidgetRef ref,
    CardEditor editor,
  ) async {
    await editor.refreshDetails();
    if (!context.mounted) return;
    final CardEditState? current = ref.read(cardEditorProvider(id)).value;
    // A failed re-read already shows its own ProblemView; editing details
    // on top of a row nobody could read would write back guesswork.
    if (current == null || current.error != null) return;
    final bool? saved = await showEditCardDetailsSheet(
      context,
      card: current.card,
    );
    if (saved != true) return;
    await editor.refreshDetails();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    CardEditor editor,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await SpectraDialog.show<bool>(
      context: context,
      title: l10n.cardsDetailDeleteTitle,
      content: Text(l10n.cardsDetailDeleteBody, style: cardBodyStyle(context)),
      actions: (BuildContext context) => <Widget>[
        SpectraButton(
          label: l10n.commonCancel,
          variant: SpectraButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        SpectraButton(
          label: l10n.cardsDetailDelete,
          variant: SpectraButtonVariant.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    if (confirmed != true || !context.mounted) return;
    await _deleteAndLeave(context, ref, editor);
  }

  /// Deletes the card, then leaves for the library only if it is gone. A
  /// failed delete keeps this page, so its ProblemView can offer Try again;
  /// that action runs this same helper, so a retry that works leaves too.
  ///
  /// Leaving after the await cannot flash "not found": `deleteCard` and the
  /// `go` run in one continuation, before the next frame is drawn.
  Future<void> _deleteAndLeave(
    BuildContext context,
    WidgetRef ref,
    CardEditor editor,
  ) async {
    final GoRouter router = GoRouter.of(context);
    await editor.deleteCard();
    if (!context.mounted) return;
    final AsyncValue<CardEditState?> after = ref.read(cardEditorProvider(id));
    if (after.hasValue && after.value == null) router.go(AppRoutes.cards);
  }
}

/// The detail body. Wide, the card, its fields and actions sit in a 304 px
/// column and the dump with its editor fills the rest; narrow, everything
/// stacks in one column.
class _Detail extends StatelessWidget {
  const _Detail({
    required this.id,
    required this.state,
    required this.loading,
    required this.onDelete,
    required this.onEditDetails,
    required this.onLoadToSlot,
    required this.onWriteToCard,
    required this.onRetry,
  });

  final String id;
  final CardEditState state;

  /// True while `save`/`discard`/`deleteCard` is in flight: the fields keep
  /// showing (see the doc comment above [CardDetailPage.build]), only the
  /// controls disable.
  final bool loading;
  final VoidCallback onDelete;

  /// Opens the name/folder/colour sheet (R34).
  final VoidCallback onEditDetails;

  /// Spec 7.7 step 5: opens the slot picker, then [showLoadToSlotSheet].
  final VoidCallback onLoadToSlot;

  /// Spec 7.7 step 5: opens [showWriteToCardSheet].
  final VoidCallback onWriteToCard;

  /// [ProblemView]'s action when [CardEditState.error] is set (Phase 6
  /// ruling 29 item 1, R-2): re-runs [CardEditState.failedOp] — the edits
  /// are still on screen and "Try again" means try *that* operation again.
  final VoidCallback onRetry;

  /// The wide layout starts here, measured on the body.
  static const double _wideBreakpoint = 760;

  /// Width of the left column in the wide layout.
  static const double _summaryWidth = 304;

  /// Copies what is on screen — the working copy, unsaved edits included —
  /// not the stored row. The alternative (export the row, and disable the
  /// button while dirty) makes the user save before they can copy; this way
  /// the export always matches the hex above it, which is the thing they
  /// are looking at when they press it.
  Future<void> _export(BuildContext context, SavedCard card) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String text = exportCardsJson(<SavedCard>[card]);
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.cardsExported, style: cardBodyStyle(context)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    // Ruling 29 item 2: the working copy, not the stored row — an edit that
    // has not been saved yet must show its own problems, not the last
    // saved dump's.
    final List<String> problems = validateSavedCard(state.workingCard);
    final String? folder = state.card.folder;

    final Widget summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        CardFaceFrame(
          child: SavedCardFace(card: state.card, size: SpectraCardSize.large),
        ),
        const SizedBox(height: 20),
        SpectraFieldList(
          labelWidth: 88,
          fields: <SpectraField>[
            SpectraField(
              l10n.cardsFieldType,
              tagTypeLabel(state.tagType, l10n),
            ),
            // The working copy, like the problems below: an unsaved edit to
            // block 0 changes the UID this describes.
            for (final DumpField field in describeSavedCard(state.workingCard))
              SpectraField(
                field.label,
                null,
                mono: field.value.isEmpty
                    ? null
                    : (field.label == 'UID' || field.label == 'ID')
                    ? spaceHex(field.value)
                    : field.value,
              ),
            SpectraField(l10n.cardsFieldFolder, folder ?? l10n.cardsNoFolder),
            SpectraField(
              l10n.cardsFieldSaved,
              l10n.cardsSavedOn(state.card.updatedAt.toLocal()),
            ),
            SpectraField(
              l10n.cardsFieldData,
              l10n.cardsDetailBytes(state.bytes.length),
            ),
          ],
        ),
        if (problems.isNotEmpty) ...<Widget>[
          const SizedBox(height: 20),
          WarningCallout(title: l10n.cardsDetailProblems(problems.join(', '))),
        ],
        const SizedBox(height: 20),
        SpectraButton(
          label: l10n.cardsLoadToSlot,
          onPressed: loading ? null : onLoadToSlot,
        ),
        const SizedBox(height: 8),
        SpectraButton(
          label: l10n.cardsWriteToCard,
          variant: SpectraButtonVariant.secondary,
          onPressed: loading ? null : onWriteToCard,
        ),
        const SizedBox(height: 8),
        SpectraButton(
          label: l10n.cardsDetailEdit,
          variant: SpectraButtonVariant.secondary,
          onPressed: loading ? null : onEditDetails,
        ),
        const SizedBox(height: 8),
        // Spec 7.3's export: the clipboard, not a file dialog — see
        // `card_import_sheet.dart`'s doc comment for why a native save
        // dialog is a deliberate v1 gap that Phase 9 revisits.
        SpectraButton(
          label: l10n.cardsExport,
          variant: SpectraButtonVariant.secondary,
          onPressed: loading ? null : () => _export(context, state.workingCard),
        ),
        const SizedBox(height: 8),
        SpectraButton(
          label: l10n.cardsDetailDelete,
          variant: SpectraButtonVariant.danger,
          onPressed: loading ? null : onDelete,
        ),
      ],
    );

    final Widget block = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (state.error != null) ...<Widget>[
          ProblemView(
            error: state.error!,
            variant: SpectraButtonVariant.secondary,
            onAction: onRetry,
          ),
          const SizedBox(height: 20),
        ],
        // The dump view and the editor below it. Edits go through
        // CardEditor, one chunk at a time.
        CardHexEditor(
          id: id,
          state: state,
          highlights: trailerHighlights(
            state.tagType,
            colors.warning,
            label: l10n.cardsTrailerLabel,
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < _wideBreakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[summary, const SizedBox(height: 20), block],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(width: _summaryWidth, child: summary),
            const SizedBox(width: 28),
            Expanded(child: block),
          ],
        );
      },
    );
  }
}
