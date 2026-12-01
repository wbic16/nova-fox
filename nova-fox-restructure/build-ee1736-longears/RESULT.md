# Nova Fox BUILD — The Long-Ears (Pillar redesign, F-GAME-90 slice 4, monster stream) — EE 1736 tick

Builder's own checks (not the TEST verdict). All execution hub-side on aletheia-core
(100.88.154.1, wbic16) via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory).
Nothing built on the hatch VM except this RESULT.md. No e2e/Jenkins (TEST tick's job),
no commit/push to exo, no staging to awsbox, no Gumroad/wiki, no NF_SHIP_EE stamp.
Evidence: verify.out, create.out, inspect.out…inspect13.out, edit-world.out,
edit-game.out, edit-test.out, build.out, fix1.out, fix2.out, unit2.out, final.out,
hub-*.sh, hub-edit-world.py, hub-edit-game.py, hub-edit-test.py, hub-fix1.py, hub-fix2.py.

## Starting-state verification (verify.out, create.out, final.out)
- Hub `origin/exo` == `ls-remote origin exo` ==
  `5c3baaac84bbd869dff27b20bd44b2e0b9c69062` (EE 1734 stamp head, demo168 lineage) —
  exactly the briefed base; still unmoved at end of tick (final.out re-check).
- REBASE-NEEDED: total **0** across all top-level `*.md` in ~/nf-repo — no flag to answer.
- demo169 FREE hub-wide before use: no `~/nf*/builds/demo169`, no demo169 anywhere in
  the hub-wide find; worktree path `~/nf-build-ee1736` also free.
- demo168 identity (in `~/nf-ship-ee1734/builds/demo168`): index.html sha256
  `efe1ae1afdf674079e1b1d45daab17da6971440ddec2eab64225d44c8fa322c2`,
  game3.js `7ec4040d…`, world.js `a92e1c6e…`, test3.mjs `8079aa8e…`,
  build3.py `821e5fba…`, page3.html `ac44b1a4…`; NF_SHIP_EE:1734 exactly 1×.
  demo168 verified untouched at end of tick (final.out hashes match start).

## Fresh tree demo169
- New hub worktree `~/nf-build-ee1736`, branch `ee1736-longears`, at exo head 5c3baaa.
- Copied with the ship worktree's snapshot discipline:
  `bash ~/nf-ship-ee1734/copy-tree.sh builds/demo168 builds/demo169`
  (rsync excluding `assets/[0-9]*/`; "left behind 0 generated snapshot dirs").
  Post-copy hashes byte-identical to demo168 (create.out). demo168 never edited.

## What was built

### world.js — Long-Ears measures as named constants + pure helpers
- **Ears (independent, lagged):** `LONGEARS_EAR_FOX_LAG_MS` **300** (0.3 s),
  `LONGEARS_EAR_BEHIND_LAG_MS` **900** (0.9 s); `longearsEarLagMs(ear)`,
  `longearsEarTarget(ear)` (the target discipline: `"fox"` / `"behind"`),
  `LONGEARS_BEHIND_CELLS` 3, `longearsBehindPoint(fox, fwd, dist)`,
  `longearsLaggedYaw(samples, nowMs, lagMs)` (each ear wears its target's yaw from
  its own lag ago; null on no samples).
- **Face/eyes:** `LONGEARS_FACE_D` 0.62; `LONGEARS_LEFT_EYE_CLOSE_DIR` **"top-down"**,
  `LONGEARS_RIGHT_EYE_CLOSE_DIR` **"bottom-up"**; `LONGEARS_BLINK_CYCLE_MS` 4700,
  `LONGEARS_BLINK_CLOSE_MS` 280, `longearsEyeClose(tMs)` (one slow blink — both eyes
  close together in time; only the direction differs); `longearsFaceOpacity`
  (the face stands lit at any body presence, 0 at none).
- **Binary motion:** `LONGEARS_REST_TICKS` 6 (the stillness between strides);
  `longearsBinaryAccel(striding)` = **0 or `MONSTER_SPEED_CEILING`, nothing between**;
  `longearsStrideVelocity(dx, dy)` = the asked direction at the active ceiling.
  Wired inside `_monsterMove` only (see the composition statement): a gate for
  `kind === "pillar" && !opts.hunt` requantizes rate + desired after the ceiling
  clamp — stillness at rest, exactly one ceiling stride from rest (a final approach
  inside one cell keeps its tapered desired, so the stride lands ON the target),
  then `LONGEARS_REST_TICKS` of forced stillness (desired zeroed, ceiling brake);
  a spent stride — integrated or wall-refused — sets the rest in the
  post-constraint return beside the Captain/Honeybear ledgers.
- **Sound:** `LONGEARS_TICK_RANGE_CELLS` **6**, `LONGEARS_TICK_COUNT` **2**,
  `LONGEARS_TICK_HZ` 2100, `LONGEARS_TICK_GAIN` 0.05 (very quiet),
  `LONGEARS_TICK_CYCLE_MS` 3600; `longearsTickOffsetsMs()` = **[300, 900] — the tick
  offsets ARE the two ear lags** (exactly two, never three); `longearsTickAudible(d)`.
- **Build measure:** `LONGEARS_EAR_H` 1.15 (each black ear column's height).

### game3.js — mesh, sync, voice
- **Mesh (pillar branch of `buildMonsterMesh`, extended — the monument base
  stands):** the shipped column body (`body.scale.set(0.8, 1.45, 0.8)`), capital
  (`BoxGeometry(1.0, 0.18, 1.0)`) and plinth (`BoxGeometry(1.1, 0.16, 1.1)`) are
  untouched. Added: a **white 1928 face** (`LONGEARS_FACE_D`, materials built
  directly, **NOT via `mat()`** — never in the glimpse fade's list, and no light
  of its own is added: the face is lit as if by a source not in the realm, worn
  as emissive + sync-driven opacity); **vertical-oval eyes** with lids built from
  the close directions (left lid anchored at the top, growing down; right lid
  anchored at the bottom, growing up); **two black ear columns** on independent
  pivots with a **seam where ear meets head, worried smooth** (a smooth torus ring
  at each ear's base). userData: longearsFace, longearsFaceMats, longearsEyes,
  longearsEyeLids, longearsEars {fox, behind}.
- **`syncLongEars(m, mesh, now, dt)`** (called in `syncMonsterMeshes` for pillar
  kind, beside syncCaptain's/syncHoneybear's calls): face mats' opacity from
  `longearsFaceOpacity`; per-frame yaw histories for the fox and for the point
  behind the fox (his facing line, `LONGEARS_BEHIND_CELLS` behind him), each ear
  wearing `longearsLaggedYaw` at its own lag; lids scaled from `longearsEyeClose`;
  the two-tick voice fired when `longearsTickAudible(distCells)` (≤ 6 cells) on a
  per-thing `LONGEARS_TICK_CYCLE_MS` cooldown (`longearsTickAt`).
- **Sfx:** `longearsTick()` — exactly the two offsets from `longearsTickOffsetsMs()`
  sounded as very quiet sine ticks; there is no third slot to sound.
- **Charm exemption:** `cuteMotion` returns immediately for pillar kind — the body
  is pillar-still; only the ears and the eyes move. (The shipped call line
  `if (m.kind !== "flicker") cuteMotion(...)` stands byte-identical — see fix 1.)
- **Intro card:** pillar renamed on its own card to **THE LONG-EARS** with the
  teaching addition as epithet ("stillness is a posture, not an absence").
- **Untouched:** fight tables/mechanics — kind id `pillar`, hp 3, stage
  ticks [10, 20] / names [Flagged, Posted, Pillared], action repertoire
  [guard, lunge, spit], base ticks 6, spit range 11, `pillarRises` 1-in-4 before
  bracehold, phase≠2 visibility, carriable, cap-counted, scar-only drops — all
  pinned standing (see longears pins + the pre-existing pillar section, green).

### test3.mjs — new `longears:` pins (25 checks, all passing)
Ear lags 0.3 s / 0.9 s distinct; ear target discipline (one fox / one behind);
behind-point math; lagged-yaw reads (300 ms vs 900 ms over one history, empty →
null); binary accel 0-or-ceiling; stride desired at ceiling in the asked
direction only; **behavioral `_monsterMove` sequence — one ceiling stride, six
still ticks, one more stride**; a spent stride sets the rest state; final
approach inside one cell lands ON the target; **hunt path NOT gated** (1.0 from
rest, as F-GAME-51 pins it); body pillar-still at rest (no spool, no drift);
gate wiring source pin; eye-close directions named; the blink's shape; face
opacity split; mesh source pins (ear columns, white face, vertical ovals, seam,
face mats outside the fade list); lid construction + sync source pins; ear sync
source pins; tick discipline (range 6, exactly two offsets [300, 900], audible
boundary, gain); sfx/sync firing source pins; charm-motion exemption pin; fight
tables untouched incl. **no `MONSTER_ACCEL.pillar` entry** (`monsterAccelFor`
still 1.0); spawned pillar kind/hp; measures-not-reused pin; intro-card pin.
One pre-existing pin updated, named below (deviation 3).

## Composition statement (required)
- **F-GAME-51 (accel model + ceilings) — binary motion, stated explicitly:**
  the Long-Ears layer composes **inside** `_monsterMove`'s integration, on the
  pillar's **non-hunt gaits only** (drift home, search, the held-state settle),
  downstream of `monsterAccelFor` (which still reads the shipped default 1.0 for
  this kind — no `MONSTER_ACCEL` entry is added, per the pre-existing pillar pin)
  and at the desired-velocity ceiling clamp: the gate either leaves the rate at
  **0** (stillness — the default state, not a pause between gaits) or sets it to
  the **active ceiling rate** with the desired velocity requantized to the stride
  velocity (`longearsStrideVelocity` = the active `MONSTER_SPEED_CEILING` in the
  asked direction). There is no intermediate spool: from rest the body is at
  ceiling within the tick, travels **exactly one stride** (one tick at ceiling),
  then the gate zeroes the desired and brakes at the ceiling rate while
  `LONGEARS_REST_TICKS` of stillness run out. The EE 1427/1429 ceilings stand —
  the stride desired IS the active ceiling, so no ceiling can be exceeded, in
  normal or hardcore mode alike. **Fight timing pins are unaltered:** the hunt
  path (`opts.hunt` — the fight's own movement, the stalker's post, the lunge)
  is deliberately NOT gated and spools exactly as shipped; the F-GAME-33/51/97
  hunt, pursuit-cap and snare pins measure that shipped spool on this kind and
  stand green, held additionally by a dedicated longears pin (hunt moves 1.0
  from rest, no rest state written). Action base ticks, stage ticks and cadence
  dials are untouched.
- **Displacement / walls:** no movement source in this design writes a position.
  The stride's displacement integrates through `_monsterMove`'s constraint pass
  (`_monsterEnterable`: the F-GAME-44 bubble plus `_monsterPassable`) exactly
  like every other motion — a stride whose destination cell is refused is
  projected or spent against the wall by that pass, and the stillness follows
  all the same. A recoil-carried velocity (F-GAME-96 writes velocity only) is
  never a gait: on a non-hunt integration the gate zeroes the desired and the
  body brakes to stillness inside one tick, its displacement still passing the
  same constraint pass.
- **F-GAME-97 (stance):** composition stands for the pillar — its stance terms
  are the shipped full factor (only flicker/guardian are special-cased,
  untouched). `syncLongEars` writes only the ear pivots' local yaw, the eye
  lids' scale and the face materials' opacity — never mesh rotation.z, scale.y
  or position — so the stance lean/crouch/shift remain applied by the caller's
  block after heading yaw exactly as shipped, with nothing of the Long-Ears'
  to compose against them.
- **F-GAME-96 (recoil):** composition stands — `STRIKE_RECOIL_*`, the aggression
  dials and `_monsterStepBack` are untouched; the recoil impulse writes velocity
  only and its displacement integrates through the (ungated) hunt path exactly
  as shipped, so the F-GAME-96 displacement pins stand. `syncLongEars` writes
  no mesh position offsets, so the recoil/flinch offsets stand exactly as shipped.
- **Earlier slices' measures NOT reused:** no split blink, no held grin, no
  whistle, no limp, no never-blink, no head scale/tilt, no stitch eye, no gaze
  offset, no fourth-step hitch, no mis-gapped hum — pinned by the not-reused
  check over both the pillar mesh branch and `syncLongEars` (his wrongness is
  the independent lagged ears, the asymmetric eye closes, the pillar-still body,
  the binary one-stride ceiling translation, and the two-tick sound, and his alone).

## Build + builder's unit checks (build.out, fix1.out, fix2.out, unit2.out)
- `python3 build3.py` (full): exit 0 — NOT degraded (narration: 38 beats embedded);
  then `python3 build3.py --lite`: exit 0 (assets/1734 snapshot regenerated,
  54 files + manifest; git-guard rule 6 holds). "intro film: NOT EMBEDDED — video
  dropped per Play 1, EE1232" is the shipped behavior of this lineage, not a
  degradation (no NOT FOUND).
- **Unit (builder's own check, final): `node test3.mjs` — 2486 passed, 0 failed,
  exit 0,** including all 25 new `longears:` checks and every pre-existing pin
  (pillar fight/seeding/visibility, F-GAME-33/51/95/96/97, Whistler, Captain,
  Honeybear, ceilings) unweakened. 2461 (EE 1734 consumer count) + 25 = 2486.
- First run was 2481/5: four failures were the builder's own pin wiring — the
  mesh-source slice ended at the first `if (kind === "mesa")` in the file (an
  earlier occurrence outside the mesh builder), fixed by slicing from the pillar
  branch's own anchor (hub-fix1.py) — and one was a real collision: the
  cuteMotion call-line edit broke the Whistler's exact-string stillness pin,
  fixed by restoring the shipped call line byte-identically and moving the
  pillar exemption inside `cuteMotion` as an early return. Second run 2485/1:
  the not-reused pin's `limp` token false-matched the shipped word "glimpse"
  (the fade's own vocabulary, present in the pillar branch's shipped comments);
  the token was narrowed to the actual measure (`the limp` / `LIMP`) — the
  check's intent and coverage are unchanged (hub-fix2.py, test-only). Third run
  fully green. **No pre-existing assertion was weakened, reworded, or removed**
  except the single intro-card rename pin named in deviation 3.

## Build hashes (final.out)
- demo169/index.html sha256 `881b97575fbb174396cffc3077fc619b5dfbede3ef8439b5e285974988fec870` (6,637,097 B)
- demo169/_built_module3.mjs sha256 `7b06115bdc4d0112e3377c98a0811f638380ab5690e8ef50dd872a90702b3f1c`
- demo169/lite.html sha256 `a9ff004a53dbbf72f09024b4f598cdd65eebcb0638605e1347c9d5a538e555a1`
- demo169/world.js `eb573584…`, game3.js `754a00e5…`, test3.mjs `b7a404c8…`
- **NF_SHIP_EE:1734 exactly 1× in index.html, lite.html and game3.js** — never stamped.

## Delta footprint vs demo168 (final.out, `diff -rq`, snapshot dir excluded)
Exactly the hot files named at DESIGN: **world.js, game3.js, test3.mjs** changed;
built outputs **index.html, _built_module3.mjs, lite.html** regenerated by
build3.py only. **build3.py and page3.html byte-identical** (cmp-verified).
lite.html differing is a regenerated build output (its loader embeds the package
hash, which changed because the sources changed — the EE 1679 pattern), not a
source edit. demo169/assets/1734/ is the git-ignored snapshot the tree's own
build regenerates.

## Deviations named
1. **Binary motion composes on the non-hunt gaits only.** The EE 1731 design
   layers binary motion "inside the accel model" while pinning the shipped
   pillar fight as unchanged. Those two clauses collide on the hunt path: the
   generic F-GAME-33/51/97 pins stage the shipped hunt spool, pursuit cap,
   stalker pace and snare on this kind, and gating the hunt would rewrite them
   (the Honeybear slice hit the same collision and resolved it the same way,
   EE 1710 deviation 1). The build resolves it in favor of both texts as far
   as they can both hold: the binary gate applies to drift home, search and
   the held-state settle — the walks by which a player first meets him, where
   "stillness is a posture" is the encounter's feel — while the hunt (the
   fight's own movement) spools exactly as shipped, held by a dedicated
   longears pin. The one-stride translation remains the attack's *read*: the
   lunge is a single committed stride at the post, and the mesh/sync layer
   wears the stillness everywhere (charm-motion exemption, ears/eyes only).
2. **lite.html regenerated** (above) — a necessary output of the `--lite` build
   the unit suite requires, as at EE 1679.
3. **One pre-existing pin updated for the redesign's own rename:** the pillar
   intro-card pin now reads `THE LONG-EARS` instead of `THE PILLAR` — the
   redesign renames the kind on its own card, exactly as the Honeybear slice
   renamed the glimmer's card (its pin updated the same way at EE 1710). The
   pin's other clauses (own-name intro key, buildMonsterMesh) stand unchanged,
   and a new longears pin holds the card name + teaching addition.
4. **No pin gap:** every designed behavior the brief listed is pinned in unit
   (independent 0.3 s / 0.9 s ear lags, one ear on the fox / one behind him,
   body pillar-still with only ears/eyes moving, binary accel 0-or-ceiling,
   exactly one stride per translation, left eye top-down / right eye
   bottom-up, no sound at range + exactly two ticks never three inside 6
   cells, fight tables untouched, kind id pillar unchanged, earlier measures
   not reused). Nothing was left unpinned.

## State left for the TEST tick
- Uncommitted, exactly as producer practice requires: hub worktree
  `~/nf-build-ee1736` on branch `ee1736-longears` at HEAD
  `5c3baaac84bbd869dff27b20bd44b2e0b9c69062`; `git status --porcelain` shows only
  `?? builds/demo169/`. exo unmoved at 5c3baaa. Nothing staged, stamped, pushed,
  or installed; demo168 and every staged/live tree untouched.
- Ready for TEST: unit green on the builder's own checks (2486/0); Jenkins e2e is
  the TEST tick's to run. Rulings preserved: Lance unruled/dormant, token (n)/(o)
  draft behavior, price $6 via Gumroad only.
