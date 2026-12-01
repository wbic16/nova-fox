# P-4 — Fight Skills, Tier 2 (world skills) — producer report

Producer item P-4 under the producer/consumer model (Will, 2026-11-27).
Requirements: REQUIREMENTS-EE1087-BATCH.md, Feature 4. Deliverable is a
MERGE REQUEST (tree + commit on exo + entry in DEV-LOOP-LOG.md), never a
ship: this producer does not stage, stamp, or install.

Seed: wbic16/nova-fox@exo head **621608c** (builds/demo43 — the demo41
baseline + Item #4's G1 port (demo42) + Item #5's harness port, harness
only; game files are demo42's). Working tree: nf-env area `p4-fight`
(CDP port 9420), `engine/integration` = the demo43 tree copy with P-1's
delta applied on top (world.js / game3.js / test3.mjs from P-1's area —
the stack base for stack position 1). Baseline unit on this assembled
tree, before any P-4 change: **594 passed, 0 failed** (574 demo42 +
20 P-1 pins; the dispatch brief's "571" was demo41's count, superseded
by the G1 port and P-1 — recorded here so the MR's arithmetic is
honest).

Stack position: 4 of 4 (P-1 geometry → P-2 digging/material → P-3
monsters → P-4). Merge-ready means rebased onto that stack.

## Design (written before the code)

Tier 1 (demo35, EE 1037) is the pattern book: bindings live in the one
store (BINDING_ACTIONS / BIND, Esc-menu remap panel, swap-on-conflict),
verbs are `tryDash`-shaped guards over `performance.now()` stamps in
state, the HUD skills line and the field guide read the LIVE bindings,
and the physics seams sit where the dash already sits (the movement
step's wish direction; the gravity term). Tier 2 follows it exactly.

### Bindings (defaults)

- **feint** — "Gravity feint", default **KeyK**. Home row, beside the
  dash's J; free, unreserved, plays no note (LETTER_KEYS is the top
  row only), walks in neither scheme.
- **shapeStrike** — "Shaping strike", default **BracketRight** ("]").
  Free and unreserved (its left twin plays note 11; this one does
  not). Every other letter is owned — a note, a scheme key, or a
  tier-1 verb.
- **Flute snare** takes NO new binding: it rides the spectral flute's
  existing verb (shift-drag with the mouse, the t-flute touch mode —
  feedback #6), exactly as the requirements frame it.

### 1. Shaping strike — one block, mid-fight, through the record

- Aim is the chisel's own ray (eye + facing, 0.4→5.2 in 0.1 steps,
  first solid cell) — the player's shaping eye, not a new one. ONE
  cell per strike: the current brush is ignored; a combat verb moves
  one block, as a strike lands one blow.
- The write path is P-1's, verbatim: `geoEditRefusal(realm, cell,
  BLOCK.AIR)` first (a refused cell is not carved and not recorded,
  and the popup names the reason in the chisel's own sentences);
  then `sub.chiselBlock` (a cell that will not break names itself —
  bedrock / deepstone / gone); on a break, exactly one
  `geometryLine(realm, cell, BLOCK.AIR, playerName, ts)` queued
  through `queueEcoLine(BACKEND.geoCoord, …)` and
  `reconcileGeometry()` — the same frame, the same outbox discipline
  as a chisel stroke.
- **Combat rate limit** (the requirement: it can never out-dig the
  shaping tools): `SHAPE_STRIKE_CD_MS = 1200` between strikes, plus a
  rolling cap of **30 strike-writes per 60 s** — one line per strike
  against the gateway's ~115/min shared budget, where a single
  full-brush chisel stroke can write 16 lines at a click. The gate
  is a pure function in world.js (`shapeStrikeAllowed(now, lastMs,
  windowStartMs, windowCount)`), unit-pinned at its edges; game3
  keeps the counters.
- **P-2 composition — CARVE-ONLY in this build.** P-2 (carved
  material as inventory) has not landed in the stack at build time,
  so the strike carves only. The place half is a designed seam, not
  a stub: `geoEditRefusal` already judges non-AIR deltas (the hall
  fill and shaft-seal refusals exist for exactly this), and
  `geometryLine` already carries a block id — when P-2 lands, its
  placing verb's consume call is the one call this strike needs to
  place the held material instead of carving; the rate limit above
  already bounds it. Recorded here per the dispatch instruction.
- The strike is a swing: `showSwing()`, the break's noise, the
  popup. It never also strikes a monster, never begins a charge,
  and is not the chisel (no degrees, no brush, no fall-through).

### 2. Gravity feint — a dodge that borrows the realm's gravity

- A dodge, not a dash: `FEINT_MS = 350` ms of *tilted gravity*,
  `FEINT_CD_MS = 2000`. Direction is the wish if there is one, else
  the facing (the dash's rule, same movement-step seam).
- Physics, one pure function in world.js —
  `feintAccel(gravDir, dirX, dirZ, active)` → the acceleration the
  movement step integrates:
  - inactive: `{ax: 0, ay: -23 * gravDir, az: 0}` — the standing
    gravity term, unchanged (23 is the game's gravity constant).
  - active: `ay` is quartered (`FEINT_GRAV_SCALE = 0.25` — the fox
    hangs in the air a breath longer) and the missing pull reappears
    sideways: `ax = dirX * FEINT_BIAS`, `az = dirZ * FEINT_BIAS`,
    `FEINT_BIAS = 30` blocks/s² (between air accel 12 and ground
    accel 42: decisive, not a teleport).
  - The vertical term follows `gravDir`, so in an inverted realm
    the feint hangs toward the ceiling and biases along the dodge
    exactly as it does under honest gravity — the skill reads the
    realm's declared down and leans on it.
- **Read-only, by construction.** The feint consults
  `state.gravDir` — the view's standing read of `sub.gravityOf` —
  and writes nothing: no `queueEcoLine`, no `geometryLine`, no
  `gravityShiftLine`, no `sub.log`. The once-per-day-per-realm
  shift rule is not touched, not even read. The unit suite pins
  both halves: the pure function's output under both gravities,
  and a source pin over `tryFeint`'s body (no write call appears
  in it), plus a Subspace snapshot (wal length, gravity
  resolution, scroll set) unchanged across feint exercise.
- Not untouchable: the dash owns the untouchable breath and the
  ward-strike (`stepDashCombat` keys on the dash alone). The feint
  is positioning — it moves you out of the slam's circle while the
  telegraph runs. In flight, the feint applies its sideways bias
  only (flight already replaces the gravity term).

### 3. Flute snare — the first audio offense

- While the spectral flute sounds (a band change on a mouse
  shift-drag or the touch flute), every living thing of the dark
  in the player's realm within **SNARE_RADIUS_BLOCKS = 18** blocks
  (monster world position to the fox) is snared:
  `m.snareTicks = SNARE_TICKS`, refreshed by every new note while
  the drag lasts.
- `SNARE_TICKS = 6` — the physics tick is 650 ms, so a snare holds
  ≈ **3.9 s** from the last note ("a few seconds"). `SNARE_FACTOR
  = 0.5`: a snared monster moves at half rate. Because monster
  movement is whole cell-steps per tick, the halving is an
  accumulator, not a rounding — pure `snareStepSplit(acc, steps)`
  in world.js returns the whole steps to take and the carried
  fraction, so speed 1 alternates 0,1,0,1 and speed 2 takes 1
  every tick, each averaging exactly half over any window.
- The split sits in the monster tick's shared step computation —
  the pursuit loop AND the drift-home loop — so any movement the
  tick drives is slowed, including P-3's coming search (a pack
  searching its last-known ground moves through the same steps:
  **a snared pack searches slower**, by construction, recorded
  here as the composition point). The counter decrements beside
  the aggro counter's.
- **The Shadow is not snared.** The guardian's fight is its own
  state machine (stalk → telegraph → slam → exposed); the flute
  does not reach it, and the boss probe pair's mechanics stay the
  ones demo35 tuned. `fluteSnare` skips kind "guardian", and the
  tick never consults a guardian's snare field.
- **The cost is the strike window**, mechanically: while
  `state.flute` is active, `tryStrike` and `tryShapeStrike` are
  refused ("your hands are on the flute") — your hands are
  literally on the instrument, and the mouse hand that would
  strike is the hand that drags. Keyed tunes are untouched:
  `playNote` itself gains no snare; only the flute-drag call
  sites (mouse + touch) call `fluteSnare` after sounding a band.

### Tier-1 interactions, stated once

- Feint during a dash: the dash owns horizontal velocity while it
  lasts; a feint queued into it still lends its quartered gravity
  (you hang through the burst) — no double horizontal.
- The Ward's charge is spent by nothing in tier 2. The charged
  strike is unchanged. Shaping strike does not spend, start, or
  cancel a charge.
- HUD: the skills line gains feint and shaping-strike segments
  (ready word or cooldown seconds, from the live bindings, the
  dash segment's idiom) and a snare segment while anything in the
  realm stands snared. The field guide gains the three rows,
  written from the live bindings like tier 1's rows.
- `combatState()` gains `feintCdLeft`, `feinting`, `shapeCdLeft`;
  a new `snareState()` handle lists the realm's snared monsters
  ({id, snareTicks}) for the probe. The Lance is not built, priced,
  hinted, or named anywhere in this item.

### Hot files (the cooperative-rebasing broadcast)

world.js (pure helpers + the monster tick's two step loops and one
counter decrement), game3.js (two BINDING_ACTIONS rows, state
fields, tryFeint / tryShapeStrike / fluteSnare, the movement step's
feint seam, the gravity term's feint branch, two keydown rows, two
flute call sites, the strike-window guard, skills line, guide rows,
combatState), test3.mjs (pins), probe-p4.mjs (new), and the built
artifacts (index.html, lite.html, _built_module3.mjs) via
build3.py. Known neighbours: P-3 also works the monster tick (my
hunks are the step-split in its two loops + one decrement line);
P-2 works the HUD's purse line (mine is the skills line only).

## Build record

Built in the nf-env `p4-fight` area (CDP port 9420), working tree
`engine/integration` = the demo43 tree copy with P-1's delta
(world.js / game3.js / test3.mjs from P-1's area) as the stack
base, then P-4's changes:

- **world.js** — the tier-2 pure section after P-1's geometry
  block: `shapeStrikeAllowed` + `SHAPE_STRIKE_CD_MS` (1200) /
  `SHAPE_STRIKE_WINDOW_MS` (60000) / `SHAPE_STRIKE_WINDOW_MAX`
  (30); `feintAccel` + `FEINT_GRAV_SCALE` (0.25) / `FEINT_BIAS`
  (30); `snareStepSplit` / `snaredSteps` + `SNARE_TICKS` (6) /
  `SNARE_FACTOR` (0.5). The monster tick gains the snare
  countdown beside the aggro counter and routes both step loops
  (pursuit, drift home) through `snaredSteps` when snared.
- **game3.js** — two BINDING_ACTIONS rows (feint KeyK,
  shapeStrike BracketRight); state stamps/counters beside the
  dash's; `FEINT_MS` 350 / `FEINT_CD_MS` 2000 beside DASH_MS;
  `tryFeint` (queue-only, no write call anywhere in its body);
  `tryShapeStrike` (gate → spend → the chisel's aim ray → one
  cell through P-1's write path: geoEditRefusal, chiselBlock,
  one geometryLine via queueEcoLine, reconcileGeometry);
  `fluteSnare` (18-block earshot, guardian + wisp skipped),
  called at both flute band-change sites (mouse + touch) after
  playNote; the strike-window guard in tryStrike
  ("your hands are on the flute"); the feint consumed in the
  movement step (wish-or-facing, dash's rule) and applied at the
  gravity term through feintAccel (flight: bias only; dashing:
  hang only); two keydown rows consulting BIND; the HUD skills
  line gains feint / shaping / snare segments; the field guide
  gains the three rows from the live bindings; combatState
  gains feintCdLeft / feinting / shapeCdLeft / shapeWindowCount;
  new `snareState()` handle.
- **test3.mjs** — 23 P-4 pins: the gate at its edges (first
  press, inside/at the gather, window cap, window expiry, the
  window's share of the gateway minute); feintAccel standing /
  feinting under both gravities; the feint writes NOTHING (wal +
  scroll set unchanged across 1,000 exercises, and a source pin
  over tryFeint's body: no queueEcoLine / geometryLine /
  gravityShiftLine / queueIdeaLine / sub.log); the bindings +
  dispatch source pins; the strike's geometry-path source pin;
  the flute's guardian-skip source pin; the snare split's exact
  sequences (1 → 0,1,0,1; 2 → 1,1,1; 3 → exactly half over 20);
  and the snare in the tick (a hunter closes 12 cells unsnared,
  6 under a held snare, 9 under a 6-tick snare, in 12 ticks).
- **probe-p4.mjs** — the dedicated probe (see Gate evidence).
- Artifacts rebuilt with build3.py --lite: Full index.html
  7,244,766 B (build measure); Lite lite.html **1,730,817 B on
  disk (1,729,866 build measure) — under the 1.9 MB cap** on
  both measures; comment-strip discipline unchanged, sources
  untouched. Tree port: cdp_test3.mjs 9463 → 9471 (demo44's).

## Gate evidence

- **Unit: 617 passed, 0 failed** (stack-base baseline 594 + 23
  P-4 pins), nf-unit.sh p4-fight, hub-side.
- **Probe build #19 (nova-fox-e2e, TREE=builds/demo44,
  HARNESS=probe-p4.mjs): FAILURE 37/11 — a harness failure, not a
  game failure.** Every local leg passed: bindings + live remap,
  skills line + guide, snare (halved closing, strike-window
  refusal), the full boss pair (competent fox wins with
  feintDodges ≥ 1, exposure ≥ 2, phases ≥ 2; standing fox falls),
  inverted feint. The 11 failures share two roots, both in the
  probe's own plumbing: (a) the page booted from a file:// URL —
  Origin null — and the phext.tech gateway's CORS admits only the
  game's own origin, so the page never came online and every
  scroll leg (strike persistence, context-B read-back, flush)
  read empty; (b) the token was seeded raw while the game's LS
  wrapper stores JSON-encoded values, so gameToken() read
  nothing back. Two measurement legs were also hardened (the
  strike's aim whiffed over a slope the 5.2-block ray could not
  reach — the slot was honestly spent; the feint's dv was
  sampled after a polling wait and caught only the breath's
  tail, −3.11 against a −3.0 bar). Fixes (tree follow-up commit
  404a9a3): the page is served as https://fox.phext.io from a
  local stand-in (~/p4-serve.py, 127.0.0.4:443, serving the
  demo44 tree — the P-1/P-2 pattern on P-4's own loopback); the
  token seeds in LS form; the strike scans with an advance until
  its ray meets ground; the feint is measured against a
  same-session control fall with pre-press sampling; the
  artifact check resolves the tree under the runner. Probe
  re-run queued behind the full suite.
- **Probe build #21: FAILURE 39/12 — one runner fact still
  missing.** The Jenkins runner exports NF_URL=file://<tree>
  for the harness lineage it was built for; the probe honored
  it and was back on Origin null. (Its local legs all passed
  again, and the strike legs now passed in full — known 0→1→2
  locally.) A one-minute direct diagnostic (same Chrome,
  stand-in origin) proved the route: version fetch 200, geo
  select 200, geoState online with the scroll read. Round-2
  fixes (tree commit 7faf5dd): PAGE_URL ignores NF_URL
  (NF_PAGE_URL is the probe's own override; NF_URL only
  locates the artifact); the token reads through a fallback
  that survives rotation; the feint is sampled on keyDown
  inside its own breath (the key() helper's sleeps had pushed
  the sample past the 350 ms window: dv −3.87 vs control
  −4.37); the cooldown bar reads the wait that remains; the
  post-flute strike re-faces and presses again before it is
  called refused.
- **Probe build #23 (nova-fox-e2e, TREE=builds/demo44,
  HARNESS=probe-p4.mjs, PORT=9471): SUCCESS — 51 passed,
  0 failed.** Every leg: bindings stand + live remap; the
  game online against the real gateway; the strike carves
  ONE block through the record (the scroll itself now
  carries geo|nova|200,17,199|0|probe-p4-skills and
  geo|nova|200,16,199|0|probe-p4-skills, read back by curl
  from this session), the gather refuses a second press,
  the strike answers after it; a fresh profile renders both
  carves from the chart alone; the feint quarters the fall
  against a same-session control and lends its pull
  sideways, in honest gravity and inverted; the snare
  halves a hunter's closing and the strike window is spent
  while the flute sounds; the boss pair stands — a
  competent fox WINS with the feint as the telegraph dodge
  (feintDodges ≥ 1, exposure ≥ 2, phases ≥ 2, the charged
  release never glances), a standing fox FALLS; the
  artifact carries the tier-2 work; no console errors.
- **Full suite: nova-fox-e2e #20 (TREE=builds/demo44,
  HARNESS=cdp_test3.mjs, PORT=9471): 166 passed / 22
  failed. Baseline: #22 (TREE=builds/demo43, same harness,
  PORT=9463): 166 passed / 22 failed. The named failure
  sets are IDENTICAL (22/22 names common, compared on
  name-normalized lines) — no new failure names; the
  EE 1088 consumer gate standard is met.** The 22 are the
  lineage's standing set under this harness (portal/
  crossing family, strike-hint family, fox-vision family,
  one touch landing, and the runner's own scratch-dir
  artifact ENOENT, which fires on both trees alike).

## Merge request

Appended to ~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md
(EE 1102): item P-4, tree builds/demo44 at commit 7faf5dd
(game content 878be2c + two probe-only follow-ups), base
head 621608c (demo43) with P-1's delta in the stack base,
stack position 4 of 4. Flags carried in the MR: the
carve-only shaping strike (P-2's material was not in the
stack at build time; the place half rides P-2's consume
call through the same path when composed), and the P-3
composition point (P-3's search steps call _monsterStep
directly — route them through snaredSteps at composition,
per P-3's own MR note; a REBASE-NEEDED flag on this item
will be answered immediately). The stand-in server
(~/p4-serve.py, 127.0.0.4:443, serving builds/demo44) is
left running on the hub for the consumer's probe re-runs.

---

## Follow-up (EE 1142): T-1 — the place half, implemented, unit-green, probe-parked

P-4 shipped the shaping strike carve-only and recorded the
place half as a designed seam: P-2's consume call on P-1's
geometry path, under the strike's own gate. T-1 (build 42
close-out, dispatched EE ~1126) implemented it. **Disposition:
NOT LANDED** — parked at the parent's convergence call after
25 dedicated-probe builds; the record below is the pickup
state for the next build's producer.

### What was built (all of it in the area, nothing pushed)

- **Stack base:** exo head 31629b8 (demo54) with P-4's delta
  (demo44) and the P-2 yield-fix delta (demo52) composed by
  3-way merge (base = demo43 files). Conflicts were additive
  collisions throughout; one hand-repaired merge corruption
  in test3.mjs (a brace on the P-6 banner line), verified by
  the green suite.
- **tryShapePlace()** (game3.js): guards (dead; flute hands)
  → the carve's own gate, `shapeStrikeAllowed` over the SAME
  state counters (shapeLastMs / shapeWindowStart /
  shapeWindowCount — carve and place spend one budget) →
  spend-on-press, matching the carve's refusal-after-spend
  discipline → P-2's target ray and body/bounds refusals in
  tryPlace's sentences → `geoEditRefusal` with the non-AIR
  delta, refusals popped by name via geoRefusalPopup →
  consume exactly one unit of the selected material
  (eco.materials decrement + persistEco; empty pack refuses
  with P-2's sentence, slot already spent) → one
  `geometryLine(...)` under the striker's name via
  queueEcoLine + reconcileGeometry → place popup naming the
  block ("it stands for everyone").
- **Binding:** new BINDING_ACTIONS row `shapePlace`, default
  **Backslash** — the design record left the trigger
  unspecified; a sibling binding in the one store follows the
  carve half's pattern (Shift is run in this game, so
  shift-modifiers were out). Field-guide row added additively.
  NOVA_FOX3 handle exposes tryShapePlace beside tryPlace.
- **Binding collision found and resolved:** in the composed
  stack, KeyK is P-2's `place` (landed first); P-4's feint
  default KeyK was only "free" inside P-4's own stack. This
  stack moves feint's default to **Slash** (verified free:
  LETTER_KEYS are the top row + BracketLeft; digits/Minus are
  notes; KeyX is the hard-coded chisel alias; KeyN is fox
  vision). **Consumer flag:** if composition resolved the
  collision differently, drop that one-line hunk.
- **Unit: 673 passed / 0 failed** — 635 (demo54) + 23 (P-4) +
  5 (P-2 fix) + 10 T-1 pins: place consumes exactly one unit;
  carve+place consult the same gate and spend the same
  counters; non-AIR refusal consulted before any write; the
  placed block stands in resolveGeometry replay under the
  striker's name and a carve-back line takes it away; the
  empty-pack sentence; no two BINDING_ACTIONS defaults share
  a key (parsed from source); the feint-default pin amended
  to Slash with the supersession recorded. Log:
  ~/nf-env/registry/unit-t1-place.log (hub).
- **Artifacts rebuilt in the area:** Full index.html
  7,275,926 B on disk; **Lite 1,774,424 B** (cap 1.9 MB).
  NF_SHIP_EE token untouched (inherited 1081).

### The dedicated probe — exact state (nova-fox-e2e-t1place-probe, builds #1–#25)

Best runs: **42 passed / 3 failed** (builds #20, #22, #23,
#24); build #5 was 40/41 with only the arrival leg failing.
Legs that passed repeatedly, including in the 42/3 runs:
composed-stack bindings + remap round-trip; field guide
teaches the place half; gravity at the range stands DOWN;
fight-context place — consumes exactly one unit, the game
names the place, the block stands in the geometry layer,
the shared gate is spent; a second press inside the gather
places nothing; the geometry scroll carries the place line
under `probe-t1-place`; context B (fresh profile, no token)
renders the placed block from the scroll alone; the
arrival-pad place is refused by name ("spawn") and writes
nothing; the artifact carries the place half; no console
errors.

The persistently failing cluster, all downstream of one
leg: **the strike CARVE of the placed block** (leg 4), and
its cascades — the shared-gate leg judged on the carved
cell standing empty, the re-place into the same cell, and
(in some runs) the chisel carve-back's aim/pack accounting.

### Diagnosis: harness + hub load, not the feature

- The carve is P-4's shipped verb; T-1 adds no carve code.
  In direct CDP sessions on a fresh port at light load, the
  exact sequence (chisel a pack → Backslash place → wait →
  BracketRight carve) succeeds: popup "shaping strike —
  broken through", the cell reads AIR and stays AIR for
  9.5 s of polling (no read-back resurrection).
- In Jenkins runs the presses demonstrably SPEND the gate
  (shapeWindowCount rises, shapeCdLeft restarts) but the
  strike's ray finds no solid where the probe's data-layer
  scan (geoBlockAt) verifies the placed block as first
  solid. The strike's ray reads the built chunk store
  (getBlockWorld → chunkStore), the scan reads the geometry
  data layer; the two diverge in the probe's sessions and
  never did in direct ones. Labelled honestly: an open
  question about chunk-store vs data-layer divergence under
  load/teleport churn — worth a future producer's first
  hour, and NOT a T-1 defect (T-1's place writes through
  the same reconcile path as P-2's tryPlace).
- Compounding environment facts, each proven by a run's own
  dump: the shared range world is persistent — 25 runs of
  digging/stacking at (200,200) excavated it past yielding
  (the probe grew a ground-hunt with a meadow-datum rule);
  an earlier session left the range scroll's gravity UP
  (probe identity spent its one nova shift for 2026-11-27
  turning it DOWN; the record persists DOWN); P-3's hunters
  survive the old two-strike kill and shoved the fox cells
  off its stance mid-aim (dump: hp 2, pos off-stance); the
  fox bled out mid-carve in build #20 (hp 0, dead) from the
  fight and ambient monsters; hub load hit 65–87 during
  these runs (one build took ~30 min; eval round-trips
  outlasted the 1200 ms gather, making one refusal leg's
  second press legitimately place — the game was right);
  trees grow on the arrival pad's south edge (the pad leg's
  stance search works all four sides now).
- Full e2e (nova-fox-e2e-t1place) was **not run**: the
  brief's gate order spends it after a green probe.

### Pickup state (hub, aletheia-core)

- Area: `~/nf-env/areas/t1-place` (CDP port 9430), seeded
  from 31629b8; `engine/integration` holds the full work:
  game3.js (T-1 + feint Slash), world.js (P-2 fix), test3.mjs
  (673 pins), probe-t1.mjs (the dedicated probe, 25 builds of
  iteration, with failure dumps inline), probe-p4.mjs,
  built Full + Lite artifacts.
- Jenkins jobs exist: `nova-fox-e2e-t1place-probe`,
  `nova-fox-e2e-t1place` (created via REST as builders;
  delete + recreate to change — config POSTs 500 silently).
- A stand-in server from this session may still run on the
  hub: /tmp/t1-serve.py on 127.0.0.3:443 serving the area.
- No builds/demoN tree was created; exo untouched by T-1;
  the consumer's trees (demo55+) were never touched.
- Suggested pickup order: (1) re-run the probe at a quiet
  hub hour — the 42/3 runs were one carve-leg coin-flip from
  green; (2) if the carve still whiffs, instrument
  getBlockWorld vs geoBlockAt at the target cell in a live
  session before pressing; (3) then the full suite, land as
  the next free demoN, and flip this MR to landed.
