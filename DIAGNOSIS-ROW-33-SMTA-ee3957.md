# DIAGNOSIS — ROW-33-SMTA (EE 3957): Q5 contact tell, row 33, Sm + Ta

## Census finding (PACKET-2, demo333 numbering)
Row 33 | Contact-noise fix | Si ✓ · So ✓ · Sm ✗ · To ✓ · Ta ✗ · Ti ✓ | NOT.
- Sm ✗: "The contact ring is a fixed 0xfff2b0, not a scent class." — `flashContactTell` built the ring's MeshBasicMaterial with the constant 0xfff2b0 whatever kind touched the fox.
- Ta ✗ (data-only): `tellRecipe("contact", kind)` carries `register: kind`, but nothing read it: the ring was the same torus (0.55 / 0.05 / 8 / 24) for every kind, and `q5StepContactFlashes` read the recipe with a fixed "husk".

## Already-complete check (EE 3957, live demo369 tree at exo 7b701e2)
Not complete: no `ROW33`/`row33` mechanism in game3.js or test3.mjs (grep count 0); the fixed hex stands at the ring's creation and the step's fixed "husk" read stands. Port proceeded.

## Design choices, grounded in the tree's own machinery
- Sm class source: `scentClassFor(kind)` (world.js, GROK-1B's SCENT_KIND_CLASS) and `SCENT_CLASSES[cls].hex` — the exact read Row 84's flash and Row B-1's defeat floater use. All 18 Q4 monster kinds are classed in that table, so every real contact resolves a frame; the frame answers null only for unclassed/garbage kinds, where the wiring keeps the shipped ring form (default material colour, 24 segments, full arc) rather than inventing a colour. S-DANGER cannot occur: it is a state overlay, absent from the kind table, and `row33ContactScentClass` additionally refuses any class marked `state` (the Row 84 read).
- Ta shape source: `shapeRecipe("monster:"+kind)` (the Rows 124/B-1 read) → family BEAST for every monster kind, so family alone cannot differentiate kinds — the differentiation is keyed to the frame's own per-kind fields: the silhouette key's trait count (segment count), the key's own size mark (×1.3 husk / ×0.6 smallone, parsed from the key itself, never a per-kind table written here), and the scent-class degree (arc notch). 13 distinct (segments, scale, arc) geometry tuples across the 18 kinds; the full frame (family, key, primitive) also rides the ring's userData, so the shape identity is readable in play even where two kinds share a geometry tuple.
- Verb: "RING" — the contact tell recipe's own treatment (`treatment: "ring"`), read off the recipe and upper-cased in the frame idiom, not a new GROK-1C verb invented for this row.
- The step's scale change: `q5StepContactFlashes` previously set the ring scale absolutely (1 → 1.6); the frame's ringScale must multiply that expansion or the Ta scale would be erased on the first step. The expansion factor and fade are unchanged in form — scale = frame scale × (1 + (1−k)×0.6) — so Ti (260 ms, ×1.6, 0.95×k fade) stands; PIN-R33-G pins the shipped forms on both trees.
- Kind change on a reused mesh: monster meshes are pooled per id; if a ring built for one kind is flashed by another kind, the old ring is removed and rebuilt with the new kind's geometry (geometry/material disposed) — otherwise the first kind's shape would persist under the second kind's colour.

## Scope held
Sm + Ta only. Si (flashContactTell at the contact seam), So (the contact noise at the seam), To (the kind-material impact sound) and Ti (the step's span/fade/expansion forms) mechanisms untouched except the two named wiring reads above; tellRecipe itself is byte-untouched; world.js untouched; no economy number moved.

## Named re-pins
None. P6/P8/P10/P12 Q5, P12 Q4 and all other guards pass unmodified on the final tree (4266/0 ×2). No porting fix was needed: the first ported run was already 4266/0.
