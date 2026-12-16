# MR-ENTRY — Row 118 Sm+Ta, To NOT-LOCATED under W-2 (EE 4761 producer)

Branch: ee4761-row118-tosmta (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 118 — F-GAME-142, stored flux speeds the melt — To, Sm, Ta (census EE 3080, PACKET-6).

Mechanism (builds/demo369/game3.js):
- ROW118SMTA pure block (carrier region, after ROW75SOTOSMTATI-END):
  - `row118MeltFrame(block, cap, applied)`: scentClassForBlock(the melting block), shapeRecipe("block") ANGULAR cube SHRINK, twelfths = (cap − applied) / cap of the flux-fed flow.
- ROW118-RUNTIME block (after ROW10-RUNTIME-END):
  - `row118MeltBlock`: the standing block, read as meltRefusal judges it.
  - `row118MeltOpen` and `row118StepMelt` in animate() (beside row69StepForm) draw the melt118 sprite over the pressed cell, held 800 ms after the flow ends.
  - Hook: melt118.
- Wiring in trySandMelt (both typeof-guarded): the block read before applyMelt; `row118MeltOpen(flow, block)` after `xsMeltFlow = flow` when cells changed.
- **To NOT-LOCATED:** W-2 (EE 2919) retired m4Touch(118) / m5Seam(118) at the press, and the press is the only contact with the flux-fed melt. No call is added (pinned in PIN-R118-G).
- Unchanged: meltVoice (So), the M2 flow (Ti), M4_ROWS[118], world.js, and the PIN-MELT set.

Files:
- builds/demo369/{game3.js, test3.mjs, row118smta-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row118smta-pins.mjs (root), this file, DIAGNOSIS-ROW-118-TOSMTA-ee4761.md

Tests:
- Pristine 4716/0. Ported 4723/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4723/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 118. Expected: Sm + Ta present; To stays NOT-LOCATED (W-2). A fix for To needs a ruling on W-2, which is Will's.
