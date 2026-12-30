import 'package:material_ui/material_ui.dart';
import 'package:spectra_ui/spectra_ui.dart';

/// Groups with titles, actions and footnotes, list rows, and field lists.
Widget buildGroupsPage(BuildContext context) {
  return ListView(
    padding: const EdgeInsets.all(SpectraSpacing.xl),
    children: <Widget>[
      SpectraGroup(
        title: 'Device',
        action: SpectraIconButton(
          glyph: SpectraGlyph.edit,
          label: 'Edit device',
          onPressed: () {},
        ),
        footnote: 'Changes apply on the next connect.',
        children: <Widget>[
          SpectraListTile(title: 'Firmware', value: '2.0.1'),
          SpectraListTile(
            title: 'Nickname',
            subtitle: 'Shown on the device list',
            leading: const SpectraIcon(SpectraGlyph.edit),
            trailing: const SpectraIcon(SpectraGlyph.chevronRight),
            value: 'Bench unit',
            onTap: () {},
          ),
        ],
      ),
      const SizedBox(height: SpectraSpacing.xl),
      SpectraGroup(
        title: 'Card',
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(SpectraSpacing.lg),
            child: const SpectraFieldList(
              fields: <SpectraField>[
                SpectraField('UID', '04 A1 B2 C3', mono: '04A1B2C3'),
                SpectraField('Type', 'MIFARE Classic 1K'),
                SpectraField('Key B', null, mono: 'FFFFFFFFFFFF'),
                SpectraField('Notes', null),
              ],
            ),
          ),
        ],
      ),
    ],
  );
}
