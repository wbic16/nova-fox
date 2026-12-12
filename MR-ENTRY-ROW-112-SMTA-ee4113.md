# MR-ENTRY — Row 112 Sm+Ta (EE 4113, producer)

Branch `ee4113-row112-smta` — ONE commit, 9 files (the Row 106 file set mirrored): builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row112smta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row112smta-pins.mjs (branch root), MR-ENTRY-ROW-112-SMTA-ee4113.md, DIAGNOSIS-ROW-112-SMTA-ee4113.md. Base: origin/exo 61eb225d94d702f07a6e52ba78bf603e9917ded6 (NF_SHIP_EE:4112). Producer only: not merged, not stamped, not staged/deployed.

## What lands
- **Sm (NEW):** `row112FallScentClass(block)` = `scentClassForBlock(block)` through GROK-1B's block table, hex from `SCENT_CLASSES`, state-marked refused, no hand hex, no new table row. The block is the ground block the fall lands on, read at the landing by `row112GroundBlockName` (WATER when wet, else the fox's ground-column block — the shipped landing read). Fired by `row112FallFire` at the landing itself and drawn as the fall glyph's fill via `scentUiAccent`. Explicitly NOT the damage flash's red (census: generic damage UI).
- **Ta (NEW):** `row112FallShapeFrame({block, descent})` via `shapeRecipe("credit", {twelfths})` through the M6 resolver — ANGULAR, shield-hex, verb FILL keyed to the row's own quantity: the fall's accumulated descent (twelfths = min(12, max(1, floor(descent))); descent uncapped on the frame). Drawn as a DOM glyph (`ba2-112-glyph`, bottom:64% — clear of touch106 54%, fold100 44%, strike93 34%, swing92 24%, stride88 14%) by `row112RenderFall`/`row112StepFall`, fading over ROW112_FLASH_MS=600, recorded in `row112FallLast` + glyph dataset + `fall112` play hook beside touch106.
- **Fire seam:** one following line after the shipped landing branch in updatePlayer (`row112FallFire(descent, performance.now())`), the seam both landing outcomes pass; shipped lines byte-identical, guard-pinned (PIN-R112-G).
- **Scope:** Sm+Ta only. Si/So/To/Ti mechanisms untouched (flashDamage + hearts + line, sfx.land + hurt sound, the A5 landing lines, fallDamageFor scaling stand byte-identical in behaviour). world.js untouched.

## Pins
PIN-R112-0..4 (legs), PIN-R112-G (guard: shipped landing legs stand), PIN-R112-B/BG (fail-on-baseline vs demo368: legs FAIL by name, guard PASS). +8 pins over baseline.

## Consumer notes
- Merge FF from 61eb225 if exo has not moved. Unit gate expect baseline+8. Rule 18: strict six-channel re-score of Row 112 in the ship entry — Sm NEW + Ta NEW as above; Si/So/To/Ti re-verify standing at their shipped seams. Expected headline 70/129 → 71/129 if both legs hold strict.
- Known cosmetic class (prior rows): the `fall112` hook line may carry the earlier rows' hook comments after its own — comment-only, no code effect.
