# DIAGNOSIS — Row 115 Sm+Ta+Ti (EE 4753, producer: claude-rock-mountain, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-6, demo333)
Row 115 — F-GAME-139 the board panel is not busy — NOT, missing Sm, Ta, Ti.
- Si ✓: boardfold.js BOARD_GROUPS folds, plus labelled status lines.
- So ✓: toggleBoard plays `sfx.uiSound("open"/"close")`.
- To ✓: `m4Touch(115)` plays WOOD A4 beside it.
- None of the three is rebuilt or re-labelled here. All three are guard-pinned (PIN-R115-G).

## Record check (EE 4753)
- `cadence/CADENCE.md:444`: "F-GAME-139 (demo257→demo258) … shipped-staged EE 2302". That entry is the fold itself (Si), **not** a landing of Sm, Ta or Ti. **No landing found for any of the three legs.**
- In the base game3.js, a grep for `ROW115|row115|boardMark` finds 0 hits. No scent, shape or clock touches the board panel.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Fetched at start and unmoved. Branch `ee4753-row115-smtati` is cut from it.

## The board-panel sites — LOCATED
- **BOARD_GROUPS:** boardfold.js:18. There are six groups. G0 "Your state" (`fold: ""`) never folds. scores (`bfold-phone`), purse, carry, road and form (`bfold`) fold.
- **Fold glue:** game3.js:26136, `for (const g of BOARD_GROUPS)`. A header click flips `.on` with `sfx.uiSound("fold", { open })`. page3.html's CSS hides a `.bfold` body unless `.on` is set, and hides a `.bfold-phone` body only under the phone/coarse blocks.
- **toggleBoard:** game3.js:26546. It plays uiSound open/close and `m4Touch(115)`, sets `#board` display, and calls renderBoard (:26033) on show.
- **M4_ROWS[115]:** game3.js:401, `{ action: "A4", mat: "blockname:WOOD" … seam: "toggleBoard: the board panel's open/close contact" }`.
- **The frame loop:** `animate()` (game3.js:30610) is driven by `renderer.setAnimationLoop(animate)`. It runs every frame, including while the board overlay is up, and has no early return before the hook (:30634).
- boardfold.js, world.js and page3.html are not edited (guard-pinned for boardfold.js and world.js).

## Per-leg evidence (all three on the board panel's own mark)

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **Sm (NEW)** | game3.js `row115ScentClass()` (ROW115SMTATI pure block, :7839–:7922) resolves `scentClassForBlock(ROW115_BLOCK)`. `ROW115_BLOCK` = "WOOD", which is M4_ROWS[115]'s own material, giving **S-GROWTH** through the shipped GROK-1B block table ("so touch and smell agree on what a block is"). State-marked classes are refused. The hex comes only from SCENT_CLASSES, and the accent from `scentUiAccent(cls, SCENT_UI_ALPHA_MAX)`. The block has no colour literal (pinned). `row115DrawMark` (:26521) paints the square's border (1.5 px) and fill in it. | Open the board (B key, the Arrival stone screen, or the menu) → toggleBoard shows `#board` → next animate() frame → `row115StepBoard(now)` (:26527) → `row115DrawMark` paints the square in `#board > h2`. |
| **Ta (NEW)** | `row115MarkFrame(open, foldable, shown)` resolves `shapeRecipe("block")` to **ANGULAR**, primitive cube ("hold, guard, measure"), so the mark is a square. Verb **FILL** uses the credit resolver (`shapeRecipe("credit", {twelfths})`, the Row 49/61/74 precedent). **The quantity is the board's open share:** of the BOARD_GROUPS that fold (`row115Foldable` = 5), the count whose `.bsec-body` the player actually sees. `row115OpenCount` (:26499) reads `getComputedStyle(body).display`, so desktop's open-by-default scores group counts and a phone's folded one does not. `row115Target` turns that into twelfths (0..5 → 0, 2, 5, 7, 10, 12). The fill is a `linear-gradient(to top …)` up to `fillPct`. | Same open; unfolding or folding a group header changes the target. |
| **Ti (NEW)** | `row115Stage(shown, target, carryMs, dtMs)` is the mark's own clock, **ROW115_STAGE_MS = 90 ms**. Each tick moves the shown fill **one twelfth** toward the target. At the target it holds and does not bank time. When the target drops, it leaves one twelfth per tick. `row115StepBoard(now)` runs it from **animate()** (:30634) only while `#board` is up. On each opening edge the fill resets to empty, so every opening is seen staging in over about a second (5 groups open → 12 ticks ≈ 1.08 s). When the board closes the step exits, and the next opening stages again. | Opening the board, then watching the title square fill; unfolding or folding a group raises or lowers it tick by tick. |

Readable in play: `NOVA_FOX3.boardMark115()` (:32228) returns the last frame drawn (class, accent, family, verb, open/foldable, target, twelfths, holding).

## Design choices and rejected alternatives
1. **Sm keyed to WOOD (the shipped touch material), not to the Arrival stone screen (S-STONE).** The in-world stone screen is the board's billboard, not the panel. M4_ROWS[115] already decided that the hand on the panel touches wood, and GROK-1B's block rows exist so that touch and smell agree. Keying smell to stone would put touch and smell in disagreement on one surface, and colour must not lie. **Named as keyed to that material**, routed through `scentClassForBlock`, with no hand mapping.
2. **Ta measure = groups shown open**, the board's "busyness", which is the row's own subject. REJECTED: the count of summary lines. All five always stand, so it would never move.
3. **Ti clock = a stage clock in animate().** REJECTED: rendering only in renderBoard. That runs on show and on data refresh, not on seen time, so a fold change would jump instead of staging.
4. **Open state read from computed display, not from `.on` alone.** `.on` misses the desktop scores group, which is open with no `.on`. The computed display is what the player sees.
5. **The mark's placement:** the board's own title, not a group header. One mark measures the whole board, and the headers' click targets stay unchanged.

## Named deviations and risks
- **getComputedStyle cost:** five reads per 90 ms tick, only while the board is up. That is negligible.
- **Runtime placement:** the block was first placed after `toggleBoard`. F-GAME-139's P10 (`fnSlice(toggleBoard … telling door)`, which forbids `bsec|nextFold|classList`) caught it on the first run. I moved it above `toggleBoard`, and P10 is green again. toggleBoard itself is byte-unchanged.
- **Baselines not obtained:** demo368, and the older siblings demo306/316/320/324/326/329/330/331/345/356/363, are not in this clone's builds/, and the hub (aletheia-core) is down. So PIN-R115-B falls in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine origin/exo 448a64f `game3.js` + `world.js` + `boardfold.js` (extracted with `git show`). PIN-R115-0..4 FAIL by name and PIN-R115-G PASSES.
- **Play verification:** not run on the MCP play server in this unit (it was not reachable from this seat), and browser automation is barred. The evidence is the code path plus executing pins: the pure block runs tick by tick and the Ta measure is read off the real BOARD_GROUPS. The runtime wiring is string-pinned, including the animate() call.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369; same node layout for both runs)
- Pristine (origin/exo 448a64f, recorded first in this unit with the edits stashed): **4542 passed / 94 failed**. All 94 belong to the baseline-absent set on this node.
- This tree, run 1: **4548 / 95**. Run 2: **4548 / 95**, identical failure set. Delta: +6 passes (PIN-R115-0..4, G) and +1 fail (PIN-R115-B, baseline absent). Otherwise identical to pristine (the FAIL lines were diffed).
- `node --check` passes on game3.js, test3.mjs and row115smtati-pins.mjs. NF_SHIP_EE appears exactly once, still `NF_SHIP_EE:4517` (no stamp minted). The loader was rebuilt with `build3.py --lite` (lite.html LOADER hash record regenerated; assets/4517 stays ignored). world.js and boardfold.js are untouched.
