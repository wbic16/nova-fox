# MR-ENTRY — Row 63 To+Sm+Ta (EE 4741, producer)

Branch `ee4741-row63-tosmta`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row63tosmta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row63tosmta-pins.mjs (branch root), MR-ENTRY-ROW-63-TOSMTA-ee4741.md, DIAGNOSIS-ROW-63-TOSMTA-ee4741.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed. Independent of the Row 29 and Row 30 branches; all three are cut from the same base.

## What lands (on the dance's own seam)
- **To (NEW):** each hop landing (the drawn hop's zeros at dph 0 and 0.5, two per DANCE_MS) plays the shipped A5 landing envelope at 0.3 on the ground under the dancer (`materialForBlockName`). It comes from the row's own record ROW63_TOUCH and is counted in `sfx.stats.r63DanceLandings`. It fires for the local dancer (beside m5DanceEdge) and for remote dancers (in mpSyncMeshes).
- **Sm (NEW):** `scentClassForBlock(ground)`, so touch and smell agree. The hex comes from SCENT_CLASSES, at the SCENT_UI_ALPHA_MAX cap, on a ring at the dancer's feet (a child of the remote fox's own mesh, or at the local fox's feet) while the dance runs.
- **Ta (NEW):** `shapeRecipe("figure")` → FIGURE, verb FILL in twelfths of DANCE_MS, drawn on the ring's 12 segments. Readable in play through the `danceShape63` hook.
- **Untouched:** tryDance, playBeat and the toast, m5DanceEdge, the hop-bob/sway, the mp "dance" tag, and M4_ROWS[63] (seam:null). All guard-pinned.

## Pins
PIN-R63-0..4 (legs), PIN-R63-G (guard), PIN-R63-B/BG (fail-on-baseline vs demo368). +8 pins total.

## Consumer notes
- Unit counts on this node: pristine 4571/77 → this tree 4577/78 (×2, identical). Every failure is in the baseline-absent set, because demo363 and demo368 could not be obtained (the hub is down). With demo368 present, expect pristine + 8 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–4 FAIL by name and G PASSES.
- Merge order with Rows 29 and 30: all three branches add a pure block after ROW103SOTO-END, a play hook after `musicShape7`, and a pins section at the end of test3.mjs. Those are textual neighbours, so a trivial rebase conflict is expected, with no semantic overlap.
- Rule 18 re-score: To, Sm and Ta are new on the dance seam. Named reading risk: Sm is the ground's class (GROK-1B has no fox class); see DIAGNOSIS.
- Not play-verified on the MCP play server in this unit.
