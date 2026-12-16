# MR-ENTRY — Row 126 So+Sm+Ta (EE 4760, producer)

Branch `ee4760-row126-sosmta`, one commit, 9 files:
- builds/demo369/game3.js
- builds/demo369/test3.mjs
- builds/demo369/row126sosmta-pins.mjs
- builds/demo369/_built_module3.mjs
- builds/demo369/index.html
- builds/demo369/lite.html
- row126sosmta-pins.mjs (branch root)
- MR-ENTRY-ROW-126-SOSMTA-ee4760.md
- DIAGNOSIS-ROW-126-SOSMTA-ee4760.md

Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, stamped, staged or deployed. Independent of the other open row branches; all are cut from the same base.

## What lands (the auto-capture's hold: the lock movement intent takes, and the stillness cut that lets it go)
- **The act:** `m4CaptureContact`'s `cause === "auto"` branch begins the hold, beside the standing `m4Touch(126)` and row 85's fire. `pointerlockchange` ends it at every unlock; when the unlock was the stillness cut (the consumed `autoCap.autoUnlock`), the release is voiced. Row 85's centred count glyph, its m5Seam press and the silent `m5Seam(126,"own")` are untouched.
- **So (NEW):** the hold, voiced at both ends, through `sfx.tone`.
  - At the lock: two sine notes a major third up (M2 bodyHz×3 = 528 Hz, then 660 Hz).
  - At the stillness cut: the same third down, softer.
  - Counted in `sfx.stats.autoLocks126` and `sfx.stats.autoReleases126`.
  - An Esc or any other unlock takes the bar down without a release voice.
- **Sm (NEW):** M4_ROWS[126]'s WOOD through the shipped block table: `scentClassForBlock("WOOD")` = **S-GROWTH**. Row 85's lock wears the same class, because it is the same capture contact. It is drawn through `scentUiAccent` at the 0.35 cap on the hold's own mark: a 48×6 px bar 34 px above the crosshair, shown while the auto hold stands and gone at any unlock.
- **Ta (NEW):** `shapeRecipe("block")` → **ANGULAR**, verb **FILL** through the credit resolver.
  - The measure is the stillness elapsed toward the 750 ms auto-release (`now - autoCap.stillSince`), in twelfths: half the window is 6/12, the cut is 12/12.
  - Moving again empties the bar.
  - `row126StepHold` in `animate()` draws it.
  - Readable in play through the `autoHold126` hook.

## Pins
PIN-R126-0..4 (the legs), PIN-R126-G (the guard), and PIN-R126-B/BG (fail-on-baseline vs demo368), +8 pins in all.

## Consumer notes
- Unit counts on this node: pristine 4542/94 → this tree 4548/95 on both runs, with an identical failure set. The only new failure is PIN-R126-B, because demo368 is absent (the hub is down). With demo368 present, expect pristine + 8 passes and no new failures. Row 85's pins and the F-GAME-123/-132/-133 and Gameplay #3 capture pins stay green.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–4 FAIL by name and G PASSES.
- Shared insertion points with the open rows:
  - the pure block after ROW103SOTO-END;
  - the play hook after `musicShape7`;
  - the animate() line after `row85StepCapture`;
  - the end of test3.mjs.

  Row 107's branch also touches `m4CaptureContact` (its drag branch) and the area just after ROW85-RUNTIME-END. Expect a trivial textual rebase, then regenerate the loader hash.
- Not play-verified on the MCP play server in this unit.
