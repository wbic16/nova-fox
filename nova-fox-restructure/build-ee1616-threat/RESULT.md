# F-GAME-97 — Threat Presentation — RESULT (EE 1616–1618)

Evidence class: unit + build (hub-side, read-back from the committed tree). Played-path verdict is Will's on a carrying build; this producer did not stage, stamp, merge to exo, or contact awsbox.

## Identity
- Item: F-GAME-97 (facing, stance, approach dynamics) — fixture in ACCEPTANCE-FIXTURES.md, annotated BUILT-AWAITING-PLAYED-PATH at EE 1618.
- Branch / commit: `ee1616-threat-presentation` @ `09064dc7f2956cd953472d1856a60c7773873c50` (pushed, ls-remote verified == local HEAD; worktree tracked-clean).
- Tree: `builds/demo132` (copy of demo131) in hub worktree `~/nf-threat-ee1616` on aletheia-core.
- Delta base: exo `e63b21e324195fe35b9f1d90caf21d25129c533e` ("demo131: stamp NF_SHIP_EE:1616"). exo untouched by this build (ls-remote still e63b21e after push).
- Design: recorded BEFORE code as the "EE 1616 — DESIGN — F-GAME-97" entry in DEV-LOOP-LOG.md; MERGE REQUEST recorded as the "EE 1616 — MERGE REQUEST — F-GAME-97" entry in the same log.

## Deviation from the dispatch brief (named, not smoothed)
The brief expected exo head `e0d4a670` (demo126, NF_SHIP_EE:1603), tree demo131 as next free, and baseline 2121/0. Between dispatch and build, consumer EE 1614 landed THE MOSS + ExoSand PRESENCE FIX + F-GAME-45 as demo131 (`f726509`) and the EE 1616 ship stamped it (`e63b21e`). Following the brief's build-on-current-head rule: delta base demo131 @ e63b21e, producer tree demo132 (verified free across all hub worktrees), baseline 2177/0 (consumer EE 1614 gates, re-verified pre-edit in demo132: 2177 passed, 0 failed; demo132 index carried NF_SHIP_EE:1616 exactly once, inherited, not stamped).

## Named dynamics implemented
1. **FACING PASS** (world.js tick): per-tick `facedThisTick` discipline — the hunt branch's shipped `_turnMonster` marks the tick; any engaged/aggro monster not already turned (hold/fight in the disengage window, search-while-engaged) is turned toward the fox's cell by a dedicated pass before `_fightTick`. Cap MONSTER_TURN_RAD_PER_TICK untouched; never two turns in a tick. Stated bound: facing error ≤ 15° after a settle window of ceil(initialError / 25°) ticks for a stationary fox, and sustained ≤ 15° against a fox whose bearing rate is ≤ the cap.
2. **FLICKER TRANSIT FACING**: the hunt's single turn for a bursting flicker targets the fox's cell, not the captured burst target. Burst movement unchanged (pinned).
3. **CUTE-MOTION GATE** (game3.js): `cuteMotion` returns for `m.engaged` as well as `m.aggro` — an engaged mesh is never neighbour-turned or twirled away from its heading.
4. **THREAT STANCE** (world.js `monsterThreatStance` + game3.js syncMonsterMeshes): active iff (engaged || aggro) and outside the reengage hysteresis; wisp never; flicker active at zero terms (stillness doctrine); guardian × 0.5. Terms: THREAT_LEAN_RAD 0.18 (`mesh.rotation.z -=`, additive after F-GAME-95's tilt assignment point), THREAT_CROUCH_FRAC 0.12 (`mesh.scale.y *=`), THREAT_LEAN_SHIFT 0.14 (mesh position along heading). Never-engaged pose is the shipped pose term-for-term.
5. **COMMITTED LINE** (world.js hunt): aim cell = commit target captured from the fox's cell; re-capture only at fox displacement ≥ COMMIT_RECAPTURE_CELLS (2), COMMIT_TICKS (8) expiry, or range ≤ 2 cells (per-tick re-capture, direct aim as shipped). Non-flicker kinds only.
6. **STALKER'S PAUSE** (role "stalker" only): once per engagement, entering continuous distance band [5, 8] cells sets STALK_PAUSE_TICKS (3) at pace 0 through `_monsterMove` (brakes inside the accel model; facing keeps tracking); then the committed close resumes. Hunters never pause; flicker and guardian exempt.
State: `commitTx/commitTy/commitTicks`, `stalkPauseTicks/stalkPaused` — spawn-born, reset on engage birth and in `_disengage`.

## Guardian design correction (tested and reverted, on evidence)
The design entry proposed heading turns in the guardian's held states (telegraph/slam/exposed). Bisect (hub `~/gsim.mjs`, the F-GAME-61 reference-fight sim): demo131 ttk 65 / dmgTaken 47; demo132 with held-state turns ttk 59 / dmgTaken 59; with them removed, back to 65 / 47 exactly. The heading feeds rushDir (taken at wind) and the shadow-spit arc gate, so held-state turning is a rush/fight change, not presentation — it worsened the F-GAME-61 proxy and violated the brief's guardian constraint. Removed; a pin now holds the shipped no-turn behaviour. The guardian's F97 legs are stance (half terms) + shipped stalk/wind facing.

## Test evidence
- Pre-edit baseline (demo132, unmodified copy of demo131): **2177 passed, 0 failed**.
- Post-edit, pre-pin run: 2172 passed, 5 failed — the 4 stalker pace pins (pause cost, gx=14 vs 11 at 12 ticks) and F-GAME-61 (guardian turns, above). Both causes identified and addressed as recorded.
- Final (committed tree, re-run in the commit script): **2203 passed, 0 failed** — baseline 2177 + 26 new f97 checks, with the 4 named re-pins (below) inside the 2177's successors.
- `node --check` clean: world.js, game3.js, test3.mjs.
- `python3 build3.py`: full build succeeds — index.html (Full) 6,498,198 bytes; narration line unchanged ("38 beats embedded, 28 in manifest").
- Footprint vs demo131 (`diff -rq`): exactly world.js, game3.js, test3.mjs + regenerated _built_module3.mjs, index.html. Nothing else differs; no only-in files.

## The 26 new f97 pins
Facing (9): chase settle ≤15° in the stated window (80° off, 4 ticks); single-turn cap discipline; strafe sustain ≤15° after settle (bearing rate 10°/tick); hold-at-range facing via the pass ≤15° in 5 ticks; facing is not pursuit (holder does not move); flicker transit facing turns to the fox (error falls at the cap); flicker burst movement unchanged (captured target, px advances toward it); guardian held telegraph does not turn (F-GAME-76 guard); cuteMotion source gate.
Stance (7): never-engaged rest pose; engage terms exact (0.18/0.12/0.14); exits on disengage inside hysteresis while aggro still burns; Whistler active-at-zero; guardian half terms; wisp never; view-wiring source pin.
Approach (8): stalker pause triggers in the [5,8] band with the 3-tick count from the entry tick; pause plants the body (no closing displacement, count spent); pause once per engagement and the close resumes (gx < 14 after); hunter in the same band never pauses and keeps closing; commit holds under ±1-cell strafe; commit re-captures at ≥2 cells of fox movement; committed-line velocity deviation ≤10°; ceilings hold across pause/commit/chase in both modes (max |v| ≤ 1.939275 normal, ≤ 3.16875 hardcore).
Reset (2): disengage clears commit/pause/stance/latch; fresh spawn carries shipped presentation state.

## Named re-pins (4)
stratum / reach / pillar / moss "a stalker at normal pace — it closes and presses at the fox's side": arrival expectation unchanged (gx === 11) with the window extended twelve → fifteen ticks, titled in place with the cause ("F-GAME-97 re-pin: the stalker's pause spends three of the twelve"). Staging functions gained a `ticks` parameter (default 12); the snare legs in the same sections still run 12 ticks and pass unmodified. No other existing pin was modified.

## Constraint statement
F-GAME-42: no engage/disengage/re-engage constant or geometry changed; facing pass and stance respect the hysteresis window and the login guard. F-GAME-44: gates read, never written (no FIGHT_HEIGHT_TOLERANCE / front-hemisphere / _monsterEnterable / bubble line touched). F-GAME-51: accel model untouched; no desired velocity ever raised (commit changes the aim cell only; the pause only sets pace 0); ceilings hold at every tick (pinned, both modes). F-GAME-95 composition: stance lean is `-=` after the flinch's assignment point, crouch multiplies, shift adds — see the MR entry for the consumer note. F-GAME-96 composition: no strike/recoil/aggression surface touched; shared functions (_disengage, spawnMonster) gained independent adjacent lines only. Guardian (F-GAME-76): no steering/state/rush change (see the correction above).

## Producer discipline
Design before code ✓ (DEV-LOOP-LOG). Hub-side build ✓. Unit green ✓. MR in DEV-LOOP-LOG ✓. Fixture annotated ✓. No staging, no NF_SHIP_EE stamp (1616 inherited once from the copied tree), no merge to exo, no awsbox contact ✓.
