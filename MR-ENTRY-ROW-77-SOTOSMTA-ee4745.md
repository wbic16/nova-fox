# MR-ENTRY — Row 77 So+To+Sm+Ta (EE 4745 producer)

Branch: ee4745-row77-sotosmta (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 77 — F-GAME-114 guardian never enters the wall — So, To, Sm, Ta (census EE 3080, PACKET-4).

Mechanism (builds/demo369/game3.js; world.js untouched):
- **M4_ROWS[77] seamed:** A3 / mat "block" / 0.5, seam row77StepWall.
- ROW77SOTOSMTA pure block (carrier region, after ROW75SOTOSMTATI-END):
  - `row77ProbeDir`: one 0.2-cell sweep sample toward the quarry.
  - `row77StopEdge`.
  - `row77StopFrame`: scentClassForBlock → S-STONE for BRICK; shapeRecipe("block") ANGULAR cube FILL, one twelfth per stop.
- ROW77-RUNTIME block (after ROW10-RUNTIME-END):
  - `row77StepWall` in animate() (beside row69StepForm) reads `sub._guardianBodyClearAt` here vs at the probe. On the stop edge it calls `m4Touch(77, {block})` and `row77WallHold` (A10, counted r77WallHolds).
  - The row77 stop-mark sprite stands on the wall face for ROW77_MARK_MS 1500.
  - Hooks: wallStop77 / wallStops77.
- Unchanged (PIN-R77-G): world.js (byte-identical), the guardian body half-extent, the swept test, the Hall's BRICK walls.

Files:
- builds/demo369/{game3.js, test3.mjs, row77sotosmta-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row77sotosmta-pins.mjs (root), this file, DIAGNOSIS-ROW-77-SOTOSMTA-ee4745.md

Tests:
- Pristine 4716/0. Ported 4724/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4724/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 77 (expected FULLY PRESENT if all four hold strict).
