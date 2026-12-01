# PRODUCER DIAGNOSIS — demo75 touch/flip e2e failure set — EE 1376 (2026-11-28)

Diagnosis only, hub-side on aletheia-core. No fix implemented, no commit, no push, no stamp, no staging. One Jenkins build was triggered under the task's hypothesis rule (see §4): **nova-fox-e2e #63**, which decided hypothesis (c).

## Verdict

**Classification: (ii) test/harness artifact — exposed by the tuning delta's legitimate monster-movement changes. NOT a game regression in the flip/gravity/shift system, and NOT a tree-construction artifact.**

The 5-name set is **one failure plus a four-name cascade**:

1. The touch section's scripted crossing to Ashfall times out (`walk through rift to ashfall` 60 s + `touch crossing` 15 s). The fox never leaves Nova Prime.
2. Every subsequent touch/flip leg then runs in Nova, where the day's gravity shift is **already correctly spent** — the harness's own payload proves it: `gravityState() = {"dir":1,"known":4,"allowed":false,"correction":false}`. In Nova the flip button is *supposed* to be refused (one shift per realm per day; that is exactly why the suite crosses to a fresh realm first, cdp_test3.mjs touch preamble comment). So "flip button turns down", "lands on the new ceiling 17.0001" (= the fox's Nova ground height, still upright), "correction window stands open", and "second flip refused" all fail deterministically as downstream consequences of the single crossing timeout. There is no independent flip defect.

**The flip system itself is proven working in the very same runs, minutes earlier, through the keyboard path** (console #60/#63, all `ok`): `G flips the realm's gravity (per-world memory, feedback #25)`, `the fox lands on the new ceiling`, `F-2 correction: the window stands open over the fox's own fresh shift`. All gravity/shift unit pins also pass (unit 1314/0 on the tuned tree, incl. the F-1/F-2 correction pins in test3.mjs).

**What is NOT established:** the micro-mechanism by which the scripted W-walk stalls in the tuned state (see §5). The harness logs no fox position/yaw/rift/transit/death state at this timeout — the check's payload is only the final realm string `"nova"`. Naming a more specific mechanism would be smoothing over an evidence gap.

## 1. Jenkins evidence (builders-token REST GETs, hub-side; consoles in /tmp/nf1376/console{59,60,61,62,63}.txt on aletheia-core)

| Build | Tree | Result | Summary | Touch set |
|---|---|---|---|---|
| #59 | builds/demo74 (untuned + Flicker) | SUCCESS | 265/0 | all pass |
| #60 | builds/demo75 (tuned only) | FAILURE | 260/5 | 5 names, first run |
| #61 | builds/demo75 | FAILURE | 257/8 | same 5 + ladder trio flake |
| #62 | builds/demo74 (tuned + Flicker) | FAILURE | 257/8 | same 5 + ladder trio |
| **#63 (this tick)** | **builds/demo73 (tuned, original tracked tree)** | **FAILURE, 257/8, duration 456,775 ms** | same 5 + ladder trio | identical |

Console excerpts (#60, identical in #61/#62/#63):

```
.. timeout waiting for: walk through rift to ashfall
.. timeout waiting for: touch crossing
FAIL  the touch tests cross to Ashfall (a fresh realm for the flip button) nova
  ok  touch: a world-owned probe point exists for the drag legs
  ok  touch: the first touch raises the touch controls
  ok  touch: the stick walks the fox
  ok  touch: a drag on the world turns the fox
  ok  touch: the jump button jumps
.. timeout waiting for: touch flip
FAIL  touch: the flip button turns down upside down
.. timeout waiting for: ceiling landing (touch)
FAIL  touch: the fox lands on the new ceiling 17.0001
FAIL  touch: the correction window stands open over the fox's own fresh shift {"dir":1,"known":4,"allowed":false,"correction":false}
FAIL  touch: a second flip is refused — the realm's shift is spent for today (demo10) {same payload}
  ok  touch: a drawn triangle opens the bridge rift, and spends the arming   <- rift system works, later in the same section
```

A sorted check-name diff of #59 vs #60 shows **the 5 touch names are the only differences in the entire run** — every prior check (including 10+ rift crossings: guide, drawn triangle, standing door, veer, slope, pocket) passes identically in both.

Runner mechanics (read from /var/lib/jenkins/nova-fox-e2e-runner.sh): the job serves `file:///home/wbic16/nf-repo/<TREE>/index.html` with a fresh Chrome profile and runs the tree's own `cdp_test3.mjs` (sed-adapted copy). The harness file is byte-identical across demo73/demo75 (sha256 `205d5f66…`).

## 2. The tuning diff — ebd9b62..b6550d4 (hub ~/nf-repo; full diff /tmp/nf1376/tuning.diff, 2,592 lines)

9 files, +1523/−177, all inside builds/demo73. Logical sources: `world.js` +260/−39, `game3.js` +11/−1, `test3.mjs` +441/−19 (unit pins only); the rest are regenerated artifacts (`index.html`, `_built_module3.mjs`, `lite.html`, assets phext/manifest).

Every game-code change is monster movement/combat, F-GAME-41/42/43/44:

- `world.js`: FAMILIAR_RANGE_CELLS 48→24; RISE_MIN_CELLS 34→56 (rises land 56–66 cells out); new DISENGAGE_TICKS=10, REENGAGE_TICKS=30 / REENGAGE_CLOSE_CELLS=18, DISENGAGE_HARD_MULT=1.5, PURSUIT_CAP_CELLS=2, MONSTER_TURN_RAD_PER_TICK=25°, MONSTER_STRIKE_ARC_RAD=±60°, LOGIN_GUARD_TICKS=60; heading state (`angleWrap`, `turnHeadingToward`, `headingAimCell`, `facingErrorRad`, `monsterMeshYaw`); hunt steps run along the heading aim cell instead of the old intercept point; Nova scroll-spawn placement clearing (no Nova monster placed within 24 cells of Arrival; relocation via `mx2/my2` hash salts, spawn suppressed if no cell clears); login guard (`armLoginGuard`, gates engage/hunt/fight/rise while held); `_disengage`; F-GAME-44 minimum separation in `_monsterStep` (a step never lands on the fox's cell — monster steps only); guardian stalk through the same capped heading; strike damage gated on facing arc.
- `game3.js` (3 hunks only): `sub.armLoginGuard(...)` at spawn and in `respawnAtArrival`; monster mesh yaw from heading in `syncMonsterMeshes`.

**Negative evidence (grep of the full diff):** no hunk touches gravity/flip/shift (`flipGravity`, `gravityCorrection`, `gravityState`), the rift/tunnel/transit code (`openRift`, `beginTransit`, `transitStep`, `ensureTunnelsForLink`), the instrument/chord path (`playNote`/`playChord`), player movement/speed, spawn position, or `cdp_test3.mjs` at all. Hypothesis (a) — tuning changed a shared constant/function the flip logic uses — is **excluded by the diff**: the flip logic and the tuning delta share no function or constant. Hypothesis (b) — tuning changed animation/timing the e2e waits depend on — no timing constant in the player/rift path changed; the only new clock is the subspace monster tick behaviour.

## 3. What the failing checks assert (cdp_test3.mjs, tuned demo73)

- Touch preamble (~line 1369–1377): closes the board, sends keys `1`,`4`,`9` (bridge tune → `openRift` plants a ring in front of the fox at his current ground/yaw, game3.js `openRift`/`riftEnd`), then `walkThroughRift("ashfall")` = hold W and poll `state.realm === 'ashfall'` for up to 60 s (cdp_test3.mjs:150). The check itself then waits 15 s more. **The preamble does not position the fox**: no teleport, no yaw set. It inherits wherever the preceding sections left him — the strike-hint sections end wherever the guardian (the Shadow) was last met and felled (`meetShadow` teleports the fox to the guardian's *current* position), followed by minutes of idle board/economy/ladder/viewer sections.
- Flip legs (~1459–1485): tap `#t-flip` → wait `gravDir === -1` (20 s); wait `pos.y > 40` (ceiling = Ashfall vault); assert `gravityState().correction === true`; tap again → correction restores `gravDir === 1`, `allowed === false`, comms shows "Correction". All of these presuppose the fox is in Ashfall with a fresh day. In Nova they cannot pass, by design of the game's own daily-shift rule (game3.js `flipGravityHere` ~7696: `correction = !dailyOpen && !unlocked && gravityCorrection(...)`; refusal toast "This realm's gravity has already been shifted today").
- "17.0001" in the ceiling FAIL name is the check's payload: the fox's actual `pos.y` in Nova, upright on the ground — i.e. he never flipped and never left the ground plane. "known:4" = 4 gravity records known in Nova (the day's shift among them).

The harness already knows this crossing pattern is fragile: `crossHomeToNova` (cdp_test3.mjs, A2-HARNESS fix batch #4) exists precisely because a blind tune+W-walk from an uncontrolled position intermittently fails — it teleports to the Arrival meadow (8,8), re-plays the tune, holds W with early-abort detection (dead fox / folded rift), and retries up to 3 times. The touch preamble uses none of that robustness.

## 4. Hypothesis (c) — tree-construction artifact: DECIDED, excluded

- demo75 in ~/nf-repo is byte-identical to demo73: `diff -rq builds/demo73 builds/demo75` empty; sha256 of index.html (`0cea899c…`), world.js (`9e7ffe84…`), cdp_test3.mjs (`205d5f66…`) identical in both trees.
- The placed-copy method itself passed in #59 (demo74 placed copy, 265/0).
- **Decisive run this tick: Jenkins nova-fox-e2e #63 (queue item 645, TREE=builds/demo73, PORT=9535, builders-token REST, exactly one trigger) — FAILURE 257/8 with the identical 5 touch names + ladder trio, duration 456,775 ms.** The tuned content in its original, tracked, committed tree fails identically. The failure follows the tuning *content*, not the copy, the tree name, or the placement route.

## 5. Attribution and the open micro-mechanism

What tuning changed that can move this specific leg (hypothesis (d), narrowed): the touch crossing is the **only** crossing in the suite that starts from an uncontrolled fox position/facing — every other `walkThroughRift` call site is preceded by harness positioning (teleports/guide path). The fox's end position for the touch preamble is set by the strike-hint sections, whose geography is monster-position-dependent (`meetShadow` finds the guardian wherever its stalk has taken it), and tuning rewrote exactly that movement: guardian stalk now runs through the capped-heading/no-intercept path (world.js guardian tick + `_turnMonster`), Nova monster placement around Arrival changed, and engaged monsters now disengage/re-engage on new radii. Any of these can leave the fox (or his rift ring / bore mouth) somewhere the blind 60 s W-hold cannot complete — e.g. facing geometry, a bore whose mouth the fox's line misses (`transitStep`: straying `|lat| > 3` or `along < -2` aborts the transit and disarms the ring), or a death folding the rift (rift leash, game3.js `riftStep`: dist > RIFT_RANGE=30 folds it). **Which of these fired is not established** — the console carries no position/death/rift state for this leg, and no instrumented run was performed. This does not block the fix below, because the fix is at the harness layer that is fragile regardless of which tuned-state detail trips it; but if the fix's author wants the micro-cause first, the named next experiment is: **one Jenkins run with an instrumented harness copy (HARNESS= a diag variant added to a scratch tree) that logs `state.pos`, `state.yaw`, `!!state.rift`, `!!state.transit`, `state.dead`, `state.hp` every 5 s during the touch crossing** — that log decides wall/shaft vs death vs bore-miss in a single run.

Player-facing read: no evidence any player-visible system is broken. A player re-aims, re-opens the rift, or walks around; the game's flip, rift, transit, and daily-shift rules all demonstrably work in the same runs. This is a scripted-path fragility that the tuning's intended behaviour changes (monsters move and stand differently — the point of F-GAME-41..44) exposed. It should not be "fixed" by reverting or weakening tuning.

## 6. Recommended fix (for a BUILD tick — NOT done here)

Harness-only, in `cdp_test3.mjs` (the tree's e2e harness), touch section preamble (~lines 1369–1377):

1. Replace the bare `key 1/4/9 + walkThroughRift("ashfall")` with the harness's own established robust pattern, mirroring `crossHomeToNova`: teleport the fox to a known meadow position in Nova first (`NOVA_FOX3.teleportTo(8, 8)` — the Arrival meadow the home-crossing helper uses), settle, then play 1-4-9 and walk with the same retry discipline (up to 3 attempts; abort an attempt early on `state.dead` or a folded rift — `!state.rift && !state.transit` after ~4 s).
2. No game-code change (`world.js`/`game3.js` untouched); no test-expectation change — every existing check name and assertion stays as-is, including the flip/correction legs, which should then run in Ashfall as designed.
3. Re-gate via Jenkins only (job nova-fox-e2e on the fixed tree): expected outcome if this diagnosis is right — the 5 touch names pass and the set reduces to at most the known ladder trio flake. If the crossing still times out from the controlled Arrival start, the diagnosis reopens at §5's instrumented experiment and the charge moves back toward a real transit/game defect.

Consumer implication: the demo75 gate failure should be re-charged from "consumer build / tuning" to this harness item; tuning v2 (b6550d4, already landed on exo) and the Flicker MR (e648ae6) are both blocked only by this harness fix + a consumer re-gate, not by any game change.

## Evidence in this directory

diag1.out (exo head, tuning log/stat, demo73↔demo75 diff), diag2.out (Jenkins #59–#62 api + consoles + touch FAIL context), diag3.out (failing-check source locations; flip/correction code locations), diag4.out (touch section source), diag5.out (walkThroughRift/crossHomeToNova source; tuning hunk index), diag6.out (world/game tuning diffs; #59↔#60 check-name diff), diag7.out (suite geography before the touch section), diag8.out (memory-screen/Arrival context; openRift locations), diag9.out (openRift/beginTransit source), diag10.out (minimum-separation + tunnel locations), diag11.out (ensureTunnelsForLink/transit state sites), diag12.out (transitStep source), diag13.out (strike/contact sections; TUNNEL_LEN/RIFT_RANGE), diag14.out (console heads; runner invocation), diag15.out (Jenkins runner script), diag16.out (_playerCell/chord/tick greps), diag17.out (keyboard flip legs passing in failing runs; demo73↔demo75 hashes), trigger73.out (queue 645 → build #63), poll63.out (#63 FAILURE 257/8, identical set). Hub-side scratch: /tmp/nf1376/ (tuning.diff, world.diff, game.diff, console59–63.txt, j*.json).
