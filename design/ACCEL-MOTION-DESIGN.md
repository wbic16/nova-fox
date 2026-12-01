# ACCEL MOTION DESIGN — F-GAME-51 (EE 1420)

Will's words (EE ~1416, verbatim): "monster motion is not
realistic - they should control accel, not vel or pos".
Fixture F-GAME-51 (OPEN): steering integrates acceleration —
velocity changes only through a bounded acceleration over
time, position only through velocity; the tuning v2 caps
survive as limits the model respects, not as writes.

## The defect, as recon found it (FEEDBACK-PLAY-EE1405.md)

Monsters carry no velocity state. Position IS the cell
(m.gx, m.gy); _monsterStep writes the cell directly to a
greedily chosen neighbour; speed is a per-tick step count.
A monster is at full speed the tick it starts and at a dead
stop the tick it arrives. Tuning v2's caps ride that
machine: the pursuit cap is a step-count limit, the
25°/tick heading cap bends an aim cell the step then
teleports along.

## The machine that replaces it

State per monster (world.js, spawnMonster + lazy init on
first move, so hand-built records in tests and any restore
path are covered):

- m.px, m.py — continuous position, cell units (integer =
  a cell's centre, the same space gx/gy index).
- m.vx, m.vy — velocity, cells per 650 ms tick.
- m.gx, m.gy — the DERIVED cell: gx = Math.round(m.px),
  gy = Math.round(m.py), written only by the integrator's
  sync (and at spawn placement). Every existing cell reader
  — fight ranges, strike reach, serialization, the Vision —
  keeps reading gx/gy with unchanged meaning.

One movement primitive replaces every step loop:

  _monsterMove(m, tx, ty, pace)   — one tick of steering
  toward the target cell (tx, ty) at desired pace.

1. Desired velocity D: direction from m.p to the target
   centre, magnitude = pace with an arrival taper:
   - hunt (target = the fox's cell): full pace at distance
     ≥ 1.5 cells, tapering to half pace at the 1-cell hold
     ring — it keeps pressing (the constraint below stops
     the centre; it never stops wanting), and never
     tapers to zero against a living target.
   - waypoint targets (search ring, home, the guardian's
     post): full pace at distance ≥ 1 cell, tapering
     proportionally inside 1 cell — momentum may still
     carry it past the centre; steering then brings it
     back. Overshoot and recover is the fixture's feel,
     not a bug.
2. Acceleration a = D − v, bounded by decomposition
   against the current velocity (when |v| > 0):
   - longitudinal (parallel to v): |a_par| ≤ A_kind.
   - lateral (perpendicular to v): |a_perp| ≤ |v| ×
     MONSTER_TURN_RAD_PER_TICK. Turn rate therefore
     EMERGES from acceleration: the velocity's heading
     can change at most 25°/tick, exactly F-GAME-41's
     ruled rate, with no clamp on any aim. At |v| = 0
     there is no lateral frame: |a| ≤ A_kind (a body at
     rest may start in any direction; its FACING still
     turns at the cap — see below).
   Because each component of a is a shortened (D − v),
   v' = v + a never overshoots D: |v| ≤ max(|v|, |D|)
   every tick, so a desired-speed ceiling is a true
   invariant of |v|, not a clamp applied to v.
3. Integration: v += a; p += v (semi-implicit Euler, one
   tick). Position changes nowhere else.
4. Constraint pass (below) accepts, projects, or refuses
   the candidate position; then gx/gy sync from p, and
   the press-in scroll log fires if the scroll changed,
   exactly as _monsterStep logged it.

Facing (m.heading) is unchanged machinery: born facing
the fox at engagement, turned by _turnMonster at the
25°/tick cap, read by strikes (±60° arc) and the mesh.
Movement no longer reads headingAimCell — steering aims
at the target itself and physics does the curving.
headingAimCell / turnHeadingToward / facingErrorRad stay
exported with their pins; _turnMonster still runs on the
hunt and stalk paths so facing and travel stay married.

## The per-kind table (cells/tick; tick = 650 ms)

Desired-speed ceilings are the record's own composed
speeds, unchanged: monsterSpeed() = 1–2 by world size;
hunt composition (speed + aggro 1 + stage≥2 1 + stalker
far 1) under PURSUIT_CAP_CELLS = 2 (= 6.15 blocks/s; the
fox runs 2.21 cells/tick, so escape at a run stays real —
F-GAME-33). The step-split accumulators (snare ×0.5,
husk ×0.5, bracehold ×0.5, composing multiplicatively)
become pace FACTORS on desired velocity — the same
average pace over any window, exact continuously instead
of by integer carry. The accumulator functions stay
exported and pinned as pure functions; movement reads
the factor.

| kind      | desired speed (hunt)      | accel A | derivation |
|-----------|---------------------------|---------|------------|
| surface   | composed steps, cap 2     | 1.0     | ceiling in 2 ticks: spool-up you can see, engagement pressure (F-GAME-33) intact; stopping distance from ceiling v²/2A = 2 cells — the overshoot the fixture asks for |
| flicker   | transit burst: (snared ? speed : speed×2), cap 2; stop phase: 0 | 2.0 | a 3-tick burst at A=2 runs 2+2+2 = 6 cells — the old burst's exact displacement; decel 2→0 in one tick with no travel, so the stop phase still holds perfectly still (its readable beat is design, EE 1365) |
| husk      | composed × 0.5            | 0.5     | slow by nature (item #6): half pace AND half spool — mass, not just a smaller cap |
| bracehold | composed × 0.5 (×0.25 snared) | 0.5 | the slowest hunter spools slowest (EE 1409 design) |
| guardian  | stalk 1 (phase 3: 2)      | 1.0     | the stalk's shipped paces, spooled |
| guardian  | rush: 4 along rushDir     | 4.0     | the lunge: reaches its full 4-cell travel in one tick unobstructed — the old rush's footprint — but as a body (below) |

Search paces are the shipped ones (speed; flicker burst
speed×2 — search is not pursuit and was never under the
cap). Drift home: speed × the kind's pace factor.
Guardian held states (telegraph, slam, exposed, wind)
run the integrator with desired 0 — it plants its feet
and its velocity dies inside the tell (≤2 ticks at A=1
from stalk pace), so the rush starts from a body at rest
whose direction is its heading, as shipped.

## The paths, re-cast

- Hunt: the composed steps become the desired pace
  (cap, factors as above); _turnMonster still turns the
  facing; ONE _monsterMove toward (tx, ty) — the fox's
  cell, or the flicker's CAPTURED burst target (no
  mid-burst re-aim, as shipped). _noteSeen unchanged.
- Search: _monsterSearch keeps its memory, ring, and
  time-slices; its step loop becomes one _monsterMove
  toward the waypoint at the search pace. The give-up
  tick moves nothing, as shipped (velocity persists,
  unintegrated, that one tick).
- Drift home: one _monsterMove toward (hx, hy); the
  branch gate (derived cell ≠ home) is unchanged.
- Guardian stalk: one _monsterMove at stalk pace; slam
  reach reads the derived cell (Chebyshev ≤ 1), as now.
- Guardian rush: steering suspended. Desired velocity =
  rushDir × 4 with A = 4; rushDir locks from the heading
  at rush start (as shipped — the wind still turns the
  heading at the cap) and is never re-aimed. The rush
  accumulates travelled distance and ends at 4 cells or
  when the constraint pass fully blocks it; then exposed,
  as shipped. The fox's cell refuses it (F-GAME-44),
  below.
- Recoil: _monsterStepBack keeps its name and its caller
  (game3's landed strike) but becomes an IMPULSE:
  v += awaŷ × 2 cells/tick, position untouched by the
  call. The next integrations carry the body back ~1 cell
  before hunt steering recovers it — "one step back, not
  three" (EE 1034) in effect, as physics. The mesh flinch
  (recoilTicks) is untouched.
- Gates (heldOff hysteresis, login guard, cross-realm):
  unchanged as gates. A gated tick integrates nothing —
  velocity is state and persists; the login guard was
  never a motion rule and stays a gate on engagement,
  hunt, and rises (F-GAME-43). The flee law
  (DISENGAGE_TICKS 10 beyond 24 cells, instant at 36,
  REENGAGE_TICKS 30 / 18-cell close-in release) is state
  machinery above motion and is UNCHANGED in effect —
  its pins must pass unedited.

## Constraints — sampled by the motion, never violated

enterable(cell) = cell ≠ the fox's cell (F-GAME-44
bubble separation) AND _monsterPassable(m, cell) — the
shipped ground rule (surface: edited-ground height step
≤ 3; guardian: the Hall's bounds). _monsterPassable reads
m.gx/m.gy as the current cell, which during integration
is still the pre-move derived cell — correct by
construction.

Candidate cell C1 = round(p′). If C1 = current cell,
accept. Else:
- full move enterable → accept;
- else axis-separated (the old machine's wall-slide, as
  projection): the axis whose single-axis cell is
  enterable carries the motion; the blocked axis's
  velocity component is zeroed (spent against the wall);
- both single-axis cells enterable but the diagonal not
  (a corner): move on the axis closing more distance to
  the target, zero the other component;
- nothing enterable: position holds, velocity zeroes.
The centre therefore never enters a cell the step machine
would have refused, and round-derivation makes the test
exact: the centre is in a cell iff round(p) names it.

## Rendering

game3.js monsterWorldPos(m) — the one placement reader
for every monster including the guardian — reads the
continuous position when present:
bx = (m.px !== undefined ? m.px : m.gx) * 2 + 1.
Everything else in the view keeps reading cells.

## Out of scope, named

- Gummy bears: their own mover on g records (world.js
  ~1320/1346), no fight state — untouched.
- Damage, morph, the fight clock, strike arcs: untouched
  except that rush reads its lock as above.
- F-GAME-52 (portals): its footprint (chordTarget,
  world.js ~3113; doCross / portalDestInfo, game3.js) is
  disjoint from this item's (world.js constants ~355–400,
  tick/movement ~1540–2400, spawn ~2045; game3.js
  monsterWorldPos only). This item stacks on the current
  exo head (2089be0, demo82 lineage); whichever lands
  second rebases across disjoint regions.

## Pins (test3.mjs, on the real paths)

New F-GAME-51 section: (1) accel bounded — per-tick
|Δv| ≤ A_kind + ε over a hunt; (2) no instant start —
spawn v = 0, first hunt tick |v| ≤ A < ceiling, first-tick
displacement < full-speed displacement; (3) ceiling
invariant — |v| ≤ PURSUIT_CAP_CELLS + ε across a long
composed hunt; (4) lateral bound — velocity heading
changes ≤ 25°/tick + ε while moving, fox re-placed 90°
off-axis; (5) momentum — at ceiling, a target reversal
still carries the body ≥ 1 cell along its old heading
before the turn wins; (6) bubble — 100 hunt ticks against
a standing fox: derived cell never the fox's, settles
adjacent with |v| small; (7) passability — a >3-step wall
between monster and fox is never entered; the body slides
or stops with the wall-normal velocity component zeroed;
(8) rush — ≤ 4 cells travelled, locked direction under a
moving fox, never the fox's cell, ends exposed; (9)
recoil — the call moves no position, v gains ≥ 1
away-component, the body gives ~1 cell over the next
ticks; (10) a source pin in the suite's idiom that fails
if a direct monster position write reappears on the
movement paths (the only m.gx/m.gy writers: spawn
placement and the integrator sync).
Re-pinning rule for old-machine expectations: ruled
effects (fixtures F-GAME-33/41/42/43/44, the flicker's
beat, the splits' average paces) keep their bars — pins
asserting the old machine's incidental exact cells after
N ticks are re-derived from the new machine and the
change noted in the MR. Unit ends fully green.

## Hot files

world.js (constants, spawnMonster, the tick's movement
branches, _monsterSearch, _guardianTick, _monsterStep /
_monsterStepBack), game3.js (monsterWorldPos only),
test3.mjs (F-GAME-51 section + re-pins). Tree: demo83,
copied from demo82 at exo 2089be0.

## Addendum — EE 1427 speed-ceiling ruling (applied at BUILD, EE 1426)

Will (EE ~1427, verbatim): "make sure monsters max
velocity is 65% of the player's". Applied as a HARD
INVARIANT: no monster's speed ever exceeds 0.65 × the
fox's max velocity, on any movement path. Where a number
in this design exceeded the ceiling, the ceiling won;
the adjustments are recorded here and in the MR.

- Fox max velocity, as found in code: the DASH.
  Ordinary movement clamps horizontal speed to
  (run ? 6.8 : 4.4) × (swift charm ? 1.35 : 1) blocks/s
  (game3.js movement step; best sustained run+swift =
  9.18 blocks/s), but the dash overrides velocity
  outright: vel = dashDir × DASH_SPEED, DASH_SPEED = 15
  blocks/s (DASH_MS 220). True maximum = 15 blocks/s =
  4.875 cells/tick — FOX_MAX_SPEED_CELLS in world.js.
- Monster ceiling: MONSTER_SPEED_CEILING = 0.65 ×
  4.875 = 3.16875 cells/tick.
- Enforcement: the desired-velocity magnitude is
  clamped to the ceiling inside _monsterMove — the one
  point every path (hunt, search, drift, flicker burst,
  guardian stalk, rush, held-state settle) passes
  through — plus a post-kick clamp in _monsterStepBack.
  Since v' = v + a never overshoots D, |v| ≤ ceiling is
  a true invariant, not a clamp on v. A unit pin
  exercises the invariant per kind on the real paths
  (surface/husk/bracehold hunts, flicker search burst,
  guardian stalk, guardian rush).

Per-kind desired velocities vs the ceiling (3.16875):

| path | desired | vs ceiling |
|---|---|---|
| surface hunt | composed, cap 2 | under — unchanged |
| husk / bracehold hunt | composed ×0.5 (→1); bracehold snared ×0.25 | under — unchanged |
| flicker hunt burst | speed×2 under the pursuit cap → 2 | under — unchanged |
| flicker search / drift-home burst | speed×2 = 4 at world speed 2 | ADJUSTED → 3.16875 (never under the pursuit cap; the _monsterMove clamp catches it) |
| guardian stalk | 1 (phase 3: 2) | under — unchanged |
| guardian rush | 4 (this design) | ADJUSTED → min(4, ceiling) = 3.16875; the 4-cell travel cap is unchanged (the final tick's desired = remaining distance; ends on constraint-block / no-progress / 4 cells travelled) |

F-GAME-33 escape math: the effective pursuit cap is
min(2, 3.16875) = 2 — UNCHANGED, and nothing else was
re-tuned. The escape relationship improves in the fox's
favour everywhere else: the sustained run (2.21
cells/tick) already outran the pursuit cap; now even a
capped rush (3.16875) is slower than a dash (4.875),
where the design's rush at 4 ran closer to dash speed.

## Build notes — nuances the BUILD surfaced (EE 1426)

- The 25°/tick emergence claim (above) is exact only
  when the body is not braking: with longitudinal decel
  clamped at −A_kind, a 90° target re-place at |v| = 2
  yields a ~41° first-tick velocity-heading change.
  The build implements the operative formula exactly as
  designed; pin (4) pins the formula plus convergence
  (within 0.35 rad of the new line in 6 ticks).
- Pin (1)'s bound is measured over free-running
  steering. The constraint pass may zero a velocity
  component outright (Δv up to 2 in one tick) — that is
  the named constraint mechanism, not steering
  acceleration; the pin text says so.
- Centre-sampling is this design's exactness rule (the
  centre is in a cell iff round(p) names it): a pace-2
  body can pass over a 1-cell trench without deriving
  into it. Observed at BUILD against a staged trench;
  the shipped pace-1 P-3 trench pin passes unedited.
  Recorded, not changed.
- The rush gained one end condition beside the
  design's constraint-block end: a tick that moves
  nothing ends the rush. Axis-projection can let the
  in-cell axis through (moved = 0) without flagging a
  full block — e.g. a rush spent against the Hall bound
  — and without this the rush never ends. The effect
  matches the design's intent (blocked → exposed).

## Addendum — EE 1429 ceiling-basis ruling (applied at AMENDMENT, EE 1428–1429)

Will (EE ~1429, verbatim): "yes, 65% of normal run
speed...keep the current rate for hardcore mode lol" —
confirming the parent's flag that the EE 1427 ceiling had
been computed from the DASH, and re-basing it: the 65%
ceiling is of the fox's NORMAL RUN speed; the dash-based
rate is kept as the hardcore rate.

- Normal run speed, recomputed from the code constants:
  game3.js's movement step clamps horizontal speed to
  (run ? 6.8 : 4.4) × (swift charm ? 1.35 : 1) blocks/s;
  best sustained run+swift = 6.8 × 1.35 = 9.18 blocks/s
  = 9.18 × 0.65 s-per-tick / 2 blocks-per-cell = 2.9835
  cells/tick — FOX_RUN_SPEED_CELLS in world.js.
- MONSTER_CEILING_NORMAL = 0.65 × 2.9835 = 1.939275
  cells/tick — now the ACTIVE default ceiling
  (MONSTER_SPEED_CEILING, a live `let` binding).
- MONSTER_CEILING_HARDCORE = 0.65 × 4.875 = 3.16875
  cells/tick — the EE 1427 rate, preserved exactly.
- Mode wiring: NO hardcore/difficulty mode exists in the
  tree or the record (searched both). The ceiling is a
  named mode-parameterized pair of constants selected by
  setMonsterCeilingMode("normal" | "hardcore") (unknown
  modes throw; monsterCeilingMode() reads back). No
  player-facing hardcore switch exists yet and no game
  code calls the setter today — the mode UI is NOT
  invented under this item; the hardcore value is present
  and pinned, waiting for a mode to select it.
- Enforcement unchanged in shape: the desired-velocity
  clamp inside _monsterMove and the post-kick clamp in
  _monsterStepBack now read the ACTIVE ceiling, so the
  rush and the flicker search/drift burst clamp to
  1.939275 in normal mode (3.16875 in hardcore).
- Consequences re-checked: F-GAME-33's effective pursuit
  cap = min(PURSUIT_CAP_CELLS 2, active ceiling) =
  1.939275 in normal mode — the cap drops slightly, as
  the brief foresaw (in hardcore it is min(2, 3.16875)
  = 2, the EE 1427 value). The flee law is timer/state
  machinery above motion: every flee/disengage/login-
  guard pin passes UNEDITED under the lower ceiling.
- Pins: the EE 1427 ceiling pins are re-pinned as EE 1429
  (basis + values, ruling cited) and three added — mode
  rejection, the hardcore flicker burst passing the
  pursuit cap again under 3.16875, restore-to-normal.
  Two F-GAME-51 pins re-derived (incidental numbers of
  the old speed regime; ruled effects kept): (5) momentum
  — the ≥ 1 cell carry was pace-2 arithmetic; the pin now
  injects pace = the active ceiling and bars the carry at
  ceiling − A = 0.939275 (measured exactly that). (8) rush
  — travel is now measured at the first exposed sample
  (the rush's own end): at the lower ceiling the rush
  travels 1.939275 to the Hall's bound and the stalk that
  follows walks the body back, erasing the travel from an
  end-of-loop reading (measured 0); the bar stays the
  rush's own > 0 and ≤ 4 cells on the locked line.
- Unit: 1441/0 → 1444 passed / 0 failed. Amendment
  commit e1bd2d5 on branch accel-motion (stacked on
  62fc391), pushed, ls-remote verified. The item stays
  MERGE-READY; F-GAME-51 stays OPEN.
