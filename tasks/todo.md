# Spectra brainstorm (architectural path)

- [x] Explore project context (AGENTS.md, docs/research/*)
- [x] Propose 2-3 architecture approaches with recommendation (A: SDK + app, 4 packages, approved)
- [x] Present design section by section, approval after each (8 sections approved)
- [x] Write spec to docs/superpowers/specs/2026-09-02-spectra-design.md, commit
- [x] Spec self-review (renamed CommandTimeout, defined Tools tab contents)
- [x] Adversarial review by a context-free Fable 5.1 agent; spec revised (DFU strategy, session state machine, BLE runtime, cache, lease, l10n, lifecycle, import, testing, cuts)
- [x] User reviews spec (approved 2026-09-02)
- [x] Invoke writing-plans: roadmap + Phase 0 + Phase 1 plans written (2026-09-02)

## Review
(filled in when the brainstorm closes)

## Review
Brainstorm closed 2026-09-02. Spec approved after one adversarial review round.
Handed off to a new session for planning and implementation.

# Wallet redesign (2026-12-30)

Plan: `docs/superpowers/plans/2026-12-30-wallet-redesign.md`. Workers use scratch
clones under `/tmp/spectra-w`; the controller merges and verifies.

- [x] Task 1: tokens, theme, restyled basics
- [x] Task 2: card face, lights, page, shell components
- [x] Task 3: slot colours and live IDs
- [x] Task 4: shell, routing, connect, device
- [x] Task 5: slots screens
- [x] Task 6: cards screens
- [x] Task 7: tools, settings, dictionaries
- [x] Task 8: window size, gallery, clean-up, docs
- [x] Task 9: verification

## Review (wallet redesign)

- Every screen follows the approved mockup, in both themes. Checked with
  screenshots at four window sizes, and at text scale 2 and 3.
- Green at `36e6240`: 620 app tests, 342 SDK, 278 transport, 131 tooling, the
  six macOS integration flows, a release build that launches, and CI on all
  five platforms (run 52867369736).
- Two separate defect reviews found 16 issues; ten are fixed. Left alone:
  button text cut-off in a row (no screen reaches it), right-to-left layout
  (English only), spinners under Reduce Motion, muted text on raised surfaces,
  and two contrast trade-offs that are part of the approved mockup: faint
  control outlines, and small type on the red, violet and blue cards.
- Not tested on a real Chameleon: see `docs/hardware-checklist.md`.
- Test lesson: Drift stores whole seconds, so rows saved together tie on
  recency. Read the order from the screen instead of assuming it.
