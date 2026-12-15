# MR-ENTRY — Row 27 So+Sm+Ta+Ti (EE 4743 producer)

Branch: ee4743-row27-sosmtati (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 27 — F-GAME-60 Hall boss exits — So, Sm, Ta, Ti (census EE 3080, PACKET-2).

Mechanism (builds/demo369/game3.js):
- ROW27SOSMTATI pure block (carrier region, after ROW75SOTOSMTATI-END):
  - `row27ExitEdge`: playerInHall true→false; via climb/port/pull; boss down or pull.
  - `row27SoundResolve`: A10 hold on BRICK/M3, 0.4.
  - `row27HallScentClass`: S-STONE.
  - `row27ReleaseFrame`: shapeRecipe("block") ANGULAR cube, SHRINK, twelve 500 ms stages (ROW27_RELEASE_MS 6000).
- ROW27-RUNTIME block (after ROW10-RUNTIME-END):
  - `row27StepHall` in animate() (beside row69StepForm) sounds `row27HallSound` (sfx.impactSound, counted r27HallExits).
  - It draws the hall27 mark beside #comms, removed at release.
  - `row27NotePull`; hooks hallExit27 / hallRelease27.
- Wiring: `row27NotePull()` in slidersPullCross, after the shipped m4bTouch(27).
- Unchanged (PIN-R27-G): the "hall lets go" toast, doCross to Willow, m4bTouch(27), Row 54's sliders sounds, M4B_ASSIGN[27], the world.js shaft spiral.

Files:
- builds/demo369/{game3.js, test3.mjs, row27sosmtati-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row27sosmtati-pins.mjs (root), this file, DIAGNOSIS-ROW-27-SOSMTATI-ee4743.md

Tests:
- Pristine 4716/0. Ported 4724/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4724/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 27. The census To is thin at slidersPullCross only; this unit's exit edge reaches all three exits for So/Sm/Ta/Ti.
