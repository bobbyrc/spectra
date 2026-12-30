import 'dart:typed_data';

import 'package:chameleon/chameleon.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;

import '../../../data/data.dart';
import '../../../l10n/app_localizations.dart';
import '../../slots/slots.dart' show showSlotPicker;
import '../state/card_codec.dart';
import 'card_picker.dart';
import 'card_text.dart';
import 'load_to_slot_sheet.dart';
import 'write_card_sheet.dart';

/// Spec 7.7 step 5: which slot, then load the card into it. Shared by the
/// cards panel and the detail page so both run the same flow.
///
/// Choosing a slot changes nothing on the device; the load sheet does the
/// write. Dismissing either step is the normal way out, so nothing is shown.
Future<void> loadCardToSlot(
  BuildContext context, {
  required TagType type,
  required Uint8List bytes,
  required String name,
  int? color,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final int? slotIndex = await showSlotPicker(context);
  if (slotIndex == null || !context.mounted) return;
  final bool? loaded = await showLoadToSlotSheet(
    context,
    slotIndex: slotIndex,
    type: type,
    bytes: bytes,
    name: name,
    color: color,
  );
  if (loaded != true || !context.mounted) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        l10n.cardsLoadedToSlot(slotIndex + 1),
        style: cardBodyStyle(context),
      ),
    ),
  );
}

/// Spec 7.7 step 5: put the card back onto a physical blank. The sheet owns
/// every outcome, so nothing is reported here.
Future<void> writeCard(
  BuildContext context, {
  required TagType type,
  required Uint8List bytes,
  required String name,
}) => showWriteToCardSheet(context, type: type, bytes: bytes, name: name);

/// The Slots feature's "Change card" (`ChangeCard`): pick a saved card, then
/// load it into [slotIndex], a wire index 0..7. Resolves with nothing, as the
/// slot screen only needs to know the flow finished.
Future<void> loadCardIntoSlot(BuildContext context, int slotIndex) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final SavedCard? card = await showCardPicker(context);
  if (card == null || !context.mounted) return;
  final bool? loaded = await showLoadToSlotSheet(
    context,
    slotIndex: slotIndex,
    type: tagTypeFromName(card.tagType),
    bytes: card.bytes,
    name: card.name,
    color: card.color,
  );
  if (loaded != true || !context.mounted) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        l10n.cardsLoadedToSlot(slotIndex + 1),
        style: cardBodyStyle(context),
      ),
    ),
  );
}
