# MR-ENTRY — ROW-59-SMTA (EE 4020): F-GAME-97 threat presentation (first form), Sm + Ta legs

- Branch: `ee4020-row59-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `acef2c1cb1c4a5a51c98663ecd7e6c58b78fd8ae` (live NF_SHIP_EE:4018; working tree builds/demo369).
- Census: Row 59 (PACKET-3, demo333 numbering) NOT, missing Sm and Ta. Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** at a threat the only colour answer was the shared S-DANGER hit-heat (a state, shared by aggro and every hit), refused as INDIRECT for rows 55–59. The row's own M4 entry (M4_ROWS[59], fam M4-F1) names its material "kind": the threatening thing itself, at the seam "the first authored hit from each monster id". The kind table resolves that stuff: `row59ThreatScentClass(kind)` = `scentClassFor(kind)` (husk S-EMBER, bouncer/guardian S-METAL, wisp S-COLD, smallone S-GLIMMER), and `row59ThreatHex()` returns `SCENT_CLASSES[cls].hex` (anchors #ffa726 / #ff5a00), state-marked classes refused, never a hand-written hex, no new table row added.
- **Ta (taste→shape):** the stance lean and crouch were silhouette changes not routed through Q4/M6 (census). Now `row59ThreatShapeFrame({kind, stance})` resolves `shapeRecipe("monster:"+kind)` through the M6 resolver — family BEAST, the kind's own silhouette key, primitive monster-<kind> — verb FILL, keyed to the stance's own quantity: the threat commitment, leanRad / THREAT_LEAN_RAD (0.18, world.js's own stance constant). A full stance commits 1 → 12 twelfths; the guardian's rooted half stance (THREAT_STANCE_BOSS_FACTOR 0.5) commits 0.5 → 6; the crouch and shift ratios agree because the stance scales all three terms by the same factor. Twelfths = round(commitment × 12) clamped 1..12. NOTCH rejected (Row 124's mark cuts a struck body at a strike; a threat stance is not a cut), TURN (a value shown on a token), SHRINK (consumed/eaten — the shipped crouch is this row's Si, not its shape grammar), SPLIT (broken/spent); no sixth verb. The stance is read, never written; no stance, damage or economy number moves.
- **Rendered on the stance itself:** `row59StepThreatHalo` runs per frame from syncMonsterMeshes beside the Row 55/56/58 halo steps. It resolves its frame only while the monster's threat stance holds (its own pure monsterThreatStance read, active) — the stance's own lifetime — and draws one additive halo sprite per presenting mesh, parented to the mesh so the halo rides the stance's own lean/crouch/shift pose, tinted with the frame's class hex (Sm), scaled by the frame's FILL measure (Ta, `row59HaloScale`), opacity by the M3 distance law (`row59ThreatK`) while the stance lasts, hidden when the stance ends. The frame is recorded on the mesh (`userData.threatShape59` while presenting, null at rest) and in the row's frame map, exposed by the `threatShape59` play hook. An unclassed kind — and the Whistler (flicker), whose active stance carries every motion term at zero, so its commitment is 0 — resolves no frame and renders exactly as before. See DIAGNOSIS for the named deviations from the Row 55/56/58 patterns.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4338 passed, 0 failed**.
- Ported final tree: **4346 passed, 0 failed ×2** (+8: PIN-R59-0..4/G/B/BG).
- Fail-on-baseline (demo368): PIN-R59-0..4 FAIL by name, PIN-R59-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row59smta-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:4018 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: every standing guard passes unmodified on the final tree, including PIN-M5B-59 and the F-GAME-97 source pins (the stance pose lines, the signatureVoice rising-edge line, and m4Touch(59) stand byte-identical).

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 59's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
