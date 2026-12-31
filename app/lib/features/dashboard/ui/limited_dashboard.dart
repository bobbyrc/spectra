import 'package:chameleon/chameleon.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/errors/error_catalog.dart';
import '../../../core/errors/warning_callout.dart';
import '../../../core/routing/routes.dart';
import '../../../l10n/app_localizations.dart';

/// Spec 7.2: a `limited` session can do exactly one thing, so this screen
/// offers exactly one action.
class LimitedDashboard extends StatelessWidget {
  const LimitedDashboard({
    required this.state,
    required this.title,
    required this.subtitle,
    required this.onDisconnect,
    super.key,
  });

  final SessionLimited state;
  final String title;
  final String subtitle;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SpectraPage(
      title: title,
      subtitle: subtitle,
      children: <Widget>[
        WarningCallout(
          title: ErrorCatalog(l10n)
              .describe(UnsupportedFirmware(state.reason, 'limited'))
              .message,
        ),
        const SizedBox(height: SpectraSpacing.lg),
        Wrap(
          spacing: SpectraSpacing.sm,
          runSpacing: SpectraSpacing.sm,
          children: <Widget>[
            SpectraButton(
              label: l10n.commonUpdateFirmware,
              onPressed: () => GoRouter.of(context).go(AppRoutes.update),
            ),
            SpectraButton(
              label: l10n.dashboardDisconnect,
              variant: SpectraButtonVariant.secondary,
              onPressed: onDisconnect,
            ),
          ],
        ),
      ],
    );
  }
}
