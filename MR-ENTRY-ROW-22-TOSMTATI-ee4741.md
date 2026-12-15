# MR-ENTRY — Row 22 To+Sm+Ta+Ti (EE 4741 producer)

Branch: ee4741-row22-tosmtati (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 22 — F-GAME-50 Hall name — To, Sm, Ta, Ti (census EE 3080, PACKET-2).

Mechanism (builds/demo369/game3.js):
- ROW22TOSMTATI pure block (carrier region, after ROW75SOTOSMTATI-END):
  - the Hall is BRICK: `row22HallScentClass` = S-STONE, `row22HallTouchResolve` = M3 / A8 step / 0.5;
  - `row22HallNameFrame`: shapeRecipe("block") ANGULAR cube, FILL, twelve 500 ms stages, held one, done at 6500 ms;
  - `row22NameEdge`: once per naming window.
- ROW22-RUNTIME block (after ROW10-RUNTIME-END):
  - `row22HallNamed` → `row22HallTouch` (sfx.impactSound, counted r22HallNamings).
  - `row22StepHallName` draws the hall22 mark beside #comms (S-STONE via scentUiAccent, FILL height), removed when done.
  - Hooks: hallName22 / hallTouch22.
- Wiring:
  - `row22HallNamed(performance.now())` after the BEAT-barrow entry toast, and in srFireSplit after the Hall split's toast;
  - `row22StepHallName(now)` in animate(), after row69StepForm.
- Unchanged (PIN-R22-G): the beat, the 7000 ms toast, the beat line, the split toast. world.js and speedrun.js are untouched.

Files:
- builds/demo369/{game3.js, test3.mjs, row22tosmtati-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row22tosmtati-pins.mjs (root), this file, DIAGNOSIS-ROW-22-TOSMTATI-ee4741.md

Tests:
- Pristine 4716/0. Ported 4723/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4723/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 22 (expected FULLY PRESENT if all four hold strict).
