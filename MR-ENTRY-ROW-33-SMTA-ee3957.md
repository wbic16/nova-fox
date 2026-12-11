# MR-ENTRY — ROW-33-SMTA (EE 3957): Q5 contact tell "Contact-noise fix" — Sm + Ta legs

- Branch: `ee3957-row33-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `7b701e25cde25a2112506d4b403c0e680bc3e402` (live NF_SHIP_EE:3954; working tree builds/demo369).
- Census: Row 33 (PACKET-2, demo333 numbering) NOT, missing Sm and Ta (Ta data-only). Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** ROW33SMTA pure block in game3.js's Q4/M6 region. The contact ring's colour was one fixed pale gold (0xfff2b0) for every kind. Now `row33ContactShapeFrame(kind)` takes the contacting kind's GROK-1B scent class from the tree's own machinery — `scentClassFor(kind)` (world.js SCENT_KIND_CLASS) and the hex from `SCENT_CLASSES[cls].hex`, the Row B-1 defeat-floater / Row 84 read — never a hand-written hex, and never S-DANGER (the kind table holds no state class; a state-marked class answers null). `flashContactTell` creates the ring material with the frame's hex, re-sets a live ring's colour from the frame at every flash, and records the class on the ring's userData (`scentClass`, plus `row33Kind`). The fixed constant is gone from game3.js entirely.
- **Ta (taste→shape):** the contact recipe's register — the contacting kind itself — is finally read. `row33ContactShapeFrame(kind)` resolves the tree's own M6 shape for the kind, `shapeRecipe("monster:"+kind)` → family BEAST, the kind's one-line silhouette key, its monster-<kind> primitive (the Rows 124/B-1 read), and keys the ring's drawn form to the frame: TorusGeometry segment count = 12 per silhouette-key trait (stratum 12 … guardian 48), ring scale = the key's own size mark where it carries one (husk ×1.3, smallone ×0.6, unmarked kinds 1), arc notch = the kind's scent-class degree in tens of degrees. A ring built for another kind is rebuilt. The frame (shapeFamily, silhouetteKey, shapeVerb "RING" — the tell's own treatment, read off the recipe) is recorded on the ring's userData and in `row33ContactShapeLast`. `q5StepContactFlashes` now reads `tellRecipe("contact", ring.userData.row33Kind || "husk")` — the flash's actual kind, not the fixed "husk" — and expands around the frame's own scale; the 260 ms span, the 0.95×k fade and the ×1.6 expansion stand byte-for-byte in form (Ti untouched).

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4258 passed, 0 failed**.
- Ported final tree: **4266 passed, 0 failed ×2** (+8: PIN-R33-0..4, PIN-R33-G, PIN-R33-B, PIN-R33-BG).
- Fail-on-baseline (demo368): PIN-R33-0..4 FAIL by name, PIN-R33-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row33smta-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3954 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: P6/P8/P10/P12 Q5, P12 Q4 and every other guard pass unmodified.

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 33's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
