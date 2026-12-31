import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/discovery/discovery_provider.dart';
import '../../../core/errors/problem_view.dart';
import '../../../core/errors/warning_callout.dart';
import '../../../core/flags/feature_flags.dart';
import '../../../core/routing/sub_page_scaffold.dart';
import '../../../core/session/active_device.dart';
import '../../../l10n/app_localizations.dart';
import '../state/firmware_package_source.dart';
import '../state/recover_target.dart';
import '../state/update_controller.dart';
import '../state/update_steps.dart';

/// Firmware update (spec 7.7 step 6, 4.5, 5.6).
///
/// Two entry points: the Tools tab with a device connected, and the connect
/// screen's "Recover" action, which passes the bootloader's transport id in
/// [recoverTransportId] (Task 12 wires that half).
class UpdatePage extends ConsumerWidget {
  const UpdatePage({this.recoverTransportId, super.key});

  /// The bootloader a "Recover" action named, from `?recover=`.
  final String? recoverTransportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final UpdateState state = ref.watch(updateControllerProvider);
    final UpdateController controller = ref.read(
      updateControllerProvider.notifier,
    );
    final FeatureFlags flags = ref.watch(featureFlagsProvider);
    final LoadedFirmwarePackage? package = state.package;
    final String? deviceName = ref.watch(activeSessionProvider)?.device.name;
    // Only resolved while recovering: watching `discoveryProvider` runs a
    // scan, which a normal connected flash has no business starting. A
    // recovery id that is no longer listed is never the connected device
    // either — falling back there would flash a stale `?recover=` link's
    // healthy device instead of failing honestly.
    final DiscoveredDevice? recover = recoverTransportId == null
        ? null
        : recoverTarget(
            ref.watch(discoveryProvider).value?.devices ??
                const <DiscoveredDevice>[],
            recoverTransportId,
          );
    final String? targetName = recoverTransportId != null
        ? recover?.name
        : deviceName;
    final bool busy = state.running || state.loading;

    final SpectraColorScheme colors = SpectraTheme.of(context).colors;

    return SubPageScaffold(
      title: l10n.updateTitle,
      children: <Widget>[
        // Hidden once the run has completed: a finished flash has nothing
        // left to recover, and the instructions (hold button B, the stale
        // transport id) would otherwise linger on a screen that is done.
        if (recoverTransportId != null && !state.completed)
          Padding(
            padding: const EdgeInsets.only(bottom: SpectraSpacing.xl),
            child: WarningCallout(
              // A `?recover=` link (or a "Recover" tap) whose bootloader
              // is no longer listed has no honest id to show — the raw
              // transport id belongs to a target we could not find, so
              // the generic "nothing to update" copy replaces it instead.
              title: recover == null
                  ? l10n.updateRecoverTargetMissing
                  : l10n.updateRecoverTarget(recoverTransportId!),
              body: l10n.updateRecoverInstructions,
            ),
          ),
        SpectraGroup(
          title: l10n.updatePackageSection,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(SpectraSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.updateReleasesHint(firmwareReleasesUrl),
                    style: SpectraTypography.body.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: SpectraSpacing.md),
                  SpectraButton(
                    label: l10n.updateLoadPackage,
                    variant: SpectraButtonVariant.secondary,
                    busy: state.loading,
                    onPressed: busy ? null : controller.pickPackage,
                  ),
                ],
              ),
            ),
            if (package != null)
              Padding(
                padding: const EdgeInsets.all(SpectraSpacing.lg),
                child: SpectraFieldList(
                  labelWidth: 72,
                  fields: <SpectraField>[
                    SpectraField(
                      l10n.updatePackageLabel,
                      l10n.updatePackageSummary(
                        package.fileName,
                        package.imageCount,
                        package.totalBytes,
                      ),
                    ),
                    SpectraField(
                      l10n.updateModelLabel,
                      switch (package.targetModel) {
                        DeviceModel.ultra => l10n.updatePackageForUltra,
                        DeviceModel.lite => l10n.updatePackageForLite,
                        null => l10n.updatePackageForUnknown,
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (state.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: SpectraSpacing.xl),
            child: ProblemView(
              error: state.error!,
              variant: SpectraButtonVariant.secondary,
              onAction: controller.reset,
            ),
          ),
        SpectraGroup(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(SpectraSpacing.lg),
              child: Row(
                children: <Widget>[
                  SpectraIcon(SpectraGlyph.device, color: colors.textSecondary),
                  const SizedBox(width: SpectraSpacing.md),
                  Expanded(
                    child: Text(
                      targetName != null
                          ? l10n.updateTargetConnected(targetName)
                          : l10n.updateNoTarget,
                      style: SpectraTypography.body.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (state.running)
          SpectraGroup(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(SpectraSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SpectraStepIndicator(
                      steps: updateStepLabels(l10n),
                      currentIndex: updateStepIndex(state.phase),
                    ),
                    const SizedBox(height: SpectraSpacing.md),
                    SpectraProgressIndicator(
                      label: l10n.updateProgressLabel,
                      // Null until the transfer reports its first byte count:
                      // the reboot and the two scans have no fraction to show,
                      // and an indeterminate bar says exactly that.
                      value: state.fraction,
                      detail: state.progress == null
                          ? null
                          : l10n.updateProgressDetail(
                              state.progress!.bytesSent,
                              state.progress!.bytesTotal,
                            ),
                      onCancel: controller.cancel,
                    ),
                    const SizedBox(height: SpectraSpacing.md),
                    WarningCallout(title: l10n.updateDoNotDisconnect),
                  ],
                ),
              ),
            ],
          ),
        if (state.completed)
          Padding(
            padding: const EdgeInsets.only(bottom: SpectraSpacing.xl),
            child: Row(
              children: <Widget>[
                SpectraIcon(SpectraGlyph.check, color: colors.success),
                const SizedBox(width: SpectraSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.updateSucceeded,
                    style: SpectraTypography.body.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (!state.running)
          // Wrap, not a bare button: a page child is stretched to the full
          // width, and the install button hugs its label.
          Wrap(
            children: <Widget>[
              SpectraButton(
                label: l10n.updateStart,
                onPressed: package == null || busy || targetName == null
                    ? null
                    : () => controller.start(bootloader: recover),
              ),
            ],
          ),
        if (!flags.dfuOverBleEnabled) ...<Widget>[
          const SizedBox(height: SpectraSpacing.xl),
          Text(
            l10n.updateBleNotice,
            style: SpectraTypography.bodySmall.copyWith(
              color: colors.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}
