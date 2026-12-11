# MR-ENTRY — ROW-45-SMTA (EE 3973): F-GAME-83 attack animation half size — Sm + Ta legs

- Branch: `ee3973-row45-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `1de52a57a6cb3d98c268d3357f768a3e3ed21578` (live NF_SHIP_EE:3971; working tree builds/demo369).
- Census: Row 45 (PACKET-3, demo333 numbering) NOT, missing Sm and Ta. Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** the swing wore no scent class — the swoosh arc's colour was a fixed pale blue from its creation. Now the swing resolves its own class at its own start: GROK-1B names no surface row for "sword" (no new surface row added), so the swing takes the vocabulary's metal surface class — `row45SwingScentClass()` = `scentSurfaceClass("coin")` = S-METAL (the metal purse; the sword is metal gear, its collect tick M4 metal in Q2's own line), and `row45SwingHex()` returns `SCENT_CLASSES["S-METAL"].hex` (anchor #ffa726), state-marked classes refused, never a hand-written hex. `row45SwingFire()` at showSwing sets the swoosh arc's colour from the frame's hex; the frame step re-sets it every frame.
- **Ta (taste→shape):** Q4's "sword" recipe was codified at the table level but `shapeRecipe("sword")` was never called at the swing. Now `row45SwingShapeFrame(swing)` resolves it through the M6 resolver at the swing, keyed to the swing's own clock (swingT over the 0.26 s sweep): verb TURN (the shipped arc sweep −0.7 → +1.2 rad), family POINTED, primitive blade-guard-grip, appendages guard/grip, proportions drawn at the half-size scale (ATTACK_ANIM_SCALE × (0.8 + swingT × 0.5), × 1.35 when charged — the shipped scale expression factored through the frame). `row45StepSwingArc()` in the swing frame loop draws it every frame: rotation.z = frame.turn, scale = frame.arcScale (× shipped lance 1.5), opacity = frame.opacity, colour re-set from frame.hex; the frame is recorded in swingShape45 and on the arc's userData.
- **Placement:** pure block inside the Q4/M6 region after ROW43SMTA-END (Row 43 placement); wiring with showSwing and the swing frame loop. See DIAGNOSIS.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4282 passed, 0 failed**.
- Ported final tree: **4290 passed, 0 failed ×2** (+8: PIN-R45-0..4, PIN-R45-G, PIN-R45-B, PIN-R45-BG).
- Fail-on-baseline (demo368): PIN-R45-0..4 FAIL by name, PIN-R45-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row45smta-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3971 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: every standing guard passes unmodified. First ported run read 4289 passed / 1 failed — P12 Q4 (boundaries) tripped on the pure block's header comment naming the shipped swing noise with its player call spelling (the guard bars that spelling from Q4 blocks); the comment was reworded, no leg code changed, and the final tree passes all guards unmodified.

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 45's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
