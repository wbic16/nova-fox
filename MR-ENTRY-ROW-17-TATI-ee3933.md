# MR-ENTRY — ROW-17-TATI (EE 3933): BA-1 proving report "The ladder and the purse" — Ta + Ti legs

- Branch: `ee3933-row17-tati` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `f2a87298c2df0d11914b74b3ada9392e0bbc39a4` (live demo372 archive, NF_SHIP_EE:3932; working tree builds/demo369).
- Census: Row 17 (PACKET-1) NOT, missing Ta (data-only) and Ti. Si/So/To/Sm present as shipped and untouched.

## What lands
- **Ta (taste→shape):** ROW17TATI pure block in game3.js's Q4/M6 region. BA-1 named this section's shapeFamily ANGULAR but no glyph existed; now `row17LadderShapeFrame` resolves the M6 resolver's own ANGULAR shape — `shapeRecipe("credit", {twelfths})` → family ANGULAR (hold, guard, MEASURE), primitive "shield-hex", the descriptor's proportions {w:1, h:1.15} and facet-ring appendage — and `row17RenderSection` draws it in the provingladder section at every report render: a ladder (two rails, rungs across) whose rise FILLs from the feet up — verb FILL keyed through the credit resolver's twelfths, one twelfth per twelfth of the ladder climbed (rungs yours of LADDER_RUNGS, the count the section itself displays), gated on a rung being yours (nothing earned fills nothing — this section's earned gate, its analogue of touchWoke). The element stamps dataset.shapeFamily / shapeVerb / primitive; `sec.dataset.family` still carries the family as data beside it.
- **Ti (TIME):** the section keeps its OWN session record (row 32 / row 14 / row 15 idiom: session-only, in memory, never stored). `ba1LadderNoteOpen` stamps the report's first opening this visit; `ba1LadderRenew` ticks once per standing 20 s poll (`ba1PollProving`, before its re-read); `ba1ProvingFacts` reads the record back as `ladderTime` via `row17LadderTimeFrame` against the live epoch clock (`epochEE`). The descriptor gains two lines in the record's own numbers (age + opening epoch; renewals + next renewal in), and the section draws a phase bar filling across the seam. Honest by construction: `ba1CheckRecord` still answers null (PIN-BA1-5's verbatim guard stands) and the descriptor's first line still says the way has not been checked yet this visit — the record is the section's own opening/renewal, not an outside check.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4231 passed, 0 failed**.
- Ported final tree: **4241 passed, 0 failed ×2** (+10: PIN-R17-0..6, PIN-R17-G, PIN-R17-B, PIN-R17-BG).
- Fail-on-baseline (demo368): PIN-R17-0..6 FAIL by name, PIN-R17-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row17tati-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3932 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: PIN-BA1-5 and every other guard pass unmodified; the Ti design was formed around PIN-BA1-5 (see DIAGNOSIS).

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 17's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict — census headline would move 44/129 → 45/129).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
