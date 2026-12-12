# MR-ENTRY — Row 119 Sm+Ta (EE 4124, producer)

Branch `ee4124-row119-smta` — ONE commit, 9 files (the Row 113 file set mirrored): builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row119smta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row119smta-pins.mjs (branch root), MR-ENTRY-ROW-119-SMTA-ee4124.md, DIAGNOSIS-ROW-119-SMTA-ee4124.md. Base: origin/exo 27035d7e3b1ac742c5e0bf4c4c1796a1fc5049f5 (NF_SHIP_EE:4122). Producer only: not merged, not stamped, not staged/deployed.

## What lands
- **Sm (NEW):** `row119TravelScentClass(block)` = `scentClassForBlock(block)` through GROK-1B's block table, hex from `SCENT_CLASSES`, state-marked refused, no hand hex, no new table row. The block is the ground block the travel lands on, read at the landing by `row119GroundBlockName` (WATER when wet, else the fox's ground-column block — the shipped landing read behind `landingSurfaceMaterial()` / m4Touch(119)). Fired by `row119TravelFire` at the travel landing itself and drawn as the travel glyph's fill via `scentUiAccent`.
- **Ta (NEW):** `row119TravelShapeFrame({block, crossings})` via `shapeRecipe("credit", {twelfths})` through the M6 resolver — ANGULAR, shield-hex, verb FILL keyed to the row's own quantity: the crossings count the travel record itself keeps (ba1Crossings over the cross snapshots; twelfths = min(12, max(1, floor(crossings))); the count rides the frame uncapped). Drawn as a DOM glyph (`ba2-119-glyph`, bottom:84% — clear of cross113 74%, fall112 64%, touch106 54%, fold100 44%, strike93 34%, swing92 24%, stride88 14%) by `row119RenderTravel`/`row119StepTravel`, fading over ROW119_FLASH_MS=600, recorded in `row119TravelLast` + glyph dataset + `travel119` play hook beside cross113.
- **Fire seam:** one guarded following line after the shipped m4Touch(119) landing-contact line in endTransit (`row119TravelFire(ba1Crossings(), performance.now())`, guarded by the same `state.transit && state.transit.crossed` condition), on the crossed path only — an aborted transit gets no frame; shipped lines byte-identical, guard-pinned (PIN-R119-G).
- **Scope:** Sm+Ta only. Si/So/To/Ti mechanisms untouched (the travel line's per-frame naming, the travel sounds per verb, m4Touch(119) at all three travel landings, and the line's state following stand byte-identical in behaviour). world.js untouched.

## Pins
PIN-R119-0..4 (legs), PIN-R119-G (guard: shipped travel legs stand), PIN-R119-B/BG (fail-on-baseline vs demo368: legs FAIL by name, guard PASS). +8 pins over baseline.

## Consumer notes
- Merge FF from 27035d7 if exo has not moved. Unit gate expect baseline+8. Rule 18: strict six-channel re-score of Row 119 in the ship entry — Sm NEW + Ta NEW as above; Si/So/To/Ti re-verify standing at their shipped seams. Expected headline 72/129 → 73/129 if both legs hold strict.
- Known cosmetic class (prior rows): the `travel119` hook line may carry the earlier rows' hook comments after its own — comment-only, no code effect.
