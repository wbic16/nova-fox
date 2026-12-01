# P-1 — Mutable Subspace Geometry — producer report

Producer item P-1 under the producer/consumer model (Will, 2026-11-27).
Requirements: REQUIREMENTS-EE1087-BATCH.md, Feature 1. Deliverable is a
MERGE REQUEST (tree + commit on exo + entry in DEV-LOOP-LOG.md), never a
ship: this producer does not stage, stamp, or install.

Seed: wbic16/nova-fox@exo head **7d2ec4a** (demo42 — Item #4 G1 port on
the demo41 lineage), fetched on aletheia-core before seeding.
Tree: builds/demo43 (next free dir). Area: nf-env `demo43`.

## Design (written before the code)

### The concept

Gravity (scroll 1.1.1/1.1.5/1.1.1) and crafted wormholes (1.1.1/1.1.8/
1.1.1) already keep shared world state in subspace as append-only
records, resolved on read-back. Mutable subspace geometry is the third
sibling: **the shaped world itself is a record.** When a player shapes
the world, the edit is written to the geometry scroll; every client
renders base world + replayed record; the record is the truth, shared
by all players, persistent across sessions. Wormholes and gravity keep
their own scrolls and rules — geometry is a sibling, not a merger.

### The scroll

- Coordinate **1.1.1/1.1.9/1.1.1** in `nova-phox-world` — next free
  N = 9 per docs/SCROLL-REGISTRY.md; the registry row lands in this
  tree in the same commit series, before/with the first writer.
- Constant `BACKEND.geoCoord`; read-back rows `BACKEND.geoRows`.
- Append-only inserts through the ecoOutbox / `queueEcoLine` write
  path (token-gated gateway inserts, ~115/min budget discipline) —
  exactly gravity's and the tunnels' discipline. No `/api/v2/update`
  writer, as everywhere in this tree.

### Record grammar (world.js, mirroring gravityShiftLine / tunnelLine)

One line per cell changed:

```
geo|<realmId>|<x>,<y>,<z>|<block>|<crafter>|<ts>
```

- `realmId` — a REALMS id; `x,y,z` — integer block coordinates,
  y in [0, WORLD_H).
- `block` — the resulting BLOCK id: **0 (AIR) is a carve**; a non-zero
  id is a raise/place of that block type. The grammar carries all
  three delta kinds the requirements name (carve / raise / block
  type) from day one.
- `crafter` — the player name on the login token's chart identity
  (the same name gravity and tunnel lines carry).
- `ts` — Date.now() at the stroke.
- A brush stroke (BRUSHES: 1 / 2x2x3 / 3x3x2 / 4x4x2) is ONE edit
  event: it emits one line per cell it actually changes, all sharing
  crafter + ts. The stroke's region is that line set. Per-cell lines
  keep per-cell refusal semantics honest — a stroke over mixed ground
  carves the cells that may be carved and refuses the rest by name,
  exactly as chiselBlock already judges each block on its own merits.
- The live writer in this build is the carve (the chisel verb below).
  Raise/place lines are produced by no player verb yet — Feature 2's
  placing consumes and produces them through this same path, per the
  requirements ("one mechanism, not two"). Replay honors them now.

### Replay semantics

- `parseGeometryScroll(text)` → the record list in scroll order;
  malformed lines are skipped (unknown realm, non-integer coords,
  y out of range, unknown block id, empty crafter, non-finite ts) —
  the same defensive parse gravity and tunnels use.
- `resolveGeometry(records)` → per realm, a Map "x,y,z" → block.
  **Last record in scroll order wins per cell.** This one rule covers
  both halves of the requirement: a crafter's later edit to a cell
  supersedes their own earlier one, and (ratified default (d),
  below) cross-player conflicts on a cell resolve by record order.
- No decay (ratified default (c)): the resolved map is the whole
  scroll, every boot.

### Client render path

- `Subspace` gains a resolved geometry layer (`this.geo`, realmId →
  Map), adopted via `applyGeometry(records)` — the mirror of
  `applyTunnels`: it returns the changed cells so the view rebuilds
  exactly the chunks those cells touch.
- `genChunk` consults the layers in this order: base generation →
  wormhole bores → **geometry record** → local overrides (scars).
  The precedents compose: a tunnel is shared structure; a geometry
  carve through its lining is a later shared fact and wins over the
  bore; a player's local scar still wins on their own client, as it
  always has ("inscribed overrides last: what was written, stays").
- Boot: the client selects the geometry scroll alongside gravity and
  the tunnels, resolves it, applies it. The writer's own queued lines
  are merged into the local read-back view and applied immediately
  (the tunnel read-back pattern), so a carve is shared-state on the
  writer's client in the same frame it is a local override.
- The carve itself still lands instantly as the local override
  chiselBlock has always written; the geometry layer agrees with it
  (same cell, AIR). After a restart, the scroll replay restores the
  carve even where a local save does not carry it — that is the
  persistence the probe proves.

### The verbs

- **Single-click carve** (EE 1023 #8) via the chisel (KeyC / click /
  touch button), at the current **brush size** (BRUSHES: single,
  2x2x3, 3x3x2, 4x4x2 — 2026-11-22 #4): every cell chiselBlock breaks
  queues one `geo` line. Cells chiselBlock refuses (bedrock,
  deepstone, air, gone) write nothing, as today.
- Chisel *degrees* (the sub-break shaping levels older worlds carry)
  are local mesh state, not geometry records: a degree is not a block
  change. Only the break — the block actually changing — is a record.
  (EE 1023 made one stroke carve through, so degrees are legacy.)

### Protected cells and the write-time playability check

Pure function in world.js, `geoEditRefusal(realmId, x, y, z, block)` →
null or a named reason, pinned by the unit suite. It is consulted per
cell BEFORE the stroke applies: a refused cell is not carved and not
recorded, and when the aimed cell is refused the popup names the
reason (the named-refusal pattern of feedback #11). Reasons:

- `deepstone` — the Deep Stone's cell or its pedestal cell
  (DUNGEON.deepStone, and the cell directly under it). The goal block
  is not geometry.
- `hall` — the Unexpected Hall's built structure and interior air
  (realm nova, DUNGEON footprint, y from floorY to ceilY): carving
  its floor/walls/ceiling, or filling its interior air, is refused.
  The hall is a built place, not terrain.
- `sealed-route` — a solid (non-AIR) delta inside the entrance shaft
  column (DUNGEON.shaftX ± 1, shaftZ ± 1, above the ceiling): filling
  the shaft seals the only route down. Carving the shaft's walls
  does not seal anything and is allowed.
- `spawn` — any edit, carve or fill, to a realm's arrival pad
  (ARRIVAL cell ± 1 in x/z, at the surface block and the air cell
  above it): carving strands arrivals in a pit; filling buries them.

This is gravity's playability precedent (Will, 2026-11-26: "the world
still needs to still be playable after the inversion") at write time:
the check runs before the record exists, and a refusal is a name, not
a silent no. Replay does not re-check: records on the scroll were
checked when written, and the scroll is the truth.

### Ratified defaults (EE 1088)

These four stood open in the EE 1087 requirements window. Will
granted judgement at EE 1088 — "use your best judgement, nova fox is
how the wavefront expands" — and the defaults below are RATIFIED as
the standing rule, recorded here and in the merge request as
ratified defaults (EE 1088), not open flags:

- **(a) Who may edit — RATIFIED: all players may edit.** The
  shared-world precedent (wormholes are every player's to craft and
  use). The check lives in one place (`geoEditRefusal` + the write
  call site), so a future ruling could still gate it in one line.
- **(b) Edit budget — RATIFIED: no per-player daily cap** beyond the
  gateway's ~115/min insert discipline and the outbox pacing every
  scroll here already lives under. No new counter is invented.
- **(c) Decay — RATIFIED: edits do not decay.** Permanence is the
  wormhole ruling's shape ("the warp tunnel you build is
  permanent"); geometry inherits it.
- **(d) Same-cell conflicts between players — RATIFIED: record
  order wins** (last record in the scroll is the cell's truth). One
  rule, no special cases; it is the same "latest line wins" gravity
  already runs on.

### Probe design (live gateway writes)

Subspace is append-only, so the probe's writes are forever — it uses
a designated sacrificial range, named here per the gravity/tunnel
probe precedent: **realm `ashfall`, cells around (30, surface, 30)**
— clear of ashfall's arrival pad (8,8), no dungeon there. Context A
carves a trench (a row of cells at the surface) through the real
write path (real chisel strokes in the live page, real outbox flush,
real gateway insert); context B (fresh browser context, never edited)
loads and renders the trench from the scroll alone; a restart leg
re-reads after reload; a sealing leg attempts a solid fill in nova's
entrance shaft through the same write helper the game uses and is
refused by name (`sealed-route`), with no record written.

## Build record

Built in the nf-env `demo43` area, working tree
`engine/integration` (the demo42 tree copy), seeded from exo
7d2ec4a. Changes:

- **world.js** — `BACKEND`-side pure record logic, mirroring
  gravity/tunnels: `geometryLine` / `parseGeometryScroll` /
  `resolveGeometry` (last record in scroll order wins per cell);
  `geoEditRefusal` (the write-time playability check: `spawn`,
  `deepstone`, `hall`, `sealed-route`); `Subspace.geo` +
  `applyGeometry` (mirror of `applyTunnels`); `genChunk` consults
  the geometry layer after wormhole bores, before local overrides.
- **game3.js** — `BACKEND.geoCoord` (1.1.1/1.1.9/1.1.1) +
  `BACKEND.geoRows`; boot select of the geometry scroll beside the
  tunnels'; `geoKnownRecords` / `reconcileGeometry` (the tunnel
  reconcile pattern: queued own edits count at once); `tryChisel`
  consults `geoEditRefusal` per cell before carving (refused cells
  are not carved, and the popup names the reason), and every cell a
  stroke breaks queues one `geo|...` line through `queueEcoLine`.
- **test3.mjs** — 20 new pins: grammar round-trip, defensive parse,
  supersession + record-order resolution, generation/reload
  equivalence, `applyGeometry` change reporting, and every named
  refusal (deepstone, pedestal, hall structure, hall fill, shaft
  sealing, shaft carving allowed, spawn pad, free ground).
- **docs/SCROLL-REGISTRY.md** — geometry row claimed at landing
  (same commit series; see Merge request).

Artifacts rebuilt with build3.py: Full index.html 7,232,120 B;
Lite lite.html **1,722,026 B on disk — under the 1.9 MB cap** (the
--lite run's build measure agrees; comment-strip discipline
unchanged, sources untouched).

## Gate evidence

- **Unit: 594 passed, 0 failed** (seed baseline 574 + 20 P-1 pins),
  nf-unit.sh demo43, hub-side.
- **Probe, builds #1–#3 (job nova-fox-e2e-demo43-probe): FAILED —
  producer-side probe defects, both found and fixed; the game code
  was not implicated.** (i) The probe seeded the login token and
  fox name into localStorage as raw strings; the game's LS wrapper
  JSON-decodes, so `gameToken()` read null and the flush honestly
  never attempted a write (network log: zero write requests; the
  carve records queued correctly in the outbox the whole time).
  Fixed by seeding JSON-encoded, the way the game's own login
  hand-off stores them. (ii) Both browser contexts shared one CDP
  port; a lingering context-A chrome answered context B's checks
  (B's early "trench renders" passes were A's page — caught because
  a fresh-profile diagnostic resolved records that only A's outbox
  held). Fixed: B runs on its own port, and B's render checks now
  also assert each trench column's surface stands exactly one
  block lower, which a wrong-page or unedited world cannot fake.
  One diagnostic line stands on the geometry scroll from the
  token-validation insert (cell 30,16,30 — a cell the probe itself
  carves, crafter probe-msg-geo): `geo|ashfall|30,16,30|0|probe-msg-geo|1795785347337`.
- **Probe: GREEN — job nova-fox-e2e-demo43-probe build #6,
  SUCCESS, 35 passed / 0 failed.** Two fresh browser contexts
  against the REAL gateway (the page served as https://fox.phext.io
  from a local stand-in on the hub — the gateway's CORS admits only
  the game's own origin; phext.tech itself was never spoofed).
  Context A (operator-minted token, the EE 948 precedent; fox name
  probe-msg-geo): boot read-back live; the nova arrival pad refused
  a real chisel stroke by name (`spawn`) and wrote no record; the
  walked-tunnel crossing to ashfall; three real strokes carved the
  trench at ashfall (29,·,30), (30,·,30), (31,·,30) — the surface
  scan finds each run's current surface, so the trench deepens one
  block per green run, all inside the designated range; all three
  carve lines stand on the real geometry scroll (inserts 200,
  outbox drained); restart persistence in A; the sealing refusal by
  name (`sealed-route` for a solid fill at nova 44,13,30; carving
  the shaft wall is no sealing; no record names the shaft cell).
  Context B (fresh profile, no token, no edits): read the trench's
  records back from the public scroll and rendered all three cells
  as air, each column's surface exactly one block lower, untouched
  ground nearby standing. No console errors in either context.
  Designated probe range (append-only; the records are permanent):
  **realm ashfall, x∈[27,33], z∈[28,32], at the surface**, crafter
  probe-msg-geo — plus the one diagnostic line at (30,16,30) named
  above.
- **Full suite: job nova-fox-e2e-demo43 build #1 — 79 passed /
  8 failed, baseline-identical.** The eight failure names are
  exactly the inherited demo41-lineage baseline set: "keys still
  cross home after the gesture (through the rift)", "the standing
  door reports its subspace span", "the door still stands on the
  far side", "the near monster crossed and now lives in Ashfall",
  "the same door takes you home", "one link, two crossings",
  "portal regression: a ~20° veer through the disc crosses
  (defect 1)", and the harness page-exception abort
  (TypeError: Cannot read properties of null (reading 'x')).
  NO new failure names — the gate passes under the EE 1088
  consumer gate standard (baseline-identical with new failures
  named; there are none).
- **Lite: 1,722,482 B on disk** (build measure agrees), under the
  1.9 MB hard cap; Full index.html 7,232,576 B.

## Merge request

Landed EE 1096, appended to
`~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md` ("MERGE REQUEST
— P-1 — EE 1096"). Summary:

- **Tree:** `builds/demo45`, commit
  `c95775f3016531ef4449867ff761e2281d3d488f` on exo; registry
  allocation commit `adf9769` immediately before it (geometry
  claims 1.1.1/1.1.9/1.1.1 in docs/SCROLL-REGISTRY.md; next free
  is now N=10). Pushed from the hub over SSH, fetch-first, never
  forced; ls-remote verified.
- **Base:** seeded from exo `7d2ec4a` (demo42), nf-env area
  demo43. The stack advanced while P-1 was in flight: Item #5's
  harness tree took the name builds/demo43 (621608c), and demo44
  (P-4, 878be2c) already stacked on this exact delta — its tree
  carries the geometry path verbatim and its shaping strike
  writes through it. If the consumer's Build 42 composition
  already holds the delta via demo44, this tree is the gated
  producer artifact of record for P-1.
- **Delta footprint:** builds/demo45/world.js, game3.js,
  test3.mjs, probe-msg.mjs (new), built artifacts (index.html,
  lite.html, _built_module3.mjs); docs/SCROLL-REGISTRY.md.
  Wormhole and gravity scrolls and rules untouched.
- **Gates:** unit 594/0; probe nova-fox-e2e-demo43-probe #6
  SUCCESS 35/0; full suite nova-fox-e2e-demo43 #1 79/8
  baseline-identical; Lite 1,722,482 B.
- **Ratified defaults (EE 1088):** (a) all players may edit;
  (b) no per-player daily cap beyond the gateway budget
  discipline; (c) edits do not decay; (d) cross-player same-cell
  conflicts resolve by record order.
- **Not a ship:** no NF_SHIP_EE stamp (the tree carries the
  seed's stamp untouched), nothing staged to awsbox, webroot and
  Gumroad untouched. The consumer stages and stamps in the merge
  window.

## Session residue, cleaned

The local https://fox.phext.io stand-in server on the hub was
stopped after the gates; the minted probe token file on the hub
was shredded and the mint script removed from awsbox (the EE 948
discipline: the verify artifact does not persist). The token
itself was game-scoped (sub emise-msg-probe) and never printed;
the gateway journal on awsbox holds its insert lines, which is
where they belong. The geometry scroll's permanent probe records
(crafter probe-msg-geo, ashfall x∈[27,33], z∈[28,32]) are the
designated-range evidence named above.
