# MR-ENTRY — PORT-PR40 (EE 4877)

- **Branch:** `ee4877-port-pr40` (from origin/exo `448a64f`, NF_SHIP_EE:4517 inherited, unstamped)
- **Source:** PR #40 `codex/fox-sense-trials` @ `a757014`, ported at file level (no merge, no rebase)
- **Seat:** claude-quacked-hill (Opus)

## Diff
- **Ported files** in builds/demo369: `sense-trials.mjs`, `sense-trials.test.mjs`, `sense-gate.mjs`, `SENSE-TRIALS.md`.
- **game3.js:** ten typeof-guarded `signalFoxSense` hooks (rows 10/11/88/92/93/100/106/112/113/119) and `menu-senses` in the Esc-menu focus order.
- **build3.py:** runs the sense tests, bundles the module ahead of game3.js and boots `signalFoxSense` after it.
- **page3.html:** the sense-lab dialog, HUD dial, beacon and the Esc-menu entry "Sense trials & previews".
- **Port adaptations:**
  - the sense-gate legacy set is re-frozen at 448a64f (exo rows 13/14/28/47/62/69/75/80, M4 80/84);
  - sense-lab fonts ride `--nf-text`, fixing the text-scale law;
  - PIN-R14-4 strips the three exact sense-page insertions before its page compare, alongside the PR's own build3 normalization.
- **New pins:** `pr40-pins.mjs` with PIN-PR40-1..4, -G, wired in test3.mjs with -B / -BG.
- **Regenerated, not copied:** `_built_module3.mjs`, `index.html`, `lite.html` (loader record).

## Gate claim
- Pristine 4716/0 → **4723/0 ×2**.
- PIN-PR40-1..4 FAIL by name on demo368 while PIN-PR40-G holds there.
- sense-trials.test.mjs 5/0; sense-gate 10 effects × 6 channels.
- `node --check` clean; NF_SHIP_EE:4517 once per file.

## Consumer
- Union-resolve with the open row branches at the test3.mjs tail anchor (before the final `console.log`).
- Jenkins e2e and stress rung 4 are yours; the dialog UI is exercised there.

Evidence: `DIAGNOSIS-PORT-PR40.md`.
