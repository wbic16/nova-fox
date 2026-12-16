# MR-ENTRY — Row 110 So+Sm+Ta (EE 4757 producer)

Branch: ee4757-row110-sosmta (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 110 — F-GAME-133, context-sensitive mouse capture — So, Sm, Ta (census EE 3080, PACKET-6).

Mechanism (builds/demo369/game3.js):
- ROW110SOSMTA pure block (carrier region, after ROW75SOTOSMTATI-END):
  - `row110ScentClass` = S-GROWTH, from M4_ROWS[110]'s WOOD.
  - `ROW110_CAPTURE` A10/0.35 and `ROW110_RELEASE` A3/0.25.
  - `row110PushFrame`: shapeRecipe("block") ANGULAR cube FILL, twelfths = max(exitCumY / INTENT_PITCH_SAT_PX, |spinCumX| / INTENT_SPIN_PX).
- ROW110-RUNTIME block (after ROW10-RUNTIME-END):
  - `row110CaptureFire` and `row110ReleaseFire` (sfx.impactSound on M2, counted r110Captures / r110Releases).
  - `row110StepCapture` in animate() (beside row69StepForm) fills the intent110 mark under the crosshair while the intent holds the mouse.
  - Hook: intent110.
- Wiring:
  - m4CaptureContact's "intent" branch → `{ m4Touch(110, {}); row110CaptureFire(); }`;
  - pointerlockchange → `if (intentReleased) row110ReleaseFire();`.
- Unchanged (PIN-R110-G): intentCaptureTry, m4Touch(110), the INTENT_* windows, m5Seam(110, "own"); no Q3_UI entry is added.

Files:
- builds/demo369/{game3.js, test3.mjs, row110sosmta-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row110sosmta-pins.mjs (root), this file, DIAGNOSIS-ROW-110-SOSMTA-ee4757.md

Tests:
- Pristine 4716/0. Ported 4723/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4723/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 110 (expected FULLY PRESENT if all three hold strict).
