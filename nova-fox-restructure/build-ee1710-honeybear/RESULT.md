# Nova Fox BUILD — The Honeybear (glimmer redesign, F-GAME-90 slice 3, monster stream) — EE 1710 tick

Builder's own checks (not the TEST verdict). All execution hub-side on aletheia-core
(100.88.154.1, wbic16) via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory).
Nothing built on the hatch VM except this RESULT.md. No e2e/Jenkins (TEST tick's job),
no commit/push to exo, no staging to awsbox, no Gumroad/wiki, no NF_SHIP_EE stamp.
Evidence: verify.out, inspect.out…inspect15.out, create.out, edit.out, build.out,
fix1.out, final.out, hub-*.sh, hub-edit-world.py, hub-edit-game.py, hub-edit-test.py,
hub-fix1.py.

## Starting-state verification (verify.out, create.out, final.out)
- Hub `origin/exo` == `ls-remote origin exo` == `9df44ecd720a8c34889b5d2a40f099b89de9aa13`
  (EE 1705 stamp head, demo162 lineage) — exactly the briefed base; still unmoved at
  end of tick (final.out re-check).
- REBASE-NEEDED: total **0** across all top-level `*.md` in ~/nf-repo — no flag to answer.
- demo163 FREE hub-wide before use: no `~/nf*/builds/demo163`, no demo163 anywhere in
  the hub-wide find; worktree path `~/nf-build-ee1710` also free.
- demo162 identity (in `~/nf-ship-ee1705/builds/demo162`): index.html sha256
  `89a8b67a67213c2acaf45362b72cecab4a56885fd432fecf5376b803ec42eec9`,
  game3.js `aaed1bf5…`, world.js `019ceaba…`, test3.mjs `d1804bb4…`,
  build3.py `821e5fba…`, page3.html `1364b484…`; NF_SHIP_EE:1705 exactly 1×.
  demo162 verified untouched at end of tick (final.out hashes match start).

## Fresh tree demo163
- New hub worktree `~/nf-build-ee1710`, branch `ee1710-honeybear`, at exo head 9df44ec.
- Copied with the ship worktree's snapshot discipline:
  `bash ~/nf-ship-ee1705/copy-tree.sh builds/demo162 builds/demo163`
  (rsync excluding `assets/[0-9]*/`; "left behind 0 generated snapshot dirs").
  Post-copy hashes byte-identical to demo162 (create.out). demo162 never edited.

## What was built

### world.js — Honeybear measures as named constants + pure helpers
- **Proportion:** `HONEYBEAR_HEAD_BASE_D` 0.62, `HONEYBEAR_HEAD_SCALE` **1.10**
  (head 10% too large), `honeybearHeadD()`, `HONEYBEAR_TOTAL_H` 1.85.
- **Tilt:** `HONEYBEAR_HEAD_TILT_DEG` **6**; `honeybearHeadTiltRad()`;
  `honeybearHeadTiltAt(tMs)` returns the same 6° at every time — never corrects.
- **The hitch (walk cycle one frame short):** `HONEYBEAR_STEP_CELLS` 0.6,
  `HONEYBEAR_HITCH_EVERY` 4, `honeybearStepIsHitch` (steps 3, 7, 11, …),
  `honeybearWalkCycleFrames` (3 frames on a hitch step, 4 otherwise),
  `honeybearAdvanceSteps` (step ledger advances only by distance actually
  travelled, fed `_monsterMove`'s post-constraint `movedCells` for surface kind),
  `honeybearGesturePhase` (his own gesture clock; holds for a frame on a hitch step).
- **Honey accel / heavy decel:** `HONEYBEAR_ACCEL_FACTOR` **0.55**,
  `HONEYBEAR_HITCH_ACCEL_FACTOR` **0.30**, `honeybearAccelFactor(step)`,
  `HONEYBEAR_DECEL_FACTOR` **2.4**. Wired inside `_monsterMove` only (see the
  composition statement and deviation 1): `Aeff` scales the rate on the non-hunt
  gait, and the backward (decel) clamp is `Aeff × 2.4` there. `MONSTER_ACCEL.surface`
  stays 1.0 and `monsterAccelFor` is untouched.
- **Gaze:** `HONEYBEAR_GAZE_OFFSET_DEG` **4**; `honeybearGazeOffsetRad()`,
  `honeybearGazeYaw(heading)` = heading + 4°.
- **Solid head:** `honeybearHeadOpacity(bodyOpacity)` = 1 at any body presence, 0 at none.
- **Breath:** `HONEYBEAR_BREATH_MS` 3600; `honeybearBreathScale(tMs)` — a belly swell;
  the head is never scaled or bobbed by it.
- **Hum:** `HONEYBEAR_HUM_BASE_HZ` 196 (the bear's register), `HONEYBEAR_HUM_SEMITONES`
  [0, 4, 7, 4, 0], `HONEYBEAR_HUM_REST_INDEX` 2, `HONEYBEAR_HUM_NOTE_MS` 340,
  `HONEYBEAR_HUM_GAIN` 0.12; `honeybearHumPhrase()` (exactly one null slot — the rest
  where a note should be, once per phrase; the other notes keep order and pitch),
  `honeybearHumNoteHz(slot)` (null for the rest slot).

### game3.js — mesh, sync, voice
- **Mesh (surface branch of `buildMonsterMesh`, rebuilt whole like the Whistler's
  and Captain's):** `g.clear()`; legs on pivots with **paw pads** (one main pad +
  three toe pads per foot); round **belly** with a **stitched seam** down its front
  (thread line + six alternating cross-stitches); torso; hanging arms; head group at
  `honeybearHeadD()` with small ears and a muzzle. Head materials are built directly,
  **NOT via `mat()`** — they never enter the glimpse fade's mat list, so the head
  stays solid while the body shimmers (the Captain's eye-shine/fog precedent).
  Eyes: the +z eye is a **dot** (a point), the −z eye is a **stitch** (an X of two
  crossed bars). **Unclothed** — no shirt anywhere in the branch. userData:
  honeybearHead, honeybearBelly, honeybearBellyBase, honeybearEyes {dot, stitch},
  honeybearLegs, honeybearArms, honeybearHeadMats.
- **`syncHoneybear(m, mesh, now, dt)`** (called in `syncMonsterMeshes` for surface
  kind, beside syncCaptain's call): head tilt worn every frame from
  `honeybearHeadTiltRad()`; head mats' opacity from `honeybearHeadOpacity`;
  both eye groups wear `honeybearGazeOffsetRad()`; belly scale from
  `honeybearBreathScale` (belly only — head untouched); legs/arms swing on
  `honeybearGesturePhase` fed the subspace step ledger (`m._honeybearStep`).
- **Sfx:** `honeybearHum()` (sine + sub-octave per sounded slot from
  `honeybearHumNoteHz`; the rest slot takes its time and sounds nothing), fired on a
  glimpse in the banter block beside the Whistler's whistle, per-thing 9 s cooldown
  (`honeybearHumAt`).
- **Intro card:** surface renamed on its own card to **THE HONEYBEAR** with the
  teaching addition as epithet ("not everything slow is safe, and not everything
  familiar is itself").
- **Untouched:** fight tables/mechanics — kind id `surface`, hp 3, stage
  ticks [4, 14] / names, action repertoire [lunge, spit, guard], base ticks 5,
  pack aggro, snare, phase discipline — all pinned standing (see honeybear pins).

### test3.mjs — new `honeybear:` pins (28 checks, all passing)
Head 10% large; tilt 6° uncorrected at every sampled time; hitch every fourth step;
hitch walk cycle one frame short (3 vs 4); step ledger by travelled distance only;
step advance wired post-constraint with the enterable pass standing; gesture clock
holds on the hitch step; accel factors 0.55 / 0.30 and decel 2.4×; behavioral
`_monsterMove` spool 0.55 plain / 0.30 hitch / full stop in one settle; **hunt path
NOT honeyed** (spool 1.0 from rest, as F-GAME-51 pins it); head solid while body
shimmers (opacity helper); stitch-vs-dot eyes (mesh source); head mats outside the
fade list; belly seam; paw pads; unclothed; gaze ~4° past the fox; hum phrase
exactly one rest at slot 2, notes keep order/pitch, rest slot silent; breath a
belly-only swell; fight tables untouched; spawned glimmer still kind/hp; mesh and
sync source pins; sfx/glimpse source pins; Whistler/Captain-measures-not-reused pin;
intro-card pin.

## Composition statement (required)
- **F-GAME-51 (accel model + ceilings):** the honey measures compose **inside**
  `_monsterMove`'s integration — downstream of `monsterAccelFor`, upstream of the
  EE 1427/1429 desired-velocity ceiling clamp and the constraint pass. The forward
  factor only ever lowers the rate (0.55 / 0.30); the decel factor only raises the
  rate at which velocity dies toward a slower desired velocity on the non-hunt
  gait. Neither writes a position, neither changes a desired velocity's direction,
  and no ceiling can be exceeded by them. Fight timing pins are unaltered: action
  base ticks, stage ticks, cadence dials and the hunt spool stand as shipped.
- **Displacement / through-the-vacated-space flavour (§3.2):** "goes through the
  space obstacles occupied a half-second after they are gone" is a **read of the
  shipped motion, never a new movement source**. The step ledger advances from the
  constraint pass's **actual** moved distance — a step the wall refused is not a
  step taken. Every displacement still passes `_monsterEnterable` (F-GAME-44 bubble
  + `_monsterPassable`): while an obstacle stands, the pass refuses its cell and
  the body waits at honey-slow accel; it can cross the vacated space only after
  the obstacle is gone and the pass admits the cell. **No movement source in this
  design displaces the body through walls or occupied ground while the obstacle
  still stands.**
- **F-GAME-97 (stance):** composition stands for the glimmer — surface stance terms
  are the shipped full factor (only flicker/guardian are special-cased, untouched).
  `syncHoneybear` writes only the head group's local tilt, the eye groups' local
  yaw, the belly's scale and the limb pivots — never mesh rotation.z, scale.y or
  position — so the stance lean/crouch/shift remain applied by the caller's block
  after heading yaw exactly as shipped, with nothing of the Honeybear's to compose
  against them.
- **F-GAME-96 (recoil):** composition stands — `STRIKE_RECOIL_*`, the aggression
  dials and `_monsterStepBack` are untouched; the recoil impulse writes velocity
  only and its displacement integrates through the (unhoneyed) hunt path exactly
  as shipped, so the F-GAME-96 displacement pins stand. `syncHoneybear` writes no
  mesh position offsets, so the recoil/flinch offsets stand exactly as shipped.
- **Whistler/Captain measures NOT reused:** no split blink, no held grin, no
  whistle, no limp, no never-blink — pinned by the not-reused check over both the
  surface mesh branch and `syncHoneybear` (his wrongness is head scale/tilt, the
  stitch eye, the gaze offset, the hitch, the solid head, and the mis-gapped hum).

## Build + builder's unit checks (build.out, fix1.out)
- `python3 build3.py` (full): exit 0 — NOT degraded (narration: 38 beats embedded);
  then `python3 build3.py --lite`: exit 0 (assets/1705 snapshot regenerated,
  54 files + manifest; git-guard rule 6 holds). "intro film: NOT EMBEDDED — video
  dropped per Play 1, EE1232" is the shipped behavior of this lineage, not a
  degradation (no NOT FOUND).
- **Unit (builder's own check): `node test3.mjs` — 2441 passed, 0 failed, exit 0,**
  including all 28 new `honeybear:` checks and every pre-existing pin (surface
  fight, F-GAME-33/51/95/96/97, Whistler, Captain, ceilings) unweakened.
- First run was 2436/4: the four failures were the builder's own honey wiring —
  applying the factors on the hunt path rewrote the shipped spool the generic
  F-GAME-33/51/96 pins measure on this kind (stalker second-tick close, stacked
  pursuit cap, recoil displacement 0.289 vs the >0.3 bar, recoil give 0.619 vs
  ~1 cell). Fixed by scoping the factors to the non-hunt gait (hub-fix1.py) and
  adding the hunt-stands pin — **no existing assertion was weakened, reworded,
  or removed**; the second run is fully green.

## Build hashes (final.out)
- demo163/index.html sha256 `02961bcd33c23438f9db88f67295c5cd4eeffc6aa41116e0daf344896c713ffd` (6,618,076 B)
- demo163/_built_module3.mjs sha256 `3d49f30540cee25b2496bc9ccd296a717f4ac217d2090980f0b041533e556975`
- demo163/lite.html sha256 `329af0fe91ce82fecfbf2dad899777a13d5c55ac3d632e10d8240cbd25ceef41`
- demo163/world.js `6449875c…`, game3.js `765642e6…`, test3.mjs `5c4010c7…`
- **NF_SHIP_EE:1705 exactly 1× in index.html, lite.html and game3.js** — never stamped.

## Delta footprint vs demo162 (final.out, `diff -rq`, snapshot dir excluded)
Exactly the hot files named at DESIGN: **world.js, game3.js, test3.mjs** changed;
built outputs **index.html, _built_module3.mjs, lite.html** regenerated by
build3.py only. **build3.py and page3.html byte-identical** (cmp-verified).
lite.html differing is a regenerated build output (its loader embeds the package
hash, which changed because the sources changed — the EE 1679 pattern), not a
source edit. demo163/assets/1705/ is the git-ignored snapshot the tree's own
build regenerates.

## Deviations named
1. **Honey accel/decel compose on the non-hunt gait only.** The EE 1709 design
   layers honey-slow accel / heavy decel "inside the accel model" while pinning
   the shipped glimmer fight as unchanged. Those two clauses collide on the hunt
   path: the generic F-GAME-33/51/96 pins stage the shipped hunt spool, pursuit
   cap and recoil displacement on this kind, and honeying the hunt rewrites all
   four (first-run evidence above). The build resolves the collision in favor of
   both texts as far as they can both hold: the factors apply to roam, search,
   drift, home and the held-state settle — the walks by which a player first
   meets him, and where "starts like wading, stops like a dropped weight" is
   the encounter's feel — while the hunt (the fight's own movement) spools
   exactly as shipped, held by a dedicated honeybear pin. The hitch, by
   contrast, is worn everywhere it is presentation (gesture clock + step
   ledger); its accel factor rides the same non-hunt scope.
2. **lite.html regenerated** (above) — a necessary output of the `--lite` build
   the unit suite requires, as at EE 1679.
3. **No pin gap:** every designed behavior the brief listed is pinned in unit
   (head 10% large, tilt 6° uncorrected, hitch every fourth step, head solid
   while body shimmers, stitch-vs-dot eyes, gaze ~4° past fox, honey-slow
   accel / heavy decel, hum rests-where-notes-should-be once per phrase,
   fight tables untouched). Nothing was left unpinned.

## State left for the TEST tick
- Uncommitted, exactly as producer practice requires: hub worktree
  `~/nf-build-ee1710` on branch `ee1710-honeybear` at HEAD
  `9df44ecd720a8c34889b5d2a40f099b89de9aa13`; `git status --porcelain` shows only
  `?? builds/demo163/`. exo unmoved at 9df44ec. Nothing staged, stamped, pushed,
  or installed; demo162 and every staged/live tree untouched.
- Ready for TEST: unit green on the builder's own checks (2441/0); Jenkins e2e is
  the TEST tick's to run. Rulings preserved: Lance unruled/dormant, token (n)/(o)
  draft behavior, price $6 via Gumroad only.
