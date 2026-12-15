# MR-ENTRY — Row 9 Sm+Ta+Ti at the flight-gate unlock (EE 4732 producer)

Branch: ee4732-row9-smtati (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).

Item: Row 9 — Flight gate. The census names the gate's unlock edge (the purchase-board poll, m4bTouch(9)) as the row's seam. The earlier Row 9 landing (4182138 / 6d71ace, EE 4179/4184) put Sm/Ta/Ti on the flight. This unit puts them on the gate's own unlock.

Mechanism (builds/demo369/game3.js):
- ROW9GATE pure block (right after ROW9SMTATI-END):
  - `row9GateEdge`: false→true only; the first read records.
  - `row9GateStageFrame`: 12 stages across ROW9_TICK_MS 3200, then held open.
  - `row9GateShapeFrame`: shapeRecipe credit → ANGULAR shield-hex FILL at stage/12, class S-METAL via row9FlightScentClass, hex from SCENT_CLASSES.
- ROW9GATE-RUNTIME block (after ROW9-RUNTIME-END):
  - `row9GateFire` sits in the purchase-board poll, on the line after the shipped M4b row 9 block.
  - `row9StepGate` sits in animate(), beside row9StepFlight.
  - `row9RenderGate` draws the ba2-9-gate badge in #topleft: S-METAL fill and glow, the "The sky is opening n/12" → "The sky is yours." line. It is removed when the gate turns false.
  - Hooks: gateShape9 / gateStage9.
- Unchanged: the shipped M4b row 9 lines, M4B_ASSIGN[9], toggleFlight, and the EE 4179 flight legs (guard-pinned, PIN-R9G-G).

Files:
- builds/demo369/{game3.js, test3.mjs, row9gate-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row9gate-pins.mjs (root), this file, DIAGNOSIS-ROW-9-SMTATI-ee4732.md

Tests:
- Pristine 4716/0. Ported 4724/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4724/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 9 with Sm/Ta/Ti read at the unlock edge.
