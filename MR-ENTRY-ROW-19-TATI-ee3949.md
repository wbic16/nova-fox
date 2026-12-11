# MR-ENTRY — ROW-19-TATI (EE 3949): BA-1 proving report "When a monster's touch lands" — Ta + Ti legs

- Branch: `ee3949-row19-tati` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `73ec5f24db03d1895baea69482f779205bf38d3b` (live NF_SHIP_EE:3947; working tree builds/demo369).
- Census: Row 19 (PACKET-1 line 25) NOT, missing Ta (data-only) and Ti. Si/So/To/Sm present as shipped and untouched.

## What lands
- **Ta (taste→shape):** ROW19TATI pure block in game3.js's Q4/M6 region. BA-1 named this section's shapeFamily ROUND but no glyph existed; now `row19ContactShapeFrame` resolves the M6 resolver's own ROUND shape — `shapeRecipe("heart-piece", {arcFraction})` → family ROUND (give, heal, CARRY), primitive "heart-arc", the descriptor's proportions {w:1, h:1} — and `row19RenderSection` draws it in the proving24 section at every report render: a disc (round outline) whose rise FILLs from the bottom up — verb FILL keyed in twelfths, one twelfth per monster touch landed this visit (the contact-noise count the section itself displays), gated on the section's own awake state (while the sound sleeps nothing is heard and nothing fills — this section's awake gate, its analogue of touchWoke). The element stamps dataset.shapeFamily / shapeVerb / primitive; `sec.dataset.family` still carries the family as data beside it. Named deviation from the brief's example: the twelfths are keyed through the ROUND heart-arc descriptor, not the ANGULAR credit descriptor (Row 17's family) — see DIAGNOSIS.
- **Ti (TIME):** the section keeps its OWN session record (row 32 / row 14 / row 15 / row 17 idiom: session-only, in memory, never stored). `ba1ContactNoteOpen` stamps the report's first opening this visit; `ba1ContactRenew` ticks once per standing 20 s poll (`ba1PollProving`, before its re-read); `ba1ProvingFacts` reads the record back as `contactTime` via `row19ContactTimeFrame` against the live epoch clock (`epochEE`). The descriptor gains two lines in the record's own numbers (age + opening epoch; renewals + next renewal in), and the section draws a phase bar filling across the seam. Honest by construction: `ba1CheckRecord` still answers null (PIN-BA1-5's verbatim guard stands) and the descriptor's first line still says the way has not been checked yet this visit — the record is the section's own opening/renewal, not an outside check.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4248 passed, 0 failed**.
- Ported final tree: **4258 passed, 0 failed ×2** (+10: PIN-R19-0..6, PIN-R19-G, PIN-R19-B, PIN-R19-BG).
- Fail-on-baseline (demo368): PIN-R19-0..6 FAIL by name, PIN-R19-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row19tati-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3947 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: PIN-BA1-5, P12 Q4 and every other guard pass unmodified; the Ti and Ta design choices were formed around the guards (see DIAGNOSIS).

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 19's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict — census headline would move 45/129 → 46/129).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
