# MR-ENTRY — Row 97 So+To+Sm+Ta (EE 4748, producer)

Branch `ee4748-row97-sotosmta`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row97sotosmta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row97sotosmta-pins.mjs (branch root), MR-ENTRY-ROW-97-SOTOSMTA-ee4748.md, DIAGNOSIS-ROW-97-SOTOSMTA-ee4748.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed. Independent of the Row 24/29/30/63/68/86 branches; all are cut from the same base.

## What lands (each step of an enemy's interpolated, never-teleport walk)
- **The step:** in `syncMonsterMeshes`, right after the mesh takes its interpolated position (ip127), `row97StepWalk` accumulates the distance walked; every 1 cell is a step. A MONSTER_SNAP_CELLS re-placement is never a step. Walkers are every kind except the wisp and the guardian (whose own peg-strike seam stands). world.js is untouched.
- **So (NEW):** each walker's own footfall: `sfx.noise` filtered at its body material (materialForKind → filterType, baseFreq/2), with the A8 decay ×2, ramped by distance. Counted in `sfx.stats.footfalls97`.
- **To (NEW):** the row's own record ROW97_TOUCH: A8 step on the ground block underneath (materialForBlockName), force 0.15 + 0.2·ramp. Counted in `sfx.stats.r97StepTouches`. M4_ROWS[97] stays seam:null.
- **Sm (NEW):** `scentClassFor(kind)` (the hex from SCENT_CLASSES) on the print the step leaves on the ground (≤0.35), fading over 2 ticks.
- **Ta (NEW):** `shapeRecipe("monster:"+kind)` → BEAST, verb FILL: the walk's steps in twelfths; the print's ring arc sweeps twelfths/12. Readable in play through the `walkStep97` hook.
- **Limits:** one voice per 120 ms across all walkers; up to 24 prints kept; silent and printless beyond 48 blocks.

## Pins
PIN-R97-0..5 (legs, including a 100-frame simulated walk), PIN-R97-G (guard), PIN-R97-B/BG (fail-on-baseline vs demo368). +9 pins total.

## Consumer notes
- Unit counts on this node: pristine 4571/77 → this tree 4578/78 (×2, identical). Every failure is in the baseline-absent set, because demo363 and demo368 could not be obtained (the hub is down). With demo368 present, expect pristine + 9 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–5 FAIL by name and G PASSES.
- Merge order with Rows 24/29/30/63/68/86: shared insertion points (the pure block after ROW103SOTO-END, the play hook after `musicShape7`, the pins section at the end of test3.mjs; Rows 30 and 97 also both insert in syncMonsterMeshes, and Row 24 adds a call in the same loop). A trivial textual rebase is expected, with no semantic overlap.
- Rule 18 re-score: So, To, Sm and Ta are new on the walk. Reading risks are in the DIAGNOSIS (voice rate gate, guardian excluded).
- Not play-verified on the MCP play server in this unit.
