# MR-ENTRY — ROW-58-SMTA (EE 4015): F-GAME-96 struck monster recoils, Sm + Ta legs

- Branch: `ee4015-row58-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `6c3e14e83635b64f6a1c1ff3cd440414e5b499e1` (live NF_SHIP_EE:4013; working tree builds/demo369).
- Census: Row 58 (PACKET-3, demo333 numbering) NOT, missing Sm and Ta. Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** at a hit the only colour answer was the shared S-DANGER hit-heat (a state, shared by aggro and every hit), refused as INDIRECT for rows 55–59. The row's own M4 entry (M4_ROWS[58], fam M4-F1) names its material "kind": the recoiling thing itself, at the seam "the recoil set by the landed strike". The kind table resolves that stuff: `row58RecoilScentClass(kind)` = `scentClassFor(kind)` (husk S-EMBER, bouncer/guardian S-METAL, wisp S-COLD, smallone S-GLIMMER), and `row58RecoilHex()` returns `SCENT_CLASSES[cls].hex` (anchors #ffa726 / #ff5a00), state-marked classes refused, never a hand-written hex, no new table row added.
- **Ta (taste→shape):** the recoil squash was a silhouette change not routed through Q4/M6 (census). Now `row58RecoilShapeFrame({kind, streak})` resolves `shapeRecipe("monster:"+kind)` through the M6 resolver — family BEAST, the kind's own silhouette key, primitive monster-<kind> — verb FILL, keyed to the recoil's own quantity: the streak force the row's own M4 contact already reports for this recoil, force = min(1, 0.3 + 0.2 × streak), the very force the Q2 A3 recoil sound is struck with at the same event. Twelfths = round(force × 12) clamped 1..12 (streak 1 → force 0.5 → 6; streak 3 → 0.9 → 11; streak ≥ 4 → 1.0 → 12). NOTCH rejected (Row 124's mark cuts a struck body at a strike; the recoil is not a cut), TURN (a value shown on a token), SHRINK (consumed/eaten — the shipped squash is this row's Si, not its shape grammar), SPLIT (broken/spent); no sixth verb. The streak is read, never written; no recoil, damage or economy number moves.
- **Rendered on the recoil itself:** `row58StepRecoilHalo` runs per frame from syncMonsterMeshes beside the Row 55/56 halo steps. It resolves the frame only while the monster's recoilTicks last — the recoil's own lifetime — and draws one additive halo sprite per recoiling mesh, parented to the mesh so the halo rides the recoil's own offset + squash pose, tinted with the frame's class hex (Sm), scaled by the frame's FILL measure (Ta, `row58HaloScale`), opacity by the M3 distance law (`row58RecoilK`) while the recoil lasts, hidden when the recoil is spent. The frame is recorded on the mesh (`userData.recoilShape58` while recoiling, null at rest) and in the row's frame map, exposed by the `recoilShape58` play hook. An unclassed kind resolves no frame and renders exactly as before. See DIAGNOSIS for the named deviations from the Row 55/56/57 patterns.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4330 passed, 0 failed**.
- Ported final tree: **4338 passed, 0 failed ×2** (+8: PIN-R58-0..4/G/B/BG).
- Fail-on-baseline (demo368): PIN-R58-0..4 FAIL by name, PIN-R58-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row58smta-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:4013 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: every standing guard passes unmodified on the final tree, including PIN-M5-rows and the F-GAME-96 source pins (the recoil offset/squash lines, the A3 lines at both strike sites, and m4Touch(58) stand byte-identical).

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 58's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
