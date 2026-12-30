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
- [ ] Task 2: card face, lights, page, shell components
- [ ] Task 3: slot colours and live IDs
- [ ] Task 4: shell, routing, connect, device
- [ ] Task 5: slots screens
- [ ] Task 6: cards screens
- [ ] Task 7: tools, settings, dictionaries
- [ ] Task 8: window size, gallery, clean-up, docs
- [ ] Task 9: verification
