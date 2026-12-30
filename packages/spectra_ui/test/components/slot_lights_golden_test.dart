import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

import '../support/golden_harness.dart';

void main() {
  for (final (String name, Brightness brightness) in <(String, Brightness)>[
    ('slot_lights_light', Brightness.light),
    ('slot_lights_dark', Brightness.dark),
  ]) {
    goldenTest(
      'slot lights show live, dimmed and empty slots ($name)',
      fileName: name,
      builder: () => GoldenTestGroup(
        columns: 2,
        children: <Widget>[
          spectraScenario(
            name: 'live slot 3',
            brightness: brightness,
            width: 220,
            height: 80,
            child: const SpectraSlotLights(
              colors: <Color?>[
                Color(0xFFE5484D),
                Color(0xFFF76B15),
                null,
                Color(0xFF30A46C),
                null,
                Color(0xFF0090FF),
                Color(0xFF8E4EC6),
                null,
              ],
              live: 3,
              semanticsLabel: 'Slot 4 is live',
            ),
          ),
          spectraScenario(
            name: 'live slot empty',
            brightness: brightness,
            width: 220,
            height: 80,
            child: const SpectraSlotLights(
              colors: <Color?>[Color(0xFFE5484D), null, Color(0xFF0090FF)],
              live: 1,
              semanticsLabel: 'Slot 2 is live',
            ),
          ),
        ],
      ),
    );
  }
}
