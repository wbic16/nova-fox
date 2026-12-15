# MR-ENTRY — Row 107 So+Sm+Ta (EE 4756, producer)

Branch `ee4756-row107-sosmta`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row107sosmta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row107sosmta-pins.mjs (branch root), MR-ENTRY-ROW-107-SOSMTA-ee4756.md, DIAGNOSIS-ROW-107-SOSMTA-ee4756.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, stamped, staged or deployed. It is independent of the other open row branches; all of them are cut from the same base.

## What lands (a held drag re-taking the pointer lock)
- **The event:** the `cause === "drag"` branch of `m4CaptureContact`. This is the `pointerlockchange` answer to `dragCaptureTry`, never the click itself. It calls `row107CaptureFire` beside the standing `m4Touch(107)`. Neither row 85's `m5Seam(85,"ui","press")` nor the silent `m5Seam(107,"own")` is moved or re-labelled.
- **So (NEW):** the grip, played as one rising triangle tone through `sfx.tone`. It starts at the WOOD body (M2 bodyHz×2 = 352 Hz) and rises a perfect fifth (to 528 Hz) over A4's decay×1.5. Counted in `sfx.stats.dragCaptures107`. The mousedown that begins every drag has already run `sfx.unlock()`.
- **Sm (NEW):** M4_ROWS[107]'s WOOD through the shipped block table: `scentClassForBlock("WOOD")` = **S-GROWTH**. Row 85's capture wears the same class, because it is the same kind of contact. It is drawn through `scentUiAccent` at the 0.35 cap on the drag's own mark, a 48×8 px bar 30 px under the crosshair. The mark is shown only while the drag holds the capture.
- **Ta (NEW):** `shapeRecipe("block")` → **ANGULAR**, verb **FILL** through the credit resolver. The measure is the look the drag has turned since its capture: |dx|+|dy| of the locked mouse moves at the shipped 0.0023 rad/px rate, in twelfths of a half turn (15° per twelfth, capped at 12). The bar fills left to right. Each new capture starts it empty, and the bar is gone when the drag lets go or the lock ends. Readable in play through the `dragCapture107` hook.

## Pins
PIN-R107-0..4 (the legs), PIN-R107-G (guard), and PIN-R107-B/BG (fail-on-baseline vs demo368): +8 pins.

## Consumer notes
- Unit counts on this node: pristine 4542/94 → this tree 4548/95 (×2, identical). The only new failure is PIN-R107-B, which fails because demo368 is absent (the hub is down). With demo368 present, expect pristine + 8 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–4 FAIL by name and G PASSES.
- Merge order with the open rows: they share insertion points (the pure block after ROW103SOTO-END, the play hook after `musicShape7`, and the pins section at the end of test3.mjs). Expect a trivial textual rebase, then regenerate the loader hash.
- Not play-verified on the MCP play server in this unit.
