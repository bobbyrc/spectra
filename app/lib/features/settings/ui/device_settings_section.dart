import 'dart:async';

import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/errors/problem_view.dart';
import '../../../core/errors/warning_callout.dart';
import '../../../core/session/session_streams.dart';
import '../../../l10n/app_localizations.dart';
import '../state/device_settings_controller.dart';
import '../state/settings_labels.dart';
import 'option_sheet.dart';

/// Spec 7.7 step 7: LEDs, buttons, sleep and pairing.
///
/// The values come from `settingsProvider` — the session's write-through
/// cache (spec 4.3) — not from this widget's own state, so a change made
/// with the device's buttons shows up here too.
class DeviceSettingsSection extends ConsumerWidget {
  const DeviceSettingsSection({super.key});

  /// The firmware accepts 5..60 seconds (1039/1040); these are the values
  /// worth offering.
  static const List<int> sleepOptions = <int>[5, 8, 15, 30, 60];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DeviceSettings? settings = ref.watch(settingsProvider).value;
    final DeviceSettingsEditState edit = ref.watch(
      deviceSettingsControllerProvider,
    );
    final DeviceSettingsController controller = ref.read(
      deviceSettingsControllerProvider.notifier,
    );

    if (settings == null) {
      return SpectraGroup(
        title: l10n.settingsDeviceTitle,
        children: <Widget>[SpectraListTile(title: l10n.settingsNoDevice)],
      );
    }
    final bool busy = edit.busy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (edit.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: SpectraSpacing.xl),
            child: ProblemView(
              error: edit.error!,
              variant: SpectraButtonVariant.secondary,
              onAction: controller.clearError,
            ),
          ),
        SpectraGroup(
          title: l10n.settingsDeviceTitle,
          children: <Widget>[
            SpectraListTile(
              title: l10n.settingsAnimation,
              value: animationLabel(settings.animation, l10n),
              trailing: const SpectraIcon(SpectraGlyph.chevronRight),
              onTap: busy
                  ? null
                  : () => unawaited(
                      _pickAnimation(context, controller, settings, l10n),
                    ),
            ),
            for (final (
                  String label,
                  ButtonFunction current,
                  DeviceButton button,
                  bool long,
                )
                row
                in <(String, ButtonFunction, DeviceButton, bool)>[
                  (
                    l10n.settingsButtonA,
                    settings.buttonA,
                    DeviceButton.a,
                    false,
                  ),
                  (
                    l10n.settingsButtonB,
                    settings.buttonB,
                    DeviceButton.b,
                    false,
                  ),
                  (
                    l10n.settingsLongButtonA,
                    settings.longButtonA,
                    DeviceButton.a,
                    true,
                  ),
                  (
                    l10n.settingsLongButtonB,
                    settings.longButtonB,
                    DeviceButton.b,
                    true,
                  ),
                ])
              SpectraListTile(
                title: row.$1,
                value: buttonFunctionLabel(row.$2, l10n),
                trailing: const SpectraIcon(SpectraGlyph.chevronRight),
                onTap: busy
                    ? null
                    : () => unawaited(
                        _pickButton(context, controller, row, l10n),
                      ),
              ),
            if (settings.sleepTimeoutSeconds case final int seconds)
              SpectraListTile(
                title: l10n.settingsSleep,
                value: l10n.settingsSleepSeconds(seconds),
                trailing: const SpectraIcon(SpectraGlyph.chevronRight),
                onTap: busy
                    ? null
                    : () => unawaited(
                        _pickSleep(context, controller, seconds, l10n),
                      ),
              ),
          ],
        ),
        SpectraGroup(
          title: l10n.settingsGroupBluetooth,
          children: <Widget>[
            SpectraListTile(
              title: l10n.settingsBlePairing,
              subtitle: l10n.settingsBlePairingWarning,
              trailing: Switch(
                value: settings.blePairingEnabled,
                onChanged: busy
                    ? null
                    : (bool v) => unawaited(controller.setBlePairingEnabled(v)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(SpectraSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _PairingKeyField(
                    initialValue: settings.blePairingKey,
                    enabled: !busy,
                  ),
                  const SizedBox(height: SpectraSpacing.md),
                  Wrap(
                    children: <Widget>[
                      SpectraButton(
                        label: l10n.settingsDeleteBonds,
                        variant: SpectraButtonVariant.secondary,
                        onPressed: busy
                            ? null
                            : () => unawaited(
                                _deleteBonds(context, ref, controller, l10n),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (edit.dirty)
          Padding(
            padding: const EdgeInsets.only(bottom: SpectraSpacing.lg),
            child: WarningCallout(title: l10n.settingsUnsaved),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: SpectraSpacing.xl),
          child: Wrap(
            spacing: SpectraSpacing.sm,
            runSpacing: SpectraSpacing.sm,
            children: <Widget>[
              SpectraButton(
                label: l10n.settingsSave,
                busy: busy,
                onPressed: busy
                    ? null
                    : () => unawaited(_save(context, ref, controller, l10n)),
              ),
              SpectraButton(
                label: l10n.settingsResetDevice,
                variant: SpectraButtonVariant.secondary,
                onPressed: busy
                    ? null
                    : () => unawaited(_reset(context, controller, l10n)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> _pickAnimation(
  BuildContext context,
  DeviceSettingsController controller,
  DeviceSettings settings,
  AppLocalizations l10n,
) async {
  final AnimationMode? mode = await showOptionSheet<AnimationMode>(
    context: context,
    title: l10n.settingsAnimation,
    options: AnimationMode.values,
    labelOf: (AnimationMode m) => animationLabel(m, l10n),
    selected: settings.animation,
  );
  if (mode == null) return;
  await controller.setAnimation(mode);
}

Future<void> _pickButton(
  BuildContext context,
  DeviceSettingsController controller,
  (String, ButtonFunction, DeviceButton, bool) row,
  AppLocalizations l10n,
) async {
  final ButtonFunction? fn = await showOptionSheet<ButtonFunction>(
    context: context,
    title: row.$1,
    options: ButtonFunction.values,
    labelOf: (ButtonFunction f) => buttonFunctionLabel(f, l10n),
    selected: row.$2,
  );
  if (fn == null) return;
  await controller.setButton(row.$3, fn, long: row.$4);
}

Future<void> _pickSleep(
  BuildContext context,
  DeviceSettingsController controller,
  int current,
  AppLocalizations l10n,
) async {
  final int? seconds = await showOptionSheet<int>(
    context: context,
    title: l10n.settingsSleep,
    options: DeviceSettingsSection.sleepOptions,
    labelOf: l10n.settingsSleepSeconds,
    selected: current,
  );
  if (seconds == null) return;
  await controller.setSleepTimeout(seconds);
}

Future<void> _save(
  BuildContext context,
  WidgetRef ref,
  DeviceSettingsController controller,
  AppLocalizations l10n,
) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  await controller.saveToDevice();
  if (!context.mounted) return;
  if (ref.read(deviceSettingsControllerProvider).error != null) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        l10n.settingsSaved,
        style: SpectraTypography.body.copyWith(
          color: SpectraTheme.of(context).colors.textPrimary,
        ),
      ),
    ),
  );
}

Future<void> _deleteBonds(
  BuildContext context,
  WidgetRef ref,
  DeviceSettingsController controller,
  AppLocalizations l10n,
) async {
  final bool? confirmed = await SpectraDialog.show<bool>(
    context: context,
    title: l10n.settingsDeleteBondsTitle,
    content: Text(
      l10n.settingsDeleteBondsBody,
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
              label: l10n.settingsDeleteBonds,
              variant: SpectraButtonVariant.danger,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    ],
  );
  if (confirmed != true) return;
  if (!context.mounted) return;
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  await controller.deleteBonds();
  if (!context.mounted) return;
  if (ref.read(deviceSettingsControllerProvider).error != null) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        l10n.settingsBondsDeleted,
        style: SpectraTypography.body.copyWith(
          color: SpectraTheme.of(context).colors.textPrimary,
        ),
      ),
    ),
  );
}

Future<void> _reset(
  BuildContext context,
  DeviceSettingsController controller,
  AppLocalizations l10n,
) async {
  final bool? confirmed = await SpectraDialog.show<bool>(
    context: context,
    title: l10n.settingsResetTitle,
    content: Text(
      l10n.settingsResetBody,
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
              label: l10n.settingsResetDevice,
              variant: SpectraButtonVariant.danger,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    ],
  );
  if (confirmed != true) return;
  await controller.resetToFactory();
}

class _PairingKeyField extends ConsumerStatefulWidget {
  const _PairingKeyField({required this.initialValue, required this.enabled});

  final String initialValue;
  final bool enabled;

  @override
  ConsumerState<_PairingKeyField> createState() => _PairingKeyFieldState();
}

class _PairingKeyFieldState extends ConsumerState<_PairingKeyField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initialValue,
  );
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChange);
  bool _invalid = false;

  @override
  void didUpdateWidget(_PairingKeyField old) {
    super.didUpdateWidget(old);
    // The device's own key changed (a reset landed, or a refresh): pick it
    // up, unless the user is part-way through typing a different one — the
    // `SlotSenseSection` nickname precedent.
    if (old.initialValue != widget.initialValue &&
        _text.text == old.initialValue) {
      _text.text = widget.initialValue;
      setState(() => _invalid = false);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focus.hasFocus) unawaited(_commit());
  }

  /// Live validation feedback only — no write. The write happens on submit
  /// or focus loss ([_commit]), not per keystroke: writing on every valid
  /// keystroke made `DeviceSettingsController._run`'s drop-not-queue rule
  /// bite on a fast typist, dropping a second valid key typed before the
  /// first write reached the device.
  void _onChanged(String value) =>
      setState(() => _invalid = !isValidPairingKey(value));

  /// Writes the field's current value through, replacing whatever the
  /// device already holds.
  ///
  /// `DeviceSettingsController.setBlePairingKey` itself coalesces a second
  /// call made while one is already sending — see its doc — so this needs
  /// no queue of its own.
  Future<void> _commit([String? value]) async {
    final String v = value ?? _text.text;
    if (!isValidPairingKey(v)) return;
    await ref
        .read(deviceSettingsControllerProvider.notifier)
        .setBlePairingKey(v);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SpectraTextField(
      label: l10n.settingsBlePairingKey,
      controller: _text,
      focusNode: _focus,
      enabled: widget.enabled,
      errorText: _invalid ? l10n.settingsBlePairingKeyInvalid : null,
      onChanged: _onChanged,
      onSubmitted: (String v) => unawaited(_commit(v)),
    );
  }
}
