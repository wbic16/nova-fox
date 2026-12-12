# MR-ENTRY — Row 127 Sm+Ta (EE 4137, producer)

Branch `ee4137-row127-smta` — ONE commit, 9 files (the Row 125 file set mirrored): builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row127smta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row127smta-pins.mjs (branch root), MR-ENTRY-ROW-127-SMTA-ee4137.md, DIAGNOSIS-ROW-127-SMTA-ee4137.md. Base: origin/exo 132c21fee3bdfabaca0592e304cf497600ca621c (NF_SHIP_EE:4135). Producer only: not merged, not stamped, not staged/deployed.

## What lands
- **Sm (NEW):** `row127HitScentClass(kind)` = `scentClassFor(kind)` through GROK-1B's kind table, hex from `SCENT_CLASSES`, state-marked refused, no hand hex, no new table row. The kind is the hit author's own, fired at the landed hit itself — NOT the hitLit intensity leg (the census's failure: it rides intensity only, and the heat loop owns the mesh colour; no scent colour marked the author). Drawn as the hit glyph's fill via `scentUiAccent`.
- **Ta (NEW):** `row127HitShapeFrame({kind, amount})` via `shapeRecipe("monster:"+kind)` through the M6 resolver — family BEAST, primitive monster-<kind>, the kind's own silhouetteKey — verb FILL keyed to the row's own quantity: the hit amount, the force the row's own touch leg sounds for this very hit (twelfths = min(12, max(1, round(amount))); the amount rides the frame uncapped). Drawn as a DOM glyph (`ba2-127-glyph`, top:22% — the bottom slots are taken in order through travel119 at 84%, threat125 sits at top:12% and capture85 at top:50%; named deviation) by `row127RenderHit`/`row127StepHit`, fading over ROW127_FLASH_MS=600, recorded in `row127HitLast` + glyph dataset + `hit127` play hook beside threat125.
- **Fire seam:** one line inside q2HurtSound, after its shipped impact lines (`row127HitFire(author ? author.kind : null, amount, performance.now())`, guarded by `typeof row127HitFire === "function"`; q2HurtSound is called only from hurtPlayer, past every ward/invuln gate) — once per landed hit; shipped lines byte-identical, guard-pinned (PIN-R127-G). TEST-stage fix, named in DIAGNOSIS deviation 2: the fire line first stood after the q2HurtSound call in hurtPlayer, which pushed the death branch past the F-GAME-135 P9 pin's 2600-char slice.
- **Scope:** Sm+Ta only. Si/So/To/Ti mechanisms untouched (the author's lit stand regardless of phase, the hurt sound, the hit taken's impact edged by the author's material, and the lit window stand byte-identical in behaviour). world.js untouched.

## Pins
PIN-R127-0..4 (legs), PIN-R127-G (guard: shipped hit legs stand), PIN-R127-B/BG (fail-on-baseline vs demo368: legs FAIL by name, guard PASS). +8 pins over baseline.

## Consumer notes
- Merge FF from 132c21f if exo has not moved. Unit gate expect baseline+8. Rule 18: strict six-channel re-score of Row 127 in the ship entry — Sm NEW + Ta NEW as above; Si/So/To/Ti re-verify standing at their shipped seams. Expected headline 74/129 → 75/129 if both legs hold strict.
- Known cosmetic class (prior rows): the `hit127` hook line may carry the earlier rows' hook comments after its own — comment-only, no code effect.
