# MR-ENTRY — Row 113 Sm+Ta (EE 4119, producer)

Branch `ee4119-row113-smta` — ONE commit, 9 files (the Row 112 file set mirrored): builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row113smta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row113smta-pins.mjs (branch root), MR-ENTRY-ROW-113-SMTA-ee4119.md, DIAGNOSIS-ROW-113-SMTA-ee4119.md. Base: origin/exo 29b22fdc0c17c224bfbd4297c4149516b42f613b (NF_SHIP_EE:4117). Producer only: not merged, not stamped, not staged/deployed.

## What lands
- **Sm (NEW):** `row113CrossScentClass(block)` = `scentClassForBlock(block)` through GROK-1B's block table, hex from `SCENT_CLASSES`, state-marked refused, no hand hex, no new table row. The block is the ground block the slide lands on, read at the crossing by `row113GroundBlockName` (WATER when wet, else the fox's ground-column block — the shipped landing read behind `landingSurfaceMaterial()` / m4Touch(113)). Fired by `row113CrossFire` at the crossing itself and drawn as the crossing glyph's fill via `scentUiAccent`.
- **Ta (NEW):** `row113CrossShapeFrame({block, pullMs})` via `shapeRecipe("credit", {twelfths})` through the M6 resolver — ANGULAR, shield-hex, verb FILL keyed to the row's own quantity: the pull's maturing length PULL_DELAY_MS (twelfths = min(12, max(1, floor(pullMs/1000))); pullMs uncapped on the frame). Drawn as a DOM glyph (`ba2-113-glyph`, bottom:74% — clear of fall112 64%, touch106 54%, fold100 44%, strike93 34%, swing92 24%, stride88 14%) by `row113RenderCross`/`row113StepCross`, fading over ROW113_FLASH_MS=600, recorded in `row113CrossLast` + glyph dataset + `cross113` play hook beside fall112.
- **Fire seam:** one following line after the shipped m4Touch(113) landing-contact line in slidersPullCross (`row113CrossFire(PULL_DELAY_MS, performance.now())`), on the crossing path only — the dead/transit early return stands above it; shipped lines byte-identical, guard-pinned (PIN-R113-G).
- **Scope:** Sm+Ta only. Si/So/To/Ti mechanisms untouched (the pull arming at the Heart-piece take, the rise + land thump, m4Touch(113/119), the toast, doCross to willow, and PULL_DELAY_MS stand byte-identical in behaviour). world.js untouched.

## Pins
PIN-R113-0..4 (legs), PIN-R113-G (guard: shipped crossing legs stand), PIN-R113-B/BG (fail-on-baseline vs demo368: legs FAIL by name, guard PASS). +8 pins over baseline.

## Consumer notes
- Merge FF from 29b22fd if exo has not moved. Unit gate expect baseline+8. Rule 18: strict six-channel re-score of Row 113 in the ship entry — Sm NEW + Ta NEW as above; Si/So/To/Ti re-verify standing at their shipped seams. Expected headline 71/129 → 72/129 if both legs hold strict.
- Known cosmetic class (prior rows): the `cross113` hook line may carry the earlier rows' hook comments after its own — comment-only, no code effect.
