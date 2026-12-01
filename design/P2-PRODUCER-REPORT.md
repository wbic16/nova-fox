# P-2 — Digging with a point — producer report

Producer item P-2 under the producer/consumer model (Will, 2026-11-27).
Requirements: REQUIREMENTS-EE1087-BATCH.md, Feature 2. Deliverable is a
MERGE REQUEST (tree + commit on exo + entry in DEV-LOOP-LOG.md), never a
ship: this producer does not stage, stamp, or install.

Seed: wbic16/nova-fox@exo head **621608c** (demo43 commit — Item #5
harness port on the demo42 lineage), fetched on aletheia-core before
seeding. Stack position: P-2 merges behind P-1 (mutable subspace
geometry). P-1 is still in flight; its current tree (nf-env area
`demo43` = builds/demo42 + the P-1 delta: world.js geometry records,
game3.js geometry glue, test3.mjs pins; unit 594/0) was copied
byte-for-byte as this item's working base (nf-env area `p2dig`, CDP
port 9419), so the P-2 delta composes directly on P-1's. At
merge-ready the delta is re-measured against the landed stack (head +
P-1's merge request, in DEV-LOOP-LOG order — cooperative rebasing,
EE 1088) and any late P-1 fixes are reconciled before the MR is
recorded.

## Design (written before the code)

### The point of digging

demo34 gave pickups a purpose and EE 1034's remaining complaint was
that digging itself yields nothing: a carved block vanishes. P-2
closes the loop with one mechanism, not two: **carving yields the
block as typed material; placing spends it back into the world
through Feature 1's geometry record** — the same scroll, the same
protected cells, the same write-time playability refusal. Excess
material sells into the purse.

### Material typing and yield

- A material type is a BLOCK id. Every block `chiselBlock` breaks
  yields **1 unit of that block's type**. The judged type is the one
  the chisel itself judges (baseBlockAt — the block that breaks),
  so what you see break is what you carry.
- Unbreakable types yield nothing because they never break:
  BEDROCK and DEEPSTONE refuse by name (existing behaviour). SCAR
  is an override mark, never a base block — it has no material.
  VAULT breaks under the current chisel rules, so it yields.
- Yield is per cell actually broken, at every brush size (the
  shaping sizes of 2026-11-22 #4): single = 1 per stroke;
  2x2x3 up to 12; 3x3x2 up to 18; 4x4x2 up to 32. Cells the
  chisel refuses (bedrock, deepstone, air, gone, and P-1's
  protected cells) yield nothing. Degrees (sub-break shaping)
  yield nothing — only the break is a yield, as only the break
  is a record.
- Placed blocks are carveable again: a geometry-raised cell whose
  base is air (a placed block standing on a slope, a bridge cell)
  breaks through the geometry path — local override cleared, a
  `geo|...|0|...` line queued through the same outbox — and
  yields the placed type. (Without this, P-1's replay honoured
  place lines but the chisel judged only the base, and a placed
  block could never come back down.)
- Inventory lives with the purse: `eco.materials` (block id →
  count) in the economy state, persisted in `nova-phox-economy`
  and riding in save copies exactly as the purse does ("the
  purse rides too"). loadEconomyState sanitises it (known types
  only, whole counts ≥ 0) the way it sanitises the ladder.

### Placing — one mechanism, not two

- New remappable verbs beside the chisel: **Place block**
  (default KeyK — no note, no scheme key, unreserved) and
  **Choose material** (default Semicolon), plus a touch button
  next to the chisel's. Both live in BINDING_ACTIONS, so the
  keys panel and the field guide read them from the bindings
  like every other verb.
- The selected type is the held type the fox will place;
  Choose material cycles through held types only. With an
  empty pack the verb says so ("your pack is empty — carve a
  block first"); it never silently selects an unheld type.
- The ray mirrors tryChisel (same eye, same reach): the target
  is the last air cell before the first solid cell — the block
  stands against what you aimed at. No solid in reach → "nothing
  to build against". The fox's own two body cells refuse
  ("you are standing there").
- The write is Feature 1's, verbatim: `geoEditRefusal(realm,
  x, y, z, block)` is consulted first and its named refusals
  (deepstone / hall / sealed-route / spawn) are the popups;
  then the local override is set, one `geo|<realm>|<x,y,z>|
  <block>|<crafter>|<ts>` line is queued through queueEcoLine
  on BACKEND.geoCoord (1.1.1/1.1.9/1.1.1), and
  reconcileGeometry() attunes the writer's own mirror in the
  same frame — exactly the carve's discipline, with a non-AIR
  delta. One unit of the type is consumed when, and only
  when, the record is queued.

### Selling — rates and their anchors

Excess material sells for **flux** (the purse's coin), paid
through the demo34 visibility: coinFloater at the sale, the
purse pulse, and an ecoNote receipt. Rates are per block,
recorded here and in MATERIAL_DEFS — anchored to the existing
price level, not invented in a vacuum:

- Fork B conversion (economy.js ECO_RATES): 50 flux = 1 credit.
  Selling therefore feeds credits only through the ruled 50:1
  conversion — no new faucet, Fork B untouched.
- The cheapest ladder rung is 5 credits (Keepsake Tune Pip) =
  250 flux-equivalent. The richest single block below (crystal,
  20 flux) is worth 8% of the cheapest rung.
- The passive drip is 20 flux/hour. Digging is active work and
  should outpay it; at a brisk 100 stone/hour a digger earns
  400 flux ≈ 8 credits-equivalent/hour — still under the
  generation skill's derived 10 credits/hour (ECO_RATES P4).

| block | flux | why this rung |
|---|---|---|
| leaf | 1 | falls free off every tree |
| grass | 2 | the surface of the home meadow |
| dirt | 2 | under every grass block |
| ash | 3 | Ashfall's surface |
| moss | 3 | the lush patches |
| sandstone | 3 | dry flats and gold mesas |
| stone | 4 | the world's default rock |
| shale | 4 | strata bands |
| redrock | 5 | Ashfall / Trust Fall strata |
| basalt | 5 | the dark strata rock |
| wood | 6 | a tree is several minutes of growing |
| brick | 8 | worked stone — somebody built with it |
| ember | 12 | Ashfall's living growths |
| vault | 15 | riftstone — it only exists where gravity turned |
| crystal | 20 | the rarest growth in the world |

Selling is exact-once like the ladder: a refused sale (nothing
held of that type) never touches the purse; a landed sale moves
count → flux in one step and counts toward
lifetime.materialsSold.

### Surfaces

- **HUD:** the purse element gains the pack line — held types
  with counts beside the flux/credits line, the selected type
  marked — refreshed by the same syncHud that pulses the purse.
- **Field guide:** a new board section, "What you dig —
  material and placing", one row per type: its `use` line
  (what it is, that placing stands it in the world for
  everyone, its sell rate), how many you hold, and sell
  buttons (one / all) when you hold any. The place and
  choose-material rows read their keys from the live bindings,
  as the EE 1037 skill rows do.
- **Popups** carry the moment-to-moment truth: `+1 stone —
  in your pack` on a break (throttled to the stroke, with
  the count), the named refusal on a refused place, and the
  floater on a sale.

### Probe design (live gateway writes)

Dedicated probe (probe-p2.mjs) via a Jenkins job as the
builders identity, two fresh contexts against the real
gateway, page served as https://fox.phext.io from a local
stand-in on 127.0.0.2:443 (P-1's stand-in holds 127.0.0.1 —
the two probes never collide). Writes are append-only and
permanent; the designated sacrificial range is **realm
ashfall, around (40, surface, 40)** — clear of the arrival
pad (8,8), clear of P-1's trench range (27–33, 28–32), no
dungeon in ashfall. Records carry the shared probe identity
(the operator-minted token in /home/wbic16/msg-probe/
token.txt, the EE 948 precedent — the same file P-1's probe
uses; the crafter name on the lines is that token's).

Legs: (A) context A carves surface blocks through the real
chisel — material counts rise by the broken types; (A) places
a carried block against the trench wall — count falls by one,
the geometry scroll gains the place line; (B) a fresh context
renders the placed block from the scroll alone (geoBlockAt +
a reload leg); (A) sells material — the purse rises by exactly
count × the recorded rate.

## Build record

Built in the nf-env `p2dig` area (CDP port 9419), working tree
`engine/integration` — byte-identical to P-1's current tree at seed
time; the delta below is measured against that tree.

- **economy.js** — the pack: `eco.materials` (BLOCK id → count) in
  the economy state, sanitised on load like the ladder (unknown
  types and bad counts dropped, never carried); `lifetime.
  materialsSold`. `MATERIAL_DEFS` — the 15 breakable types with
  name, `use` line, and flux rate (anchored per the design above);
  `materialDef` / `materialCount` / `addMaterial` (the yield) /
  `heldMaterials` / `sellMaterial` (exact-once, count → flux in
  one step, a refused sale never touches the purse). One bug
  found by the unit pins and fixed during the build:
  heldMaterials' spread overwrote the numeric block id with the
  def's BLOCK name — the id now wins.
- **game3.js** — two remappable verbs in BINDING_ACTIONS (Place
  block, KeyK; Choose material, Semicolon — neither plays a note
  nor walks). tryChisel: each broken cell yields its judged type
  (baseBlockAt, the chisel's own judge) into the pack, with
  mint-idiom floaters and persistEco; plus the placed-block
  branch — a cell whose base is air but whose geometry record
  holds a solid block breaks through the record (override
  cleared, the stroke's carve line queued with the rest, the
  placed type yielded). tryPlace: the chisel's own ray; target =
  last air cell before the first solid; the fox's body cells
  refuse; `geoEditRefusal` is consulted with the non-AIR delta
  and its named refusals are the popups; spend → setOverride →
  one `geo|...` line via queueEcoLine on BACKEND.geoCoord →
  reconcileGeometry — P-1's path verbatim. HUD: the purse gains
  the pack line (held types × counts, selected marked ▸).
  renderMaterials: the field guide's material page (placing row
  read from the live bindings, one row per type with its use
  line, sell rate, held count, sell 1 / sell all), wired by
  delegation like the shop's. NOVA_FOX3 gains tryPlace /
  cycleMaterial / digState / selectMaterial / sellMaterialNow
  handles for the probe.
- **page3.html** — the board gains "What you dig — material and
  placing" (`#board-materials`) after the field guide; the touch
  row gains a `place` button beside `chisel`.
- **test3.mjs** — 12 new pins: def coverage (every breakable
  type is a material; bedrock/deepstone/scar are not), rate
  sanity (crystal richest at 20), yield by type, pack order,
  sale exactness (count × rate, once), sell-all, refused sales,
  save/load round-trip, loaded-pack sanitisation, and the
  place/carve grammar round-trip through P-1's resolver.

Artifacts rebuilt with build3.py --lite: Full index.html
7,246,564 B on disk; Lite lite.html **1,733,613 B on disk —
under the 1.9 MB cap** (the --lite run's build measures agree
in kind: 7,244,402 / 1,732,644; comment-strip discipline
unchanged, sources untouched). NF_SHIP_EE token untouched —
stamping is the consumer's, at ship.

## Gate evidence

- **Unit: 606 passed, 0 failed** (P-1 tree baseline 594 + 12
  P-2 pins), nf-unit.sh p2dig, hub-side.
- **Dedicated probe (Jenkins nova-fox-e2e-p2dig-probe): the
  in-game legs pass; the shared-scroll legs are BLOCKED on
  probe-token provisioning — an operator step, named here
  plainly.** Build #2: 24 passed / 3 failed. Every leg that
  runs inside one client passed: carve ×3, yield-by-type,
  place, consume-exactly-one, sell (drains the type, counted
  block-for-block, purse rises by exactly count × rate),
  carve-back of a placed block through the geometry path,
  carve-back yield, no console errors. The 3 failures are the
  legs that require the record to reach the shared scroll
  (place line on the scroll; context B rendering it; B after
  reload).
  Diagnosis, evidenced: the probe's context A queued its 4
  geometry lines and they never flushed in a 300 s window
  (outbox snaps: ecoQueued 4, geoQueued 4, unchanged). Two
  compounding causes, both producer-side, neither in the game
  code: (1) this probe copied P-1's PRE-FIX seeding —
  localStorage was seeded with the raw token string, but the
  game's LS wrapper JSON-parses its reads, so gameToken()
  honestly returned null and backendFlush never wrote (the
  identical defect P-1 recorded for their probe builds #1–#5;
  their landed probe double-JSON-encodes the seed). Fixed in
  probe-p2.mjs the same way (token and name). (2) The token
  file itself, /home/wbic16/msg-probe/token.txt — the
  operator-minted probe token (EE 948 precedent) that P-1's
  probe also used — was deleted at 07:49, after P-1's probe
  build #6 succeeded and P-1 landed; it no longer exists, so
  no new run can even seed. Re-provisioning it is the same
  operator step that created it at 07:02 (a token minted on
  awsbox for the probe identity); it is not a step this
  producer can substitute for. With a token file restored at
  that path, the probe job as configured re-runs unchanged
  and the 3 blocked legs are expected to pass on the fixed
  seeding — P-1's identical write path passed 35/0 in their
  build #6. Until then those legs stand UNPROVEN, and this
  merge request says so.
- **Full suite: 79 passed / 8 failed — baseline-identical
  named set, no new failure names** (Jenkins
  nova-fox-e2e-p2dig build #1; the 7 portal/crossing legs +
  the harness page-exception abort, the same names as the
  stack base's demo43 build #1, per the EE 1088 consumer gate
  standard).

## Merge request

LANDED: tree `builds/demo46`, commit
`11d19cd173e9f2c0f7718a37778f955b0da9062b` on exo (pushed from
the hub over SSH, fetch-first, never forced; ls-remote
verified). The full merge-request entry — item, base, delta
footprint, sell-rate anchors, gate evidence, and the probe
blocker — stands in DEV-LOOP-LOG.md ("MERGE REQUEST — P-2").
Stack position 2 of 4 for the Build 42 composition
(P-1 → P-2 → P-3 → P-4). Not a ship: no NF_SHIP_EE stamp,
nothing staged.

Open leg for whoever closes this item: when the operator
probe token is re-provisioned at
/home/wbic16/msg-probe/token.txt, re-run Jenkins job
nova-fox-e2e-p2dig-probe (the tree's stand-in server is live
on 127.0.0.2:443 via /home/wbic16/p2-serve.py) — the 3
shared-scroll legs should pass on the fixed seeding, and the
MR can then be amended from BLOCKED to fully gated.

## Addendum — operator probe-token restoration + probe re-runs (EE 1100)

The operator step this report named as the open leg is DONE:

- **Token re-provisioned** exactly as the original (the EE 948
  precedent): `msg-mint.py` restored to awsbox (P-1's cleanup had
  removed it; the script holds no secret — it reads the on-box
  gateway secret), minted on awsbox for the probe identity
  (sub `emise-msg-probe`), stdout captured straight into
  `/home/wbic16/msg-probe/token.txt` on the hub. Permissions 640,
  the same working state the file had when both probes read it.
  The value was never printed. **The token file STAYS in place
  this time** (operator instruction): S-2 and the other build-42
  producers still need it; it is to be shredded only after
  build 42 ships.
- **Build #3 (nova-fox-e2e-p2dig-probe): 25 passed / 2 failed.**
  **The 3 blocked shared-scroll legs PASS, by name:** "A: the
  place is a geometry record on the real scroll, crafter-named",
  "B: the placed block renders from the scroll alone", "B: after
  reload the placed block still renders". The write path the
  blocker stood on is proven end to end. The 2 failures are A2
  legs that passed in build #2: "A2: A's profile reopens, pack
  intact" and "A2: the carve-back yields the placed type again"
  (the sale legs between them passed, counted block-for-block
  against A2's own read of the pack). Mechanism NOT diagnosed:
  the pack-intact check is a compound (boot() && exact count)
  with no detail printed, and build #3 was the first run whose
  writes actually flushed — so a returning profile's boot /
  economy read-back path was exercised for the first time.
  Named here as an OPEN question, not a verdict: if a reopened
  profile's pack can come back from a stale economy snapshot,
  that is a duplication-shaped hole on the money path and S-2
  should treat it as in-scope until cleared.
- **Build #4: 19 passed / 8 failed — a state cascade, recorded
  so nobody re-runs blind.** The sacrificial range is permanent:
  build #3's carves lowered the surface at (40..42, ·, 40), so
  build #4's strokes broke the newly exposed block, whose judged
  type is 7, not the probe's hardcoded ASH — yield worked
  exactly (pack {"7":3}, block-for-block), but every
  type-keyed leg downstream (place, scroll line, B render,
  A2 counts) failed in cascade. This is the probe's
  fixed-type/fixed-range assumption expiring against append-only
  world state — the same deepening P-1 documented in its trench
  range. Further re-runs only deepen the range further.
- **Gate standing after this addendum:** the blocker this MR
  recorded is CLOSED (shared-scroll legs proven in build #3).
  The dedicated probe does NOT stand at 27/27: its cleanest
  fully-flushed run is 25/27 with the two A2 legs named above
  undiagnosed, and the probe cannot produce a clean full run
  again without a producer revision (fresh sacrificial range
  or type-agnostic yield checks; split the A2 boot check from
  the pack-count check so a failure says which half failed).
  That revision is producer work; no game-code failure is
  proven by either run, and none is claimed.

## Probe revision — started EE 1101 (2026-11-27)

Producer revision of the dedicated probe `nova-fox-e2e-p2dig-probe`
begun. Plan: fresh sacrificial range (new coordinates, recorded
below once chosen), type-agnostic yield checks (assert exact
counts of whatever type the carved block judges, read from game
state), and the compound A2 pack check split into separately
named legs (boot reopens / pack count exact / pack types exact).
Progress recorded here at each step.

- EE 1101, revision state found: the working copy the Jenkins
  job runs (`~/nf-env/areas/p2dig/engine/integration/probe-p2.mjs`
  on the hub) already carries the full revision — fresh range
  (carve x 64–66, place x 68, z 64), type-agnostic judged-type
  checks with a FLUX rate table used only for the purse check,
  and the A2 compound split into "profile reopens (boot
  returns)" / "pack count exact after reopen" / "pack types
  exact after reopen", each printing the pack it saw. The
  previous attempt wrote this file but never committed it to
  the tree, never ran it, and never recorded it; the committed
  copy in builds/demo46 is still the pre-revision probe.
  Jenkins shows builds #1–#4 only — the revised probe has not
  run yet. This pass: syntax-check, commit the revision
  path-scoped to builds/demo46, then run the job.

- EE 1101, correction to the note above: the revision was in
  fact committed and pushed by the previous attempt — commit
  **6ce1c5a** on exo ("builds/demo46: P-2 probe revision …"),
  byte-identical to the area working copy (md5 6b368c78…).
  What remained undone was only the run and the record. Syntax
  check passes; the 127.0.0.2 stand-in (p2-serve.py) is live;
  token file in place. Triggering the job now.

- EE 1101, probe build #5 (first run of the revised probe):
  5 passed / 6 failed — an early cascade, not the A2 question.
  The crossing leg failed: the fox never reached ashfall inside
  the 60 s walked-tunnel window, so the strokes fell in the
  home realm (the pack's {"2":2,"17":2} is home-realm carve)
  while the ashfall cells stood unbroken. The fresh range is
  confirmed virgin terrain (surface reads h 18–21, judged
  type 6 = ASH at all three columns). The crossing code is
  byte-identical to builds #2–#4, which crossed fine; #5 ran
  under concurrent hub load (s1narr probe + the nova-fox-e2e
  pipeline), the known timing-collapse hazard. Re-running.

- EE 1101, probe build #6: identical failure, byte-for-byte in
  outcome — crossing leg fails, strokes land in the home realm,
  pack {"2":2,"17":2}. Now reproducible, not a flake. Builds
  #2–#4 crossed fine on the same crossing code; something in
  the served game or the shared world changed between #4 and
  #5. Diagnosing before any further re-run: check what the
  stand-in serves and where the fox actually stops.

- EE 1101, crossing failure DIAGNOSED (instrumented runs, hub
  side): the arrival structure generates ~20 s after boot —
  surface at the spawn columns reads y≈17, then y=47, and a
  fox standing at y=18 is carried up to the deck at y=46.
  openRift stands the rift where the fox stands AT CLICK TIME
  (observed: rift at (8.5, z 5.1) feetY=17). A probe that
  clicks early and walks late passes over its own rift on the
  deck, forever. Builds #2–#4 won that race; #5/#6 and two
  diagnostic runs lost it. Named as a game-behaviour
  observation, not a P-2 defect: a player who arms a rift and
  then stands still through the arrival generation can strand
  it the same way; re-clicking the realm row re-arms it at the
  current stand. Probe fix (probe-side, player-plausible):
  settle until the fox's stand is stable, THEN click, then
  walk — in both the A and A2 crossings.
- Also diagnosed: the shared probe identity's pack is no
  longer virgin — diagnostic runs' home-realm carve yields
  flushed to the identity's economy record, and a fresh
  profile restored them ("pack starts empty" failed in the
  third diagnostic run). The probe's checks must measure
  deltas against a recorded baseline, not absolutes. The
  failed crossings also carved permanent geo records at nova
  (64..66, ·, 64) — the probe's own strokes in the wrong
  realm; the ashfall fresh range (64..66, z 64) was never
  touched and stays virgin.

- EE 1101, patched probe direct test run: **28 passed / 1
  failed.** The settle fix works (settled nova@46.0 in 8 s,
  crossed; A2 settled in 4 s). All A legs green on the fresh
  range (carve x3, type-agnostic yield exact, place, consume
  exactly one, scroll line present, queue drained 4→0); all B
  legs green; the split A2 legs all green — pack after reopen
  exactly {"2":2,"6":2,"17":3} as the baseline-relative
  expectation computed; sale legs exact at the recorded rate.
  The ONE failure: "A2: the carve-back yields the placed type
  again" — pack gained +2 of the placed type (before=0,
  after=2) across the retry-loop strokes. Two candidate
  mechanisms: (probe) the first stroke broke the placed block
  but the cell read had not attuned when the loop re-read it,
  so a second stroke broke the ash ground cell beneath — one
  unit per broken cell, probe's own double-break; (game) a
  single stroke yields the placed type twice — a real
  duplication bug in P-2's placed-block yield. A single-stroke
  isolation run decides which; running it now.

- EE 1101, carve-back isolation verdict: **the game is
  correct.** One stroke on a placed block yields exactly 1
  unit; the placed cell clears within 0.5 s and the ground
  cell beneath stays intact (isolated run at ashfall
  (76..78, ·, 64): pack 0 → 1, ground cell still standing).
  The probe's +2 came from its own retry loop re-stroking
  across a not-yet-attuned read — probe artifact, not a
  duplication bug in P-2's yield. Probe fix: the carve-back
  leg now fires ONE stroke and reads the settled state
  (cell at 0 across two reads a second apart) before
  asserting the exact +1 delta.

- EE 1101, probe build #7 (first Jenkins run of the second
  revision): 24 passed / 5 failed — and the failures are a
  NEW, sharper signal, not the old ones. The range's second
  run dug into strata: all three columns judged type 7, the
  yield expectation {7:3} — but the pack also gained +1 of
  type 6 from the carve strokes; the surplus rode through
  the place and A2 pack checks; and the carve-back of the
  placed type-7 block yielded +1 of type 6 and NO type 7,
  while the placed cell itself cleared. One stroke, wrong
  type yielded, in the placed-block branch's own territory.
  Reading the chisel/yield code before touching anything.

- EE 1101, DEFECT NAMED (game code, P-2's own feature — not
  fixed here, per scope): **the chisel's yield judge is
  base-only, so a geometry-placed block standing on a
  base-solid cell yields the buried base type and the placed
  type vanishes.** Mechanism, from the code: world.js
  `chiselBlock` judges only `baseBlockAt` (base generation);
  game3.js `tryChisel` yields `baseB` on every base-branch
  break, and the placed-block branch (yield the geometry
  type) fires only when the base is AIR. Re-filling a carved
  ground cell puts the placed block over base-solid, so the
  base branch consumes it. Evidence on the scroll (realm
  ashfall, (68, 22, 64), base = ASH by the y === h strata
  rule): line 38 place type 7 (build #7), line 39 carve —
  pack +1 type 6, +0 type 7. Violates the design's own
  invariant ("what you see break is what you carry",
  P2-PRODUCER-REPORT design section). Fix direction for the
  producer: judge the yield by the effective block at the
  cell, or route geometry-solid cells to the geometry
  branch regardless of base.
- Build #7's other surplus (+1 type 6 in the carve phase)
  is the replay-lag family, probe-side: context A carved
  before its geometry replay completed (scroll lines 34+35:
  (64,18) re-broken across the lag, then (64,17)), and the
  yield followed the lagging mirror. `geoState()` exposes
  rows vs known — the probe now waits for replay
  completeness before carving (third revision). Expected
  re-run outcome: everything green except the carve-back
  yield leg, failing by exactly the named defect.

## Probe revision — FINAL (EE 1101): 28/29, the one failure is a named game defect

Three revisions landed on exo, probe-only (no game code
touched): **6ce1c5a** (fresh range ashfall carve x 64–66 /
place x 68, z 64; type-agnostic judged-type checks; the A2
compound split into boot / count / types legs), **1ff851b**
(settle-then-click crossings; pack expectations as deltas
against a recorded baseline; carve-back = one stroke + a
settled read), **f3ddd35** (wait for geometry-replay
completeness — geoState rows ≥ known, stable — before
carving).

Run history of the revised probe: builds #5/#6 (first
revision) failed at the crossing — the arrival-generation
race since diagnosed; a direct patched run scored 28/29
with only the retry-loop carve-back artifact failing;
build #7 scored 24/29 (the replay-lag carve surplus + the
defect, below); **build #8 (Jenkins nova-fox-e2e-p2dig-probe,
REST as builders): 28 passed / 1 failed.** Every leg green:
crossing, three carves, type-agnostic yield exact, place,
consume-exactly-one, place line on the real scroll, all
context-B legs, the three split A2 reopen legs (pack exactly
the baseline-relative expectation — the EE 1100 "stale
snapshot" question is thereby ANSWERED: the reopened
profile's pack matched the server's record exactly, first
read and settled, two runs running), sale counted
block-for-block at the recorded rate, carve-back clears the
placed cell.

**The one failure is the named game defect, reproduced in a
fully attuned client (replay settled 43/43 before the
stroke):** "A2: the carve-back yields the placed type
again" — the placed type-7 block at ashfall (68, 22, 64)
carved back to a pack gain of +1 type 6 (ash, the buried
base type at that cell) and +0 type 7. tryChisel yields
baseBlockAt on base-branch breaks; the placed-block branch
(yield the geometry type) fires only over base air, so a
placed block re-filling a base-solid cell is consumed for
the base type. The placed type vanishes — against the
design's "what you see break is what you carry."

**Final standing: P-2 is MERGE-READY WITH THE NAMED DEFECT
AS ITS CAVEAT** (superseding the EE 1100 A2 caveat, which is
closed). Unit green and the full suite baseline-identical
stand as previously recorded; the dedicated probe stands at
28/29 with its single failure being a defect in P-2's own
feature code, named with mechanism, scroll evidence, and
fix direction (judge the yield by the effective block at
the cell, or route geometry-solid cells to the geometry
branch regardless of base). The consumer decides at the
window with the caveat in hand; the fix itself is producer
work for P-2's owner / S-2's money-path remit, not this
probe task.

## Fix — the chisel-yield defect (producer follow-up, in progress)

The named defect from the EE 1101 probe revision is being fixed by
a producer follow-up. Working tree: `builds/demo50` (provisional
number — copied from demo46 in area `p2fix` on the hub, seeded
from exo head 5d278f5; the number is re-verified free at commit
time). Fix applied in the area:

- **world.js** gains `chiselYield(sub, realmId, x, y, z)` — the
  pure yield judge: where the geometry record speaks with a
  placed block, that block stands (placed: true, yield its type);
  where the record is silent or has carved the cell away, the
  base block judges, exactly as before.
- **game3.js `tryChisel`** consults the judge before the base
  branch: a standing placed block breaks through the record path
  (override cleared, carve line queued with the rest of the
  stroke, placed type yielded) regardless of the base under it.
  The old over-base-air branch is subsumed; base cells, refusals,
  and the shaped path are byte-for-byte the old behavior.
- **test3.mjs** gains 5 pins: base judge with no record; placed
  over base-solid yields the placed type; placed over base air
  unchanged; carved-away cell falls back to the base judge;
  record/pack agreement after a carve-back.

Gates pending at this writing: unit, dedicated probe re-run
against the fixed tree, full suite. Results appended below as
they land.

**Gate update (probe):** unit **611 passed / 0 failed** (606 +
the 5 new pins, all green). Dedicated probe, Jenkins
nova-fox-e2e-p2fix-probe (new job; the tree's probe copy runs
against the fixed tree served from a p2fix stand-in on
127.0.0.7 — one-line host-resolver plumbing, assertions
untouched):
- Build #1: 25/29 — **the carve-back leg PASSED** ("the
  carve-back yields the placed type again"), the direct proof
  of the fix in the real client. The 4 failures were one cause:
  the shared identity's economy record landing late under hub
  load (~77) — A's baseline read {} mid-landing (one phantom
  ASH in the yield delta), and A2's reopen poll (20 s) expired
  before the pack landed; the sale legs after it read the pack
  exact.
- Control, same conditions: nova-fox-e2e-p2dig-probe build #9
  on the UNFIXED tree: 27/29, failing both carve-back legs —
  the yield leg with the defect's exact signature (placed
  type 8 carved back: pack +1 type 6 (ash), +0 type 8). Its
  baseline/A2 reads landed in time, so its other legs were
  clean — the race is timing luck, not tree state.
- Build #2 (fixed tree): 25/29 — A fully green; A2's pack poll
  expired again, and the carve-back stroke fired before A2's
  chunk view stood the placed block, breaking the ground cell
  under it (+1 ash) — the same "carves back" failure the
  control showed.
- Probe copy in this tree therefore carries a disclosed
  fix-verification revision (header point 5): three settle
  windows widen (baseline read until two consecutive reads
  agree; A2 poll 90 s; carve-back waits until the placed block
  stands in A2's own view) — every assertion byte-identical.
  Re-run follows.

## FIX — final gate standing (EE 1110)

**Build #3 (fixed tree, after the settle revision): 23/29 —
worse, and the new information ended the re-run loop.** A
baseline stabilized at {} (two consecutive equal EMPTY reads
cannot distinguish "not yet landed" from "landed empty"); the
A yield read one extra type 18 (SHALE — bands exactly 2 thick,
so a double-break of one column across mirror lag reads
exactly like this); A2's pack read {} for the entire 90 s
poll; the carve-back's readiness check reported the placed
block standing, yet the single stroke produced no yield and
the placed cell never cleared in 20 s of polling.

**Investigation (code + a dedicated diagnostic job,
nova-fox-diag-p2fix-pack):** the pack is localStorage-only.
game3.js loads eco from LS (`nova-phox-economy`) and
persistEco writes LS only; the gateway eco-ledger fetch
carries gift/handdown/purchase lines, never materials
(parseEcoLedger verified); digState().materials is exactly
eco.materials. The diagnostic booted the fixed tree in a
fresh profile with the probe's own seeding: the pack stayed
{} at every snapshot (boot, reload, splash click, enterWorld
click, +20 s, +60 s idle) — no network restore exists, and
the revision header's "flushed and restored" line describes
the revision agent's own diagnostic handling, not a game
mechanism. The A2 losses are a flush race: the probe closes
Chrome with SIGKILL, and under hub load (65–77 through these
runs, five-plus producers probing concurrently) the async
localStorage flush loses to the kill. The control run's
non-empty baseline remains unexplained by any code path —
recorded as an environment anomaly, not smoothed over. The
p2dig area's game and probe files were verified blob-identical
to committed demo46, so the control's defect signature stands
as measured.

**Decision: no further blind re-runs.** Each run churns the
shared sacrificial range and the shared probe identity, and
at load ~65 the harness races dominate. The probe standing
for this MR is the A/B on the defect's own leg:
- Fixed tree, nova-fox-e2e-p2fix-probe build #1: the
  carve-back yield leg PASSED ("the carve-back yields the
  placed type again") — the direct proof of the fix in the
  real client.
- Unfixed tree, control nova-fox-e2e-p2dig-probe build #9,
  same conditions: the same leg FAILED with the defect's
  exact signature (placed type 8 → +1 type 6, +0 type 8).
- Full probe 29/29 was NOT achieved on either tree under
  these conditions (fixed: 25/29, 25/29, 23/29; control:
  27/29). The residual failures are the load-correlated
  harness races named above, present on both trees; they are
  recorded here as the honest standing, and the consumer may
  re-run the probe at the window under lighter load.

**Full suite (Jenkins nova-fox-e2e-p2fix build #1): 79
passed / 8 failed — the named failure set is identical to
the lineage baseline** (7 portal/crossing legs: keys-cross-home
after gesture, standing-door subspace span, door stands on the
far side, near monster crossed, same door home, one link two
crossings, portal veer defect-1; plus the harness
page-exception abort). No new failure names. Gate standard
(EE 1088) satisfied.

**Landing — with an incident, recorded plainly.** The tree
first landed as builds/demo51, commit 14d1ce1: P-5 had
claimed demo51 (9543acb) minutes earlier, and the landing
script's existence guard compared the bare tree name against
ls-tree's prefixed paths (`builds/demo51`), so it never
fired; 7 of P-5's files were overwritten. Recovery, same
session: builds/demo51 restored byte-for-byte to P-5's tree
(commit 6ae1db7; verified — no diff against 9543acb for the
path at current head; nothing of P-5's was lost, its tree
stood complete in history), the guard fixed, and the fix
tree re-landed as **builds/demo52, commit
97f6f670cc15cb3dab4ecc7e4c95e46e263007b0** on exo (147 files,
all new). Artifacts in-tree: Full 7,245,733 B, Lite
1,732,937 B (under the 1.9 MB cap); NF_SHIP_EE:1081
inherited, untouched (×1). Producer discipline held
throughout: nothing staged, no stamp, webroot and Gumroad
untouched.

**Fix MR standing: MERGE-READY.** Tree builds/demo52 @
97f6f67, stack position immediately after P-2 (demo46,
11d19cd). Gates: unit 611/0 (incl. the 5 defect pins);
dedicated probe A/B on the defect leg as recorded above;
full suite 79/8 baseline-identical. P-2's EE 1101 caveat is
replaced by this fix MR (see the DEV-LOOP-LOG amendment,
EE 1110).
