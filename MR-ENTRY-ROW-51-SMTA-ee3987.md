# MR-ENTRY — ROW-51-SMTA (EE 3987): ExoSand XS-2 sand skill, the set — Sm + Ta legs

- Branch: `ee3987-row51-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `f7cfb28932cb74ca6d0a76f667db2eb890f22c11` (live NF_SHIP_EE:3986; working tree builds/demo369).
- Census: Row 51 (PACKET-3, demo333 numbering) NOT, missing Sm and Ta. Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** at the set itself no GROK-1B class was ever resolved — the only scent near the row was row 111's placement glow (S-EARTH for sandstone at tryPlace), refused as INDIRECT for this row. The set's own product is named in world.js XS-3: the molten surface becomes GLASS. The block table resolves that stuff: `row51SetScentClass()` = `scentClassForBlock("GLASS")` = S-COLD, and `row51SetHex()` returns `SCENT_CLASSES["S-COLD"].hex` (anchor #c8d4e0), state-marked classes refused, never a hand-written hex. In trySandSet the frame is keyed on the line before the set floater call (the B-1/Row 49 pending-seam idiom); the floater renderer consumes it and wears it — the floater's text colour is built from the frame's hex and its underline rides the shipped UI-accent rule for the class.
- **Ta (taste→shape):** no M6 assignment existed for the sand skill. Now `row51SetShapeFrame({cells})` resolves `shapeRecipe("credit", {twelfths})` through the M6 resolver, twelfths = the number of cells that set into glass capped at the glyph's 12 segments: verb FILL (the B-1/Row 49 floater precedent — a floater shows a count, and the count fills its shape), family ANGULAR, primitive shield-hex, appendages facet-ring. The renderer draws it through the shipped M6 glyph path (`m6FloaterGlyph`, the B-1 drawing path) as a coinfloat-glyph span at the floater's head, tinted with the class hex and filled from the bottom to the frame's fillPct; the frame is recorded in lastFloaterShape51, on the element's dataset (scentClass / shapeFamily / shapeVerb / silhouetteKey), and exposed by the `sandSetShape51` play hook.
- **Placement:** pure block inside the Q4/M6 region after ROW49SMTA-END; pending seam beside the Row 49 seam above the floater renderer; keying lines in trySandSet, typeof-guarded in the Row 84 harness idiom (the melt-pins scope carries no floater seam). See DIAGNOSIS.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4298 passed, 0 failed**.
- Ported final tree: **4306 passed, 0 failed ×2** (+8: PIN-R51-0..4, PIN-R51-G, PIN-R51-B, PIN-R51-BG).
- Fail-on-baseline (demo368): PIN-R51-0..4 FAIL by name, PIN-R51-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row51smta-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3986 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: every standing guard passes unmodified, including PIN-MELT-3 (the typeof guard keeps the melt-pins harness scope, which carries no floater seam, from reaching the new lines) and the PIN-RB1 / PIN-R49 pins (their seams beside the new one stand).

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 51's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
