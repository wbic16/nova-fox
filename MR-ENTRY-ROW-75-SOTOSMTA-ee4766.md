# MR-ENTRY — Row 75 So+To+Sm+Ta (EE 4766, producer)

Branch `ee4766-row75-sotosmta`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row75sotosmta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row75sotosmta-pins.mjs (branch root), MR-ENTRY-ROW-75-SOTOSMTA-ee4766.md, DIAGNOSIS-ROW-75-SOTOSMTA-ee4766.md. Base: origin/exo 448a64f (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed.

## Finding
Row 75's So/To/Sm/Ta (and Ti) are **already on exo** (ROW75SOTOSMTATI, EE 4193; PIN-R75-* green). The census and ship record calling them not present is a record discrepancy for the consumer to reconcile. This unit is therefore the strengthening diff the brief requires.

## What lands
- **Boot viewport fix:** `onResize();` in `initThree` is restored as its own statement. The EE 4193 insertion had folded it into a `//` comment, so since then the boot left the camera aspect at 1 and the renderer unsized to the stage until the first resize.
- **Sm+Ta stand from load:** `row75GridStand()` draws the standing landscape answer's S-COLD / ANGULAR FILL mark at the first read, silently (no So/To, no record renewal).
- **Ta follows the viewport:** `onResize` re-frames the FILL (the height's share of 700 px) inside one answer. A pending condition edge is left to `row75GridFire`, so the shipped So/To still sound.

## Pins
PIN-R75S-0..3 (legs), PIN-R75S-G (guard), PIN-R75S-B/BG (fail-on-baseline). The shipped PIN-R75-* pins are unchanged and green.

## Consumer notes
- Unit counts: pristine 4571/77 → this tree 4576/78 (×2, identical). The only new failure is PIN-R75S-B, because demo368 is absent (the hub is down). With demo368 present, expect pristine + 7 passes.
- Fail-on-base was verified on pristine 448a64f: legs 0–3 FAIL by name and G PASSES.
- Merge order: the pins section at the end of test3.mjs is shared with the other open row branches (a trivial textual rebase). The game3.js edits are at sites no other open branch touches (initThree, onResize, ROW75-RUNTIME).
- Not play-verified on the MCP play server. The boot-resize fix is worth a quick look in the consumer's play pass.
