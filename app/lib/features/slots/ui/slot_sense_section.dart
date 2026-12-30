import 'dart:async';

import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/format/tag_labels.dart';
import '../../../l10n/app_localizations.dart';
import '../state/slot_editor_controller.dart';
import '../state/slot_nickname.dart';
import '../state/slot_view.dart';
import 'tag_type_sheet.dart';

/// One side of a slot as a group: its tag type, its enable switch, its name
/// and the destructive clear. Every change goes through `slotEditorProvider`.
///
/// A `ConsumerStatefulWidget` because the name field keeps its own editing
/// state (a `TextEditingController` disposed with the widget).
class SlotSenseSection extends ConsumerStatefulWidget {
  const SlotSenseSection({
    required this.view,
    required this.sense,
    required this.busy,
    super.key,
  });

  final SlotView view;
  final Sense sense;

  /// True while a change to this slot is in flight: every control is
  /// disabled so a second tap cannot race the first.
  final bool busy;

  @override
  ConsumerState<SlotSenseSection> createState() => _SlotSenseSectionState();
}

class _SlotSenseSectionState extends ConsumerState<SlotSenseSection> {
  late final TextEditingController _name = TextEditingController(
    text: _deviceNick,
  );

  TagType get _type => widget.sense == Sense.lf
      ? widget.view.slot.lfType
      : widget.view.slot.hfType;

  bool get _enabled => widget.sense == Sense.lf
      ? widget.view.slot.lfEnabled
      : widget.view.slot.hfEnabled;

  String get _deviceNick => widget.sense == Sense.lf
      ? widget.view.slot.lfNick
      : widget.view.slot.hfNick;

  @override
  void didUpdateWidget(SlotSenseSection old) {
    super.didUpdateWidget(old);
    // The device's own nickname changed (a save landed, or a refresh): pick
    // it up, unless the user is part-way through typing a different one.
    final String previous = old.sense == Sense.lf
        ? old.view.slot.lfNick
        : old.view.slot.hfNick;
    if (previous != _deviceNick && _name.text == previous) {
      _name.text = _deviceNick;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SlotEditor editor = ref.read(
      slotEditorProvider(widget.view.index).notifier,
    );
    final SlotNicknameError? nameError = validateSlotNickname(_name.text);
    final bool canSave =
        !widget.busy && nameError == null && _name.text != _deviceNick;

    final Widget field = SpectraTextField(
      label: l10n.slotNameLabel,
      controller: _name,
      enabled: !widget.busy,
      errorText: switch (nameError) {
        SlotNicknameError.tooLong => l10n.slotNicknameTooLong,
        null => null,
      },
      onChanged: (_) => setState(() {}),
    );
    final Widget save = SpectraButton(
      label: l10n.slotSaveName,
      variant: SpectraButtonVariant.secondary,
      onPressed: canSave
          ? () => unawaited(editor.rename(widget.sense, _name.text))
          : null,
    );

    return SpectraGroup(
      title: senseLabel(widget.sense, l10n),
      children: <Widget>[
        SpectraListTile(
          title: l10n.slotTagType,
          value: tagTypeLabel(_type, l10n),
          trailing: const SpectraIcon(SpectraGlyph.chevronRight),
          onTap: widget.busy ? null : () => unawaited(_changeType()),
        ),
        SpectraListTile(
          title: l10n.slotEnabled,
          trailing: Switch(
            value: _enabled,
            onChanged: widget.busy
                ? null
                : (bool next) =>
                      unawaited(editor.setEnabled(widget.sense, next)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(SpectraSpacing.lg),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              // Under 340 px for the whole group, the button drops below
              // the field rather than squeezing it.
              final bool stacked = c.maxWidth < 340 - 2 * SpectraSpacing.lg;
              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    field,
                    const SizedBox(height: SpectraSpacing.sm),
                    save,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(child: field),
                  const SizedBox(width: SpectraSpacing.sm),
                  save,
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            SpectraSpacing.lg,
            0,
            SpectraSpacing.lg,
            SpectraSpacing.lg,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SpectraButton(
              label: l10n.slotClear,
              variant: SpectraButtonVariant.danger,
              onPressed: widget.busy || _type == TagType.undefined
                  ? null
                  : () => unawaited(_clear()),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _changeType() async {
    final TagType? chosen = await showTagTypeSheet(
      context,
      sense: widget.sense,
      current: _type,
    );
    if (chosen == null || !mounted) return;
    await ref
        .read(slotEditorProvider(widget.view.index).notifier)
        .setTagType(chosen);
  }

  Future<void> _clear() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await SpectraDialog.show<bool>(
      context: context,
      title: l10n.slotClearTitle,
      content: Text(l10n.slotClearBody(senseLabel(widget.sense, l10n))),
      actions: (BuildContext context) => <Widget>[
        SpectraButton(
          label: l10n.commonCancel,
          variant: SpectraButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        SpectraButton(
          label: l10n.slotClear,
          variant: SpectraButtonVariant.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;
    await ref
        .read(slotEditorProvider(widget.view.index).notifier)
        .clearSense(widget.sense);
  }
}
