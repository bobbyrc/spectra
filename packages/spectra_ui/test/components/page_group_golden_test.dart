import 'package:alchemist/alchemist.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

Widget _page(Brightness brightness) {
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
  goldenTest(
    'a page with a titled group renders in both schemes',
    fileName: 'page_and_group',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: <Widget>[
        spectraScenario(
          name: 'light',
          width: 420,
          height: 440,
          child: _page(Brightness.light),
        ),
        spectraScenario(
          name: 'dark',
          brightness: Brightness.dark,
          width: 420,
          height: 440,
          child: _page(Brightness.dark),
        ),
      ],
    ),
  );
}
