import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/routing/routes.dart';
import '../../../l10n/app_localizations.dart';

/// A real list from the start: Task 16 only fills in the pages behind it.
class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SpectraPage(
      title: l10n.navTools,
      children: <Widget>[
        SpectraGroup(
          children: <Widget>[
            SpectraListTile(
              title: l10n.toolsDictionaries,
              subtitle: l10n.toolsDictionariesSubtitle,
              leading: const SpectraIcon(SpectraGlyph.key),
              trailing: const SpectraIcon(SpectraGlyph.chevronRight),
              onTap: () => GoRouter.of(context).go(AppRoutes.dictionaries),
            ),
            SpectraListTile(
              title: l10n.toolsFrameLog,
              subtitle: l10n.toolsFrameLogSubtitle,
              leading: const SpectraIcon(SpectraGlyph.log),
              trailing: const SpectraIcon(SpectraGlyph.chevronRight),
              onTap: () => GoRouter.of(context).go(AppRoutes.frameLog),
            ),
            SpectraListTile(
              title: l10n.toolsUpdate,
              subtitle: l10n.toolsUpdateSubtitle,
              leading: const SpectraIcon(SpectraGlyph.update),
              trailing: const SpectraIcon(SpectraGlyph.chevronRight),
              onTap: () => GoRouter.of(context).go(AppRoutes.update),
            ),
          ],
        ),
      ],
    );
  }
}
