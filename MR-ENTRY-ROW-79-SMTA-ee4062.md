# MR-ENTRY — Row 79 Sm+Ta (EE 4062, producer)

Branch `ee4062-row79-smta` — one commit, producer stage only (not merged, not shipped).

Row 79 — Prince ear-flick trigger wiring — was NOT, missing exactly Sm and Ta (census PACKET-4):

- **Sm (was none):** no row-79 assignment existed. Now the flick resolves its own class at its own event: `row79FlickScentClass()` = `scentClassFor("mesa")` = S-STONE (GROK-1B's kind table — the Prince is the mesa; no new row), hex from SCENT_CLASSES (#d9a441), state-marked refused, no hand hex — fired in syncPrince at the flick itself, beside the row's So.
- **Ta (was none):** `row79FlickShapeFrame` resolves the flick's shape through the M6 resolver — `shapeRecipe("monster:mesa")` → family BEAST, primitive "monster-mesa", silhouette key "low, wide, flat-topped cap" (the mesa's own GROK-1C key) — verb TURN, turn keyed through the credit resolver to the feature's own quantity: the shipped ear angle itself (flicking → turn 0.55 rad; at rest → 0). `row79StepFlick` draws a flat-cap glyph on the Prince's own mesh (material colour = the frame's class hex, rotation.x = the frame's TURN measure, standing only while a flick stands); frame recorded in `row79FlickLast`, on the mesh (`userData.row79Shape`), and exposed by the `princeFlick79` hook.

Named, NOT fixed by this port: the census's touch defect — `m4Touch(79, {kind: "prince"})` passes a non-existent kind (the Prince is "mesa"), so materialForKind falls back to M1 instead of the mesa's M3. The line stands byte-identical (guard PIN-R79-G); fixing it is a separate To item for a later run — see DIAGNOSIS.

Pins: PIN-R79-0..4/G/B/BG (+8). Ported 4392/0 ×2 (final, after two comment-only fix passes). Fail-on-baseline vs demo368: PIN-R79-0..4 FAIL by name, PIN-R79-G PASS. `node --check` clean; `build3.py --lite` rc=0; producer tree unstamped (NF_SHIP_EE:4060 ×1). Note for the consumer gate: the as-run baseline read 4383/1 with sole failure P12 Q4 (GUARD, boundaries) — traced to an "sfx." string inside the Q4 block (P12 bans "sfx." there); the port's own header initially carried one such string, removed in fix pass B, after which the tree passes 4392/0 ×2 and a direct scan of pristine HEAD's Q4 block shows none of P12's banned patterns. Full account in the producer RESULT.

Consumer: merge, unit gate (expect 4392/0), Jenkins once, stamp, archive both homes, deploy.sh only, Gumroad, wiki-sync, work measure, Rule 18 re-score of Row 79, retire branch.
