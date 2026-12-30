import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

void main() {
  for (final (String name, Brightness brightness) in <(String, Brightness)>[
    ('controls_light', Brightness.light),
    ('controls_dark', Brightness.dark),
  ]) {
    goldenTest(
      'segmented control, search field and icon button ($name)',
      fileName: name,
      builder: () => GoldenTestGroup(
        columns: 2,
        children: <Widget>[
          spectraScenario(
            name: 'segmented',
            brightness: brightness,
            width: 320,
            height: 80,
            child: SpectraSegmentedControl<String>(
              segments: const <(String, String)>[
                ('a', 'All'),
                ('b', 'Folder one'),
                ('c', 'Archive'),
              ],
              selected: 'b',
              onChanged: (_) {},
            ),
          ),
          spectraScenario(
            name: 'search',
            brightness: brightness,
            width: 320,
            height: 80,
            child: const SpectraSearchField(label: 'Search cards'),
          ),
          spectraScenario(
            name: 'icon button',
            brightness: brightness,
            width: 220,
            height: 80,
            child: SpectraIconButton(
              glyph: SpectraGlyph.close,
              label: 'Close',
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }
}
