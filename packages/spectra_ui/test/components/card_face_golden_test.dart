import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

const Color _red = Color(0xFFE5484D);
const Color _blue = Color(0xFF0090FF);

void main() {
  for (final (String name, Brightness brightness) in <(String, Brightness)>[
    ('card_face_light', Brightness.light),
    ('card_face_dark', Brightness.dark),
  ]) {
    goldenTest(
      'card faces render every size and state ($name)',
      fileName: name,
      builder: () => GoldenTestGroup(
        columns: 4,
        children: <Widget>[
          for (final SpectraCardSize size
              in SpectraCardSize.values) ...<Widget>[
            spectraScenario(
              name: '${size.name} high',
              brightness: brightness,
              width: 200,
              height: 140,
              child: SizedBox(
                width: 180,
                child: SpectraCardFace(
                  name: 'Chameleon',
                  color: _red,
                  type: 'MIFARE Classic 1K',
                  id: 'A1B2C3D4',
                  coil: SpectraCoil.high,
                  size: size,
                ),
              ),
            ),
            spectraScenario(
              name: '${size.name} low selected',
              brightness: brightness,
              width: 200,
              height: 140,
              child: SizedBox(
                width: 180,
                child: SpectraCardFace(
                  name: 'Bike',
                  color: _blue,
                  type: 'EM410x',
                  coil: SpectraCoil.low,
                  selected: true,
                  size: size,
                ),
              ),
            ),
            spectraScenario(
              name: '${size.name} off',
              brightness: brightness,
              width: 200,
              height: 140,
              child: SizedBox(
                width: 180,
                child: SpectraCardFace(
                  name: 'Off card',
                  color: _red,
                  type: 'NTAG215',
                  coil: SpectraCoil.high,
                  off: true,
                  size: size,
                ),
              ),
            ),
            spectraScenario(
              name: '${size.name} empty',
              brightness: brightness,
              width: 200,
              height: 140,
              child: SizedBox(
                width: 180,
                child: SpectraCardFace.empty(name: 'Slot 4', size: size),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
