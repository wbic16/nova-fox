# Nova Fox BUILD — The Captain (guardian redesign, F-GAME-90 slice 2, monster stream) — EE 1690 tick

Builder's own checks (not the TEST verdict). All execution hub-side on aletheia-core
(100.88.154.1, wbic16) via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory).
Nothing built on the hatch VM except this RESULT.md. No e2e/Jenkins (TEST tick's job),
no commit/push to exo, no staging to awsbox, no Gumroad/wiki, no NF_SHIP_EE stamp.
Evidence: verify.out, inspect.out…inspect9.out, create.out, edit.out, edit-test.out,
build.out, test.out, fix1.out, final.out, hub-*.sh, hub-edit-world.py,
hub-edit-game.py, hub-edit-test.py, hub-fix1.py.

## Starting-state verification (verify.out, create.out, final.out)
- Hub `origin/exo` == `ls-remote origin exo` == `7a64ec35f50cedcd3a82d8d19df133babc748cfa`
  (EE 1685 stamp head, demo158 lineage) — exactly the briefed base; still unmoved at
  end of tick (final.out re-check).
- demo159 FREE hub-wide before use: no `~/nf*/builds/demo159`, no demo159 in any
  worktree scan; worktree path `~/nf-build-ee1690` also free.
- demo158 identity (in `~/nf-ship-ee1685/builds/demo158` — it does not live in
  ~/nf-repo's working tree): index.html sha256
  `9868f4c223c55615a8541be4b98ac945ae83b693a97e3761f5612b632194f8a4`,
  game3.js `e9f5da4e…`, world.js `802854d0…`, test3.mjs `482cb9af…`,
  build3.py `821e5fba…`, page3.html `189074d6…`; NF_SHIP_EE:1685 exactly 1×.

## Fresh tree demo159
- New hub worktree `~/nf-build-ee1690`, branch `ee1690-captain`, at exo head 7a64ec3.
- Copied with the ship worktree's snapshot discipline:
  `bash ~/nf-ship-ee1685/copy-tree.sh builds/demo158 builds/demo159`
  (rsync excluding `assets/[0-9]*/`; "left behind 0 generated snapshot dirs").
  Post-copy hashes byte-identical to demo158 (create.out). demo158 never edited.

## What was built

### world.js — Captain measures as named constants + pure helpers
- **Proportion:** `CAPTAIN_HEAD_BASE_D` 0.68, `CAPTAIN_HEAD_SCALE` **0.92** (head 8%
  too small — the inverse of the Whistler's drift), `captainHeadD()`, `CAPTAIN_TOTAL_H` 1.9.
- **The limp (accel model):** `CAPTAIN_STRIDE_CELLS` 1.0, `CAPTAIN_LIMP_WHOLE_FACTOR`
  **1.0**, `CAPTAIN_LIMP_PEG_FACTOR` **0.62**, `captainStrideIsPeg` (odd strides are the
  peg's), `captainAccelFactor`, `captainAdvanceStride` (stride ledger advances only by
  distance actually travelled). `monsterAccelFor` now multiplies the guardian's rate by
  `captainAccelFactor(m._captainStride || 0)`; `_monsterMove` feeds its
  post-constraint-pass `movedCells` into `captainAdvanceStride` for guardians.
  `MONSTER_ACCEL.guardian` stays 1.0; kind id `guardian` unchanged.
- **Never blink:** `captainBlinkState(t)` returns both eyes open at every time.
- **Head lag:** `CAPTAIN_HEAD_LAG_MS` **500**; `captainHeadYaw(body, lagged, turning)`
  returns the lagged heading while the body turns and the body's heading the moment it
  stops — arrival all at once.
- **Still phase:** `CAPTAIN_STILL_MS` **3000**; `captainStillActive(ms)`;
  `captainGripClose(ms)` (0→1 across exactly the still phase); `captainGesturePhase`
  (the Captain's OWN gesture clock — see deviation/fix note below).
- **Face:** `captainFaceFor(heartBared)` returns one identical descriptor
  (`{blink:false, expression:"unchanged", eyesTrackFox:true}`) for either heart state.
- **Mouth:** `CAPTAIN_MOUTH_OPEN_MS` 700; `captainMouthOpen(msSinceRoar)` — 0 with no
  roar, opens over 120 ms inside the window, shut after.
- **Sound (derived, documented in code):** the Whistler's first note is
  `whistleNoteHz(0)` = `WHISTLE_BASE_HZ` = **784 Hz** (world.js whistle block).
  The Captain's held note is a perfect fifth below: `CAPTAIN_NOTE_INTERVAL_SEMITONES`
  −7 → `captainNoteHz()` = 784 × 2^(−7/12) = **523.257 Hz**; `CAPTAIN_NOTE_HOLD_MS` 2600,
  `CAPTAIN_NOTE_GAIN` 0.1. Peg late: `CAPTAIN_STEP_CYCLE_MS` 1300,
  `CAPTAIN_PEG_LATE_FRACTION` **1/16**, `captainPegStrikeDelayMs`. Roar:
  `CAPTAIN_HALL_RESONANCE_HZ` 98 (named design constant — the Hall's low mode),
  `CAPTAIN_ROAR_CENTS` **−50** (the Captain's own quarter-tone constant),
  `captainRoarHz()` ≈ 95.21 Hz.

### game3.js — mesh, sync, voice
- **Mesh (guardian branch of `buildMonsterMesh`, rebuilt whole like the Whistler's):**
  `g.clear()`, shipped 1.7 scale kept; bulk torso + low belly sphere (captain's
  posture), one whole leg with boot, one **peg leg on the +z side — the wrong side
  from the 1928 frames** (stated in code), peg shaft with three wood-grain growth
  rings stood proud and an **iron shoe**; arms with **hands that can fully close**
  (four fingers per hand, finger groups stored as `captainFingers`); head at
  `captainHeadD()` with captain's cap, small close-set eyes with eye-shine points
  built outside the fade's mat list; mouth group with an upper teeth row (slightly
  uneven heights) stored as `captainTeeth`; **breath-fog plane at the mouth only,
  never the nose** (`captainFog`, basic material outside the fade list); the chest
  **Heart rebuilt exactly as shipped** after the clear (`heartMesh`, same plane /
  texture / opacity, `syncGuardianHeart` untouched). userData: captainHead,
  captainFace, captainEyes, captainMouth, captainTeeth, captainFingers, captainArms,
  captainLegs, captainPeg, captainFog, heartMesh.
- **`syncCaptain(m, mesh, now, dt)`** (called in `syncMonsterMeshes` for guardians):
  held note once on first engage; heading history pruned at `CAPTAIN_HEAD_LAG_MS`,
  head group yaw from `captainHeadYaw`; eyes explicitly worn open from
  `captainBlinkState` every frame; face descriptor read from `captainFaceFor` and
  never re-expressed; phase change (`guardianPhase`) starts the still clock —
  breath sfx once, fingers curl by `captainGripClose`, fog fades in at the mouth;
  legs swing on `captainGesturePhase` (frozen whole during the still phase, peg
  swinging shorter); a peg stride beginning (`captainStrideIsPeg` on subspace's
  `_captainStride`) fires the peg strike; mouth scale/teeth from `captainMouthOpen`
  against `captainRoarAt`.
- **Sfx:** `captainHeldNote()` (sine at `captainNoteHz()` + sub-octave, held decay),
  `captainPegStrike()` (wood/iron hit delayed by
  `captainPegStrikeDelayMs(CAPTAIN_STEP_CYCLE_MS)` = 81.25 ms),
  `captainRoar()` (sawtooth at `captainRoarHz()`), `captainBreath()` (one slow
  lowpass exhale). The fight-event roar branch now routes guardians to
  `captainRoar()` + `captainRoarAt` (other kinds keep `monsterMorph`); the
  damagePopup line is unchanged.
- **Intro card:** guardian renamed on his own card to **THE CAPTAIN** with the
  teaching addition as epithet ("authority kept too long in the dark").
- **Untouched:** fight tables/mechanics — phases, Heart gate, slam Y-gate,
  shadow-spit/roar repertoire, hp — all pinned standing (see captain pins below);
  Heart collection NOT gated/ungated (F-GAME-114 stays a separate open ruling);
  no drops added (death leaves one scar, as every kind).

### test3.mjs — new `captain:` pins (26 checks, all passing)
Limp 100%/62% per stride + composition inside `monsterAccelFor` + stride ledger by
travelled distance only; stride advance wired post-constraint with the enterable pass
standing; head 8% small (0.92); never-blink over a sampled minute; head-lag
half-second then all-at-once arrival; 3 s still phase; grip closing across exactly
it; face unchanged at heart-bare; mouth opens only for the roar; held note a fifth
below the Whistler's first note (exact Hz); peg a sixteenth late; roar a
quarter-tone under the Hall resonance; shipped fight stands (kind, exact-thirds
phases, gate, repertoire, hp 30, spawned-guardian behavior); mesh care pins (whole
build, peg grain + iron shoe + wrong side, closing hands, teeth, Heart rebuilt,
mouth-only fog); syncCaptain and sfx source pins; Whistler-measures-not-reused pin;
intro-card pin.

## Composition statement (required)
- **F-GAME-114 (displacement discipline):** the limp changes **accel per stride,
  never displacement discipline**. It composes multiplicatively inside
  `monsterAccelFor`, upstream of `_monsterMove`'s desired-velocity ceiling clamp
  (EE 1427/1429) and its constraint pass. It never writes a position, never changes
  a desired velocity's direction, and only ever lowers the accel rate (1.0 / 0.62),
  so no ceiling can be exceeded by it. The stride ledger advances from the
  constraint pass's **actual** moved distance — a stride the wall refused is not a
  stride taken. Every displacement still passes `_monsterEnterable`
  (F-GAME-44 bubble + `_monsterPassable`'s guardian Hall bounds): **no movement
  source in this design displaces the body through walls**. The rush keeps its
  explicit `GUARDIAN_RUSH_ACCEL` (it bypasses `monsterAccelFor`, as shipped — the
  limp is an approach gait, not a lunge change).
- **F-GAME-97 (stance):** composition stands — guardian at the 0.5 rooted factor
  (`THREAT_STANCE_BOSS_FACTOR`, untouched). The Captain adds **no lean of his own**;
  `syncCaptain` writes only the head group's local yaw, fingers, mouth and fog —
  never mesh rotation.z, scale.y or position — so the stance lean/crouch/shift
  remain applied by the caller's block after heading yaw exactly as shipped, with
  nothing of the Captain's to compose against them.
- **F-GAME-96 (recoil):** composition stands — `STRIKE_RECOIL_*`, the aggression
  dials and `_monsterStrikeRecoil` are untouched; the limp multiplies the same
  `monsterAccelFor` the aggression factor already multiplies (both factors ≤ their
  shipped maxima compose inside the one rate, ceilings still enforced downstream).
  `syncCaptain` writes no mesh position offsets, so the recoil/flinch offsets stand
  exactly as shipped.
- **Whistler measures NOT reused:** no blink at all (not a split blink — the blink
  state is open at every time), no whistle (the held low note instead), and — caught
  by the builder's own not-reused pin during this build — the Captain's legs swing
  on his **own** `captainGesturePhase`, not the Whistler's gesture clock.

## Build + builder's unit checks (fix1.out, build.out)
- `python3 build3.py` (full): exit 0 — NOT degraded (narration: 38 beats embedded);
  then `python3 build3.py --lite`: exit 0 (assets/1685 snapshot regenerated,
  54 files + manifest; git-guard rule 6 holds).
- **Unit (builder's own check): `node test3.mjs` — 2413 passed, 0 failed, exit 0,**
  including all 26 new `captain:` checks and every pre-existing pin (guardian fight,
  F-GAME-95/96/97, Whistler, ceilings) unweakened.
- First run was 2411/2: both failures were the builder's own new pins — (1) a
  hand-computed held-note constant in the pin was arithmetically wrong
  (523.2511… vs the true 523.2572…; the code was right, the pin's literal was
  corrected — the formula assertion at 1e-9 was and is the binding check);
  (2) the not-reused pin caught `syncCaptain` borrowing `whistlerGesturePhase` —
  fixed by giving the Captain his own `captainGesturePhase` (hub-fix1.py). No
  existing assertion was weakened or reworded.

## Build hashes (final.out)
- demo159/index.html sha256 `12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594` (6,596,345 B)
- demo159/_built_module3.mjs sha256 `3094e22b1480bd7a6d3d5a34ac8a1d7097f4a5667a712ab2b126cced7ed7722a`
- demo159/lite.html sha256 `cb9071205b41b9a83db2439fd7f0176625da7eab3d7b36d57fe30c24430b0f9d`
- demo159/world.js `019ceaba…`, game3.js `37612e46…`, test3.mjs `7a0baca4…`
- **NF_SHIP_EE:1685 exactly 1× in index.html, lite.html and game3.js** — never stamped.

## Delta footprint vs demo158 (final.out, `diff -rq`, snapshot dir excluded)
Exactly the hot files named at DESIGN: **world.js, game3.js, test3.mjs** changed;
built outputs **index.html, _built_module3.mjs, lite.html** regenerated by
build3.py only. **build3.py and page3.html byte-identical** (cmp-verified).
lite.html differing is a regenerated build output (its loader embeds the package
hash, which changed because the sources changed — the EE 1679 pattern), not a
source edit. demo159/assets/1685/ is the git-ignored snapshot the tree's own
build regenerates.

## Deviations named
1. **Still phase lives in the view layer, not the boss wheel.** The 3 s stillness is
   a pure clock in world.js (`CAPTAIN_STILL_MS` / `captainStillActive`) started by
   `syncCaptain` at each `guardianPhase` change and worn as breath/grip/fog/frozen
   gait. The shipped `_guardianTick` wheel (telegraph/slam/exposed timings) is NOT
   delayed by it — inserting 3 s into the wheel would have changed the pinned fight
   timings, which the design forbids ("the shipped guardian fight stands unchanged").
2. **Hall resonance is a named invented constant** (`CAPTAIN_HALL_RESONANCE_HZ` = 98 Hz):
   no resonance constant existed in the build to read; the design's "the Hall's own
   resonance" is therefore defined by this build, in code, and the roar is pinned a
   quarter-tone under it.
3. **lite.html regenerated** (above) — a necessary output of the `--lite` build the
   unit suite requires, as at EE 1679.
4. **No pin gap:** every designed behavior the brief listed is pinned in unit
   (limp, head scale, never-blink, head-lag + arrival, 3 s still, peg sixteenth-late,
   face at heart-bare, plus mouth/roar/note/fight-stands). Nothing was left unpinned.

## State left for the TEST tick
- Uncommitted, exactly as producer practice requires: hub worktree
  `~/nf-build-ee1690` on branch `ee1690-captain` at HEAD
  `7a64ec35f50cedcd3a82d8d19df133babc748cfa`; `git status --porcelain` shows only
  `?? builds/demo159/`. exo unmoved at 7a64ec3. Nothing staged, stamped, pushed,
  or installed; demo158 and every staged/live tree untouched.
- Ready for TEST: unit green on the builder's own checks (2413/0); Jenkins e2e is
  the TEST tick's to run. Rulings preserved: Lance unruled/dormant, token (n)/(o)
  draft behavior, price $6 via Gumroad only.
