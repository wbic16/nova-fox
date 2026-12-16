# MR-ENTRY — Row 67 Sm+Ta+Ti (EE 4762, producer)

Branch `ee4762-row67-smtati`. One commit, 9 files:
- builds/demo369/game3.js
- builds/demo369/test3.mjs
- builds/demo369/row67smtati-pins.mjs
- builds/demo369/_built_module3.mjs
- builds/demo369/index.html
- builds/demo369/lite.html
- row67smtati-pins.mjs (branch root)
- MR-ENTRY-ROW-67-SMTATI-ee4762.md
- DIAGNOSIS-ROW-67-SMTATI-ee4762.md

Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, stamped, staged or deployed. Independent of the other open row branches; all are cut from the same base.

## What lands (choosing an earlier Nova Fox on the splash)
- **The surface:** the splash's `#variants` box. game3.js adds its own `change` listener on `#variant-pick` and a 16 px mark (`#variant-mark67`) inserted directly after `#variant-delta`. **page3.html is not edited**: the NF-VARIANT-HOST script and its `sync()` are untouched. So does the shared `#variant-go` press: its So (uiSound press with the era shade) and To (`m4bTouch(67)`, rows 67/70/72) are only read.
- **Sm (NEW):** the row's own ground. `M4B_ASSIGN[67]` resolves its `mat "ground"` to M6 earth. DIRT is the block whose Q2 material is that same M6, and `scentClassForBlock("DIRT")` gives **S-EARTH** ("dry soil, dust, ash"). A guard returns no class unless the two materials agree. The colour is applied through `scentUiAccent` at the 0.35 cap, as the mark's border and fill.
- **Ta (NEW):** `shapeRecipe("block")` → **ANGULAR**, verb **FILL** through the credit resolver. The fill measures the chosen release's era depth: (SHIP_EE − its EE) in twelfths of the span the menu itself offers (SHIP_EE − the oldest pin). On the 4517 base, EE 1659 fills 11/12 and EE 1405 fills 12/12. Today's Nova Fox has no mark.
- **Ti (NEW):** the mark's own stage clock, `ROW67_STAGE_MS` = 120 ms, stepped by `row67StepVariants` in `animate()` only while `#variants` is in view. Each tick moves the fill one twelfth toward the depth, then it holds. A new choice resets it to empty and it fills again. Readable in play through the `variantMark67` hook.

## Pins
PIN-R67-0..4 (the legs, using the real pins from page3.html's host script), PIN-R67-G (the guard), and PIN-R67-B/BG (fail-on-baseline against demo368). +8 pins in all.

## Consumer notes
- **Unit counts on this node:** pristine 4542/94 → this tree 4548/95 (×2, identical). The only new failure is PIN-R67-B, because demo368 is absent (the hub is down). With demo368 present, expect pristine + 8 passes and no new failures. The F-GAME-113 variants pins stay green.
- **Fail-on-base:** verified directly against 448a64f's game3.js. Legs 0–4 FAIL by name and G PASSES.
- **Merge:** the shared insertion points are the pure block after ROW103SOTO-END, the play hook after `musicShape7`, the animate() line after `row85StepCapture`, and the end of test3.mjs. Expect a trivial textual rebase, then regenerate the loader hash.
- **When the depth changes:** the depth is computed against SHIP_EE, so each new ship stamp deepens every pin slightly. That is intended: the releases lie further back.
- Not play-verified on the MCP play server in this unit.
