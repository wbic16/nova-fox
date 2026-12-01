# Nova Fox BUILD — The Prince (Mesa redesign, F-GAME-90 slice 5, monster stream) — EE 1761 tick

Builder's own checks (not the TEST verdict). All execution hub-side on aletheia-core
(100.88.154.1, wbic16) via fleet-ssh.sh + scp'd hub-*.sh/.py scripts (this directory).
Nothing built on the hatch VM except this RESULT.md. No e2e/Jenkins (TEST stage's job),
no push to exo, no merge, no staging/stamping/ship, no awsbox touch.
Evidence: verify.out, create.out, inspect*.out, build.out, fix1.out, final.out, commit.out,
hub-*.sh, hub-edit-world.py, hub-edit-game.py, hub-edit-test.py, hub-fix3.py in this directory.

## Starting-state verification (verify.out, create.out, final.out, commit.out)
- Hub `origin/exo` == `ls-remote origin exo` ==
  `bba1e5648515553d92170dc7d25e570f029c284a` (EE 1757 stamp head, demo172 lineage) —
  exactly the briefed base; still unmoved at end of tick (final.out + commit.out re-checks).
- demo173 FREE hub-wide before use (no demo173 found in the hub find); worktree path
  `~/nf-build-ee1761` free; no prior `ee1761*` branch local or remote.
- REBASE-NEEDED: 0 across top-level `*.md` in ~/nf-repo.
- demo172 identity (in `~/nf-ship-ee1757/builds/demo172`): index.html sha256
  `c7fa6d5067d1ee92e350ac245ed93da2ef9a95747762d2040030061dfc600c41`,
  world.js `9a56c614…`, game3.js `46108826…`, test3.mjs `14740583…`,
  build3.py `821e5fba…`, page3.html `a147ffe1…`; NF_SHIP_EE:1757 exactly 1×.
  demo172 verified untouched at end of tick (final.out hashes match start).

## Fresh tree demo173
- New hub worktree `~/nf-build-ee1761`, branch `ee1761-prince-mesa-redesign`, at exo head bba1e56.
- Copied with `bash ~/nf-ship-ee1757/copy-tree.sh builds/demo172 builds/demo173`
  ("left behind 0 generated snapshot dirs"). Post-copy hashes byte-identical to demo172.
  demo172 never edited (one world.js restore during the build copied FROM demo172, never to it).

## What was built

### world.js — Prince measures as named constants + pure helpers
- **Antlers:** `PRINCE_ANTLER_POINTS_LEFT` **7** (odd), `PRINCE_ANTLER_POINTS_RIGHT` **6**
  (exactly one fewer); `princeAntlerPoints(side)`.
- **Head:** `PRINCE_HEAD_TURN_DEG_PER_S` **12**; `princeHeadTurnRadPerS()`;
  `princeHeadYaw(cur, target, dtS)` — steps toward the target along the shortest arc by at
  most 12°/s × dt, never overshooting (distance-independent by construction).
- **Eyes:** `PRINCE_SPECULAR_PER_EYE` **2**; `princeSpecularCount(eyes)`.
- **Shadow:** `PRINCE_SHADOW_SUN_OFFSET_DEG` **10**; `princeShadowAzimuthDeg(realmId)` =
  `sunDirFor(realmId).azimuthDeg + 10`, wrapped.
- **Repositioning:** `PRINCE_RING_WIDTH_CELLS` 4; `princeRingIndex`, `princeRingCrossed`;
  `PRINCE_WATCH_HALF_ANGLE_DEG` 90; `princeFoxCanWatch(fox, heading, cand)` (front
  half-plane = watchable; unknown geometry reads watchable — no reposition on doubt);
  `princeRepositionAllowed({prevDistCells, nextDistCells, fox, foxHeadingRad, candidate,
  passable, occupied})` — true only on a ring crossing, only for a blind (unwatchable)
  candidate, never onto the fox, never when the F-GAME-44 passable callback refuses,
  never onto occupied ground.
- **Sound:** `PRINCE_BRANCH_SNAP_PAN_OFFSET_DEG` **40**, `PRINCE_BRANCH_SNAP_HZ` 1800,
  `PRINCE_BRANCH_SNAP_GAIN` 0.14; `princeBranchSnapPanDeg(bearing)`;
  `princeBranchSnapShouldFire(m)` / `princeMarkBranchSnapFired(m)` over the once-only
  flag `m._princeSnapFired`.
- **Ears:** `PRINCE_EAR_FLICK_DELAY_MS` **500**; `princeEarFlickAt(soundAtMs)`,
  `princeEarFlickDue(soundAtMs, nowMs)`.
- **Breath:** `PRINCE_BREATH_RATE_FACTOR` **0.8**, `PRINCE_RESTING_BREATH_MS` 3000,
  `princeBreathPeriodMs()` = 3750; `PRINCE_COLD_REALMS` ["ashfall","ni-knight","halycon","trust"];
  `princeBreathVisible(realmId)`; `princeBreathScale(realmId, tMs)` (1 outside cold realms).

### game3.js — mesh, sync, voice
- **Mesh (mesa branch of `buildMonsterMesh`, extended — the shipped mesa body/cap slabs
  stand):** a stag head group (`princeHead`); antler beams with **individually modelled
  point meshes** built by looping `princeAntlerPoints(side)` (left 7, right 6);
  two deer ears (`princeEars`); **two specular point meshes per eye** (`princeSpeculars`,
  looped over `PRINCE_SPECULAR_PER_EYE`); a breath plane (`princeBreath`, hidden by
  default); a shadow mesh (`princeShadow`) yawed by the 10° offset. userData:
  princeHead, princeAntlers {left, right}, princeEars, princeSpeculars, princeShadow, princeBreath.
- **`syncPrince(m, mesh, now, dt)`** (called in `syncMonsterMeshes` for mesa kind, beside
  the Captain/Honeybear/Long-Ears calls): head yaw via `princeHeadYaw` at the constant
  12°/s toward the fox; shadow yaw re-derived every frame from
  `princeShadowAzimuthDeg(state.realm) − sunDirFor(state.realm).azimuthDeg` (= 10°);
  ear flicks from `princeEarFlickDue` (0.5 s after the causing sound recorded in the
  sync's sound ledger); breath visible/scaled only when `princeBreathVisible(state.realm)`;
  the branch-snap fired **exactly once** per Prince on first engagement, gated by
  `princeBranchSnapShouldFire` / sealed by `princeMarkBranchSnapFired`.
- **Sfx:** `princeBranchSnap(trueBearingDeg)` — a band-passed snap burst routed through a
  StereoPanner set from `princeBranchSnapPanDeg` (~40° off his true position); falls back
  to the plain noise voice where no StereoPanner exists.
- **Intro card:** mesa renamed on its own card to **THE PRINCE** with the teaching
  addition as epithet ("some things are not hunting you; they are watching you, which is
  different, and worse").
- **Untouched:** kind id `mesa`, hp 2, stage ticks [8,18] / names [Sanded, Stepped, Tabled],
  actions [guard, lunge, spit], base ticks 6, spit range 9, `mesaRises` seeding,
  hunter discipline, phase-0 visibility, scar-only drops — all pinned standing.

### test3.mjs — new `prince:` pins (15 checks, all passing)
Antler asymmetry + odd left; head 12°/s at any distance (rate, half-step, no overshoot);
two speculars per eye; shadow 10° off realm sun (helper + game source); reposition only
on ring crossing; reposition only in a blind interval; never through walls / occupied
ground / onto the fox; branch-snap exactly once + 40° pan (helper + game source);
ear flick 0.5 s delay boundaries; breath cold-only at 0.8× (period 3750 ms, Logos not
cold, scale 1 outside cold); fight tables untouched incl. **no `MONSTER_ACCEL.mesa`**
(`monsterAccelFor` still 1.0); mesh source pins; sync source pins; measures-not-reused
pin; intro-card pin. Plus one pre-existing pin updated, named in deviation 1.

## Composition statement (required)
- **Blind-interval repositioning vs shipped hunter movement:** the Prince layer is a
  DECISION in world.js, never a displacement. No Prince helper writes a position.
  `princeRepositionAllowed` admits a candidate only when (a) the fox's distance crossed
  a 4-cell ring, (b) the candidate stands in the fox's blind half-plane
  (`princeFoxCanWatch` false — the F-GAME-44 behind-the-fox discipline, used here as a
  feature), (c) the caller's passable callback — the F-GAME-44 `_monsterPassable` /
  `_monsterEnterable` discipline — admits the cell, and (d) the cell is neither the
  fox's nor occupied. Any caller moving the body to an admitted candidate still
  integrates through `_monsterMove`'s shipped constraint pass, exactly like every other
  motion, so a reposition can never displace the body through walls or occupied ground
  and can never land where the fox can watch it happen.
- **The hunt stands untouched:** the shipped hunter movement (stalk, post, lunge —
  `opts.hunt`) is never repositioned, gated, or re-timed by this layer; the mesa's
  absence from `MONSTER_ACCEL` is preserved (`MONSTER_ACCEL.mesa === undefined`,
  `monsterAccelFor` = shipped default 1.0), so no accel, ceiling, stage-tick, or
  action-interval value changes. **Fight timing pins are unaltered** — the full suite's
  F-GAME-33/51/96/97 hunt, pursuit, recoil and stance pins on this kind stand green,
  and a dedicated prince pin holds the fight tables + accel absence.
- **F-GAME-97 / F-GAME-96:** `syncPrince` writes only the head group's local yaw, the
  ears' local rotation, the breath's visibility/scale, and the shadow's yaw — never
  mesh position, rotation.z, or scale.y — so the stance lean/crouch/shift and the
  recoil/flinch offsets stand exactly as shipped for the mesa.
- **Earlier slices' measures NOT reused:** no split blink, held grin, whistle, limp,
  never-blink, head scale/tilt, stitch eye, gaze offset, fourth-step hitch, mis-gapped
  hum, lagged independent ears, asymmetric eye closes, binary one-stride translation,
  or two-tick sound — pinned by the not-reused check over the Prince world block and
  the mesa card (his wrongness is the extra left antler point, the constant 12°/s head
  tracking, the doubled eye-shine, the shadow 10° off the realm sun, the blind-interval
  repositioning, and the once-only mis-panned branch-snap, and his alone).

## Build + builder's unit checks (build.out, fix1.out, final.out)
- `python3 build3.py` exit 0 (narration: 38 beats embedded; "intro film: NOT EMBEDDED"
  is the shipped EE 1232 behavior of this lineage, not a degradation);
  `python3 build3.py --lite` exit 0 (assets/1757 snapshot regenerated, 54 files + manifest).
- **Unit (builder's own check, final): `node test3.mjs` — 2520 passed, 0 failed, exit 0,**
  including all 15 new `prince:` checks. Baseline: 2505 passed at demo172 (briefed count,
  reproduced: 2520 − 15 = 2505). First full run was 2519/1 — the single failure was the
  pre-existing mesa intro-card pin (deviation 1), fixed test-only; no production change.
- `node --check` clean: world.js, game3.js, test3.mjs.

## Build hashes (final.out)
- demo173/index.html sha256 `ba3e5cce7a82918efbbb0bdf5d1e08543351b910b46325751c0a2c7eb01c0377` (6,662,368 B)
- demo173/_built_module3.mjs sha256 `d3229b34d2589cd15c5f525395d96cb0b9830d5ba1442bcf695039a5966babf0`
- demo173/lite.html sha256 `724bbf168c67539d20feeaf3788af4cccf842ae49d45e428fa35c7a5547c0a7e`
- demo173/world.js `5b2202ca6627a81cb03e852411dc745ef15e9a913e8bcc8a02a674051b606f25`
- demo173/game3.js `e461800ae835588b4dc37f4a3c3ea53776cc38a24597d64fba9f74037d3946a5`
- demo173/test3.mjs `ddc985b6efc65b0d30feb4146a4115bba05cac7425b79bea31c017982eb1dd67`
- **NF_SHIP_EE:1757 exactly 1× in index.html, 1× in lite.html, 1× in game3.js** —
  inherited stamp kept exactly as-is; producer did not stamp.

## Delta footprint vs demo172 (final.out, `diff -rq`, assets snapshot excluded)
Exactly the hot files named at DESIGN: **world.js, game3.js, test3.mjs** changed;
built outputs **index.html, _built_module3.mjs, lite.html** regenerated by build3.py only.
**build3.py and page3.html byte-identical** (cmp-verified). demo173/assets/1757/ is the
git-ignored snapshot the tree's own build regenerates.

## Git (commit.out)
- Committed in `~/nf-build-ee1761` as `dc65ba3e7a759bc075a5ce98ba961e4d45a6f010`
  on branch `ee1761-prince-mesa-redesign`; pushed to origin (push exit 0);
  `ls-remote` verifies the branch at that commit and exo still at
  `bba1e5648515553d92170dc7d25e570f029c284a`. No push to exo, no merge.

## Deviations / notes named
1. **One pre-existing pin updated for the redesign's own rename:** the mesa intro-card
   pin now reads `THE PRINCE` instead of `THE MESA` — the redesign renames the kind on
   its own card, exactly as the Honeybear and Long-Ears slices renamed theirs (their
   pins updated the same way). The pin's other clauses stand unchanged, and a new
   prince pin holds the card name + teaching addition. (hub-fix3.py; first full run
   2519/1 was this pin alone.)
2. **lite.html regenerated** — a necessary output of the `--lite` build the unit suite
   requires (the EE 1679 pattern), not a source edit.
3. **First world.js insert mis-anchored and was fully reverted before any green run:**
   the first edit anchored on a truncated comment inside a monster object literal
   (syntax error, build.out); world.js was restored byte-identical from demo172
   (sha `9a56c614…` verified) and the block re-inserted at the standalone Long-Ears /
   Bracehold boundary (fix1.out). No partial edit survives.
4. **Ear-flick live trigger is dormant by construction:** `syncPrince` reads the causing
   sound's time from `m._lastSoundAt`, a field no shipped system writes yet — the delay
   discipline itself is fully pinned in unit (`princeEarFlickAt/Due`) and the sync wiring
   is source-pinned, but the flick will not fire live until a sound ledger writes that
   field. Named here rather than smoothed over; no other system was touched to invent one.
5. **Cold-realms list is a build measure:** `PRINCE_COLD_REALMS` = ashfall, ni-knight,
   halycon, trust — the design names no canonical cold list; Logos Prime (his native
   ground) is deliberately not among them, so his breath shows only when carried abroad.
6. **E2E was NOT run** — TEST stage runs it via Jenkins only, per the loop.

## State left for the TEST tick
- Hub worktree `~/nf-build-ee1761`, branch `ee1761-prince-mesa-redesign` at commit
  `dc65ba3e7a759bc075a5ce98ba961e4d45a6f010`, pushed to origin and ls-remote-verified.
  exo unmoved at bba1e56. Nothing staged, stamped, shipped, or installed; demo172 and
  every staged/live tree untouched.
- Ready for TEST: unit green on the builder's own checks (2520/0); Jenkins e2e is the
  TEST tick's to run. Rulings preserved: Lance unruled/dormant, token (n)/(o) draft
  behavior, price $6 via Gumroad only.
