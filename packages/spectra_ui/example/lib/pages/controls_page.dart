import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

/// Segmented control, search field, icon buttons and every glyph.
Widget buildControlsPage(BuildContext context) {
  return ListView(
    padding: const EdgeInsets.all(SpectraSpacing.xl),
    children: <Widget>[
      const SpectraSectionHeader(title: 'Segmented control'),
      SpectraSegmentedControl<String>(
        segments: const <(String, String)>[
          ('all', 'All'),
          ('favourites', 'Favourites'),
          ('archived', 'Archived'),
        ],
        selected: 'all',
        onChanged: (_) {},
      ),
      const SizedBox(height: SpectraSpacing.xl),
      const SpectraSectionHeader(title: 'Search'),
      SpectraSearchField(label: 'Search cards', onChanged: (_) {}),
      const SizedBox(height: SpectraSpacing.xl),
      const SpectraSectionHeader(title: 'Icon buttons'),
      Row(
        children: <Widget>[
          SpectraIconButton(
            glyph: SpectraGlyph.edit,
            label: 'Edit',
            onPressed: () {},
          ),
          const SizedBox(width: SpectraSpacing.md),
          SpectraIconButton(
            glyph: SpectraGlyph.trash,
            label: 'Delete',
            onPressed: () {},
          ),
          const SizedBox(width: SpectraSpacing.md),
          const SpectraIconButton(
            glyph: SpectraGlyph.close,
            label: 'Close',
            onPressed: null,
          ),
        ],
      ),
      const SizedBox(height: SpectraSpacing.xl),
      const SpectraSectionHeader(title: 'Glyphs'),
      Wrap(
        spacing: SpectraSpacing.md,
        runSpacing: SpectraSpacing.md,
        children: <Widget>[
          for (final SpectraGlyph glyph in SpectraGlyph.values)
            SizedBox(
              width: 96,
              child: Column(
                children: <Widget>[
                  SpectraIcon(glyph, size: 24),
                  const SizedBox(height: SpectraSpacing.xs),
                  Text(glyph.name, textAlign: TextAlign.center),
                ],
              ),
            ),
        ],
      ),
    ],
  );
}
