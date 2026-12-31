import 'package:material_ui/material_ui.dart';

import '../theme/spectra_theme.dart';
import '../tokens/metrics.dart';
import '../tokens/typography.dart';
import 'destination.dart';
import 'icon.dart';
import 'tappable.dart';

/// The app frame. From [SpectraMetrics.wideBreakpoint] up it is a sidebar
/// with the brand, the destinations and an optional [footer]; below, a tab
/// bar at the bottom. There is no app bar: each page owns its title.
///
/// [child] gets its own `Scaffold`, so snack bars and ink work under it.
class SpectraAppShell extends StatelessWidget {
  const SpectraAppShell({
    required this.brand,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.child,
    this.footer,
    super.key,
  }) : assert(
         selectedIndex >= 0 && selectedIndex < destinations.length,
         'selectedIndex must index into destinations',
       );

  final String brand;
  final List<SpectraDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget child;
  final Widget? footer;

  static const double sidebarWidth = 216;

  @override
  Widget build(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= SpectraMetrics.wideBreakpoint;
        final Widget page = Scaffold(
          backgroundColor: theme.colors.background,
          body: child,
        );
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _sidebar(context),
              Expanded(child: page),
            ],
          );
        }
        return Column(
          children: <Widget>[
            Expanded(child: page),
            _tabBar(context),
          ],
        );
      },
    );
  }

  Widget _sidebar(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    return SizedBox(
      width: sidebarWidth,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.chrome,
          border: Border(right: BorderSide(color: theme.colors.border)),
        ),
        // Scrolls when the window is too short for the rows and footer; the
        // IntrinsicHeight lets the spacer push the footer to the bottom
        // whenever there is room.
        // The colour runs full height; only the content keeps clear of the
        // status bar on a tablet.
        child: SafeArea(
          right: false,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 0, 10, 20),
                            child: Text(
                              brand,
                              style: SpectraTypography.strong.copyWith(
                                fontSize: 16,
                                color: theme.colors.textPrimary,
                              ),
                            ),
                          ),
                          for (int i = 0; i < destinations.length; i++)
                            _sidebarRow(context, i),
                          const Spacer(),
                          if (footer != null)
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: footer,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _sidebarRow(BuildContext context, int index) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final SpectraDestination destination = destinations[index];
    final bool selected = index == selectedIndex;
    final Color color = selected
        ? theme.colors.textPrimary
        : theme.colors.textSecondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Semantics(
        container: true,
        selected: selected,
        child: SpectraTappable(
          key: Key('nav-$index'),
          semanticsLabel: destination.label,
          borderRadius: BorderRadius.circular(SpectraMetrics.controlRadius),
          onTap: () => onDestinationSelected(index),
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: selected ? theme.colors.surfaceRaised : null,
              borderRadius: BorderRadius.circular(SpectraMetrics.controlRadius),
            ),
            child: Row(
              children: <Widget>[
                SpectraIcon(destination.icon, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (selected
                                ? SpectraTypography.label
                                : SpectraTypography.body)
                            .copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabBar(BuildContext context) {
    final SpectraTheme theme = SpectraTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.chrome,
        border: Border(top: BorderSide(color: theme.colors.border)),
      ),
      // Each label gets a fifth of the width, so large system text would cut
      // them off; Material's own NavigationBar caps it at 1.3 the same way.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
            child: Row(
              children: <Widget>[
                for (int i = 0; i < destinations.length; i++)
                  Expanded(child: _tab(context, i)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int index) {
    final SpectraTheme theme = SpectraTheme.of(context);
    final SpectraDestination destination = destinations[index];
    final bool selected = index == selectedIndex;
    final Color color = selected
        ? theme.colors.textPrimary
        : theme.colors.textMuted;
    return Semantics(
      container: true,
      selected: selected,
      child: SpectraTappable(
        key: Key('nav-$index'),
        semanticsLabel: destination.label,
        borderRadius: BorderRadius.circular(SpectraMetrics.controlRadius),
        onTap: () => onDestinationSelected(index),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SpectraIcon(destination.icon, color: color),
              const SizedBox(height: 3),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpectraTypography.bodySmall.copyWith(
                  fontSize: 11,
                  height: 14 / 11,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
