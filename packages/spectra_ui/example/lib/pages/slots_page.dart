import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

/// Card faces in every size and state, and the slot lights strip.
Widget buildSlotsPage(BuildContext context) {
  const Color blue = Color(0xFF3B82F6);
  const Color green = Color(0xFF22C55E);
  const Color amber = Color(0xFFF59E0B);
  return ListView(
    padding: const EdgeInsets.all(SpectraSpacing.xl),
    children: <Widget>[
      const SpectraSectionHeader(title: 'Sizes'),
      for (final SpectraCardSize size in SpectraCardSize.values) ...<Widget>[
        SizedBox(
          width: 280,
          child: SpectraCardFace(
            name: 'My blue card',
            color: blue,
            type: 'MIFARE Classic 1K',
            id: '04A1B2C3',
            coil: SpectraCoil.high,
            size: size,
          ),
        ),
        const SizedBox(height: SpectraSpacing.md),
      ],
      const SpectraSectionHeader(title: 'Colours and states'),
      Wrap(
        spacing: SpectraSpacing.md,
        runSpacing: SpectraSpacing.md,
        children: <Widget>[
          SizedBox(
            width: 200,
            child: SpectraCardFace(name: 'Green', color: green),
          ),
          SizedBox(
            width: 200,
            child: SpectraCardFace(
              name: 'Amber',
              color: amber,
              coil: SpectraCoil.low,
            ),
          ),
          const SizedBox(
            width: 200,
            child: SpectraCardFace(name: 'Unknown colour'),
          ),
          SizedBox(
            width: 200,
            child: SpectraCardFace(
              name: 'Switched off',
              color: blue,
              off: true,
            ),
          ),
          SizedBox(
            width: 200,
            child: SpectraCardFace(
              name: 'Selected',
              color: blue,
              selected: true,
            ),
          ),
          const SizedBox(
            width: 200,
            child: SpectraCardFace.empty(name: 'Slot 4'),
          ),
        ],
      ),
      const SizedBox(height: SpectraSpacing.xl),
      const SpectraSectionHeader(title: 'Slot lights'),
      const SpectraSlotLights(
        colors: <Color?>[blue, null, green, amber, null, null, null, null],
        live: 0,
        semanticsLabel: 'Slot 1 is live',
      ),
      const SizedBox(height: SpectraSpacing.md),
      const SpectraSlotLights(
        colors: <Color?>[blue, null, green, null, null, null, null, null],
        live: null,
        semanticsLabel: 'No slot is live',
      ),
    ],
  );
}
