# MR-ENTRY — Row 30 So+Sm+Ta (EE 4737, producer)

Branch `ee4737-row30-sosmta`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row30sosmta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row30sosmta-pins.mjs (branch root), MR-ENTRY-ROW-30-SOSMTA-ee4737.md, DIAGNOSIS-ROW-30-SOSMTA-ee4737.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed. Independent of the Row 29 branch (ee4731-row29-sosmta); both cut from the same base.

## What lands (all at the bubble's admission edge, beside m4bTouch(30))
- **So (NEW):** `row30BubbleAdmit` plays the shipped A10 hold envelope ("the bubble holds") on the admitted kind's material. Force is keyed to the bubble's pressure (0.25 → 0.6). Counted in `sfx.stats.bubbleAdmits30`. Not Row 56's press.
- **Sm (NEW):** `scentClassFor(kind)`, with S-DANGER refused and the hex from SCENT_CLASSES. Drawn at the SCENT_UI_ALPHA_MAX cap on the bubble's own surface, the fox's kept-clear cell outlined on the ground, while any admitted body stands.
- **Ta (NEW):** `shapeRecipe("block")` → ANGULAR / cube, verb FILL. The cell's 12 perimeter segments light in twelfths of the pressure over its 8 neighbour cells. Readable in play through the `bubbleShape30` hook.
- **Untouched:** M4B_ASSIGN[30] and its m4bTouch call (To), Row 56's press line, world.js `_monsterEnterable` (Si/Ti). All guard-pinned.

## Pins
PIN-R30-0..4 (legs), PIN-R30-G (guard), PIN-R30-B/BG (fail-on-baseline vs demo368). +8 pins total.

## Consumer notes
- Unit counts on this node: pristine 4571/77 → this tree 4577/78 (×2, identical). Every failure is in the baseline-absent set, because demo363 and demo368 could not be obtained (the hub is down). With demo368 present, expect pristine + 8 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–4 FAIL by name and G PASSES.
- If Row 29 merges first: both branches append a pins section at the end of test3.mjs, add a play hook after `musicShape7`, and add a pure block after ROW103SOTO-END. Those are textual neighbours, so a trivial rebase conflict is expected, with no semantic overlap.
- Rule 18 re-score: So, Sm and Ta are new at the admission edge. The named reading risk is that Sm takes its class from the admitted kind (see DIAGNOSIS).
- Not play-verified on the MCP play server in this unit.
