# DESIGN investigation EE 1746 — F-GAME-114 "the guardian never enters the wall"

- Tick/stage: EE 1746, DESIGN-stage, READ-ONLY. No edits, commits, pushes, builds, or tests run.
- Evidence: hub-side on aletheia-core (100.88.154.1, wbic16) via fleet-ssh.sh; scripts `hub-check*.sh` / `hub-locate.sh` and outputs `hub*.out` in this directory.
- Surface inspected: `~/nf-ship-ee1743/builds/demo170` (a clone whose HEAD == origin/exo), cross-checked by `git grep`/`git show` against `~/nf-repo` at `origin/exo`. Source files are `world.js` (6,170 lines), `game3.js` (15,226), `test3.mjs` (14,934) in `builds/demo170/`. Line numbers below are world.js/game3.js/test3.mjs in demo170 unless noted. (`_built_module3.mjs` and `index.html` in the same tree are built copies of the same code — not separate sources.)

## 1. Head + tree confirmation

- `origin/exo` in ~/nf-repo = `bc23c7f4084f6b8337b18ef0a492a20492f23f92`; `git ls-remote origin exo` = same. **MATCHES the brief's expected head.**
- ~/nf-repo's own working-tree HEAD is an older local commit (`b3de164…`, the EE 1613 recoil branch head) and its working tree only materialises builds up to demo130 — demo170 exists in the exo tree (`git ls-tree origin/exo builds/` lists demo170) but is not checked out there. This is the known local-HEAD vs origin/exo distinction from prior ticks, not a head mismatch.
- demo170 present and byte-accounted in two hub clones: `~/nf-ship-ee1743` (HEAD == origin/exo == bc23c7f…) and `~/nf-consumer-ee1742` (origin/exo == bc23c7f…; local HEAD 8804ba2…). All reading was done in the nf-ship-ee1743 copy.

## 2. The prior diagnosis — VERDICT: CONFIRMED, and refined in three places

Prior: "`_monsterPassable` / `_monsterMove` in world.js — guardian gets only DUNGEON bounding-box test, never Hall geometry, and only the destination cell is tested."

### 2a. `_monsterPassable(m, gx, gy)` — world.js:2987 — CONFIRMED verbatim

```js
_monsterPassable(m, gx, gy) {
  const bx = gx * 2 + 1, bz = gy * 2 + 1;
  if (m.kind === "guardian") {
    // The guardian keeps the hall.
    return bx >= DUNGEON.x0 + 1 && bx <= DUNGEON.x1 - 1 &&
      bz >= DUNGEON.z0 + 1 && bz <= DUNGEON.z1 - 1;
  }
  // surface kinds: |groundHeightAt(next) - groundHeightAt(cur)| <= 3
}
```

The guardian branch is a pure bounding-box test on the cell-centre block (bx,bz). It never calls `baseBlockAt` / `dungeonBlockAt` / `isSolid` / `groundHeightAt`. Every interior solid of the Hall (pillars, pedestal — §3) is invisible to it. The surface-monster branch, by contrast, does test real (edited) ground via `groundHeightAt` — the guardian is the only kind whose passability ignores geometry entirely.

### 2b. `_monsterMove(m, tx, ty, pace, opts)` — world.js:2744 — CONFIRMED with refinement

- F-GAME-51 accel integrator: desired velocity (ceiling-clamped at `MONSTER_SPEED_CEILING` = `MONSTER_CEILING_NORMAL` 1.939275 cells/tick, hardcore 3.16875 — world.js:581-583), bounded accel, then ONE constraint pass.
- Constraint pass: candidate cell = `(round(npx), round(npy))` only. If that cell is not `_monsterEnterable`, it tries the two single-axis projection cells (wall-slide), zeroes the blocked axis's velocity; if neither, position holds, velocity zeroes, `blocked=true`. Its own comment states the invariant it actually guarantees: "The centre therefore never enters a cell the step machine would have refused."
- Refinement 1 — it is the CENTRE's destination cell, not the body: `px/py` are continuous, `gx = round(px)`; the centre may sit up to 0.5 cell off the cell centre in a "legal" cell while the rendered body (§4) overlaps the neighbouring solid block.
- Refinement 2 — no sweep: per-tick displacement can reach ~1.94 cells (rush spool, recoil carry), and only the destination cell is tested — intermediate cells are never tested, so a thin solid (a 1-block pillar = half a cell wide) can be tunnelled through or landed past even if its cell were made impassable at destination-only granularity.
- `_monsterEnterable(m, cx, cy)` — world.js:~2941: F-GAME-44 bubble (never the fox's own cell) AND `_monsterPassable`. It is the single gate every integrated displacement passes — which is good news for the fix (§7).

### 2c. Refinement 3 — "phase-transition movement" is not a separate mover

`guardianPhase(m)` — world.js:671 — is pure and hp-derived (hp 21–30 → 1, ≤20 → 2, ≤10 → 3; the exact thirds of F-GAME-61). Nothing teleports or repositions the guardian at a phase change. A phase change only re-parameterises the same wheel: phase ≥2 unlocks wind/rush, phase 3 shortens telegraph (2→1 ticks) and exposed (3→2) and raises stalk pace (1→2). The view-side Captain "still phase" at a phase change (game3.js `syncCaptain`) is animation only. So the fixture's "phase-transition movement" leg reduces to: the same stalk/rush/settle paths, at phase-2/3 parameters, must satisfy the wall bar.

## 3. Hall geometry — how the walls actually exist

- `DUNGEON` — world.js:452-460: realm "nova", footprint blocks x0=40, x1=63, z0=26, z1=45 (inclusive), floorY=4, ceilY=10, shaftX=44, shaftZ=30 (3×3 shaft), deepStone {x:60, y:6, z:35}, guardianCell {gx:27, gy:19}. `inDungeon(x,z)` :460 is footprint-only.
- The geometry oracle is `dungeonBlockAt(x, y, z, surfaceH)` — world.js:5159 (private), reached via exported `baseBlockAt(sub, realmId, x, y, z, h)` :5053, with `isSolid(b)` :51. Inside the footprint:
  - Perimeter walls: `x===x0 || x===x1 || z===z0 || z===z1`, `floorY < y <= ceilY+1` → BLOCK.BRICK.
  - Interior: floor BRICK at y=floorY; ceiling BRICK at y=ceilY+1; interior air CARVE for floorY < y <= ceilY, EXCEPT:
    - **Pillars: BLOCK.BRICK columns where `(x - x0) % 8 === 4 && (z - z0) % 9 === 5`** → x ∈ {44, 52, 60}, z ∈ {31, 40} — six 1-block-wide columns standing the full interior height.
    - **Deep Stone pedestal: (60, y=5) BLOCK.STONE, (60, y=6) BLOCK.DEEPSTONE** — note (60,35) is not a pillar cell; it is a free-standing solid inside the room.
    - Shaft (x 44–46, z 30–32, y > floorY): open air plus one spiral BRICK foothold per level on the perimeter rotation.
- Guardian's passable box in block terms is bx ∈ [41,62], bz ∈ [27,44] — i.e. it correctly excludes the perimeter wall ring (the F-GAME-96 pin's "Hall wall") but includes every pillar column, the pedestal/Deep Stone column, and the shaft's spiral bricks. In cell terms (1 cell = 2 blocks, cell centre bx = gx*2+1): e.g. pillar block x=44 lies in cell gx=22, x=52 → gx=26, x=60 → gx=30; z=31 → gy=15, z=40 → gy=20; pedestal block (60,35) → cell (30,17). A guardian centred in any of those cells is centred inside solid geometry at its standing height (it stands at DUNGEON.floorY+1 — world.js:3333, game3.js `monsterWorldPos`).
- The fox, by contrast, collides against this exact geometry: game3.js `solidAt(x,y,z)` :4763 = `isSolid(getBlockWorld(...))`, `collides()` :6922 over the `playerBox()` AABB, `moveAxis()` axis-separated with boundary clamp and y-substepping. The Hall is fully solid-aware for the player and fully invisible to the guardian.

## 4. Guardian identity and body size

- Kind id is the string `"guardian"` (spawn hp 30, world.js:834/3150; MONSTER_ACCEL.guardian = 1.0; repertoire guard/lunge/spit via the generic fight clock, plus its own boss wheel). Spawned once at DUNGEON.guardianCell (gx 27, gy 19) when scroll (0,0) of nova opens (world.js:2056-2057). It is excluded from `carryMonster` (world.js:3227) — no rift-carry repositioning exists for it.
- **No body radius/extent exists in subspace.** Monsters are a continuous point (px,py) + derived cell (gx,gy). There is no radius/half-extent constant for any monster in world.js.
- The rendered body is large: game3.js monster group scale 1.7 for guardian (:5151ff, :6481), torso BoxGeometry 0.78×0.72×0.92 local → ≈1.33×1.56 blocks at scale; CAPTAIN_TOTAL_H = 1.9 local units (world.js, Captain block) × 1.7. Mesh position = `monsterWorldPos` (game3.js:6082): centre at block (px*2+1.5, floorY+1, py*2+1.5). So a centre legally inside a cell adjacent to a pillar/wall already renders the body overlapping that solid by up to ~0.8 block — the visual "clipped into the wall" Will saw does not even require the centre cell to be solid.

## 5. Every guardian movement source — enumerated

Dispatch: world.js:2435 — in `tick()`, the guardian branch runs `_fightTick` (if engaged/aggro) + `_guardianTick` and `continue`s: **the generic hunt/search/drift-home machinery never moves the guardian.** `_guardianTick(m, pcx, pcy)` — world.js:3437 — the boss wheel (guard → stalk → telegraph → slam → exposed → [phase≥2: wind → rush] → exposed → stalk …):

| Source | Call site (world.js) | Mechanism | Passes constraint pass? |
|---|---|---|---|
| Drift to post (guard state, away from home) | `_guardianTick` guard branch, `_monsterMove(m, m.hx, m.hy, 1)` :3450 | accel integration | yes |
| Pursuit / stalk (F-GAME-76 leg) | stalk branch, `_monsterMove(m, pcx, pcy, phase===3 ? 2 : 1, {hunt:true})` :3471, heading via `_turnMonster` (F-GAME-41 cap) | accel integration toward fox's current cell | yes |
| Held states: telegraph, slam, exposed, wind | `_monsterSettle(m)` :2915 → `_monsterMove(..., {desired:{0,0}})` | velocity dies in ≤2 ticks — **but a carried recoil velocity integrates here** | yes |
| Rush (phase ≥2) | rush branch :3534, `_monsterMove(m, px+dvx*4, py+dvy*4, 0, {desired: rushDir × min(4, CEILING, remain), accel: GUARDIAN_RUSH_ACCEL=4.0})` | locked direction from heading at wind end, ≤4 cells total travel, ends on `res.blocked` / no movement / travel cap | yes |
| Recoil from fox strikes (F-GAME-96 leg) | `strikeMonster` :3264 → :3298 `_monsterStrikeRecoil(m, strikerCell)` :2976 → `_monsterStepBack` :2955 | **velocity-only impulse** STRIKE_RECOIL_IMPULSE 2.0 × STRIKE_RECOIL_BOSS_FACTOR 0.5 = 1.0 cells/tick, ceiling-clamped; writes NO position. Displacement happens only through subsequent `_monsterMove` integrations (stalk/settle/rush/drift) | yes, indirectly |
| Contact recoil `_monsterStepBack` (RECOIL_IMPULSE 2.0) | no second caller found for the guardian — `_monsterStrikeRecoil` is its only caller path in world.js | — | — |
| Fight-clock actions (lunge/spit/shadow-spit/guard/roar) | `_fightTick` :3350ff | explicitly NO body movement ("does NOT step the thing in subspace" — lunge comment); damage/events only | n/a |
| Direct gx/gy writes | `spawnMonster` placement :3230-3231 (spawn, legitimate), `_monsterKinematics` re-placement adoption :~2920 (adopts a gx/gy write as a teleport-at-rest — in shipped operation only hand-staged/restore records trigger it), `carryMonster` (guardian excluded) | bypass | spawn/staging only |

Conclusion of the enumeration: **every in-fight displacement of the guardian funnels through `_monsterMove`'s constraint pass and therefore through `_monsterEnterable` → `_monsterPassable`.** There is no hidden teleport, slam-step, or phase-jump to fix separately. The defect is entirely in what that one gate knows: bbox-only, centre-only, destination-only.

Why Will's observation happens, mechanically: stalk or rush drives the guardian at a pillar/pedestal column (e.g. chasing a fox who circles behind the (52,31) pillar, or a rush line through (60,35)); the destination cell is "passable" (inside the bbox), so the body integrates into the column and renders embedded; subsequent steering keeps pressing (hunt desired never tapers to zero) or the axis-projection finds no enterable axis change, so it stays stuck — matching "glitched into the wall and stayed stuck". Recoil composes the same way: a strike beside a pillar kicks velocity toward the column and the next settle/stalk integration carries the centre in. F-GAME-96 leg (5)'s shipped claim ("recoil respects terrain… the Hall guardian above all") is therefore FALSE for interior Hall geometry, exactly as F-GAME-114's relation note suspected — its pin only ever tested the outer bbox (see §6).

## 6. Existing test pins (test3.mjs, demo170)

Grep counts: `_monsterPassable` = 2, `_monsterMove` = 13, `_monsterEnterable` = 3, `guardian` = 142, `DUNGEON` = 24.

- The 2 `_monsterPassable` mentions are **source-string composition checks only**, not behaviour: test3.mjs:6425 ("captain: stride advance is wired into _monsterMove's post-constraint return, and the enterable pass stands (F-GAME-114 composition)" — asserts `worldSrc.includes("return this._monsterPassable(m, cx, cy);")`) and :6563 (same string for honeybear). No test calls `_monsterPassable` with a guardian and a pillar/pedestal cell.
- The one behavioural Hall-wall pin is inside the F-GAME-96 block (~test3.mjs:9855-9875): spawn guardian at cell (30,19) ("the Hall interior's east edge (bx 61; the wall refuses bx 63)"), strike it, assert halved impulse + hitsTaken, then drive `s9._monsterMove(g, 40, 19, 2)` east six times and assert the body stays within the DUNGEON interior bbox and `gx <= 30`. This pins ONLY the perimeter bbox — the behaviour that already works. It does not stage a pillar, the pedestal, a rush, a phase-2/3 fight, or body extent.
- The F-GAME-96 surface recoil pin (override wall, >3 ground jump) tests the surface branch of `_monsterPassable`, which the guardian never takes.
- No pin is named for F-GAME-114's actual check (all phases × all sources × interior geometry). The fixture's staged-Hall replay pin (FAIL on demo148, PASS on fix) does not yet exist in the suite.

## 7. Reusable helpers / swept tests

- **Hall solidity oracle (reusable, in world.js):** `baseBlockAt(sub, realmId, x, y, z, h)` + `isSolid(b)` give the true block at the guardian's standing span (floorY+1 … floorY+2) for any block column, honouring `dungeonBlockAt` (walls, pillars, pedestal, shaft bricks) and overrides. This is the same truth the fox's view collision reads (via getBlockWorld/genChunk).
- **Fox AABB pattern (reusable as design, lives in the view):** game3.js `playerBox()` (HALF=0.3, PHEIGHT=1.8), `collides()` scanning every block in the box span, `moveAxis()` per-axis move + clamp-to-boundary + revert-if-still-colliding, y-substepping at 0.4. test3.mjs:~5519 replicates this substepped AABB in a harness for the gravity fall — precedent for pinning a body-extent test in the suite.
- **No swept/segment passability test exists anywhere** for monsters: grep for swept/segment/substep across world.js/game3.js/test3.mjs finds only the fox's y-substep, the fall-sim replication, and an unrelated "swept arc" comment for the strike visual. `_monsterMove`'s axis-projection wall-slide is the nearest existing mechanism and is destination-cell only.
- `_monsterEnterable` is the natural single seam: every movement source already passes it.

## 8. Recommended fix shape (design-level only — no code written)

1. **Teach the guardian branch of `_monsterPassable` the Hall's real geometry.** For kind "guardian", a candidate cell is passable only if the block columns the body would occupy at its standing span are non-solid per `baseBlockAt`/`isSolid` — covering perimeter walls (already implied by the bbox; keep the bbox as the outer bound), the six pillar columns, the Deep Stone pedestal column, and shaft spiral bricks. Keep the surface branch untouched.
2. **Test the body, not just the centre.** Define a named guardian body half-extent in blocks (derived from the shipped mesh: scale 1.7, torso ≈0.92 local deep → half-extent ≈0.8 block; the design step should name the constant and its source) and require every block column overlapped by the body box at the candidate position to be non-solid — mirroring the fox's `playerBox`/`collides` discipline. Without this leg, centre-legal positions still render clipped into pillars/walls.
3. **Close the tunnel gap.** Either substep the `_monsterMove` integration for the guardian (sample enterability along the step, as the fox's moveAxis substeps falls) or, equivalently at cell granularity, test every cell the swept body box crosses between old and candidate positions. Destination-only testing cannot hold the bar at 1.94 cells/tick (rush/recoil carry) against half-cell-wide pillars.
4. **Keep the single seam.** Implement inside `_monsterPassable`/`_monsterEnterable` so stalk, drift, settle-carried recoil, and rush all inherit it with no call-site changes; verify no other kind's pins move (the surface branch and the F-GAME-44 bubble are shared — the guardian leg must be strictly additive for kind "guardian").
5. **Pins owed (acceptance, staged-Hall replay):** for each phase (force hp 30/20/10) × each source (stalk driven at each pillar + pedestal + each wall; recoil struck toward a pillar and toward a wall; rush locked along a line through a pillar and through the pedestal; settle with a carried recoil velocity beside a pillar) assert the guardian's body box never overlaps a solid block and its centre never enters a solid cell — plus a regression assertion that the existing F-GAME-96 bbox pin and the F-GAME-61 proxy fight still behave (guardian can still reach slam reach of a fox standing in open floor in all phases; no new softlock of the fight itself). The pins must FAIL on demo170 as-is (pillar/pedestal legs) before the fix, per the fixture-first rule.
6. **Out of scope, untouched:** Heart-collection gating (Will's separate ruling), guardian hp/phases/tuning, F-GAME-76's broader pathing quality bar (this fix removes wall entry; "paths well" remains its own played verdict).

## 9. Hot files

- `builds/demoNN/world.js` — `_monsterPassable` (2987), `_monsterEnterable` (~2941), `_monsterMove` (2744), `_monsterSettle` (2915), `_monsterStrikeRecoil`/`_monsterStepBack` (2955/2976), `_guardianTick` (3437), `guardianPhase` (671), `DUNGEON` (452), `dungeonBlockAt` (5159), `baseBlockAt` (5053), `isSolid` (51). (Primary — expected to be the only production file touched.)
- `builds/demoNN/test3.mjs` — new F-GAME-114 pins beside the F-GAME-96 guardian block (~9855-9875); composition string checks at 6425/6563 must keep passing.
- `builds/demoNN/game3.js` — read-only reference for the fix design (body scale 1.7 at :5151/:6481, `monsterWorldPos` :6082, fox `playerBox`/`collides`/`moveAxis` :6913-6990, `solidAt` :4763); no change expected unless the body-extent constant is chosen to live beside the mesh.
- Built copies `index.html` / `_built_module3.mjs` regenerate from the above at build time — never hand-edited.
