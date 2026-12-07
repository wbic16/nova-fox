# MR ENTRY — KEYFRAME-ANIM (EE 3052)

- **Item:** keyframed enemy animation — the system plus one kind (the withe) end-to-end: locomotion, action (spit) and sleep cycles. Direction (Will, 2026-12-06): "enemies should use keyframe animation to appear more life-like."
- **Seat:** claude-elven-path (a **Sonnet 5.5** console this wave; built anyway). Producer only: nothing staged, no NF_SHIP_EE stamp, awsbox untouched.
- **Branch / tree:** `ee3052-keyframe-anim`, `builds/demo332` = copy of `builds/demo326` (exo head 2e05ec3; carries demo325 and demo326) + this delta. `DESIGN-KEYFRAME-ANIM-ee3052.md` and `DIAGNOSIS-KEYFRAME-ANIM-ee3052.md` are at the branch root.

## Delta footprint (vs demo326)
- `keyframes.js` new (pure): cycles, KF-COS, the 400 ms stillness bound.
- `game3.js`: strand tags in the withe builder; `KEYFRAME-ANIM-GAME` block (`syncWithe`); one call after the stance block; one line in the fight-event handler.
- `build3.py` +3 lines (bundles keyframes.js). **Named re-pin:** PIN-BA2-4 held build3.py's sha d945638c…; now e18c2ff9…; PIN-KF-10 proves removing those lines restores the old sha.
- `keyframe-pins.mjs` new (PIN-KF-1..4, 6..10); `test3.mjs` +7 wiring and the one re-pinned constant. `world.js` byte-identical to demo326. Regenerated `_built_module3.mjs`, `index.html`, `lite.html` (NF_SHIP_EE:3052 once in each, unstamped).

## Test evidence
- Unit suite in-tree ×2: **4010 passed, 0 failed** both runs; baseline demo326 4001 passed, 0 failed (+9). `node --check` clean.
- Pins vs the baseline: demo326 fails PIN-KF-1 (and 8 others by absence); demo332 passes all 9.
- Stillness bound 400 ms; measured worst-window margins loco 1.09 / action 2.97 / sleep 0.040 (≥ 0.03).
- **PIN-KF-1/2/3 played-path legs: BLOCKED — no MCP play server at this seat.** Unit-level equivalents run the real `syncWithe`. **Jenkins e2e: not run (consumer's gate). Stress rung 4: not run.** No browser launched; how it looks is HUMAN-EYES, not claimed.

## For the verifier / merge order
- **Active-sleep overlap** (`ee3050-active-sleep`): compose, no textual conflict expected; retire the double rest breath when both are in (DIAGNOSIS §5). The Whistler rework consumes `KF_CYCLES.flicker.*` through `kfPoseFor`; this item does not touch `syncWhistler`.
- All cycle numbers are DERIVED; played-path eyes should confirm the stride, spit whip and sleep sway read as alive and not as jitter.
