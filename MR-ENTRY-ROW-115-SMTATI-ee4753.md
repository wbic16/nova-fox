# MR-ENTRY — Row 115 Sm+Ta+Ti (EE 4753, producer)

Branch `ee4753-row115-smtati`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row115smtati-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row115smtati-pins.mjs (branch root), MR-ENTRY-ROW-115-SMTATI-ee4753.md, DIAGNOSIS-ROW-115-SMTATI-ee4753.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, stamped, staged or deployed. Independent of the Row 97/99/122/123 branches; all are cut from the same base.

## What lands (the board panel's own mark)
- **The surface:** a 14 px square inside the board's own title, "The board of foxes" (`#board > h2`). It is created on first use and drawn only while toggleBoard has the panel up. boardfold.js, page3.html, toggleBoard and the fold glue are untouched.
- **Sm (NEW):** the board's own material class. M4_ROWS[115] resolves the hand on the board as WOOD, and the shipped block table gives `scentClassForBlock("WOOD")` = **S-GROWTH**, so touch and smell agree. The accent comes through `scentUiAccent` at the 0.35 cap and paints the square's border and fill.
- **Ta (NEW):** `shapeRecipe("block")` → **ANGULAR** (cube), verb **FILL** through the credit resolver. The measure is how many of the board's foldable groups (five of BOARD_GROUPS' six) currently show their body to the player, in twelfths: 0..5 open → 0, 2, 5, 7, 10, 12. The square fills from the floor.
- **Ti (NEW):** the mark's own stage clock, `ROW115_STAGE_MS` = 90 ms, stepped by `row115StepBoard(now)` in `animate()` while the board is up. The shown fill moves one twelfth per tick toward the open share and holds there. Each opening stages from empty. Unfolding a group raises the fill a twelfth per tick, and folding one lowers it the same way. Readable in play through the `boardMark115` hook.

## Pins
PIN-R115-0..4 (legs; the stage clock executed tick by tick; the Ta measure read off the real boardfold.js BOARD_GROUPS), PIN-R115-G (guard), and PIN-R115-B/BG (fail-on-baseline vs demo368). That is 8 pins added.

## Consumer notes
- Unit counts on this node: pristine 4542/94 → this tree 4548/95 (×2, identical). The only new failure is PIN-R115-B, because demo368 is absent (the hub is down). With demo368 present, expect pristine + 8 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–4 FAIL by name and G PASSES.
- Merge order with the open rows: they share insertion points (the pure block after ROW103SOTO-END, the play hook after `musicShape7`, the animate() line after `row69StepForm`, and the pins section at the end of test3.mjs). Expect a trivial textual rebase. Regenerate the loader hash after any rebase.
- The runtime block sits above `toggleBoard`, not below it. F-GAME-139's P10 pin slices `toggleBoard` up to the telling-door header and forbids fold words there. Below would have tripped it on the first run; above keeps P10 green.
- Not play-verified on the MCP play server in this unit.
