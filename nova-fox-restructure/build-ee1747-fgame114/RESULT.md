# Nova Fox BUILD — F-GAME-114 "the guardian never enters the wall" (engine stream) — EE 1747 tick

Builder's own checks (not the TEST verdict). All execution hub-side on aletheia-core
(100.88.154.1, wbic16) via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory).
Nothing built on the hatch VM except this RESULT.md. No e2e/Jenkins (TEST stage's
job), no push to exo, no merge, no staging to awsbox, no NF_SHIP_EE stamp.
Evidence: verify.out, create.out, inspect*.out, fixture-first3.out,
fixture-first4.out, fix.out, fix2.out, fix3.out, recap2.out, recap3.out,
final.out, commit.out, hub-*.sh / hub-edit-*.py in this directory.

## Starting-state verification (verify.out, create.out)

- Hub `origin/exo` == `ls-remote origin exo` ==
  `bc23c7f4084f6b8337b18ef0a492a20492f23f92` (EE 1743 stamp head, demo170
  lineage) — exactly the briefed base; still unmoved at end of tick (final.out).
- demo171 FREE hub-wide before use; worktree path `~/nf-build-ee1747` free;
  no prior `ee1747*` branch local or remote.
- demo170 identity (in `~/nf-ship-ee1743/builds/demo170`): index.html sha256
  `a3540e03ef7e9c98863797e8bc9815fa2dc6e20f277da982749c0c7ddbf8a375`,
  world.js `eb573584c5a81c676b253ab47787c1ae67a8b9d7f0f3599a2f8fd2e6f673a9a9`,
  test3.mjs `b7a404c836cbbe94c488aa7da6c24433c8936ba0f5122404aae88d007e19ebab`,
  build3.py `821e5fba…`, page3.html `8be22b28…`; NF_SHIP_EE:1743 exactly 1×.
  demo170 verified untouched at end of tick (final.out hashes match start).

## Fresh tree demo171

- New hub worktree `~/nf-build-ee1747`, branch
  `ee1747-fgame114-guardian-wall`, at exo head bc23c7f.
- Copied with the repo's copy-tree.sh:
  `bash ~/nf-ship-ee1743/copy-tree.sh builds/demo170 builds/demo171`
  ("left behind 0 generated snapshot dirs"). Post-copy hashes byte-identical
  to demo170. demo170 never edited.

## Fixture-first evidence (pins before production code)

19 new `fgame114:` pins were written into demo171/test3.mjs FIRST and run
against the unfixed world.js (demo170 code). Two pin-strengthening passes
were needed and are part of the record:

- First form (fixture-first3.out): 2495 passed / 10 failed — the recoil and
  settle-carry pins passed pre-fix because a settle brakes a 1.0 impulse
  inside one tick with zero displacement (F-GAME-51 physics), so those
  scenarios as staged never displaced the body. The recoil pin was
  re-driven as the fight actually carries a kick (kick + the next stalk
  integrations) and the settle-carry pin at a carried ceiling-speed
  velocity (fixture-first4.out: 2489 passed / 16 failed).
- Final form (recap3.out — final pin set, world.js restored byte-identical
  to demo170's, sha `eb573584…`): **2489 passed, 16 failed, exit 1. All 16
  failures are fgame114 pins; zero non-fgame114 failures.** The 3 pins
  that pass pre-fix are the open-floor slam-reach regression pins (one per
  phase) — they pass both ways by design; they guard against the fix
  stranding the guardian. Representative failures (every phase):
  `_monsterPassable` admits pillar/pedestal/wall-adjacent cells; stalk
  drives the body into pillar block (52,5,31) at pos 26.00,15.00; rush
  enters it at 25.94,15.00; settle-carry likewise.
- Pin coverage: phase (hp 30/20/10 → guardianPhase 1/2/3) × source (stalk
  pursuit, F-GAME-96 strike recoil carried by the next integrations, rush
  at GUARDIAN_RUSH_ACCEL with the wheel's own desired-velocity shape,
  settle with a carried MONSTER_SPEED_CEILING velocity) × obstacle (all
  six pillar columns (44/52/60 × 31/40), the Deep Stone pedestal (60,35),
  all four perimeter walls), asserting the body box never overlaps a solid
  block via the baseBlockAt/isSolid oracle — plus direct `_monsterPassable`
  refusal/admission pins per phase and the per-phase open-floor
  slam-reach regression.

## The fix (demo171/world.js only — production)

1. **Named body half-extent:** `GUARDIAN_BODY_HALF_BLOCKS = 0.8` (exported),
   pinned from the shipped mesh: game3.js guardian scale 1.7, torso
   BoxGeometry 0.78×0.72×0.92 local ≈ 1.33×1.56 blocks worn; the deep
   axis's half is 0.78, rounded to the 0.8 square half-extent.
2. **`_guardianBodyClearAt(m, px, py)`** (new Subspace method): the body
   box about the position must stay inside the Hall interior span and off
   every solid column it overlaps at the standing span (floorY+1..floorY+2),
   read through `baseBlockAt(this, …)` + `isSolid` — perimeter brick, the
   six pillar columns, the pedestal, shaft spiral bricks. Outside the
   dungeon realm it returns true (bbox rule alone stands, as shipped).
3. **`_monsterPassable` guardian branch:** the DUNGEON bbox is kept as the
   outer bound; a candidate cell is additionally passable only if the whole
   body centred on that cell is clear (`_guardianBodyClearAt(m, gx, gy)`).
   The surface branch is byte-untouched — strictly additive for "guardian".
4. **Swept integration in `_monsterMove`:** for kind "guardian" only, the
   constraint pass's accepted displacement is swept — body-clear sampled
   every 0.2 cells along the step; a refused sweep falls back to the swept
   axis projections (mirroring the existing wall-slide), else the position
   holds, velocity zeroes, `blocked=true` (the rush reads that as spent,
   exactly as a centre refusal). No call-site changes; stalk, drift,
   settle-carried recoil and rush all inherit through the single seam.
   No other kind's motion changes (the sweep block is guardian-gated).

Heart-collection gating untouched, per the fixture's out-of-scope ruling.

## Deviation — body-box centre convention (named, with evidence)

The DESIGN RESULT (§4) reads the mesh centre from game3.js
`monsterWorldPos` as (px*2+1.5, py*2+1.5) — verified accurate as the mesh
GROUP anchor (bx = px*2+1, returned +0.5). Centring the body box there at
half-extent 0.8 was implemented first and produced: all 19 fgame114 pins
green, but 3 shipped pins red — F-GAME-41 (rush from the guardian's post
travels 0: the post row, gy 19, becomes impassable past the (60,40) pillar
corner at cell 29), F-GAME-51 (8) (same rush, travelled=0; its shipped
comment records the rush as "spent against the Hall's own bound" — the
east wall), F-GAME-61 (proxy fight ttk 56 < 60: recoil east is arrested a
cell early, shortening every fight cycle).

Resolution: the body box is centred on the cell's representative block
point (px*2+1, py*2+1) — the point `_monsterPassable` itself has always
named for a cell (bx = gx*2+1) — at the same 0.8 half-extent. Under this
convention every fixture-matrix cell (each pillar, the pedestal, the
wall-adjacent cells) is still refused, the guardian's shipped reach is
preserved exactly (east reach still ends at the wall, gx ≤ 30 as F-GAME-96
pins), and the full suite is green with no assertion weakened, reworded,
or removed. The convention and its reason are also recorded in code
comments at `GUARDIAN_BODY_HALF_BLOCKS` and `_guardianBodyClearAt`.
Evidence: fix.out (mesh-anchor form: 2502 passed / 3 failed, the 3 above),
fix3.out + final.out (representative-point form: 2505 / 0).

## Final verification (final.out, commit.out)

- **Full unit suite (hub-side, demo171): 2505 passed, 0 failed, exit 0**
  (2486 at demo170 + 19 new fgame114 pins, all 19 ok).
- Builds: `python3 build3.py` exit 0 and `python3 build3.py --lite` exit 0
  (the --lite run regenerates the assets/1743 snapshot + lite.html; the
  suite's T-3/MW checks read them). index.html 6,641,655 B, sha256
  `a7aacda78466a25ef57e7f3ddd18efb3f393d9ac82effbcc89cb667880134fba`.
- `node --check` clean: world.js, game3.js, test3.mjs, ideas.js,
  economy.js, forms.js, _built_module3.mjs. (build3.py/page3.html are not
  JS; they are byte-identical to demo170's, below.)
- **NF_SHIP_EE:1743 exactly 1× in index.html and 1× in lite.html** —
  inherited stamp kept; producer did not stamp.
- **Delta footprint vs demo170:** source changes ONLY in
  `builds/demo171/world.js` (sha `9a56c614944a0773bb0a038be1add64b0701bc4e32248c6772d7723502c8fbf9`)
  and `builds/demo171/test3.mjs` (sha `147405837dda7c76cc9e37a44d84f29c985ae231de31e45d34e0d13fc50d2d7d`);
  built outputs regenerated by build3.py only (index.html,
  _built_module3.mjs `0271ec1a…`, lite.html `b73df7b2…`; the git-ignored
  assets/1743 snapshot regenerated in-tree). **build3.py, page3.html and
  game3.js byte-identical to demo170** (cmp-verified).
- Git: committed in `~/nf-build-ee1747` as
  `0689864350cb77e0b8b53c953e97fcb8379b0c10` on branch
  `ee1747-fgame114-guardian-wall`, pushed to origin (push exit 0);
  `ls-remote` verifies the branch at that commit and exo still at
  bc23c7f4084f6b8337b18ef0a492a20492f23f92. Nothing staged to awsbox.

## Notes / not verified

- One mid-run runner call was interrupted by a hatch service restart
  before it reached the hub; hub state was checked before re-running
  (fix2.out / diag10.out) — no partial edit resulted; a first patch
  attempt then failed on a comment-string mismatch and applied nothing
  (fix2.out), corrected in fix3.
- E2E was NOT run — TEST stage runs it via Jenkins only, per the loop.
- The fixture itself stays OPEN until Will's played verdict on an
  installed carrying build (per the EE 1746–1747 design entry); this
  BUILD's bar was the staged-Hall replay pins, which now pass.
