# MR-ENTRY — ROW-60-SMTA (EE 4025): Modularization step 1, Sm + Ta legs

- Branch: `ee4025-row60-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `cbd2f514e55e09b891d1e794a1d270040df398d6` (live NF_SHIP_EE:4023; working tree builds/demo369).
- Census: Row 60 (PACKET-3, demo333 numbering) NOT, missing Sm and Ta. Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** the only colour was a fixed S-GLIMMER border on the menu section's chrome, refused by the census as not the feature's scent (and the descriptor routes around GROK-1B's music-tint bar, `musicTint: null`). The feature's own stuff is named by its own touch: the modules recipe's touch material is M8, "glimmer". Touch and smell agree on what a thing is in this tree — IMPACT_BLOCK_MATERIAL names CRYSTAL as the M8 block and GROK-1B's block table names CRYSTAL S-GLIMMER — so `row60ModulesScentClass()` = `scentClassForBlock("CRYSTAL")` = S-GLIMMER and `row60ModulesHex()` returns `SCENT_CLASSES[cls].hex` (anchor #b8a0ff), state-marked classes refused, never a hand-written hex, no new table row added. Every module row now carries the resolved class name; ba2AppendSection's shipped row branch draws each row's border from `scentUiAccent(row.scent)` and records `dataset.scent`, and the section glyph's fill wears `scentUiAccent(frame.scentClass)` at the UI-accent cap. The descriptor itself stays hex-free with `musicTint` still null — the music-tint bar (PIN-BA2-4) stands, and no class colour touches the marker or phase bar.
- **Ta (taste→shape):** `shapeFamily: "FIGURE"` landed only as `sec.dataset.family` — data-only, no glyph drawn for the module rows. Now `row60ModulesShapeFrame({modules})` resolves the section's own FIGURE shape through the M6 resolver — `shapeRecipe("figure", {id: "modules"})`, family FIGURE, primitive "figure", the descriptor's archetype and appendages (the Row 15 idiom) — verb FILL, keyed to the feature's own liveness measure: the pieces standing of the pieces listed, in credit twelfths (23/23 → 12, half → 6, none → 0). TURN rejected (a value shown on a token), SHRINK (consumed/eaten), NOTCH (stale/owed — row 14's build-age mark), SPLIT as the frame verb (broken/spent); no sixth verb. Each module row also carries its shape-state mark through BA2_VERB_GLYPH, the parts rows' own idiom: standing = place/FILL (■), not found = break/SPLIT (◩), drawn by the shipped MARK branch with `dataset.glyph` recorded.
- **Rendered on the menu surface itself:** `row60RenderSection` runs from ba2AppendSection for the modules section at every render — ba2RenderWorld at open and the 250 ms ba2PollWorld (the row's Ti) while the menu stands open — and draws the figure glyph (head, body, appendage arms) whose rise fills by the frame's FILL measure, its fill wearing the frame's class (Sm). The frame is recorded in `row60ModulesShapeLast` and on the glyph (dataset shapeFamily/shapeVerb/archetype/scent), exposed by the `modulesShape60` play hook. Garbage facts resolve no frame and the section renders exactly as before. See DIAGNOSIS for the named deviations and the one named re-pin (PIN-R14-4).

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4346 passed, 0 failed**.
- Ported final tree: **4354 passed, 0 failed ×2** (+8: PIN-R60-0..4/G/B/BG).
- Fail-on-baseline (demo368): PIN-R60-0..4 FAIL by name, PIN-R60-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row60smta-pins.mjs, row14-ti-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:4023 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- One named re-pin: PIN-R14-4 (EE 4025, in row14-ti-pins.mjs) — normQ6/strip excuse exactly Row 60's two recipe lines and one renderer call line, nothing else. Every other standing guard passes unmodified, including PIN-BA2-4 (music-tint bar) and PIN-BA2-1/2/5/6.

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 60's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
