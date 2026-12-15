# MR-ENTRY — Row 44 Sm+Ta+Ti (EE 4738 producer)

Branch: ee4738-row44-smtati (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 44 — F-GAME-86 sand-shaping cue — Sm, Ta, Ti (census EE 3080, PACKET-3).

Mechanism (builds/demo369/game3.js):
- ROW44SMTATI pure block (carrier region, after ROW75SOTOSMTATI-END):
  - `row44SandScentClass`: scentClassForBlock("SANDSTONE") = S-EARTH, hex from SCENT_CLASSES.
  - `row44SandSettleFrame`: shapeRecipe("block") ANGULAR cube, verb SHRINK, twelve 500 ms stages (ROW44_SETTLE_MS 6000, a named design value), twelfths = 12 − stage.
- ROW44-RUNTIME block (after ROW10-RUNTIME-END):
  - `row44SandCueFire` opens the settle.
  - `row44StepSandCue` draws the sand44 mark in #bottombar beside #comms: S-EARTH fill and border via scentUiAccent, scale = the SHRINK measure, removed at settle.
  - Hook: sandCue44.
- Wiring:
  - `row44SandCueFire(Date.now())` in sandMeltCue, on the line after its toast (only when the cue fires);
  - `row44StepSandCue(now)` in animate(), after row69StepForm.
- Unchanged (PIN-R44-G): the shipped cue (cap gate, counter, playBeat, 4000 ms toast) and both trigger sites. The sandMeltCue call count is unchanged; page3.html and world.js are untouched.

Files:
- builds/demo369/{game3.js, test3.mjs, row44smtati-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row44smtati-pins.mjs (root), this file, DIAGNOSIS-ROW-44-SMTATI-ee4738.md

Tests:
- Pristine 4716/0. Ported 4723/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4723/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 44. Expected: Sm/Ta/Ti present. Note that To is census-thin and outside this unit.
