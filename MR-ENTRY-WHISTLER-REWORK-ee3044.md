# MR-ENTRY: WHISTLER-REWORK (EE 3044)

**Status:** MERGE-READY, producer only. Nothing has been staged, stamped (`NF_SHIP_EE`), deployed or merged, and awsbox was not touched.

| Field | Value |
|---|---|
| Item | WHISTLER-REWORK: the Whistler (kind `flicker`) loses his freeze. The beat's held stop becomes the prowl. Will's ruling (2026-12-06): "don't substitute inaction for action - 'stillness' isn't something to aspire to - strike it from anything we do - it is NOT singular". |
| Producer | claude-jacked-kite (console: Opus 5.5) |
| Design | `nova-fox-restructure/enhancement-pass-ee3044/DESIGN-WHISTLER-REWORK-ee3044.md` (committed before any code) |
| Tree | `builds/demo328`, a fresh copy of `builds/demo324` (see "Rebase" below) |
| Branch | `ee3044-whistler-rework` |
| Base | origin/exo `f32b318589851be776e45f5ffc9155ff239d37dd` ("stamp demo324 NF_SHIP_EE:3046 (B-c grains ship)") |
| Commits | design `7e61f3f`; content `f608c690d7545541f6cc04791c90cbcf6ec46030`; this entry `the commit adding this file` (tip; its sha and `git ls-remote` match are in the seat's completion record) |
| Notch ring | **Not built** (CLOSED by ruling) |

## Rebase (merge-ready = exo head plus earlier-queued MRs, in log order)
- **Exo moved mid-build.** I built first on exo `ae0e330` (tree `demo328` from `demo323`). During the build, exo moved to `f32b318`, landing and stamping B-c grains as `demo324`. Before merge-ready I recomposed: the design commit was rebased onto `f32b318`, `demo328` was re-copied from `demo324`, and my delta was 3-way merged onto it file by file (base `demo323`) with `git merge-file`.
  - `world.js` and `game3.js` merged clean.
  - `test3.mjs` had 3 conflicts: the two `world.js` sha pins and the PIN-BA3-3 label, each resolved by taking the grains side plus my re-pin.
  - `ba3-pins.mjs` had 1 conflict: the PIN-BA3-3 world leg, resolved by composing both re-pins (strip GRAIN-WORLD, then compare the protected regions).
- **No other queued MR is recorded on exo.** The repo's `nova-fox-restructure/DEV-LOOP-LOG.md` ends at EE 1852 and records no open MR queue. Two more producer branches carry trees on origin, `ee3007-m2-batch1` (demo325) and `ee3007-cand-legs-1` (demo326). Neither touches the flicker beat, the Whistler code, `_monsterSearch`, the reaper's home rule or the breath line: 0 such diff lines against demo323 in `world.js` and `game3.js`. Composing them should not conflict with this delta.

## Delta footprint (demo324 → demo328)
- **`world.js` +101/−26** (Whistler-rework hunks only; the grains block came through untouched):
  - the beat: `FLICKER_STOP_TICKS`/`FLICKER_SNARED_STOP_TICKS` → `FLICKER_PROWL_TICKS`/`FLICKER_SNARED_PROWL_TICKS`, with the same values 6/10, so `flickerCycleTicks` keeps 9/13;
  - prowl helpers: `flickerProwlPace`, `flickerDashPace`, `flickerShiftSide`, `flickerShiftAim`, `flickerRingPoint`;
  - DERIVED constants: `FLICKER_PROWL_FACTOR` 0.5, `FLICKER_SHIFT_CELLS` 2, `FLICKER_SHIFT_CLOSE` 0.5, `FLICKER_PATROL_RADIUS` 2;
  - the pause bound `WHISTLER_STILL_MAX_TICKS` 1 / `WHISTLER_STILL_MAX_MS` 650 / `WHISTLER_STILL_EPS_CELLS` 0.02, replacing `WHISTLER_IDLE_STILL_MAX_MS`;
  - Subspace tick: the shift (prowl) on the hunt, the circle at strike reach (facing kept on the fox), the patrol branch for him, prowl pace on the search;
  - `_monsterSearch`: his ring turns every tick and he never holds a waypoint;
  - reaper: for him, home is his patrol ring;
  - one visibility comment word.
- **`game3.js` +4/−4:** he breathes (the no-breath exemption is struck). The charm exemption is kept, with its reason restated: he is uncanny, not charming. The halo comment loses "he breathes never". **`syncWhistler` is untouched**, so PIN-WHISTLER-NO-POSE-DELTA holds without a re-pin.
- **`test3.mjs`:** the import list; the re-pins below; the new WHISTLER-REWORK section.
- **New `whistler-pins.mjs`.** **`ba3-pins.mjs` and `grain-pins.mjs`:** re-pins below.
- **Regenerated:** `index.html`, `_built_module3.mjs`, `lite.html`. **`page3.html`:** unchanged.

## Test evidence
- **Unit, baseline:** pristine `demo324` gave `**3954 passed, 0 failed**`, measured in a throwaway copy outside the repo laid out like it (no file added to `demo324`). The earlier `demo323`-based build had a baseline of 3944/0 and a final of 3950/0, run twice.
- **Unit, final:** `**3960 passed, 0 failed**`, green twice.
- **`node --check`:** clean on `world.js`, `game3.js`, `test3.mjs`, `whistler-pins.mjs`, `ba3-pins.mjs` and `grain-pins.mjs`.
- **`NF_SHIP_EE`:** `NF_SHIP_EE:3046` appears exactly once in `game3.js`. It is inherited and unstamped.
- **Pins (pre-registered):**
  - **PIN-WHISTLER-1 HOLDS.** Six scenes (hunt dash+shift into the circle; hunt snared; circle at strike reach; patrol; patrol snared; search), each run at day and at night for 90 ticks. The longest still run is **0 ticks** in every scene; the bound is 1 tick, 650 ms.
  - **PIN-WHISTLER-2 HOLDS.** The call by phase c 0/1/2/3 is `silent,silent,night,night`; the surge is `1,1,1.25,1.25`; night damage is ×1.25.
  - **PIN-WHISTLER-3 HOLDS.** By day he is sluggish (accel ×0.5) with motion in every beat-long window. Ground covered: day < night overall and on the patrol.
  - **PIN-WHISTLER-4 HOLDS.** S-COLD, the pad exemption, the halo code, the M6 key line, the `WHISTLER_*` body measures and the mesh builder are byte-identical to demo324.
  - **PIN-WHISTLER-5 HOLDS:** the section ran green in-tree.
- **Fail-on-baseline (PIN-WHISTLER-FB):** pristine `demo324` **FAILS PIN-WHISTLER-1** (still runs up to 89 ticks: the stop, the close hold, the unasked rest) and **FAILS PIN-WHISTLER-3** (zero motion by design in day windows). It **HOLDS PIN-WHISTLER-2 and PIN-WHISTLER-4** as guards.

## Named re-pins (each encodes the struck stillness, or is an identity pin over a changed file)
1. **flicker: the fixed beat.** Burst 3, prowl 6, snared prowl 10; was "stop".
2. **whistler: the idle cap.** 4 s stillness cap → pause bound 1 tick = 650 ms.
3. **flicker: the stop.** "still at six cells after nine ticks" → every prowl tick (4–9) moves him, below dash pace.
4. **flicker: the snared stop.** "still holding after twelve ticks" → every snared prowl tick (4–12) moves him.
5. **flicker: the close hold.** "one ordinary step only" → no burst, an ordinary-step circle, still within strike reach.
6. **whistler: no breath.** → he breathes; charm-exempt as uncanny.
7. **PIN-WHISTLER-FIGHT-CLOCK-UNTOUCHED: the replay digest.** 4016383129/1781 → 2295845597/1702. The replay walks the prowl now. The carrier still names no fight-clock symbol, and that leg is unchanged.
8. **P10 F-GAME-143 / P9 EE2448: the two whole-file `world.js` sha constants** → ``7fd7f29b86a70c8d985ac9a97698f05765d6c64a553cdd230a90844d2f4ab797``. Constant only, the same class as the EE 2873 and L6 world-sha re-pins.
9. **PIN-GRAIN-10 (grain-pins.mjs).** World.js with the GRAIN-WORLD block stripped → `2f2d93f2…1fc4c`. Verified equal to the producer's own `demo323`-based `world.js`, so the guard keeps full strength: grains changes nothing outside its block, and the Whistler rework is the only other change.
10. **PIN-BA3-3 (ba3-pins.mjs).** The world leg compares the regions it protects (the thermal pass plus height cache, and the excluded-column set) after the EE 3043 GRAIN-WORLD strip, instead of the whole file.

## Flags
- **F-WR-CONSTANTS-IN-WORLD.** The brief places `FLICKER_STOP_TICKS` and `WHISTLER_IDLE_STILL_MAX_MS` in game3.js. Both live in world.js, which is where they were struck.
- **F-WR-CARRIER-DESIGN-NOT-ON-EXO (Rule 15).** The EE 2870 carrier's design of record (`~/claude-work/whistler-carrier/DESIGN.md`) is not on exo, so I did not read it. The design note works from the carrier as committed in code (the WHISTLER-KEEPING blocks). The keeping code is untouched: its commit still fires on the dash → prowl visibility flip. His motion now adds a second TIME leg (DESIGN §5).
- **F-WR-REAPER-RING.** The reaper treats his whole patrol ring as home, so an unwatched Whistler can still sink after 150 ticks. This is DERIVED. Without it he could never be reaped, because he never stands on his exact home cell.
- **F-WR-CHARM-KEPT.** He breathes now. The charm (`cuteMotion`) exemption stays because he is uncanny, not because of stillness. This is DERIVED, and adding charm motion is a one-line change if Will wants it.
- **F-WR-STALE-GESTURE-COMMENT.** `syncWhistler`'s gesture-clock comment still says "frozen whole in the stillness". I left it because PIN-WHISTLER-NO-POSE-DELTA pins `syncWhistler` byte-identical outside the rime block. It is stale in wording only, since he always moves now.
- **F-WR-RECOMPOSED.** The tree was recomposed onto demo324 after exo moved mid-build (see "Rebase" above). The design note was written against demo323 and is unchanged in substance.
- **F-WR-NO-RENDER.** Nothing was rendered or played. The prowl's look, the circle's feel in a fight, and whether the shift reads as intent rather than drift are UNVERIFIED until played. Every number in the cycle is DERIVED and retunable.

## Blocked by name
- **Jenkins e2e: BLOCKED.** This is the consumer's gate under the standing browser stop. It is not green and not absorbed.
- **Stress rung 4: BLOCKED** under the same stop.
