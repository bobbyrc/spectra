# Wallet Redesign Implementation Plan

> **For agentic workers:** the controller dispatches one task per worker (superpowers:subagent-driven-development, with parallel waves). Workers do only their own task and never spawn agents. Steps use checkbox (`- [ ]`) syntax.

**Goal:** Rebuild every screen of the app to the approved "A. Wallet" mockup.

**Architecture:** `spectra_ui` gets new tokens and a small set of components (card face, lights, page, group, field list, segmented control, icons, shell). App screens are then recomposed from those components in parallel. One new piece of state remembers slot colours in the existing preferences table.

**Tech Stack:** Flutter 3.47.2, material_ui 1.1.1, Riverpod 3 codegen, go_router, Drift, google_fonts with bundled fonts, alchemist.

**Spec:** `docs/superpowers/specs/2026-12-30-wallet-redesign-design.md` and the mockup HTML beside it.

## Global Constraints

- Every shell command starts with `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer PATH="$(mise where flutter)/bin:$PATH"`.
- No new packages. `spectra_ui` never imports a device package. Features never import `package:flutter/material.dart` (use `package:material_ui/material_ui.dart`) nor another feature's internals (only its barrel, `features/x/x.dart`).
- `cards` may import `slots`; `slots` never imports `cards`.
- User-facing strings come from `AppLocalizations` / `SpectraUiLocalizations`; no literals in widgets. `// l10n-exempt: reason` only for non-language text.
- Colours, sizes and type come from tokens or from values stated in this plan.
- No Material `Icon(Icons.*)` in `lib/`: use `SpectraIcon(SpectraGlyph.x)`.
- Everything works with the device absent. Tests use `FakeDevice`; use `pumpFrames`, never `pumpAndSettle`, in app tests.
- Every tappable has a semantics label; focus stays visible; status is never colour alone.
- A test may be changed only because the design changed what it looks at. Never delete a behavioural assertion; re-point it at the new widget.
- `dart format .` and `dart analyze --fatal-infos` are clean at the end of each task.
- Golden comparisons fail on this Mac by design; ignore `*_golden_test.dart` pixel failures, fix compile failures.
- Commit messages: imperative subject, short body saying why, ending with `Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>`.

## Review Focus

1. A slot renamed or reloaded by another app: must show grey, not a stale colour (Task 3).
2. Firmware that refuses the ID read, or a disconnect mid-read: hero shows no ID and no error (Task 3).
3. Names of 32 bytes and long type names on the smallest card: one line, ellipsis, no overflow at 320 px width and 1.3 text scale (Task 2).
4. A folder list wider than the window: the segmented control scrolls instead of overflowing (Task 2, 6).
5. Tapping a slot when the device refuses: the page shows the problem and the live marker does not move (Task 5).

---

### Task 1: Tokens, theme and restyled basics (`spectra_ui`)

**Files:** Modify in `packages/spectra_ui`: `lib/src/tokens/{color_scheme,colors,typography}.dart`; create `lib/src/tokens/metrics.dart`; `lib/src/theme/theme_data.dart`; `lib/src/components/{button,text_field,list_tile,card,section_header,tappable,dialog,bottom_sheet,status_chip,disclosure,progress_indicator,step_indicator}.dart`; `lib/spectra_ui.dart`; `assets/google_fonts/` (delete Inter and JetBrains files, Geist is already there; rewrite README.md); the matching tests under `test/`. Also every reference to `textDisabled` in `app/` and the gallery, and the two `icon:` arguments on `SpectraButton` in `app/lib/features/cards/ui/cards_page.dart`.

**Produces:**
- `SpectraColorScheme` with fields exactly as the spec table: `accent, onAccent, background, chrome, surface, surfaceRaised, border, borderStrong, textPrimary, textSecondary, textMuted, success, warning, danger, connected, scrim`. `textDisabled` is renamed to `textMuted`.
- `SpectraTypography.{display,headline,title,body,label,bodySmall,mono}` per the spec; all with `fontFeatures: [FontFeature.tabularFigures()]`; `sansFamily = 'Geist'`, `monoFamily = 'Geist Mono'`; `GoogleFonts.geist` / `GoogleFonts.geistMono`.
- `abstract final class SpectraMetrics { static const double wideBreakpoint = 760; static const double controlRadius = 9; static const double groupRadius = 14; static const double dialogRadius = 16; static double controlHeight(BuildContext c) => MediaQuery.sizeOf(c).width >= wideBreakpoint ? 36 : 44; }`

- [ ] Tests first: update `tokens_test.dart` (exact hex for every role in both schemes; textPrimary, textSecondary and textMuted at least 4.5:1 on background, chrome and surface; onAccent on accent at least 4.5:1; remove the borderStrong 3:1 test and the "same brand accent" test, both contradict the spec) and `typography_test.dart` (sizes `[32,24,18,14,14,13,12]` for display, headline, title, body, label, bodySmall, mono; Geist family; no style heavier than w600). Run, see them fail, implement.
- [ ] `textTheme`: display* from display; headline* from headline; titleLarge/Medium from title, titleSmall from label; bodyLarge/Medium from body; bodySmall from bodySmall in textSecondary; labelLarge from label; labelMedium/Small from bodySmall. No size overrides.
- [ ] Theme: scaffold/canvas background; `textButtonTheme` (textPrimary, label style, radius 9, padding 0/12); `switchTheme` (on: track accent, thumb onAccent; off: track surfaceRaised, thumb textMuted, outline textMuted; no icons); `snackBarTheme` (floating, surfaceRaised, body textPrimary, radius 9, elevation 0, width 420 only when wide is not possible in a theme, so leave width unset); `tooltipTheme` (surfaceRaised, bodySmall textPrimary, radius 6, wait 400 ms); `progressIndicatorTheme` (accent on surfaceRaised); `dialogTheme` surface, radius 16, border side; `splashFactory: NoSplash.splashFactory`; `dividerColor` border.
- [ ] Button: height `SpectraMetrics.controlHeight`, padding 0/14, radius 9, `label` style. primary accent/onAccent, no border; secondary surfaceRaised/textPrimary with `border`; danger surfaceRaised/danger with `border`. Disabled: surfaceRaised fill, textMuted text. Remove `icon`. Busy: 16 px spinner replaces the label but width does not change (keep the label laid out, invisible). The label is one line with ellipsis. Width: hugs its label unless the parent forces a width.
- [ ] Text field: visible `label` above the field in bodySmall textSecondary, 6 gap, then a field at least controlHeight high, radius 9, surface fill, borderStrong outline, focus outline 2 px accent, 12 horizontal padding, body style, hint textMuted; error text under it in bodySmall danger. No floating label. The label names the field for screen readers (`Semantics(label:)`, label text itself excluded). Keep every constructor parameter.
- [ ] List tile: padding 16 horizontal, 10 vertical, min height 48; title body textPrimary; subtitle bodySmall textMuted; new optional `String? value` drawn right-aligned before `trailing` in body textSecondary (flexible, one line, ellipsis); leading/trailing icon theme textSecondary, size 18; gap 12. `SpectraCard`: surface, border, radius 14, padding 16.
- [ ] Section header: title in label textPrimary, no horizontal padding, 10 bottom padding; action in bodySmall textSecondary, min 36 high.
- [ ] Tappable: hover overlay textPrimary at 6%, pressed overlay at 10%, focus ring 2 px textPrimary. Durations stay `SpectraMotion.fast`, and zero when `MediaQuery.disableAnimationsOf(context)`.
- [ ] Dialog: max width 420, radius 16, 24 padding, border. Bottom sheet: `show` uses `showDialog` with a 440 wide `Dialog` (radius 16, border) when `MediaQuery.sizeOf(context).width >= 760`, else the modal bottom sheet with top radius 16. In both cases the content is a `SpectraBottomSheet`, scrolls when taller than the space, and stays above the keyboard. Test both widths.
- [ ] Status chip becomes a quiet status: an 8 px dot in the tint and the label in bodySmall in the tint (battery: no dot, textMuted, or danger when low). No border, fill or icon.
- [ ] Disclosure, progress, step indicator: same behaviour, new tokens; progress bar 4 high.
- [ ] `flutter test` in `packages/spectra_ui` (only golden pixel failures allowed), `flutter test` in `app`, analyze, commit "Give the design system the graphite tokens and Geist".

### Task 2: New components (`spectra_ui`)

**Files:** Create `packages/spectra_ui/lib/src/components/{icon,icon_button,card_face,slot_lights,segmented_control,page,group,field_list,search_field}.dart` with a behaviour test each and one golden file per: card_face, slot_lights, controls (segmented, search, icon button), page and group. Rewrite `app_shell.dart`, `destination.dart`; extend `hex_viewer.dart`. Export all from `lib/spectra_ui.dart`. Replace every `Icon(Icons.…)` in `packages/spectra_ui/lib`. Minimal call-site fixes in `app/lib/core/routing/{app_sections,shell_scaffold}.dart` and the gallery so everything compiles. `slot_tile.dart` stays until Task 8.

**Consumes:** Task 1.

**Produces (exact signatures):**

```dart
enum SpectraGlyph { device, slots, cards, tools, settings, search, close, back,
  chevronRight, chevronDown, chevronUp, check, key, lock, trash, edit, log,
  update, export, document, warning, sort }
class SpectraIcon extends StatelessWidget { const SpectraIcon(this.glyph, {this.size = 18, this.color, super.key}); }
class SpectraIconButton extends StatelessWidget { const SpectraIconButton({required this.glyph, required this.label, required this.onPressed, this.size = 32, this.iconSize = 18, this.color, super.key}); }

enum SpectraCoil { high, low, none }
enum SpectraCardSize { small, medium, large, stack }
class SpectraCardFace extends StatelessWidget {
  const SpectraCardFace({required this.name, this.color, this.coil = SpectraCoil.none,
    this.type, this.id, this.off = false, this.size = SpectraCardSize.small,
    this.selected = false, this.onTap, this.semanticsLabel, super.key});
  const SpectraCardFace.empty({required this.name, this.size = SpectraCardSize.small,
    this.selected = false, this.onTap, this.semanticsLabel, super.key});
  static const Color unknownColor = Color(0xFF8C8C99);
  static const double aspectRatio = 1.586;
  bool get isEmpty;
}
class SpectraSlotLights extends StatelessWidget { const SpectraSlotLights({required this.colors, required this.live, required this.semanticsLabel, super.key}); final List<Color?> colors; final int? live; }
class SpectraSegmentedControl<T> extends StatelessWidget { const SpectraSegmentedControl({required this.segments, required this.selected, required this.onChanged, super.key}); final List<(T, String)> segments; final T selected; final ValueChanged<T> onChanged; }
class SpectraPage extends StatelessWidget { const SpectraPage({required this.title, required this.children, this.subtitle, this.leading, this.actions = const <Widget>[], this.maxContentWidth = 640, super.key}); }
class SpectraGroup extends StatelessWidget { const SpectraGroup({required this.children, this.title, this.action, this.footnote, super.key}); }
final class SpectraField { const SpectraField(this.label, this.value, {this.mono}); final String label; final String? value; final String? mono; }
class SpectraFieldList extends StatelessWidget { const SpectraFieldList({required this.fields, this.labelWidth = 120, super.key}); }
class SpectraSearchField extends StatelessWidget { const SpectraSearchField({required this.label, this.onChanged, this.controller, super.key}); }
final class SpectraDestination { const SpectraDestination({required this.label, required this.icon}); final String label; final SpectraGlyph icon; }
class SpectraAppShell extends StatelessWidget { const SpectraAppShell({required this.brand, required this.destinations, required this.selectedIndex, required this.onDestinationSelected, required this.child, this.footer, super.key}); }
// SpectraHexViewer gains: this.rowLabel, this.selectedRow, this.onRowTap
//   final String Function(int row)? rowLabel; final int? selectedRow; final ValueChanged<int>? onRowTap;
```

- [ ] `SpectraIcon`: a `CustomPainter` on a 24-unit grid scaled to `size`, stroke `1.5 * 24 / 18` grid units, round caps and joins, `IconTheme` colour then textPrimary. Paths for device, slots, cards, tools, settings and search are the mockup's SVG shapes, line 70 of the mockup HTML, translated exactly (`arcToPoint` for `a`). The rest are plain two-to-five-stroke outlines in the same grid (close: two diagonals 6..18; back: chevron left; check: 5,12.5 9.5,17 19,7.5; and so on). Decorative: `ExcludeSemantics`.
- [ ] `SpectraCardFace` sizes (padding, radius, name size, mono size): small 11, 12, 13, 10.5; medium 16, 14, 17, 12; large 18, 16, 20, 13; stack 14 vertical 16 horizontal, 16, 15, 12. Name height 1.25, mono height 1.4. ID line only when `id != null` and size is medium or large, above the type. Text is one line with ellipsis, text scale clamped to 1.3. Coil painter, in a 160 by 126 viewBox scaled by `width / 160`, vertically centred on the card:

```dart
final double s = size.width / 160;
canvas.translate(0, (size.height - 126 * s) / 2);
canvas.scale(s);
if (compact) canvas.translate(0, -4); // small cards: keep clear of the type line
// high: for i in 0..4 RRect.fromLTWBH-style (96+4i, 32+4i, 56-8i, 62-8i) radius 10-i
// low:  for i in 0..6 circle (124, 63) r = 31-4i
// stroke 1.6, ink #0D0E10 at .17; off: textPrimary at .12
```

  Clip to the radius. The highlight is a 1 px white line at 28% inside the top edge following the corners (paint the RRect ring, clipped to the top half). Dashed outline for empty: dash 4, gap 3, following the rounded rectangle via `Path.computeMetrics`. The selected outline is drawn outside the bounds in a non-clipping `Stack` and animates opacity with `SpectraMotion.fast`. Default semantics: name, id, type joined with ", ".
- [ ] `SpectraSlotLights`: 14 by 6 pills, radius 3, gap 6. live: full colour; other non-null: 38% opacity; null: borderStrong. A null live colour shows textMuted.
- [ ] `SpectraSegmentedControl`: surfaceRaised track radius 9, padding 3; segments padding 4 by 12, radius 6, bodySmall textSecondary; selected surface fill, 1 px border, textPrimary. Horizontally scrollable when too wide. Each segment is a button with `selected` semantics.
- [ ] `SpectraPage`: `ListView` with horizontal padding 28 (20 when the pane is under 480), vertical 24, SafeArea; first row leading, title (headline, header semantics, one line), optional subtitle (bodySmall textMuted) under the title, actions with 8 gaps on the right; 20 below; then the children, each limited to `maxContentWidth` and left aligned.
- [ ] `SpectraGroup`: optional title in label with optional `action` at the right, 10 below; a surface card (border, radius 14, clipped) with the children separated by 1 px `border` lines inset 16; optional footnote bodySmall textMuted 8 below; 24 below the whole group.
- [ ] `SpectraFieldList`: label column textMuted, value body textPrimary, mono line under it in mono textSecondary (textPrimary when there is no value), 8 between rows, 12 between columns. A field whose value and mono are both null shows "Empty" from the kit's l10n (`slotTileEmpty`) in textMuted.
- [ ] `SpectraSearchField`: controlHeight, radius 9, surface, borderStrong, search glyph 18 textMuted, hint = label, label as semantics.
- [ ] `SpectraAppShell`: from `SpectraMetrics.wideBreakpoint` of its own width, a 216 px sidebar on `chrome` with a right border, padding 20/12/16: brand (16/600, 10 left, 20 below), rows (36 high, radius 9, glyph 18, gap 10, padding 10, 2 between; selected surfaceRaised, textPrimary, w500; else textSecondary), spacer, footer padded 10. Sidebar scrolls if too short. Below: tab bar on `chrome`, top border, padding 8/6/8 plus safe area, glyph then 11/14 text with 3 gap, selected textPrimary else textMuted, targets at least 48 high. Tab and sidebar items carry `selected` semantics. The child sits in a `Scaffold`. Tests: 759 shows the tab bar, 760 the sidebar.
- [ ] `SpectraHexViewer`: mono 12/20; row label (default the hex offset, `rowLabel` overrides) in textMuted in a fixed column sized to the longest label; bytes; ASCII in textMuted. With `onRowTap`, each row is a tappable with the row label as semantics; `selectedRow` has a surfaceRaised fill, radius 6. Remove the header row. Highlights colour the byte text, not the background.
- [ ] Tests: card face renders at 144 px wide with a 32-character name at text scale 1.3 without exceptions; empty shows no type; `off` ignores `color`; lights count; segmented control in a 200 px box with six segments does not overflow and reports taps; shell breakpoint; hex row tap. Commit "Add the card face, lights and page components".

### Task 3: Slot colours and live IDs (`app`, no UI)

**Files:** Create `app/lib/features/slots/state/slot_cards_provider.dart`, `app/lib/features/slots/state/live_slot_ids_provider.dart`, `app/lib/core/session/device_status.dart`, and tests beside the existing ones. Modify `slot_view.dart`, `slot_views_provider.dart`, `slot_editor_controller.dart`, `slots.dart`, `app/lib/features/cards/state/load_to_slot_controller.dart`, `app/lib/features/cards/ui/{load_to_slot_sheet,card_detail_page}.dart` (pass the colour through), `app/lib/l10n/app_en.arb`, generated files.

**Produces:**

```dart
/// What Spectra loaded into one side of one slot.
final class SlotCardRecord { const SlotCardRecord({required this.type, required this.nick, required this.color}); final TagType type; final String nick; final int color; }
typedef SlotSide = ({int slot, Sense sense});
@Riverpod(keepAlive: true)
class SlotCards extends _$SlotCards {           // provider: slotCardsProvider
  Future<Map<SlotSide, SlotCardRecord>> build(); // for the active device; empty when none
  Future<void> record(int slot, {required TagType type, required String nick, required int? color}); // null color removes
  Future<void> renamed(int slot, Sense sense, String nick);
}
// SlotView gains `final int? color;` and:
//   bool get isEmpty;            // no HF and no LF type
//   bool get hasHf, hasLf;
// buildSlotViews(List<Slot> slots, int? activeIndex, [Map<SlotSide, SlotCardRecord> records = const {}])
@riverpod Future<({String? hf, String? lf})> liveSlotIds(Ref ref); // spaced upper-case hex
String deviceStatusLine(AppLocalizations l10n, {required TransportKind? kind, required BatteryInfo? battery});
String deviceModelName(AppLocalizations l10n, DeviceInfo? info, {required String fallback});
// SlotLoader.load and showLoadToSlotSheet gain `int? color`.
```

- [ ] Storage: one `PreferencesRepository` value per device, key `slotCards:<identity.value or toString>`, JSON object `{"0.hf": {"type": <TagType.name>, "nick": "...", "color": 123}}`. Unreadable JSON or an unknown type is treated as no record, never an error.
- [ ] A record supplies `SlotView.color` only when the slot's current type and nickname for that side equal the record's. HF side first, then LF.
- [ ] `SlotLoader` calls `record` after the read-back check succeeds, with the nickname actually written. `SlotEditor.rename` calls `renamed` after success. `clearSense` and `setTagType` need nothing: the type no longer matches.
- [ ] `liveSlotIds` watches the active session, active slot and slots; reads `emulator.getAntiColl()` when the live slot has an HF type and `emulator.getLfId(type)` when it has an LF type; each read is guarded on its own and yields null on `ChameleonException` or `ArgumentError`.
- [ ] ARB: add `slotsLiveIn` "Live in slot {number}", `slotsNoneLive` "No slot is live", `slotStateLive` "Live", `slotStateOff` "Off", `slotStateHigh` "High", `slotStateLow` "Low", `slotStateBoth` "High and low", `slotChangeCard` "Change card", `slotEdit` "Edit slot", `slotEditNumber` "Edit slot {number}", `slotsOther` "Other slots", `slotsEmptyOnes` "Empty slots", `slotsLights` "Slot {number} of 8 is live", `slotCardSemantics` "Slot {number}, {name}, {state}", `deviceStatusBattery` "{connection}, {percent}% battery", `cardsCountRecent` "{count, plural, one {{count} card, most recent first} other {{count} cards, most recent first}}", `cardsCountName` same with "by name", `cardsSortHint` "Change the order", `cardsFieldType` "Type", `cardsFieldId` "ID", `cardsFieldFolder` "Folder", `cardsFieldSaved` "Saved", `cardsFieldData` "Data", `cardsDataEdit` "Edit", `cardsSavedOn` "{date}" (DateTime placeholder, custom format `d MMM y`), `cardsNoFolder` "None", `cardsSelectPrompt` "Choose a card to see it here.", `settingsGroupBluetooth` "Bluetooth pairing", `toolsUpdateSubtitle` "Install a firmware package". Change values: `cardsAllFolders` "All", `slotActive` "Live", `slotMakeActive` "Make live", `slotInactive` "Not live", `dashboardActiveSlot` "Live slot". Fix tests that quoted the old values.
- [ ] Tests: record then view shows the colour; device nickname changed elsewhere shows null; rename through the editor keeps it; a load with null colour clears it; corrupt JSON yields no colours; two devices do not share records; IDs come back for the fake's slot 1 as "DE AD BE EF" and null when the transport refuses. Commit "Remember which card colour went into each slot".

### Task 4: Shell, routing, connect and device screens (`app`)

**Files:** `app/lib/core/routing/{app_sections,shell_scaffold,sub_page_scaffold,redirect}.dart`, create `core/routing/device_footer.dart`; `core/errors/{problem_view,warning_callout}.dart`; `features/connect/ui/*`, `features/dashboard/ui/*`; `app/test/support/app_harness.dart`; their tests and any test that assumed landing on Device; create `app/lib/features/slots/ui/device_slot_lights.dart` (exported).

**Produces:** `class DeviceSlotLights extends ConsumerWidget { const DeviceSlotLights({super.key}); }`; `SubPageScaffold({required String title, required List<Widget> children, List<Widget> actions = const [], double maxContentWidth = 640})`, a `SpectraPage` whose leading is `BackButton` (icon through `actionIconTheme`, still `Navigator.maybePop`); harness `openDevice(tester)`, and `openSlot(tester, number)` which taps `find.byKey(Key('editSlot-$number'))` (Task 5 supplies it; until then keep the old tap).

- [ ] `SessionReady` on `/connect` now goes to `AppRoutes.slots`; limited still goes to Device.
- [ ] Footer: device model name in label, status line bodySmall textMuted, 10, lights. Nothing when no session.
- [ ] `appSections` builds `SlotsPage(onChangeCard: loadCardIntoSlot)` and `SlotDetailPage(index:, onChangeCard: loadCardIntoSlot)` once Tasks 5 and 6 are merged; the controller wires this.
- [ ] Connect: centred 440 column, 72 top padding when wide (24 narrow): brand 16/600, 32, headline title, subtitle textSecondary, 24, then one `SpectraGroup` of devices (device glyph, name, kinds, chevron; preselected row filled surfaceRaised with `selected` semantics; bootloader row with a Recover button), or in the same group one row with the scanning or nothing-found text. Then "Reconnect to last device" secondary, then the port disclosure.
- [ ] Device: `SpectraPage` titled with the model name, subtitle status line; lights; group with rows Mode, Live slot, Firmware (`value:`); a disclosure group for Build, Chip ID, Bluetooth address (mono values); Disconnect secondary. Limited variant: warning text, Update primary, Disconnect secondary.
- [ ] `ProblemView`: surface card with a warning glyph in danger, message body, instructions bodySmall textSecondary, details disclosure, action button hugging its label.
- [ ] All app tests pass. Commit "Move the app into the wallet shell".

### Task 5: Slots screens (`app`)

**Files:** `app/lib/features/slots/ui/{slots_page,slot_detail_page,slot_sense_section,slot_picker,tag_type_sheet}.dart`, create `ui/slot_card.dart`; `app/test/features/slots/**`, `app/test/flows/slot_edit_flow_test.dart`, `app/integration_test/slot_edit_flow_test.dart`.

**Produces:** `typedef ChangeCard = Future<void> Function(BuildContext context, int slotIndex);` exported from `slots.dart`; `SlotsPage({this.onChangeCard})`, `SlotDetailPage({required index, this.onChangeCard})` (the button is hidden when null); `class SlotCardFace extends ConsumerWidget { const SlotCardFace({required SlotView view, SpectraCardSize size, String? id, bool selected, VoidCallback? onTap, String? namePrefix}) }`.

- [ ] Name on a card: nickname, else the type label. Colour from `view.color`. Off when neither side is enabled. Coil: high if it has HF, else low.
- [ ] Wide layout and narrow layout per the spec, chosen with a `LayoutBuilder` on the pane (620). Wide: hero gap 28, 20 above and 28 below; hero text: live dot row, name headline (4 above, 14 below), `SpectraFieldList` with High frequency and Low frequency (type, then live ID), buttons 18 below; grid of 4, gap 16 across, captions 28 high with 4 above and 12 below: number bodySmall textPrimary, 6, state bodySmall textMuted, spacer, `SpectraIconButton(edit, size 28, iconSize 14, textMuted, key editSlot-<n>)`. Empty and off tiles open the editor on tap; empty tiles have no pencil but keep the key on the tile.
- [ ] Stack: each strip's card is full width at `SpectraCardSize.stack`, overlapping so 60 px shows, last one whole; 1 px black 25% line above each; pencil in ink at the top right of the strip; name prefixed "<n>  ". Empty slots: tiles 44 high, dashed, showing the number, opening the editor.
- [ ] The hero cross-fades (`AnimatedSwitcher`, medium, none when animations are disabled). A failed "make live" shows `ProblemView` under the title, cleared by its action. No live slot: hero is replaced by the `slotsNoneLive` line.
- [ ] Editor: `SubPageScaffold` titled "Slot n"; a reserved 2 px progress line so nothing shifts while saving; wide: card at 304 with Make live / Change card under it on the left, the two frequency groups on the right; narrow: stacked. Group rows: Tag type (value, chevron, opens the type sheet), Enabled (switch), Name field with Save name beside it, Clear (danger) last.
- [ ] Slot picker: two-column grid of small slot cards with captions, unselectable ones at 40% and not tappable. Tag type sheet: rows with a check glyph.
- [ ] Tests: tapping slot 1..8 behaviours (filled on, off, empty), pencil opens the editor without changing the live slot, refused `setActive` keeps the marker and shows the problem, both layouts render at 1040 by 680, 800 by 600, 390 by 844 and 320 by 640 with no exceptions, live IDs shown. Commit "Rebuild the slots screens as a wallet".

### Task 6: Cards screens (`app`)

**Files:** `app/lib/features/cards/ui/*.dart`, create `ui/{saved_card_face,card_panel,card_actions}.dart`; `cards.dart`; `app/test/features/cards/**`, `app/test/flows/{cards,write_emulate}_flow_test.dart`, `app/integration_test/{cards,load_to_slot}_flow_test.dart`.

**Produces:** `Future<void> loadCardIntoSlot(BuildContext context, int slotIndex)` (picker, then load sheet, exported from `cards.dart`, matches `ChangeCard`); `class SavedCardFace extends StatelessWidget { const SavedCardFace({required SavedCard card, SpectraCardSize size, bool selected, VoidCallback? onTap}) }`; `String? savedCardId(SavedCard card)` in `state/card_codec.dart` (the UID or ID field, spaced hex).

- [ ] Page per the spec: header actions Import (secondary) and Read a card (primary); search field and folder control on one row when the pane is 480 or wider, stacked otherwise; the folder control is hidden when no folders exist; `SliverGridDelegateWithMaxCrossAxisExtent(180, spacing 14, ratio 1.586)`; count and sort line 16 below.
- [ ] Panel (288, surface, left border, padding 24/20): medium card, 20, fields Type, ID, Folder, Saved (`labelWidth: 72`), "Data" row with Edit, first 21 bytes in three mono rows of seven, spacer, Load into a slot (primary) and Write to a card, 8 apart, full width. The first card is selected until the user picks one; a deleted selection falls back to the first. The panel scrolls when short.
- [ ] Detail page: wide: left column 304 (large card, fields including the SDK's extra ones, then the action buttons), right column the block view in a group and the block editor under it; narrow: stacked. Rows use `rowLabel` (decimal block or page number, padded to two) and `onRowTap` fills index and value. Trailer rows highlighted in warning. Delete, export, edit details keep their labels.
- [ ] Read page, save sheet (32 px swatches with a 2 px textPrimary ring 3 px outside the chosen one), import, load, write sheets, picker (two-column grid of small faces): same behaviour, new components. The result of a read shows a large card face in grey with its type and ID.
- [ ] Every load passes the card's colour. Tests as today plus: panel selection, sort line toggles, 6 long folder names at 390 px, row tap fills the editor. Commit "Rebuild the cards screens as a wallet".

### Task 7: Tools, settings and dictionaries (`app`)

**Files:** `app/lib/features/tools/ui/*`, `features/settings/ui/*`, `features/dictionaries/ui/*`, and their tests and flow tests.

- [ ] Tools: one group of three rows with key, log, update glyphs, subtitles, chevrons.
- [ ] Settings: groups Device (value rows with chevrons), Bluetooth pairing (switch, key field, forget button), Save (primary) and Reset (secondary) side by side, then App, Developer, About. The current choice shows as `value:`, not a subtitle.
- [ ] Dictionaries list, detail (keys in mono), pickers and sheets, update page (package, target, progress as groups; notices as footnotes or `WarningCallout`), frame log (mono rows, one line each, time textMuted on the right): same behaviour and strings, new components. `TextButton`s in dialogs become `SpectraButton`s: cancel secondary, destructive danger.
- [ ] Commit "Restyle tools, settings and dictionaries".

### Task 8: Window size, gallery and clean-up

- [ ] macOS xib 1040 by 680 and `contentMinSize` 380 by 560 in `MainFlutterWindow.swift`; Windows `Size size(1040, 680)`; Linux default size 1040 by 680.
- [ ] Delete `slot_tile.dart`, its tests and goldens, unused ARB keys in both packages. Gallery pages show the new components.
- [ ] Goldens regenerated on Ubuntu; docs updated (main spec 6 and 7.2, DECISIONS, CHANGELOG, AGENTS.md).

### Task 9: Verification (controller)

- [ ] All suites, codegen check, dep and string lints, release build, six macOS integration tests, screenshots of every screen in both themes and both layouts compared with the mockup, independent defect review, CI.
