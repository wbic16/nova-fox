# MR-ENTRY — ROW-43-SMTA (EE 3968): F-GAME-85 water cue — Sm + Ta legs

- Branch: `ee3968-row43-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `bda0f64d4b02ec90440c66350ae27191e2d4c8d5` (live NF_SHIP_EE:3966; working tree builds/demo369).
- Census: Row 43 (PACKET-3, demo333 numbering) NOT, missing Sm and Ta. Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** the cue wore no scent class — the WATER feature's S-WATER halo is that feature's presence, spillover the census refused. Now the cue resolves its own class at its own event: GROK-1B names no surface row for water/river (no new surface row added), so the cue takes the vocabulary's block class for its stuff — `row43WashScentClass()` = `scentClassForBlock("WATER")` = S-WATER, and `row43WashHex()` returns `SCENT_CLASSES["S-WATER"].hex` (anchor #6888e8), state-marked classes refused, never a hand-written hex. The ripple ring at the fox's feet is built in that hex and re-set from the frame per fire.
- **Ta (taste→shape):** the cue's strength — the M2 carrier the census found data-only (1 at entry/pulse, cooling on the 120 ms thermal tick) — now drives a rendered shape through the M6 resolver itself: `row43WashShapeFrame(cue)` keys `shapeRecipe("credit", {twelfths})` to the strength → verb FILL, family ANGULAR, fill in twelfths. `row43StepWashRipple(now)` (stepWater, beside stepWaterLife) draws it every frame: the ring's arc is thetaLength = fill × 2π (geometry rebuilt when filledSegments moves), its scale is the frame's rippleScale (0.7 → 1.5 across the fill), its opacity rides the cooling strength, each wade pulse re-fires it at the fox, and it hides when the cue cools out. The frame is recorded in washShape43 and on the ring's userData.
- **Placement:** pure block inside the Q4/M6 region after ROW102-END (Row 33/66/102 placement); wiring with stepWater. See DIAGNOSIS.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4274 passed, 0 failed**.
- Ported final tree: **4282 passed, 0 failed ×2** (+8: PIN-R43-0..4, PIN-R43-G, PIN-R43-B, PIN-R43-BG).
- Fail-on-baseline (demo368): PIN-R43-0..4 FAIL by name, PIN-R43-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row43smta-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3966 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: every standing guard passes unmodified.

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 43's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
