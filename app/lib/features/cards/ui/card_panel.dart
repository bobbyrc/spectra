import 'dart:typed_data';

import 'package:chameleon/chameleon.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/format/hex.dart';
import '../../../core/format/tag_labels.dart';
import '../../../core/routing/routes.dart';
import '../../../data/data.dart';
import '../../../l10n/app_localizations.dart';
import '../state/card_codec.dart';
import 'card_actions.dart';
import 'saved_card_face.dart';

/// Bytes shown under "Data" in the panel: the first three rows of seven.
const int _panelDataBytes = 21;
const int _panelDataRow = 7;

/// The wide cards layout's side panel for one card: the card, its fields,
/// the start of its data and the two actions. The page sizes it to 288 px.
class CardPanel extends StatelessWidget {
  const CardPanel({required this.card, super.key});

  final SavedCard card;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    final TagType type = tagTypeFromName(card.tagType);
    final String? id = savedCardId(card);
    final String? folder = card.folder;
    final Uint8List head = card.bytes.length > _panelDataBytes
        ? card.bytes.sublist(0, _panelDataBytes)
        : card.bytes;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(left: BorderSide(color: colors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            // Scrolls only when the window is too short for the panel; when
            // it fits, the buttons sit at the bottom.
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SavedCardFace(card: card, size: SpectraCardSize.medium),
                      const SizedBox(height: 20),
                      SpectraFieldList(
                        labelWidth: 72,
                        fields: <SpectraField>[
                          SpectraField(
                            l10n.cardsFieldType,
                            tagTypeLabel(type, l10n),
                          ),
                          if (id != null)
                            SpectraField(l10n.cardsFieldId, null, mono: id),
                          SpectraField(
                            l10n.cardsFieldFolder,
                            folder ?? l10n.cardsNoFolder,
                          ),
                          SpectraField(
                            l10n.cardsFieldSaved,
                            DateFormat('d MMM y').format(card.updatedAt),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              l10n.cardsFieldData,
                              style: SpectraTypography.body.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ),
                          SpectraTappable(
                            onTap: () =>
                                GoRouter.of(context)
                                    .go(AppRoutes.card(card.id)),
                            semanticsLabel: l10n.cardsDataEdit,
                            child: Text(
                              l10n.cardsDataEdit,
                              style: SpectraTypography.label.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (
                        int start = 0;
                        start < head.length;
                        start += _panelDataRow
                      )
                        Text(
                          toHex(
                            head.sublist(
                              start,
                              start + _panelDataRow > head.length
                                  ? head.length
                                  : start + _panelDataRow,
                            ),
                            separator: ' ',
                          ),
                          style: SpectraTypography.mono.copyWith(
                            color: colors.textSecondary,
                            height: 20 / 12,
                          ),
                        ),
                      const Spacer(),
                      const SizedBox(height: 20),
                      SpectraButton(
                        label: l10n.cardsLoadToSlot,
                        onPressed: () => loadCardToSlot(
                          context,
                          type: type,
                          bytes: card.bytes,
                          name: card.name,
                          color: card.color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SpectraButton(
                        label: l10n.cardsWriteToCard,
                        variant: SpectraButtonVariant.secondary,
                        onPressed: () => writeCard(
                          context,
                          type: type,
                          bytes: card.bytes,
                          name: card.name,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
