# MR-ENTRY — ROW-56-SMTA (EE 4000): F-GAME-93 F1 aggro truth, Sm + Ta legs

- Branch: `ee4000-row56-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `f74e7c059352dba29015b394207f57e2f393c2d4` (live NF_SHIP_EE:3999; working tree builds/demo369).
- Census: Row 56 (PACKET-3, demo333 numbering) NOT, missing Sm and Ta. Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** at the aggro flip no GROK-1B class was ever resolved for this row — the only colour answer was the shared S-DANGER aggro/hit heat (a state, shared by aggro and every hit), refused as INDIRECT for rows 55–59. The row's own M4 entry names its material "kind": the aggroed thing itself. The kind table resolves that stuff: `row56AggroScentClass(kind)` = `scentClassFor(kind)` (husk S-EMBER, bouncer/guardian S-METAL, wisp S-COLD, smallone S-GLIMMER), and `row56AggroHex()` returns `SCENT_CLASSES[cls].hex` (anchors #ffa726 / #ff5a00), state-marked classes refused, never a hand-written hex. `row56AggroFlip` fires at the aggro flip in syncMonsterMeshes — on the line following the row's own m5Seam(56) press line (that line is pinned byte-exact by the standing PIN-M5-rows guard; the recorder keeps its own rising edge, so the following line may run every frame and still answers once per flip), typeof-guarded in the harness idiom. Per frame, `row56StepHalo` (from syncMonsterMeshes) draws one additive halo sprite per aggroed mesh, tinted with the frame's hex, opacity from the M3 distance law while aggro holds, hidden when aggro drops. An unclassed kind answers null and draws nothing.
- **Ta (taste→shape):** no M6 assignment existed for aggro. Now `row56AggroShapeFrame({kind, aggroCount})` resolves `shapeRecipe("monster:"+kind)` through the M6 resolver — family BEAST, the kind's own silhouette key, primitive monster-<kind> — verb FILL, keyed to the row's own quantity: the live count of aggro monsters in the realm at the flip (the F1 readout's own head-line count), capped at the frame's 12 segments, fill = twelfths of the count. The halo stands fuller as the count fills (row56HaloScale), and the frame is recorded on the mesh (userData.aggroShape56) and exposed by the `aggroShape56` play hook. NOTCH was rejected: Row 124's mark cuts a struck body at a strike, not at an aggro flip. TURN (a value shown on a token), SHRINK (consumed/eaten), SPLIT (broken/spent) rejected; no sixth verb. FILL is not owned at this event — Row 30's admission at the same edge is a touch, not a shape. The count is read, never written; no aggro or economy number moves.
- **Placement:** pure block inside the Q4/M6 region after ROW55SMTA-END; runtime block (recorder, halo step) before ROW55-RUNTIME; step call beside Row 124's strikeNotch record in syncMonsterMeshes. See DIAGNOSIS.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4314 passed, 0 failed**.
- Ported final tree: see RESULT.md (PIN-R56-0..4/G/B/BG green).
- Fail-on-baseline (demo368): PIN-R56-0..4 FAIL by name, PIN-R56-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row56smta-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3999 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: every standing guard passes unmodified on the final tree. One fix pass was needed on this item's own wiring (not on any guard): the first ported run was 4321 passed / 1 failed, the sole failure PIN-M5-rows, whose exact-text pin of the m5Seam(56) line the first port's in-line wiring broke; the wiring moved to the following line (scripts/fix56.py, named in DIAGNOSIS).

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 56's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
