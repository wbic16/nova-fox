# P-3 — Monsters, Second Pass — producer report

Producer item P-3 under the producer/consumer model (Will, 2026-11-27).
Requirements: REQUIREMENTS-EE1087-BATCH.md, Feature 3. Deliverable is a
MERGE REQUEST (tree + commit on exo + entry in DEV-LOOP-LOG.md), never a
ship: this producer does not stage, stamp, or install.

Seed: wbic16/nova-fox@exo head **621608c** (fetched on aletheia-core
before seeding; the head carries demo41 a42d858 → demo42 7d2ec4a →
demo43 621608c, the Item #5 harness tree). Working tree: the area copy
of **builds/demo42** — the baseline tree of record (demo41 + Item #4's
G1 port). NOTE: the repo's `engine/integration` is STALE relative to
builds/demo42 (it lacks the EE 1037 guardian helpers and boss state
machine); P-3 does not build on it. Baseline unit in this tree:
**574 passed, 0 failed** (nf-unit.sh p3 builds/demo42, hub-side).
Area: nf-env `p3`, CDP port 9419.

Stack position: P-1 → P-2 → **P-3** → P-4 (cooperative rebasing,
EE 1088): at merge-ready this tree is rebased onto the stack (head +
P-1's and P-2's merge-request deltas, log order) before the MR is
recorded.

## Design (written before the code)

### Scope: behavior only

No stat changes. hp stays exactly as shipped (surface 2, wisp 2,
guardian 6 in the demo35/42 lineage), every damage number untouched,
speed law untouched (monsterSpeed, stalker bonus, aggro +1 all as
shipped), telegraphs and battle audio cues untouched (they live in the
view; this pass changes no view code). The Shadow's fight is its own
state machine (`_guardianTick`, EE 1037) and is NOT touched — the
guardian neither searches nor paths by the surface rules; it keeps the
hall, as before. The wisp is untouched: it waits where it was set.

### 1. Pathing over the world as edited

Today `_monsterPassable` compares `heightAt` — pure generation — at
cell centers. A player's carve or placed block is invisible to a
pursuing monster: it walks the ghost of the unedited hill.

New seam, one function in world.js:

```
Subspace.groundHeightAt(realmId, bx, bz) -> the surface height of one
block column in the world AS EDITED.
```

Resolution per column, highest solid block wins, scanning down from
the top of the world:

1. **local overrides** (`this.overrides` — scars and, in the baseline,
   every chisel carve, which is an AIR override) — the same layer
   genChunk stamps last ("what was written, stays");
2. **the geometry record** (`this.geo`, P-1's resolved layer, when
   present) — genChunk's order puts geometry under local overrides
   and over base generation; this function mirrors that order exactly,
   so pathing reads the same replayed record rendering does. In this
   baseline tree `this.geo` does not exist yet; the read is guarded,
   and the composition is exercised by a unit pin that installs a
   resolved geometry map by hand (the exact shape P-1's
   `resolveGeometry` produces);
3. **base generation** (`baseBlockAt` with the column's `heightAt`,
   CARVE read as air, as genChunk reads it).

Fast path: a realm with no overrides and no geometry returns
`heightAt` unchanged — the unedited world paths exactly as shipped.

`_monsterPassable` (surface kind only; the guardian's hall bounds are
unchanged) now compares `groundHeightAt` at the two cell centers,
under the shipped body rule: a step is fine if the ground does not
jump by more than 3. Consequences, all from the one rule:

- A trench carved ≥4 deep across a cell row is a pit a pursuer cannot
  enter or climb out of — it works around the ends or gives the
  ground up (the shipped wall-slide axes do the working-around).
- Placed blocks ≥4 high are a wall; a placed bridge across a trench
  (filled back to near rim height) admits the pack again.
- Dug cover works both ways: the same record the player hides behind
  is the record the pack reads.

Named limits: pathing samples cell centers (the shipped movement
grain — monsters move in cell space); a carve narrower than a cell
that misses the center column does not change a monster's step, just
as a sub-cell terrain feature never did. Wormhole bores are not read
(they run under the surface country; a bore mouth reads as base
ground, exactly as in the baseline). Life-grown features and trees
are not read (the baseline never read them either; they are weather,
not ground).

### 2. Pack search — the last known position

State per surface monster (new fields on the spawn record):
`mode` (null | "hunt" | "search"), `lastKnown` ({x, y} cell or null),
`searchTicks`, `searchIdx`.

- **Contact** = the shipped hunt condition: the player inside
  FAMILIAR_RANGE_CELLS, or the monster aggroed. On every contact tick
  a surface monster remembers: `lastKnown` = the player's cell,
  `mode` = "hunt" — and **tells the pack**: surface packmates in the
  same realm within PACK_SHARE_CELLS (8 cells — the EE 1034
  strike-aggro radius; the pack is the group that already answers a
  blow together) receive the same `lastKnown`; a packmate at rest
  joins the hunt (`mode` = "hunt"), a packmate already searching has
  its search refreshed to the fresh point with a full clock.
- **Losing the player** = a tick with no contact while `mode` was
  "hunt": the monster enters `mode` = "search" with
  `searchTicks` = SEARCH_TICKS (120 — brief: inside the 150-tick rest
  clock, well inside the 300-tick grudge). The transition is written
  to the inscription log (`search`).
- **Searching**: the monster steps (world speed, `_monsterStep` —
  geometry-aware by §1) toward the last known cell; arrived, it works
  a ring of waypoints around it (8 points at radius 2, time-sliced so
  an unreachable point never eats the whole search — a dug trench
  between the searcher and a waypoint just moves it to the next).
  The clock runs the whole search, travel included.
- **Giving up**: clock out → `mode` = null, `lastKnown` = null,
  written to the log (`give-up`) — and the shipped behavior resumes:
  the monster drifts back to where it rose and rests there. Dispersal
  is each pack member walking home, not a teleport.
- Re-contact at any point (the player steps back into the sphere, or
  a strike re-aggroes) returns it to the hunt branch the same tick —
  search never delays a live hunt.
- The search freezes while the player is in another realm (the tick
  already steps only the player's realm — v5 locality is untouched)
  and resumes or resolves when the player returns; a monster whose
  player never returns simply waits where it stands, as today.

### 3. Spawn/despawn hygiene (2026-11-22 #1)

What the baseline already does (kept, untouched): unengaged monsters
resting at their rise-place, unwatched, sink back after 150 ticks;
the dead are reaped after ~90; engaged monsters never sink (EE 995,
pinned — "what has found you stays" is a design rule, not a leak);
random rises are locally capped at 5 within the sphere.

What this pass adds:

- **No pop-in within sight.** A random rise landed 18–40 cells out;
  the farthest view distance is 4 chunks = 32 cells, so a rise could
  appear in plain sight. Rises now land **34–44 cells out**
  (RISE_MIN_CELLS = 34) — beyond the farthest sight, still inside
  the 48-cell sphere, so a risen thing can hunt in as designed.
  Scroll-open spawns are NOT rises: they are the realm's standing
  population, phase-gated invisible until their phase turns, and are
  left as designed.
- **A realm's standing bound.** Both automatic sources (scroll-open
  spawn, random rise) now respect REALM_SURFACE_CAP = 32 living
  surface monsters per realm — "respawn per realm rules" as a hard
  bound against accumulation in a long session. Deliberate spawns
  through `spawnMonster` (genesis guardians, the wisp, tests, the
  view's scripted cast) are never capped; only the two automatic
  sources consult the bound.
- **Search closes the displacement hole.** A monster that chased and
  lost the player used to freeze wherever the trail died until the
  player re-entered its realm; now it searches, gives up, and walks
  home to where the rest/fade rules can reach it.

### What stays untouched (explicitly)

- All hp and damage numbers; the guardian and its state machine;
  the wisp; monsterSpeed and the escalation law; strike/aggro
  numbers (AGGRO_TICKS, the 8-cell pack-aggro radius — reused, not
  changed); intercept math; stalker/hunter roles; carryMonster;
  telegraphs, banter, battle audio (view code — no view changes at
  all in this item); Fox Vision; the reaper's numbers (150 / 90).
- Files touched: `world.js` (pathing seam, search state machine,
  rise distance, realm bound), `test3.mjs` (pins), one probe script.
  `game3.js`, `page3.html`, `forms.js`, `economy.js`, `ideas.js`,
  `banter.js`, `scheme.js`, `speedrun.js`: untouched.

## Build record

Built in the nf-env `p3` area, working tree `engine/integration`
(the demo42 tree copy, per the P-1 precedent — the area's export of
builds/demo42 copied over its stale engine/integration), seeded from
exo 621608c. Changes, all in `world.js` unless noted:

- **Constants** — `SEARCH_TICKS` 120, `PACK_SHARE_CELLS` 8,
  `RISE_MIN_CELLS` 34, `REALM_SURFACE_CAP` 32.
- **`Subspace.groundHeightAt(realmId, bx, bz)`** — the edited
  column height: local overrides → geometry record (`this.geo`,
  guarded; P-1's resolved shape) → base generation, CARVE read as
  air; fast path returns `heightAt` when a realm carries neither
  layer. `_monsterPassable` (surface kind) now compares it under
  the shipped ≤3 body rule; the guardian's hall bounds unchanged.
  `_monsterStepBack` inherits it through `_monsterPassable`.
- **Pack memory** — spawn records gain `mode` / `lastKnown` /
  `searchTicks`; `_noteSeen` (contact remembered + shared within
  the pack radius; a searching packmate's clock refreshes, a
  resting one joins the hunt); `_monsterSearch` (enter on losing
  contact, log `search`; travel to the last known cell, then a
  time-sliced 8-point ring at radius 2; on clock-out log `give-up`,
  clear the memory, and the shipped drift home resumes). Wired into
  the tick as a branch between the hunt and the drift home;
  re-contact preempts it the same tick. `carryMonster` clears the
  memory (a carried thing's trail is cold in its new home).
- **Hygiene** — random rises land 34–44 cells out (was 18–40);
  `_realmSurfaceCount` bounds both automatic sources (scroll-open
  spawn and random rise) at REALM_SURFACE_CAP = 32 living surface
  monsters per realm. Deliberate `spawnMonster` calls uncapped.
- **test3.mjs** — 20 new pins (section "EE 1088 (P-3)"): stats
  stand (2/2/6); unedited ground = generation; carve lowers, placed
  raises; the geometry record reads (hand-installed in P-1's
  resolved shape) and a local override stands over it; a dug trench
  (3 cells × 6 deep) stops a pursuer at its edge and a placed bridge
  admits it again; a single dug pit traps the direct row; contact
  writes the last known place and the pack beyond the sphere is told
  (aggro-contact scenario — inside the sphere every packmate has its
  own contact, so the share is only observable beyond it); a lost
  pack searches, gives up (log-written), and walks home; a rise
  lands 34–44 cells out; the realm bound caps the rise at 32.
- **probe-1088-p3.mjs** (new) — the dedicated browser probe (legs
  below).
- Artifacts rebuilt with `build3.py --lite`: Full index.html
  7,228,520 B on disk; **Lite lite.html 1,720,222 B — under the
  1.9 MB cap** on both the disk and build measures; NF_SHIP_EE:1081
  stands exactly once (no restamp — producers do not stamp).

## Gate evidence — baseline tree (demo42 + P-3 delta)

- **Unit: 594 passed, 0 failed** (baseline 574 + 20 P-3 pins),
  nf-unit.sh p3, hub-side.
- **Dedicated probe** (Jenkins nova-fox-e2e-p3-probe #2):
  SUCCESS, 14/0 — pack memory end to end; a pursuer stopped by
  a player-dug trench in the real frame loop and admitted by a
  placed bridge; the live loop entering the search when the
  fox breaks away. (Run #1 was discarded untrusted: the
  nf-env port registry had raced and assigned this area port
  9419, already held by area p2dig — the EE 961 collision
  shape. The three P-3 jobs were recreated on port 9473.)
- **Boss pair** (Jenkins nova-fox-e2e-p3-boss #1, probe-1037):
  SUCCESS, 38/0 — the EE 1037 boss pair stands (competent fox
  wins, standing fox falls); no regression from the behavior
  changes.

## The stack (cooperative rebasing, EE 1088)

At merge-ready the delta was re-based onto the stack: the
p2dig area tree (demo41 baseline lineage + G1 + P-1 geometry
delta + P-2 digging delta; unit base 606/0) with the three
P-3 patch scripts re-applied — every anchor matched, no
textual conflicts; P-1's and P-2's files were hash-verified
unchanged immediately before landing. The stacked tree
became the area's working tree (the baseline tree is kept at
areas/p3/baseline). Rebuilt artifacts: Full index.html
7,252,508 B on disk; **Lite lite.html 1,737,302 B — under
the 1.9 MB cap**; NF_SHIP_EE:1081 stands exactly once.

## Gate evidence — final (stacked) tree

- **Unit: 626 passed, 0 failed** (606 stack base + 20 P-3
  pins), nf-unit.sh p3, hub-side.
- **Dedicated probe** (nova-fox-e2e-p3-probe #3): SUCCESS,
  14/0 — all legs green on the composed tree.
- **Boss pair** (nova-fox-e2e-p3-boss #3, probe-1037):
  SUCCESS, 38/0. Build #2 showed one failure — the ward-dash
  strike leg ("hp 2 -> 2") under hub load ~35 with sibling
  suites running; the identical tree re-ran clean at #3, and
  the same leg passed on the baseline tree at #1. Recorded
  as a contention flake, not a pass claimed on faith: two
  clean full runs stand against the one loaded failure.
- **Full e2e** (nova-fox-e2e-p3 #1, cdp_test3.mjs): 79
  passed / 8 failed — the failure names are exactly the
  EE 1081 lineage baseline set (keys-cross-home-after-
  gesture; standing-door subspace span; far-side door; near
  monster crossed; same door takes you home; one link, two
  crossings; portal veer regression; harness error abort).
  No new failure names: the EE 1088 consumer gate standard
  is met.

## Merge request

- **Tree + commit:** builds/demo48, commit 0fe4aa3 on exo
  (parent 7faf5dd), pushed from a clean worktree on
  aletheia-core, ls-remote verified
  (0fe4aa39bd731d12724547b9c53225b7253d28f9). The full MR
  entry is appended to DEV-LOOP-LOG.md at EE 1100.
- **Stack position:** 3 of 4 (P-1 → P-2 → P-3 → P-4).
  P-2's own tree had not landed when this MR stacked; the
  delta composes on P-2's delta as built in its area (the
  posture P-4 took on P-1).
- **Delta footprint vs the stack base:** world.js, test3.mjs
  (+20 pins), probe-1088-p3.mjs (new), rebuilt artifacts
  (index.html, lite.html, _built_module3.mjs).
- **Composition note for the consumer (P-4 over P-3):**
  P-4's flute snare routes the tick's pursuit and drift-home
  step loops through its snaredSteps split; P-3's search
  movement calls _monsterStep directly. When P-4 is composed
  over this delta, route the search loop's steps through
  snaredSteps too, per P-4's own stated intent ("a pack
  searching under P-3 inherits the slow").
- **Findings flagged:** (a) nf-area.sh port registry race —
  p2dig and p3 both assigned 9419 at 07:25 (p4-fight took
  9420); the registry append needs a lock or atomic
  increment. (b) Jenkins config.xml POST updates return 500
  and do not take (create/delete work) — job changes are
  delete + recreate on this Jenkins.
- **Producer discipline kept:** no staging to awsbox, no
  NF_SHIP_EE stamp (1081 stands untouched), no webroot or
  Gumroad contact; the only exo push is this tree commit.
