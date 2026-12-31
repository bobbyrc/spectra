import 'dart:async' show unawaited;

import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/errors/problem_view.dart';
import '../../../core/errors/warning_callout.dart';
import '../../../core/format/tag_labels.dart';
import '../../../core/routing/sub_page_scaffold.dart';
import '../../../data/data.dart';
import '../../../l10n/app_localizations.dart';
import '../../dictionaries/dictionaries.dart';
import '../../slots/slots.dart' show showSlotPicker;
import '../state/card_codec.dart';
import '../state/read_controller.dart';
import '../state/read_state.dart';
import '../state/write_target.dart';
import 'card_face_frame.dart';
import 'card_text.dart';
import 'load_to_slot_sheet.dart';
import 'save_card_sheet.dart';
import 'saved_card_face.dart';

/// Spec 7.7 step 3. Layout only: every decision is in [CardReader].
class ReadPage extends ConsumerWidget {
  const ReadPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ReadState state = ref.watch(cardReaderProvider);
    final CardReader reader = ref.read(cardReaderProvider.notifier);

    return SubPageScaffold(
      title: l10n.cardsReadTitle,
      maxContentWidth: 640,
      children: <Widget>[
        if (state.error != null) ...<Widget>[
          ProblemView(
            error: state.error!,
            onAction: reader.reset,
            variant: SpectraButtonVariant.secondary,
          ),
          const SizedBox(height: 16),
        ],
        SpectraGroup(
          children: <Widget>[
            SpectraListTile(
              title: l10n.cardsReadKeys(
                dictionaryDisplayName(
                  ref.watch(selectedDictionaryProvider).value ??
                      builtInDictionary(),
                  l10n,
                ),
              ),
              leading: const SpectraIcon(SpectraGlyph.key),
              // The 6 px keeps the 44 px button clear of the row's border on a
              // phone.
              trailing: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: SpectraButton(
                  label: l10n.cardsReadKeysChange,
                  variant: SpectraButtonVariant.secondary,
                  onPressed: state.busy
                      ? null
                      : () => unawaited(_chooseKeys(context, ref)),
                ),
              ),
            ),
          ],
        ),
        if (state.busy)
          SpectraProgressIndicator(
            label: state.progress == null
                ? l10n.cardsReadScanning
                : l10n.cardsReadDumping,
            value: state.progress,
            onCancel: reader.cancel,
          )
        else if (state.result != null)
          _Result(result: state.result!, onReadAgain: reader.reset)
        else
          _Idle(onHf: reader.readHf, onLf: reader.readLf),
      ],
    );
  }

  Future<void> _chooseKeys(BuildContext context, WidgetRef ref) async {
    final KeyDictionary? chosen = await showDictionaryPicker(context);
    if (chosen == null) return;
    await ref.read(selectedDictionaryIdProvider.notifier).select(chosen.id);
  }
}

class _Idle extends StatelessWidget {
  const _Idle({required this.onHf, required this.onLf});

  final VoidCallback onHf;
  final VoidCallback onLf;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.cardsReadHint,
          style: SpectraTypography.body.copyWith(
            color: SpectraTheme.of(context).colors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            SpectraButton(label: l10n.cardsReadHf, onPressed: onHf),
            SpectraButton(
              label: l10n.cardsReadLf,
              variant: SpectraButtonVariant.secondary,
              onPressed: onLf,
            ),
          ],
        ),
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.result, required this.onReadAgain});

  final CardReadResult result;
  final VoidCallback onReadAgain;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    final String typeLabel = tagTypeLabel(result.tagType, l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Not saved yet, so no colour: the face is grey and names the type.
        CardFaceFrame(
          child: SpectraCardFace(
            name: typeLabel,
            id: spacedIdFrom(result.fields),
            coil: coilFor(result.tagType),
            size: SpectraCardSize.large,
          ),
        ),
        const SizedBox(height: 20),
        SpectraFieldList(
          labelWidth: 88,
          fields: <SpectraField>[
            for (final DumpField field in result.fields)
              // The raw SDK type name is replaced by the product name, in body text.
              if (field.label == 'Type')
                SpectraField(field.label, typeLabel)
              else
                SpectraField(
                  field.label,
                  null,
                  mono: field.label == 'UID' || field.label == 'ID'
                      ? spaceHex(field.value)
                      : field.value,
                ),
          ],
        ),
        if (result.keysFound != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            l10n.cardsReadKeysFound(result.keysFound!),
            style: SpectraTypography.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
        if (result.isPartial) ...<Widget>[
          const SizedBox(height: 12),
          WarningCallout(
            title: l10n.cardsReadPartial(
              result.readChunks!,
              result.totalChunks!,
            ),
          ),
        ],
        if (!result.canSave) ...<Widget>[
          const SizedBox(height: 12),
          WarningCallout(title: l10n.cardsReadIdentityOnly),
        ],
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            SpectraButton(
              label: l10n.cardsSaveToLibrary,
              onPressed: result.canSave
                  ? () async {
                      final bool? saved = await showSaveCardSheet(
                        context,
                        type: result.tagType,
                        bytes: result.bytes,
                        // R33: what the reader could not get, in the same
                        // unit `readChunks`/`totalChunks` count (blocks for a
                        // MIFARE Classic — ruling 23).
                        unreadChunks: result.isPartial
                            ? result.totalChunks! - result.readChunks!
                            : null,
                      );
                      if (saved != true || !context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n.cardsSaved,
                            style: cardBodyStyle(context),
                          ),
                        ),
                      );
                    }
                  : null,
            ),
            if (slotLoadMethodFor(result.tagType) !=
                    SlotLoadMethod.unsupported &&
                result.bytes.isNotEmpty)
              SpectraButton(
                label: l10n.cardsEmulateThis,
                variant: SpectraButtonVariant.secondary,
                onPressed: () => _emulate(context, l10n),
              ),
            SpectraButton(
              label: l10n.cardsReadAgain,
              variant: SpectraButtonVariant.secondary,
              onPressed: onReadAgain,
            ),
          ],
        ),
      ],
    );
  }

  /// Spec 7.7 step 5, quick emulate: the card that was just read goes into a
  /// slot without being saved first. It has no name of its own yet, so the
  /// slot is named after its tag type — a name the user can change in the
  /// slot editor, and one that is never empty.
  Future<void> _emulate(BuildContext context, AppLocalizations l10n) async {
    final int? slotIndex = await showSlotPicker(context);
    if (slotIndex == null || !context.mounted) return;
    await showLoadToSlotSheet(
      context,
      slotIndex: slotIndex,
      type: result.tagType,
      bytes: result.bytes,
      name: tagTypeLabel(result.tagType, l10n),
    );
  }
}
