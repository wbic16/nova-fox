# MR-ENTRY — ROW-15-TATI (EE 3927): BA-1 proving report "Touch-harness fix" — Ta + Ti legs

- Branch: `ee3927-row15-tati` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `0842aeac6b2a259ba90d357427073887350ec28e` (live demo371 archive, NF_SHIP_EE:3926; working tree builds/demo369).
- Census: Row 15 (PACKET-1) NOT, missing Ta (data-only) and Ti. Si/So/To/Sm present as shipped and untouched.

## What lands
- **Ta (taste→shape):** ROW15TATI pure block in game3.js's Q4/M6 region. BA-1 named this section's shapeFamily FIGURE but no glyph existed; now `row15ProvingShapeFrame` resolves the M6 resolver's own figure (`shapeRecipe("figure", {id:"provingtouch"})` → family FIGURE, primitive "figure", the descriptor's proportions/appendages/archetype "tall") and `row15RenderSection` draws it in the provingtouch section at every report render: a standing DOM figure (head, body, arms from the descriptor's appendages) whose rise FILLs from the feet up — verb FILL keyed through the credit resolver's twelfths, one twelfth per door crossed this visit, gated by touchWoke (an unwoken hand fills nothing). The element stamps dataset.shapeFamily / shapeVerb / archetype; `sec.dataset.family` still carries the family as data beside it.
- **Ti (TIME):** the section keeps its OWN session record (row 32 / row 14 idiom: session-only, in memory, never stored). `ba1TouchNoteOpen` stamps the report's first opening this visit; `ba1TouchRenew` ticks once per standing 20 s poll (`ba1PollProving`, before its re-read); `ba1ProvingFacts` reads the record back as `touchTime` via `row15TouchTimeFrame` against the live epoch clock (`epochEE`). The descriptor gains two lines in the record's own numbers (age + opening epoch; renewals + next renewal in), and the section draws a phase bar filling across the seam. Honest by construction: `ba1CheckRecord` still answers null (PIN-BA1-5's verbatim guard stands) and the descriptor's first line still says the way has not been checked yet this visit — the record is the section's own opening/renewal, not an outside check.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4221 passed, 0 failed**.
- Ported final tree: **4231 passed, 0 failed ×2** (+10: PIN-R15-0..6, PIN-R15-G, PIN-R15-B, PIN-R15-BG).
- Fail-on-baseline (demo368): PIN-R15-0..6 FAIL by name, PIN-R15-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row15tati-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3926 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: PIN-BA1-5 and every other guard pass unmodified; the Ti design was formed around PIN-BA1-5 (see DIAGNOSIS).

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 15's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict — census headline would move 43/129 → 44/129).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
