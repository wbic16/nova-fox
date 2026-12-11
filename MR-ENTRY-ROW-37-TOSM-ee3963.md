# MR-ENTRY — ROW-37-TOSM (EE 3963): classifyStroke seam fix — To + Sm legs

- Branch: `ee3963-row37-tosm` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `572c38f4b796d828d72aba279823303040327037` (live NF_SHIP_EE:3961; working tree builds/demo369).
- Census: Row 37 (PACKET-2, demo333 numbering) NOT, missing To and Sm. Si/So/Ta/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** the stroke trail's colour was one fixed pale blue (`rgba(174,230,255,a)`) for every stroke. Now `row37TrailStrokeStyle(a)` colours every segment from the stroke's own GROK-1B class: the stroke is the rift-drawing act, and the vocabulary names the rift surface "small bright magic" — `scentSurfaceClass("rift")` = S-GLIMMER, the hex from `SCENT_CLASSES[cls].hex` (anchor #b8a0ff), never a hand-written hex, never a new surface row (SCENT_SURFACE_CLASS stays six). The shipped per-point fade alpha rides the class colour, so colour says what the stroke is while fade still says how old it is. The fixed literal is gone from game3.js entirely.
- **To (touch→sound):** M4_ROWS[37] records seam:null and its why stands (no kind, block or surface at a drawn stroke) — the record is not rewritten. Following the TV_TOUCH_ROWS precedent (rows 87/94), the row takes a table of its own in the shipped impact vocabulary: `row37TouchResolve(shape)` answers, for each classified shape only, material M8 "glimmer" (DERIVED: the shipped impact material for the bright magic the stroke is drawn in — the same class the Sm leg smells), action A7 "pickup", force 0.4, with a real impactRecipe. `row37Touch(shape)` sounds it at resolveGestureShape — the one site every classified stroke reaches on both draw paths — beside the row's shipped M5b press, records ROW37_SEAMS[37] and the frame in row37TouchLast, and counts in sfx.stats.r37TouchRows (the tvTouch idiom). Unclassified strokes never reach the site and stay silent.
- **Placement (named deviation):** the ROW37TOSM block stands with the gesture section, outside the Q4 region — P12 Q4's boundary guard bars impactRecipe/sfx calls from Q4 blocks, and this row's To leg is one. See DIAGNOSIS.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4266 passed, 0 failed**.
- Ported final tree: **4274 passed, 0 failed ×2** (+8: PIN-R37-0..4, PIN-R37-G, PIN-R37-B, PIN-R37-BG).
- Fail-on-baseline (demo368): PIN-R37-0..4 FAIL by name, PIN-R37-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row37tosm-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3961 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: P12 Q4, PIN-M5B-37 and every other guard pass unmodified.

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 37's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
