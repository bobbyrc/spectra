import 'package:alchemist/alchemist.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

Widget _page() {
  return SpectraPage(
    title: 'Device',
    subtitle: 'Chameleon Ultra',
    actions: const <Widget>[SpectraIcon(SpectraGlyph.settings)],
    children: <Widget>[
      SpectraGroup(
        title: 'Identity',
        children: <Widget>[
          SpectraFieldList(
            fields: const <SpectraField>[
              SpectraField('Firmware', '2.0.0', mono: 'Build 2a41'),
              SpectraField('Battery', null),
            ],
          ),
          const SpectraFieldList(
            fields: <SpectraField>[SpectraField('Name', 'Office')],
          ),
        ],
        footnote: 'Changes apply on the next connection.',
      ),
    ],
  );
}

void main() {
  for (final (String name, Brightness brightness) in <(String, Brightness)>[
    ('light', Brightness.light),
    ('dark', Brightness.dark),
  ]) {
    goldenTest(
      'a page with a titled group renders in $name',
      fileName: 'page_and_group_$name',
      builder: () => GoldenTestGroup(
        columns: 1,
        children: <Widget>[
          spectraScenario(
            name: name,
            brightness: brightness,
            width: 420,
            height: 440,
            child: _page(),
          ),
        ],
      ),
    );
  }
}
