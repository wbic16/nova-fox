# DIAGNOSIS — Row 24 So+To+Sm+Ta (EE 4742, producer: claude-ashfall-haven, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-2, demo333)
Row 24 — F-GAME-51 monster acceleration motion — NOT, missing So, To, Sm, Ta. Si ✓ and Ti ✓ (the continuous kinematics, rendered through the interpolated position) stand and are not rebuilt. M4_ROWS[24]: `seam: null`, "nf_state exposes integer cells and the game exposes no per-contact speed at the strike seam; force-by-speed would be invented".

## Record check (EE 4742)
- `cadence/CADENCE.md` shipped-live table: no ship books row 24 (the "→ 24" in Ship 7 is a running count, not the row). The only F-GAME-51 mentions in the tree are the shipped mechanism itself (world.js kinematics, and the view's continuous-position read). **No landing found for any of the four legs.**
- grep in base game3.js for `ROW24|row24|accelVoices|r24Accel`: 0 hits before this port.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved. Branch `ee4742-row24-sotosmta` cut from it.

## The quantity, and why the M4 "no per-contact speed" record is now answerable
F-GAME-51's own integrator (world.js `_monsterMove`) keeps every body's continuous velocity `m.vx, m.vy`, in cells per MONSTER_TICK_MS (650 ms) tick. Every move clamps it to `MONSTER_SPEED_CEILING` (normal 1.939275 = 0.65 × FOX_RUN_SPEED_CELLS). So a per-contact speed exists without inventing anything.

The strike seam is `checkMonsterContact` (game3.js). A body within the contact band must dwell 350 ms, and then the blow lands through `hurtPlayer`, followed by the recoil `_monsterStepBack`.

**Measured at arrival, not at the blow.** During the dwell the body presses into the fox's cell, which the F-GAME-44 bubble refuses, and the integrator then zeroes the blocked velocity component (world.js: "if nothing is enterable … the velocity zeroes"). The recoil kick rewrites the velocity afterwards. The honest per-contact speed is therefore **the speed the body arrived with**, sampled by `row24Arrive(m)` at the touch that opens the dwell (the `contactDwell.set` line), and carried to the landed blow. Sampling at the blow instead would read about 0 on nearly every contact. I caught this before committing and fixed it.

- **Measure:** frac = min(1, |v| / MONSTER_SPEED_CEILING); twelfths = round(12·frac).
- **M4_ROWS[24]** stays `seam: null`, byte-identical (guard-pinned). The row seams itself with its own record ROW24_TOUCH (the Row 7/37/63 own-record precedent). Its "why" is now outdated, but correcting a guard-pinned shipped record is the consumer's call.

## Per-leg evidence (all four keyed to that one quantity)

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **So (NEW)** | game3.js `row24VoiceHz(twelfths)` + `playRow24Voice(kit, f)` (ROW24SOTOSMTA pure block, :7839). A falling swish through the shipped `kit.tone`, pitched on the realm WHISTLE table extended through octaves from WHISTLE_BASE_HZ/4 (the scentPadHz construction) at degree = twelfths: 220 Hz at rest, 987.8 Hz at the ceiling. Its peak (0.04 + 0.08·frac), decay (0.10 + 0.18·frac) and downward slide (−0.4·hz·frac) all grow with speed. Counted in `sfx.stats.accelVoices24`. Not contactNoise, not hurt, not any M4/M5 seam (pinned). | A monster touches the fox (dwell opens → `row24Arrive`, :20558), stays 350 ms, and the blow lands (`state.hp < before`) → `row24Contact(m, arrival…)` (:20571) → voice. |
| **To (NEW)** | `playRow24Touch(kit, f)` with own record `ROW24_TOUCH` = {A1 strike, force 0.15 + 0.6·frac}, on the striking kind's material (`materialForKind`; bouncer M4, husk M1, …), through `sfx.impactSound`. Counted in `sfx.stats.r24AccelTouches`. | Same landed blow → `row24Contact`. |
| **Sm (NEW)** | The acceleration belongs to the striking body itself: `row24ScentClass(kind)` = `scentClassFor(kind)` (GROK-1B kind rows; state-marked refused). The hex comes only from SCENT_CLASSES, with no hex literal in the block (pinned). Drawn on **the striking body's own mesh** as its speed streak (`row24StepStreak`, ROW24-RUNTIME :20453), a child of the monster mesh and distinct from the Row 55/56/58/59 halos. Drawn at `SCENT_UI_ALPHA_MAX` and fading over one MONSTER_TICK_MS after the blow. | `syncMonsterMeshes` (every frame) → `row24StepStreak(m, mesh, now)` (:17987, beside the facing write). |
| **Ta (NEW)** | `row24ContactFrame(kind, speed, ceiling, dx, dz)` resolves `shapeRecipe("monster:" + kind)` through the M6 resolver: family **BEAST** with the kind's own silhouette key. Verb **FILL**: 12 streak segments trailing behind the body against its arrival velocity, with the first `twelfths` lit (the speed in twelfths of the ceiling) and the rest faint. At rest the streak lies back along the fox→body line with 0 lit. Readable in play through `accelShape24` (:32242). | Same as Sm. |

## Design choices and rejected alternatives
1. **Speed at the blow instant:** REJECTED after inspection. It is zeroed by the bubble during the dwell; arrival speed is the contact's own quantity (see above).
2. **The fox's own speed:** REJECTED. F-GAME-51 is *monster* acceleration motion, and the brief keys the legs to the striking body.
3. **Forcing M4_ROWS[24]:** REJECTED. The own record is the precedent, and the shipped record is guard-pinned unedited.
4. **A hand-picked "fast" scent class:** REJECTED ("colour must not lie"). The class is the striking kind's own, and the speed is carried by the shape's FILL and the sound, not the colour.
5. **Reusing the Q2 contactNoise or the hurt sound for So:** REJECTED. Those are neighbours' sounds (Q2/hurt). The swish is new and keyed only to the speed.

## Named deviations and risks
- **Only landed blows sound and draw:** a ward-deflected or invulnerable contact does not (that matches the shipped "a landed hit is an event" rule in the same branch). The arrival record is overwritten at the next dwell.
- **Slow arrivals are common:** a body that creeps up arrives slow, so many contacts read low twelfths. That is the measure being honest. A rushing guardian or a flicker burst reads high.
- **Hardcore ceiling:** the measure reads the active `MONSTER_SPEED_CEILING` (a live binding in the concatenated build), so under the hardcore ceiling the same speed reads a lower fraction. No mode UI exists today.
- **Baselines not obtained:** demo363 and demo368 are not on this node or in any git ref, and the hub is down. demo306/316/320/324/326/329/330/331/345 were restored from the local ref `ee3272-row65-ta` (untracked); demo356 was already present. So PIN-R24-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine origin/exo 448a64f `game3.js` with the same world.js. PIN-R24-0..5 FAIL by name and PIN-R24-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, and browser automation is barred. Evidence is the code path plus executing pins: the pure block is extracted and run, and the runtime wiring is string-pinned.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369, baselines as above)
- Pristine (origin/exo 448a64f, recorded at EE 4731 on a clean restore; base unmoved): **4571 passed / 77 failed**. All 77 belong to the baseline-absent set.
- This tree, final code, run 1: **4578 / 78**. Run 2: **4578 / 78**, identical failure set. Delta: +7 passes (PIN-R24-0..5, G) and +1 fail (PIN-R24-B, baseline absent); otherwise identical to pristine (diffed).
- TEST-stage fixes (pre-commit): (a) PIN-R24-5 first sliced `checkMonsterContact` against an earlier marker in the file; the slice now cuts at the function's own end (test only). (b) The arrival-speed change above (game code), with PIN-R24-5 updated to pin it. The suite counts above are from after both fixes.
- `node --check` passes on game3.js, test3.mjs and row24sotosmta-pins.mjs. NF_SHIP_EE appears once, still `NF_SHIP_EE:4517`. Loader rebuilt with `build3.py --lite`. world.js is untouched.
