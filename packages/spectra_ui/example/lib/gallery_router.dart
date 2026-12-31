import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import 'gallery_entry.dart';

/// One route per component, all inside the adaptive shell. The app starts on
/// the first entry, and `/` redirects there too, so the shell always has a
/// selected destination however it is entered (a deep link, or the web
/// address bar).
GoRouter buildGalleryRouter() {
  return GoRouter(
    initialLocation: galleryEntries.first.path,
    redirect: (BuildContext context, GoRouterState state) =>
        state.uri.path == '/' ? galleryEntries.first.path : null,
    routes: <RouteBase>[
      ShellRoute(
        builder: (BuildContext context, GoRouterState state, Widget child) {
          final int index = galleryEntries.indexWhere(
            (GalleryEntry e) => e.path == state.uri.path,
          );
          return SpectraAppShell(
            brand: 'Spectra UI', // l10n-exempt: gallery only, not shipped
            destinations: <SpectraDestination>[
              for (final GalleryEntry e in galleryEntries)
                SpectraDestination(label: e.title, icon: SpectraGlyph.document),
            ],
            selectedIndex: index < 0 ? 0 : index,
            onDestinationSelected: (int i) =>
                GoRouter.of(context).go(galleryEntries[i].path),
            child: child,
          );
        },
        routes: <RouteBase>[
          for (final GalleryEntry entry in galleryEntries)
            GoRoute(
              path: entry.path,
              builder: (BuildContext context, GoRouterState state) =>
                  entry.builder(context),
            ),
        ],
      ),
    ],
  );
}
