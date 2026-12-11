# MR-ENTRY — ROW-49-SMTA (EE 3980): Dopamine D1 score floater — Sm + Ta legs

- Branch: `ee3980-row49-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `f723dc5ec68b1ffd266e1785074af65af09f4708` (live NF_SHIP_EE:3979; working tree builds/demo369).
- Census: Row 49 (PACKET-3, demo333 numbering) NOT, missing Sm and Ta. Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** the D1 score floater was called with no class at all — it wore the stylesheet's fixed gold. The row's own M4 entry names what its rise is made of: mat blockname:CRYSTAL, seam "glimmer, as the collect tick" (DERIVED there). The block table resolves that stuff: `row49ScoreScentClass()` = `scentClassForBlock("CRYSTAL")` = S-GLIMMER, and `row49ScoreHex()` returns `SCENT_CLASSES["S-GLIMMER"].hex` (anchor #b8a0ff), state-marked classes refused, never a hand-written hex. In syncHud the frame is keyed on the line before the shipped floater call (the B-1 pending-seam idiom, so the shipped D1 lines stay byte-for-byte); the floater renderer consumes it and wears it — the floater's text colour is built from the frame's hex and its underline rides the shipped UI-accent rule for the class.
- **Ta (taste→shape):** the floater carried no shape assignment. Now `row49ScoreShapeFrame({gain})` resolves `shapeRecipe("credit", {twelfths})` through the M6 resolver, twelfths = the gain the floater announces capped at the glyph's 12 segments: verb FILL (the B-1 floater precedent — a floater shows a count, and the count fills its shape), family ANGULAR, primitive shield-hex, appendages facet-ring. The renderer draws it through the shipped M6 glyph path (`m6FloaterGlyph`, the B-1 drawing path) as a coinfloat-glyph span at the floater's head, tinted with the class hex and filled from the bottom to the frame's fillPct; the frame is recorded in lastFloaterShape49 and on the element's dataset (scentClass / shapeFamily / shapeVerb / silhouetteKey).
- **Placement:** pure block inside the Q4/M6 region after ROW45SMTA-END; pending seam beside the B-1 seam above the floater renderer; keying line in syncHud. See DIAGNOSIS.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4290 passed, 0 failed**.
- Ported final tree: **4298 passed, 0 failed ×2** (+8: PIN-R49-0..4, PIN-R49-G, PIN-R49-B, PIN-R49-BG).
- Fail-on-baseline (demo368): PIN-R49-0..4 FAIL by name, PIN-R49-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row49smta-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3979 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: every standing guard passes unmodified, including PIN-M5B-49 and the D1 pins (the shipped floater / press / touch lines are byte-identical) and the PIN-RB1 pins (the B-1 seam beside the new one stands).

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 49's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
