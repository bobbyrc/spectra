# Wallet redesign: design

Status: approved by the user on 2026-12-30 ("A is fantastic. Build that exactly").
Mockup: `2026-12-30-wallet-redesign-mockup.html`, direction A. Open it with
`#Ad` (dark) or `#Al` (light). Where this file and the mockup disagree about
something the mockup draws, the mockup wins.

## Intent

Every slot and every saved card looks like a card, in the colour the user gave
it. The rest of the app stays graphite so the cards carry the look. The faint
coil is information: rectangular means high frequency, round means low.

Goals: every screen restyled, light and dark, desktop and phone. The same five
sections and every existing feature stay. Non-goals: new device features, new
dependencies, a schema migration.

## Approaches considered

A Wallet (picked), B Bench (dense tables), C Device twin (the device drawing is
the control). From B we borrow only the per-block data view in the card editor.

## Tokens

| Role | Dark | Light |
|---|---|---|
| background | #141415 | #FAFAFA |
| chrome (sidebar, tab bar) | #0F0F10 | #F1F1F2 |
| surface (cards, panels, inputs) | #19191B | #FFFFFF |
| surfaceRaised (secondary button, active nav, segmented track) | #232325 | #E6E6E8 |
| border | #EDEDED at 8% | #171717 at 9% |
| borderStrong (inputs, empty card outline, empty light) | #EDEDED at 12% | #171717 at 14% |
| textPrimary | #EDEDED | #171717 |
| textSecondary | #A1A1A6 | #525252 |
| textMuted | #85858B | #6D6D72 |
| accent / onAccent | #EDEDED / #141415 | #171717 / #FFFFFF |
| connected and success ("live") | #4CC38A | #12804A |
| warning | #E0A93C | #8A5A00 |
| danger | #FF8A80 | #B3261E |

Type: Geist 400/500/600 and Geist Mono 400, bundled, tabular figures on.
display 32/40 500; headline 24/32 500, -0.24 tracking; title 18/24 500;
body 14/20 400; label 14/20 500; bodySmall 13/20 400; mono 12/18 400.
Weights above 600 are not used.

Radius: controls 9, segmented thumb 6, groups and panels 14, dialogs 16.
Controls are 36 high from 760 logical pixels up and 44 below that (touch).
Icons: one hand-drawn set, 18 px, 1.5 stroke, round caps, in the text colour.
No Material icon font glyphs remain in the interface.

Input outlines are decorative (12 to 14%), so a field is identified by its
visible label or, for search, its icon and placeholder at 4.5:1.

## The card face

Aspect 1.586. Fill: 160° gradient, card colour lerped 8% to white, to card
colour lerped 10% to black. A 1 px white highlight at 28% along the top edge.
Ink #0D0E10. Name top left in 600. Mono lines bottom left at 82% ink: the ID on
large cards only, then the type. Coil at 17% ink: five rounded rectangles for
high frequency, seven circles for low; high wins when a slot has both.
Colours are the seven in `cardColors`; a card without one uses #8C8C99.
Off: surfaceRaised fill, inset borderStrong line, textSecondary text, coil in
textPrimary at 12%. Empty: 1.5 px dashed borderStrong outline and "Empty".
Selected or live in a grid: 2 px textPrimary outline, 3 px outside the card.

## Layout

- Shell: from 760 px a 216 px sidebar on chrome (brand, five 36 px rows, then
  device name, "USB, 82% battery" and eight lights at the bottom). Below 760 a
  tab bar on chrome. No app bar; each page owns its title.
- The app opens on Slots after connecting (the mockup's phone home is Slots). A
  device whose firmware is too old still opens on Device.
- Slots, pane 620 px or wider: title, hero (304 px card, live dot, name,
  frequency rows, "Change card" and "Edit slot"), then four columns.
- Slots, narrower: device name and status, live card, live line with lights,
  "Other slots" as an overlapping stack showing 60 px of each, then empty
  slots as small numbered tiles. Content is at most 420 px wide.
- Cards, pane 800 px or wider: grid plus the 288 px detail panel. Narrower:
  grid only, and a tap opens the detail page.
- Form-like pages (Device, Tools, Settings, dictionaries, update, connect) are
  a title and groups of rows, at most 640 px wide, left aligned. Connect is a
  centred 440 px column.
- Sheets are centred 440 px dialogs from 760 px up and bottom sheets below.
- The desktop window opens at 1040 by 680 on macOS, Windows and Linux.

## Behaviour the mockup leaves open (our calls)

- Tapping a filled slot that is on makes it live. Tapping an empty or off slot
  opens its editor. A small pencil on each filled card's caption (or stack
  strip) opens the editor without making the slot live. On a phone, tapping the
  live card opens its editor.
- "Change card" opens the card picker, then the existing load sheet, for the
  live slot. The slot editor has the same button for its own slot.
- The hero shows real IDs read from the device for the live slot. If the
  firmware cannot answer, the ID line is left out. It is never remembered.
- Slot colour: the device stores none, so the app records type, name and colour
  per device, slot and frequency when it loads a card. A record counts only
  while the device still reports the same type and name; renaming in Spectra
  updates it. Otherwise the slot is grey.
- The caption under the card grid ("9 cards, most recent first") is the sort
  control: tapping it switches between most recent and name.
- "Data" in the Cards panel has an "Edit" action that opens the detail page,
  where the full block view, editing, export, details and delete live. Tapping a
  block row there fills the block editor.
- Danger buttons are quiet: raised fill with danger-coloured text.
- "Live" replaces "Active" everywhere for the slot being emulated.
