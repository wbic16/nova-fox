# MR-ENTRY — Row 32 Sm+Ta (EE 4729 producer)

Branch: ee4729-row32-smta (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 32 — Slope-probe hardening — Sm + Ta (census EE 3080, PACKET-1: both data-only). Ti is a later unit.

Mechanism (builds/demo369/game3.js):
- ROW32SMTA pure block (carrier region, after ROW75SOTOSMTATI-END, outside Q4/Q5/Q6):
  - `row32SlopeScentClass`: scentSurfaceClass("rift") = S-GLIMMER, agreeing with ba2SlopeRecipe's accent; hex from SCENT_CLASSES; state classes refused.
  - `row32SlopeShapeFrame`: shapeRecipe credit → ANGULAR (agreeing with the recipe's shapeFamily) / shield-hex, twelfths = proven walks (cap 12 = ba2NoteSlope's record cap), verb FILL, or NOTCH while the latest walk is unproven.
- ROW32-RUNTIME block (after ROW10-RUNTIME-END):
  - `row32RenderSlope` sets the #sloperecord border through scentUiAccent (dataset.row32scent) and draws the slope32 hex glyph: fill = the FILL measure in the class accent, notch shown for NOTCH, dataset carrying the frame.
  - `row32SlopeDraw` reads ba2SlopeLog.
  - Hook: `slopeShape32`.
- Wiring: `row32SlopeDraw()` on the line after the shipped `ba2SlopeLook()` in useViewport (the look that stands the panel), and after `ba2RenderSlopeRecord()` in syncViewports.
- Unchanged: the BA-2 renderer region (PIN-R14-4's byte-compare), ba2SlopeRecipe, the look's So/To lines, the hashed slope-walk console code (PIN-BA2-4), page3.html and world.js.

Files:
- builds/demo369/: game3.js, test3.mjs, row32smta-pins.mjs, _built_module3.mjs, index.html, lite.html
- branch root: row32smta-pins.mjs, this file, DIAGNOSIS-ROW-32-SMTA-ee4729.md

Tests:
- Pristine baseline 4716/0. Ported tree 4723/0 ×2 (+ PIN-R32-0..3, G, B, BG).
- Fail-on-baseline vs demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down: these are local baselines only (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4723/0), Jenkins, stamp, deploy, then Rule 18 re-score of Row 32. Expect Sm + Ta present; the row stays NOT until its Ti unit lands.
