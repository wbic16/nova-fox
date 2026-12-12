# MR-ENTRY — Row 82 Sm+Ta (EE 4069, producer)

Branch `ee4069-row82-smta` — one commit, producer stage only (not merged, not shipped).

Row 82 — Snapshot / persistence engine — was NOT, missing exactly Sm and Ta (census PACKET-4):

- **Sm (was none):** no row-82 assignment existed. Now the snapshot resolves its own class at its own event: `row82SnapshotScentClass()` = `scentClassForBlock("GLASS")` = S-COLD (GROK-1B's block table — the row's own M4 material is blockname:GLASS, the glass shutter; no new row), hex from SCENT_CLASSES (#c8d4e0), state-marked refused, no hand hex — fired in recordSnapshot at the snapshot itself, beside the row's So and To.
- **Ta (was none):** `row82SnapshotShapeFrame` resolves the snapshot's shape through the M6 resolver — `shapeRecipe("credit", {twelfths})` → family ANGULAR, primitive "shield-hex", facet-ring appendage — verb FILL, twelfths keyed to the feature's own quantity: the snapshot index's own growth (one twelfth per snapshot taken, capped at twelve; the count rides the frame uncapped). `row82DrawSnapshot` draws a floater in the #coinfloat layer (glyph clipped to the shield-hex form by m6FloaterGlyph, filled from the bottom by the frame's FILL measure in the frame's class hex, snapshot count as its text); frame recorded in `row82SnapshotLast` and exposed by the `snapshot82` hook.

Rejected, named in DIAGNOSIS: a kind-table class (no kind), a new surface-table row (the block table already names the carrier), S-DANGER hit-heat (shared state overlay), S-GLIMMER borrowed from the rift surfaces, a monster: BEAST frame, cap-200 keying, and drawing on a Q6 render surface instead of at the event.

Pins: PIN-R82-0..4/G/B/BG (+8). Fail-on-baseline vs demo368: PIN-R82-0..4 FAIL by name, PIN-R82-G PASS. `node --check` clean; `build3.py --lite` rc=0; producer tree unstamped (NF_SHIP_EE:4066 ×1). Test counts and hashes: see the producer RESULT.

Consumer: merge, unit gate, Jenkins once, stamp, archive both homes, deploy.sh only, Gumroad, wiki-sync, work measure, Rule 18 re-score of Row 82, retire branch.
