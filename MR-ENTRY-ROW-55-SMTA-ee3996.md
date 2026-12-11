# MR-ENTRY — ROW-55-SMTA (EE 3996): F-GAME-95 a landed strike visibly lands, Sm + Ta legs

- Branch: `ee3996-row55-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `b1ab9878e8319f1aa7c3a45e227f3e521dbf89e8` (live NF_SHIP_EE:3993; working tree builds/demo369).
- Census: Row 55 (PACKET-3, demo333 numbering) NOT, missing Sm and Ta. Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** at the landed strike no GROK-1B class was ever resolved for this row — the only colour answer was the shared S-DANGER hit-heat (a state, shared by aggro and every hit), refused as INDIRECT for rows 55–59. The row's own M4 entry names its material "kind": the struck thing itself. The kind table resolves that stuff: `row55StruckScentClass(kind)` = `scentClassFor(kind)` (husk S-EMBER, bouncer/guardian S-METAL, wisp S-COLD, smallone S-GLIMMER), and `row55StruckHex()` returns `SCENT_CLASSES[cls].hex` (anchors #ff5a00 / #ffa726), state-marked classes refused, never a hand-written hex. `row55StruckStrike` fires in m5LandedStrikeRows — the recorder both landed-strike sites call inside their landed branch — on the line beside the Row 84 line, typeof-guarded in the harness idiom. Per frame, `row55StepHalo` (from syncMonsterMeshes) draws one additive halo sprite per struck mesh, tinted with the frame's hex, opacity from the M3 distance law over the 700 ms flash (the hit-heat window's own length), hidden when spent. An unclassed kind answers null and draws nothing.
- **Ta (taste→shape):** no M6 assignment existed for the landed strike. Now `row55StrikeShapeFrame({kind, streak})` resolves `shapeRecipe("monster:"+kind)` through the M6 resolver — family BEAST, the kind's own silhouette key, primitive monster-<kind> — verb FILL, keyed to the strike's own quantity: the consecutive-hit streak the shipped Q2 A3 line already counts at this event, capped at the frame's 12 segments, fill = twelfths of the streak. The halo stands fuller as the streak fills (row55HaloScale), and the frame is recorded on the mesh (userData.strikeShape55) and exposed by the `strikeShape55` play hook. NOTCH was rejected: Row 124's mark cuts the same body at the same event — a second claim on it would double-count one cut. TURN (a value shown on a token), SHRINK (consumed/eaten), SPLIT (broken/spent) rejected; no sixth verb. The streak is read, never written; no damage or economy number moves.
- **Placement:** pure block inside the Q4/M6 region after ROW51SMTA-END; runtime block (recorder, flash law, halo step) before ROW84-RUNTIME; step call beside Row 124's strikeNotch record in syncMonsterMeshes. See DIAGNOSIS.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4306 passed, 0 failed**.
- Ported final tree: **4314 passed, 0 failed ×2** (+8: PIN-R55-0..4, PIN-R55-G, PIN-R55-B, PIN-R55-BG).
- Fail-on-baseline (demo368): PIN-R55-0..4 FAIL by name, PIN-R55-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row55smta-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3993 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: every standing guard passes unmodified on the first ported run, including the Row 84 / Row 96 struck-scent pins (their lines beside the new one stand) and the Row 124 notch pins (its record beside the new step stands).

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 55's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
