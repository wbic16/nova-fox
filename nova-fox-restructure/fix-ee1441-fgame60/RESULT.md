# F-GAME-60 — THE SOFTLOCK — producer RESULT

Built EE 1441–1443 (report stamped EE 1443). Producer item only:
not staged, not pushed, NF_SHIP_EE never re-stamped, awsbox and
the player-identity worktree (~/nf-identity-build, builds/demo87)
untouched.

## Stack base

- Worktree ~/nf-ee1427 on hub (aletheia-core), NEW branch
  `ee1427-fixes`, from exo head cb394e9 ("demo86: stamp
  NF_SHIP_EE:1440", unit baseline 1503/0 — re-verified by running
  the suite on the unmodified copy: 1503 passed, 0 failed,
  suite-baseline-full.out).
- builds/demo86 copied to builds/demo88 inside the worktree; ALL
  edits land in builds/demo88 only. This item sequences behind
  the player-identity item (demo87) in log order; the coordinator
  handles the final stack statement.
- NF_SHIP_EE stamp token in demo88/game3.js: exactly 1 occurrence
  of `NF_SHIP_EE:1440` before and after the fix (grep-verified,
  commit.out) — inherited, never re-stamped.

## Commit

- f5511e3b5cd9223bb852005e73608cc3ef8f40d3 on branch ee1427-fixes
  (parent cb394e9), ONE commit, NOT pushed.
- Footprint vs demo86 (diff -rq: exactly 3 files differ):
  - builds/demo88/world.js — 44 diff lines (dungeonBlockAt only)
  - builds/demo88/game3.js — 20 diff lines (openRift only; the
    shaping-strike Hall refusal at ~8657 is untouched — the game3
    diff is the single openRift hunk, commit.out)
  - builds/demo88/test3.mjs — 86 diff lines (one appended
    F-GAME-60 pin block; no existing pin edited or weakened)
  - Everything else in demo88 is a byte-identical copy of demo86,
    including _built_module3.mjs / index.html / lite.html: build
    outputs were NOT regenerated in this producer item (the
    demo86 landing pattern has the consumer regenerate them).

## Fix (a) — shaft foothold spiral (world.js, dungeonBlockAt)

- The shaft branch now applies for y > D.floorY (was y > D.ceilY):
  the spiral runs continuously from y = floorY+1 = 5 (stand 6, one
  rise from the hall floor's stand at feetY 5) to the top, in the
  SAME rotation (pi = (href − y) mod 8, href = heightAt at the
  shaft center = 22). Inside the shaft footprint the shaft rule
  governs the interior span — the (44,31) hall pillar no longer
  stands in the shaft for y 5..10. Center column stays open for
  the drop; floor layer (y = floorY) and everything outside the
  shaft footprint are byte-identical in behavior.
- Peg advancement: when the rotation-pegged perimeter column's
  own surfaceH <= y, the peg advances in rotation order to the
  next perimeter column with surfaceH > y. One brick per level
  wherever a covering column exists; no brick where none covers
  (y = 22, 23: none, as before in effect).
- Resulting bricks (probe-final.out): one per level y 5..21 —
  y5 (45,30), y6 (44,30), y7 (44,31), y8 (44,32), y9 (45,32),
  y10 (46,32), y11 (46,31) [the former first foothold, unchanged],
  y12 (46,30), y13 (45,30), y14 (44,30), y15 (44,31), y16 (44,32),
  y17 (45,32), y18 (46,32), y19 (46,31), y20 (46,30),
  y21 (46,32) [advanced + headroom-guarded, see Deviation].

## Fix (b) — rifts ground at the fox's level underground (game3.js)

- Seam chosen: riftEnd's feetY argument, passed from openRift.
  openRift now computes foxFeetY = Math.floor(state.pos.y − 1.01)
  (the riftStep dy convention) and passes
  `underHall ? foxFeetY : undefined`, where underHall = fox is in
  DUNGEON.realm, gravity is normal (gravityOf >= 0, so the
  inverted-realm standFeetY convention is untouched), inTheHall
  (world.js) holds at the fox's position, and heightAt at the
  fox's column exceeds foxFeetY by > 2.4 — the world's own
  inTheHall/heightAt evidence, no hardcoded y.
- Above ground, no override passes (undefined): riftEnd grounds
  the near ring on standFeetY of its own column exactly as
  before; the EE 954 slope comment and rule stand. Existing
  rift/inversion pins pass UNEDITED.

## Pins (test3.mjs, 6 added, none weakened)

1. One foothold per level y floorY+1..23 wherever a perimeter
   column covers the level (count of solid cells in the shaft
   per level == 1 if any perimeter heightAt > y, else 0).
2. BFS standable-path pin (recon probe's climb model:
   baseBlockAt/heightAt/isSolid, 8-neighborhood, falls allowed,
   max rise 2, bounded to the hall neighbourhood, early exit at
   the first surface stand): a standable path EXISTS from the
   hall floor to the surface.
3. Shaft center stays open for the drop; floor layer intact
   under the shaft.
4. openRift source pin: the underHall seam (inTheHall +
   heightAt evidence + `underHall ? foxFeetY : undefined`) is
   present in openRift's body.
5. Trigger arithmetic pin: a tune at the hall floor plants the
   near end at foxFeetY == DUNGEON.floorY, |dy| = 0 < 2.4 for
   riftStep, while heightAt grounding at the shaft center
   exceeds it by > 2.4 (the old defect, on the world's numbers).
6. Above-ground unchanged pin: the override ternary passes
   undefined off-Hall and riftEnd's default
   `? feetY : standFeetY(realmId, x, z),` stands verbatim.

### demo86-failure demonstration (required)

probe-bfs.mjs (the pin's BFS as a standalone probe) run BEFORE
the fix (baseline.out, unbounded form) and re-run with the
final bounded form (probe-final.out):
- demo86: FAIL, exit 1 — visited 390, highest feetY 7, no
  surface exit; bricks only y 11..20 (plus the (44,31) pillar
  y 5..10).
- demo88 pre-fix copy: identical FAIL.
- demo88 fixed: PASS, exit 0 — visited 408, highest feetY 22,
  surface exit at rim stand (47, 22, 31).

## Gates

- node --check world.js and game3.js: clean.
- Unit suite in demo88 (node test3.mjs): **1509 passed, 0
  failed** (baseline 1503/0 + 6 new pins). Full output:
  suite88-full.out.
- Re-pins: NONE. No existing pin was edited. The realm
  fingerprint pins are heightAt-based and the Nova column hash
  samples x/z 0..31 (outside the shaft), so no fingerprint or
  generation pin moved — verified by the fully green suite with
  zero re-pins.

## Deviation (one, named)

- Headroom guard on the peg advance (fix a): the brief's literal
  first-covering-column advance puts the y=21 brick at (46,31) —
  the same column as the y=19 foothold — sealing that foothold's
  stand (its head cell is y=21), and the brief's own BFS pin then
  FAILS one step from the surface (probe run recorded in
  patch-and-probe.out: highest feetY 19, no exit). Per the
  brief's rule that the BFS pin decides whether the climb
  completes, the advance now keeps walking the rotation past a
  covering column that repeats the raw rotation peg of two
  levels below, landing y=21 at the next covering column
  (46,32). Still one brick per level, same rotation order,
  dungeonBlockAt-local; the BFS pin passes. This is the only
  departure from the brief's literal peg rule.

## Evidence (this directory)

hub-setup.sh / setup.out, hub-inspect*.sh / inspect*.out,
hub-baseline.sh / baseline.out, probe-bfs.mjs / probe-final.out,
hub-patch.py / patch-and-probe.out, hub-patch2.py /
patch2-and-probe.out, hub-patch-tests.py, suite88.out /
suite88-full.out, suite-baseline-full.out, hub-commit.sh /
commit.out, postcommit.out (clean tree, HEAD f5511e3).
