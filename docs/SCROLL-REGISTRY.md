# Nova Fox — Scroll Registry

**The planner of record for every scroll coordinate on the shared chart.**
One phext is shared: `nova-phox-world` at phext.tech, written through the
gateway (`POST /api/v2/insert`, token-flushed outbox) and read back with
`GET /api/v2/select`. Every write in the game is an insert — all scrolls
below are **append-only**; no `/api/v2/update` writer exists anywhere in
the tree. The gateway enforces the phext name, coordinate format, and an
insert rate (~115/min held under its 120/min cap) — it has **no**
per-coordinate allowlist, so this registry is the only allocation
authority. Role created by Will, 2026-11-26 17:30 CST: *"have all nova
fox scroll claims audited and managed by one planner."*

## The table

| Coordinate | Owner | Constant | Writers | Readers | Semantics | Status |
|---|---|---|---|---|---|---|
| 1.1.1/1.1.1/1.1.1 | Inscription log (core backend, demo4) | `BACKEND.logCoord` | Game: backendFlush log segment (all builds demo4+). Ops: deploy smoke insert, engine/backend/fox-launch/install.sh | Loading trail (raw-text read); gateway round-trip checks | Append-only | **Live** (demo4 at fox.phext.io) |
| 1.1.1/1.1.2/1.1.1 | Leaderboard — purchase-number board, marks, standings (demo4) | `BACKEND.boardCoord` | Game: backendFlush board segment | backendFlush read-back; loading trail; install.sh health check | Append-only | **Live** |
| 1.1.1/1.1.3/1.1.1 | Purchase record — claims in order (D1) (demo4) | `BACKEND.purchaseCoord` | Game: ecoOutbox via queueEcoLine | backendFlush read-back (first-claim order) | Append-only | **Live** |
| 1.1.1/1.1.4/1.1.1 | Economy ledger — gift issues/redeems, hand-downs (D12) (demo4/demo5) | `BACKEND.ecoCoord` | Game: ecoOutbox via queueEcoLine | backendFlush read-back; loading trail | Append-only | **Live** |
| 1.1.1/1.1.5/1.1.1 | **Gravity** — one `grav\|` line per direction shift; a realm's latest `grav` line is its shared down (demo10). The gravity dial (demo54) appends `gdial\|` instrument lines to this same scroll: magnitude and frequency stops, latest line per player per realm. A `gdial` line never changes the realm's shared direction. | `BACKEND.gravityCoord` | Game: queueEcoLine `grav\|` lines (demo10, demo18) and, when the dial's full range is open, `gdial\|` lines (demo54) | select read-back at boot + flush (demo10 game3.js); `parseGravityScroll` reads `grav`, `parseDialScroll` reads `gdial` | Append-only; latest `grav` line per realm wins. Latest `gdial` line per (player, realm) wins. Direction shifts stay once per player per realm per day unless the dial's full range is open (paid license or the dragon), and then a 12s write gap still holds. | **Built** — direction in the merged ship tree; dial lines in producer tree demo54 |
| 1.1.1/1.1.6/1.1.1 | **Player forms** — the shapes foxes wear (demo6) | `BACKEND.formCoord` | Game: queueEcoLine `form\|` / `formoff\|` lines | select read-back → `parseFormChart` (forms.js) | Append-only | **Staged** — coordinate applied in the merged ship tree (see Ratification) |
| 1.1.1/1.1.7/1.1.1 | **Player ideas** — tellings at the idea door (demo8) | `BACKEND.ideaCoord` | Game: ideaOutbox (idea-door builds) | select read-back → `BACKEND.ideaRows`; dev-loop harvest | Append-only | **Allocated** (planner, this registry) — code adoption pending, see C2 note |
| 1.1.1/1.1.8/1.1.1 | **Wormholes** — tunnels a player crafts between two realms; shared across all players, permanent (demo34, EE 1034 batch) | `BACKEND.tunnelCoord` | Game: ecoOutbox via queueEcoLine `tun\|` (craft) / `tunx\|` (retire) lines | select read-back → `parseTunnelScroll` / `resolveTunnels` (world.js) | Append-only; reads resolve the standing set — one tunnel per (crafter, realm-pair): a new craft between the same pair retires that crafter's old one (`tunx` written before the replacement `tun`) | **Built** — in the demo34 ship tree |
| 1.1.1/1.1.9/1.1.1 | **Mutable subspace geometry** — the shaped world itself: one line per cell a player shapes, carve (AIR) or raise (block id) (P-1, EE 1087 batch, demo45) | `BACKEND.geoCoord` | Game: ecoOutbox via queueEcoLine `geo|` lines (the chisel in game3.js `tryChisel`; P-4's shaping strike writes through the same record path, demo44) | select read-back → `parseGeometryScroll` / `resolveGeometry` (world.js); `Subspace.geo` in `genChunk` | Append-only; replay resolves per cell — the last record in scroll order is the cell's truth. Ratified defaults (EE 1088): all players may edit; no per-player cap beyond the gateway budget; edits do not decay; record order resolves cross-player conflicts. Protected cells refused at write time by `geoEditRefusal` (spawn pad, Deep Stone + pedestal, Hall volume, sealing the entrance shaft) | **Built** — producer tree demo45 (merge request in DEV-LOOP-LOG); delta already stacked on by demo44 (P-4) |
| 1.1.1/1.1.10/1.1.1 | **Realmgen** — each realm's generation parameters (verticality, density, block-mix) recorded in the world record (P-5, EE 1087 batch) | `BACKEND.genCoord` | Game: queueEcoLine `rgen|` lines (genesis recording in game3.js `reconcileRealmGen` — a fox queues the derived line for any realm whose standing line is missing or disagrees) | select read-back → `parseRealmGenScroll` / `resolveRealmGen` (world.js); `realmGenAgrees` verifies the record against the derived table | Append-only; last line per realm wins. Generation derives from realm identity (`realmGenParams`) and never reads the scroll — the scroll is the world's public record of its own character, verified and self-healing | **Built** — producer tree (P-5; tree + commit in DEV-LOOP-LOG) |
| 1.1.1/1.1.12/1.1.1 | **Snapshot index** — one `SNAP|v1` line per v1 snapshot trigger event (realm crossing, death, quest completion, rung purchase, bench use): trigger, EE, player, realm, position (demo181, persistence proposals 1+3, EE 1838/1839) | `BACKEND.snapCoord` | Game: ecoOutbox via queueEcoLine `SNAP|` lines (demo181 game3.js `recordSnapshot`) | select read-back -> `parseSnapScroll` (persistence.js) | Append-only; a log, not a state — readers parse in order, no latest-wins resolution | **Built** — producer tree demo181 |

## Allocation rule

1. **Registry first.** A new shared scroll exists only when this file
   names it. The registry entry lands in the same commit as — or before —
   the first code that writes the coordinate.
2. **Unregistered writes are defects.** Any code path inserting to a
   coordinate not in the table above is a build defect, on the same
   footing as a failing test: it blocks the merge that carries it.
3. **One owner per coordinate.** A coordinate has exactly one owning
   feature. A second feature that needs shared space takes its own
   coordinate from the free ranges; it never shares, namespaces inside,
   or prefixes its way into another owner's scroll.
4. **Coordinates are never reused.** A retired scroll's coordinate stays
   retired. History on the chart is append-only; reuse would corrupt
   every reader's parse of the old lines.
5. **Builder briefs cite this registry.** Every build that touches the
   backend names the coordinates it writes and reads, from this table
   (see BUILD-QUEUE.md, "Scroll claims").

## Free ranges

The established row is `1.1.1/1.1.N/1.1.1`, allocated sequentially:

- N = 1 log · 2 board · 3 purchase · 4 economy · 5 gravity · 6 forms ·
  7 ideas (allocated, unadopted) · 8 wormholes (demo34) · 9 geometry (demo45) · 10 realmgen (P-5) · 11 solver (P-6) · 12 snapshot index (demo181)
- **Next free: N = 13** — `1.1.1/1.1.13/1.1.1`, then 14, 15, … in order.
- Allocate sequentially; do not skip numbers to "save" them, and do not
  squat a coordinate in code before its registry entry lands.

Out of scope (not shared-chart claims, not allocated here): coordinates
inside a form's own phext document (forms.js frame addressing), world.js
realm coordinates (world-internal subspace addressing), and local
per-player storage. They never touch `nova-phox-world`.

## Ratification — gravity / forms, 2026-11-26

The integration merge found demo6 (forms) and demo10 (gravity) both
claiming `1.1.1/1.1.5/1.1.1` — each feature's docs claiming the scroll,
discovered only at merge time. **Will ratified the resolution on
2026-11-26 (17:30 CST): gravity keeps `1.1.1/1.1.5/1.1.1`; forms move to
`1.1.1/1.1.6/1.1.1`.** The forms move is applied in the merged ship tree
(single-constant change to `BACKEND.formCoord`, commented in place).

**Planner's C2 note (consequence of the ratification):** `1.1.1/1.1.6/1.1.1`
was already claimed by the idea door (`ideaCoord` in the demo8 lineage —
demo14/demo20/demo21 — allocated by the dev loop as the next free
coordinate while forms still held 1.1.5). To keep one-owner-per-coordinate
true after Will's ruling, the planner allocates **ideas →
`1.1.1/1.1.7/1.1.1`** (table above). Idea-door code still writes 1.1.6
today; it must adopt 1.1.7 before the idea door merges into any
forms-carrying tree. Until adoption, 1.1.6 has exactly one live writer
in any single tree lineage — forms in the ship lineage, ideas in the
dev-loop lineage — and the two lineages must not merge until the move
lands. Full evidence: SCROLL-AUDIT-REPORT (2026-11-26), collision C2.

## History

- 2026-11-30 — Snapshot index allocated `1.1.1/1.1.12/1.1.1`
  (persistence proposals 1+3, APPROVED EE 1838, DESIGN EE 1839-1840;
  producer tree demo181): the snapshot trigger index is a shared
  append-only record under the eco outbox discipline — `SNAP|v1`
  lines, one per v1 trigger event. Registry entry lands in the same
  commit as the first writer, per the allocation rule.

- 2026-11-27 — Gravity dial instrument lines (`gdial|`) join the gravity
  scroll `1.1.1/1.1.5/1.1.1` (producer tree demo54, Grok/xAI lane).
  Not a new coordinate: the dial is the same owner. Direction stays
  `grav|`, latest per realm. Magnitude and frequency are per fox,
  latest `gdial|` per (player, realm), and never rewrite another
  fox's down. The Morse deck and the spaced-repetition primer stay
  on the player's machine (`nova-phox-morse-deck`) and write nothing.

- 2026-11-27 — Mutable subspace geometry allocated `1.1.1/1.1.9/1.1.1`
  (EE 1087 feedback batch, Feature 1; producer tree demo45): the
  shaped world is a shared subspace record under the same
  append-only discipline as gravity and wormholes — `geo|` lines,
  one per cell shaped; replay is last-record-per-cell; the four
  open questions from the requirements window stand RATIFIED as
  defaults (EE 1088, Will: "use your best judgement, nova fox is
  how the wavefront expands"). Registry entry lands in the commit
  immediately before the first writer's tree commit, per the
  allocation rule; the P-4 tree (demo44) had already stacked on
  the P-1 delta before this entry landed, and this entry cures
  the allocation for the whole stack.

- 2026-11-27 — Wormholes allocated `1.1.1/1.1.8/1.1.1` (EE 1034
  feedback batch, demo34): crafted tunnels are shared subspace records
  under gravity's append-only discipline — `tun|` crafts, `tunx|`
  retires; replacement is per-crafter, per realm-pair (Will's ruling,
  2026-11-27 00:58 CST). Registry entry lands in the same commit as
  the first writer, per the allocation rule.
- 2026-11-26 — Registry created by the Scroll Planner (audit of the full
  repo: every coordinate literal censused, every BACKEND block read,
  every writer/reader call site grepped). Base four verified single-owner
  in all builds demo4+. Collisions C1 (forms/gravity at 1.1.5, ratified),
  C2 (ideas/forms at 1.1.6, ideas reallocated to 1.1.7), C3 (stale
  gravity claim embedded in builds/demo9/index.html, a superseded built
  artifact — its game3.js carries no gravity writer) recorded in the
  audit report.
