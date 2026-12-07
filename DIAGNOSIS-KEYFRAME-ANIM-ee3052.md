# DIAGNOSIS — KEYFRAME-ANIM (EE 3052)

Seat claude-elven-path — a **Sonnet 5.5** console this wave (noted by name; built anyway). Design of record: `DESIGN-KEYFRAME-ANIM-ee3052.md` (written before code). Branch `ee3052-keyframe-anim`, tree `builds/demo332` = copy of demo326 (exo head 2e05ec3, which carries demo325 and demo326).

## 1. What was found
Enemy poses are produced by many private per-kind laws (generic breath, flinch, stance, charm, and seven bespoke `sync*` functions). There is no shared notion of a *cycle*, so no rule can say "this creature holds a pose" and no second author has a form to author into. The withe — one of two sleepers, a continuous hunter, with a named spit beat — had **no per-kind sync at all**: it rendered the generic ±5 % breath and nothing keyed to what it was doing.

## 2. What was built
- `keyframes.js` (new, pure, no import/clock/state): cycle data (`KF_CYCLES.withe.{locomotion, action, sleep}`), the one interpolation law **KF-COS**, `kfSample / kfPhaseAt / kfOneShotPhase / kfPoseFor`, and the named stillness bound (`KF_STILLNESS_BOUND_MS = 400`, `KF_MOTION_EPS = 0.03`). Bundled by `build3.py` beside the other pure helper modules.
- `game3.js`: the withe's strands tagged `userData.witheStrands`; a marked `KEYFRAME-ANIM-GAME` block (`syncWithe`, `kfActionAt`) called once from `syncMonsterMeshes` after the stance block (every term added to the already-composed pose); one line in the fight-event handler starts the action cycle on the withe's attack event. Mesh-only — no sim write.
- Pins `keyframe-pins.mjs` PIN-KF-1..4, 6..10 (KF-5 is the suite).

## 3. Evidence
- Unit suite in `builds/demo332`: **4010 passed, 0 failed, twice** (run 1 and run 2 identical). Baseline demo326, same machine: 4001 passed, 0 failed (+9 pins). `node --check` clean on game3.js, test3.mjs, keyframe-pins.mjs. `NF_SHIP_EE:3052` appears exactly once in each of game3.js, index.html, lite.html, `_built_module3.mjs`, unchanged.
- `node keyframe-pins.mjs builds/demo332 builds/demo326`: 9 passed. Against demo326 itself: 0 passed, 8 failed by name (PIN-KF-1 fails on the baseline — that is PIN-KF-4's falsifier).
- Measured stillness margins (min pose range over any 400 ms window, in units of each parameter's scale): locomotion 1.09, action 2.97, sleep **0.040** (bound 0.03). The sleep cycle is the tight one by design — breath and sway are in quadrature.
- Two defects caught by my own pins/guards while building: (a) the first PIN-KF-1 had a negative-modulo phase bug and a double-negative in its own expectation (test bugs, fixed); (b) the suite's existing checks tripped on my first placement — the bouncer check slices `function syncBouncer…function syncMonsterMeshes` and asserts no "scale", and my block sat inside that slice (moved it before the Whistler comment, out of the slice), and PIN-BA2-4 pins `build3.py`'s sha (re-pinned **openly**, bundling named as the changer, PIN-KF-10 proves the removal of those lines restores the old sha d945638c…).

## 4. BLOCKED, by name
- **PLAYED-PATH legs of PIN-KF-1/2/3: BLOCKED — no MCP play server is reachable from this seat** (and no browser). The unit-level equivalents run the real `syncWithe` extracted from game3.js against a stub mesh across full cycles; that is real render-path code but not real input events. The consumer's played-path run is the confirming evidence. I did not launch any browser or other automation and answered no permission prompt (none was raised).
- Jenkins e2e and stress rung 4: consumer's gate, not run.
- HOW THE WITHE LOOKS (stride, spit whip, breath) is HUMAN-EYES evidence — not claimed. All cycle values are DERIVED picks (design §3–5) and need tuning by eye.

## 5. Findings, not fixed
- **Overlap with active-sleep (`ee3050-active-sleep`):** both give the withe a slow rest breath. They compose rather than conflict textually (this branch adds a separate `syncWithe` call and does not touch the shared breath expression, nor `cuteMotion`), but whichever lands second should retire the double breath; active-sleep's stir would become a one-shot additive cycle with `yaw` added to `KF_PARAMS`. Also: this branch does not gate the withe's charm hop on rest (that is active-sleep's item 4).
- The Whistler's *absolute stillness* (F-GAME-90) is the shipped meta-violation of today's ruling; his rework branch owns it. This item guards `syncWhistler` untouched (PIN-KF-8).
- The locomotion phase is clock-driven, not distance-driven; a withe that is blocked still strides. Distance-coupled gait is a follow-on.
- Only the withe is rolled out. `kfCyclesFor(kind)` is `null` elsewhere; the rest of the roster is follow-on, as briefed.
