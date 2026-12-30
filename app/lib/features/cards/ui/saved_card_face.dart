import 'package:chameleon/chameleon.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/format/tag_labels.dart';
import '../../../data/data.dart';
import '../../../l10n/app_localizations.dart';
import '../state/card_codec.dart';

/// The coil a tag type draws: rectangles for high frequency, circles for low.
SpectraCoil coilFor(TagType type) => switch (type.sense) {
  Sense.hf => SpectraCoil.high,
  Sense.lf => SpectraCoil.low,
  Sense.none => SpectraCoil.none,
};

/// A saved card drawn as a card face in its own colour (spec, "The card face").
class SavedCardFace extends StatelessWidget {
  const SavedCardFace({
    required this.card,
    this.size = SpectraCardSize.small,
    this.selected = false,
    this.onTap,
    super.key,
  });

  final SavedCard card;
  final SpectraCardSize size;
  final bool selected;

  /// Null makes the face inert (the picker greys out cards it cannot offer).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TagType tagType = tagTypeFromName(card.tagType);
    final int? colour = card.color;
    return SpectraCardFace(
      name: card.name,
      color: colour == null ? null : Color(colour),
      coil: coilFor(tagType),
      type: tagTypeLabel(tagType, l10n),
      // Only the larger sizes draw the ID, so only they pay to parse it.
      id: size == SpectraCardSize.small ? null : savedCardId(card),
      size: size,
      selected: selected,
      onTap: onTap,
    );
  }
}
