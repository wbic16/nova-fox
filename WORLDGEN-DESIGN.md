# WORLDGEN-DESIGN.md — working copy

Canonical home: `~/workspace/nova-fox/design.6duml` — graph book 2, chapter 8 (word `worldgen` 1.2.8/1.1, nodes 1.2.8/1.1–7.1), full text as Appendix E. This file is generated from Appendix E (EE 1630); edit the 6DUML, regenerate this copy.

WORLDGEN-DESIGN — Nova Fox procedural world generation under the book 2 / book 3 coordinate scheme
Design pass EE 1630. Canonical home: design.6duml (graph chapter 1.2.8, this text as Appendix E).
This .md is the working copy generated from Appendix E; the 6DUML is canonical.

0. THE RULINGS AND THE GROUND THEY LAND ON

Will's rulings (EE ~1634, verbatim): "1. Each realm is endless, but with a
defined starting edge at the 1-index boundary. 2. Same scale in every
region, for continuity. 3. Unbounded height. Coordinate Mapping: all world
geometry is in book 2/chapter.section.scroll; a scroll represents one layer
of a realm - unbounded in the XY plane; a section represents the z-layer of
a realm; a chapter represents the realm number; portals are stored in book 3
using the same coordinate scheme - they merge at run-time into the world
geometry; realms are only ever connected by rifts; procedurally generate
spawn points in all 10 realms for each of our collectibles; display an
achievement whenever a collectible is found." Prior direction (EE ~1632):
procedurally generated level data added in 100x100 layers as the player
explores; each 3-digit coordinate is a new region; coordinates in 9D map to
3D coordinates in each realm.

What the shipped code already is (read this pass from builds/demo141 at
origin/exo 8bf735e, NF_SHIP_EE:1621; world.js unless noted):

- The world is ALREADY procedural. genChunk(sub, realmId, cx, cz) is a pure
  function of (realm seed, the scroll states it touches, chunk coordinates);
  heightAt / baseBlockAt are pure functions of (realm, x, z) reading
  REALM_GEN, a per-realm temperament table (mode, base, amp, density, mix).
  Same state in, same blocks out, byte for byte.
- The generation units today: CHUNK = 16 (mesh unit), SCROLL = 64 (the
  generation tile: Life grids of 32x32 cells at 2 blocks per cell, monster
  rises keyed (seed, sx, sy)), WORLD_H = 64 (columns y in [0, 64)).
- State lives in Subspace: scroll states keyed scrollKey(realmId, sx, sy);
  block overrides keyed (realmId, "x,y,z"); the inscription log (wal).
  The module header's own law: generation is derived; inscriptions
  (overrides, scars, chisel work, the log itself) are "instant, permanent,
  exactly as written" — and the header already names "the phext-lattice
  resident world" as the plan's next step.
- REALMS holds 14 rows: the 11 the realm map offers (Nova Prime plus the
  ten ranch-named realms) and three tune-only realms (the Workshop, the
  Blade Guide, the Jenny Codex). Every row carries a 9-component subspace
  coordinate (coord[]) that drives derivation (realm colour, terrain
  deltas — F-GAME-7). That coordinate is the realm's identity, NOT its
  book 2 address; section 1 keeps the two apart.
- Every realm's Arrival is block (8, 8); the fox spawns at Nova's Arrival.
  All hand-placed starting content sits at x, z >= 0, y < 64: the Dungeon
  (x 40..63, z 26..45, the Deep Stone at (60, 6, 35)), ITEM_SPOTS (max
  (52, 35)), the Workshop's crafting tables ((5, 8), (11, 8)), quest-giver
  stands (Emi (8, 12), Theia (37, 35)).
- realmFingerprint(realmId) hashes the home scroll's height and surface
  streams; the suite pins the fingerprints so a realm's character cannot
  drift silently. Those pins are this design's migration bar.

So the scheme mostly NAMES and ADDRESSES what exists. The three genuine
deltas are: (a) z-sections beyond WORLD_H (unbounded height), (b) the
1-index starting edge (today's formulas happily generate at x < 0, z < 0),
and (c) rift records in book 3 plus per-layer inscription (persistence,
section 6, flagged as a derivation).

One collision, named once and then held: Will's SCROLL (the phext layer
record, one per realm-section, unbounded in XY) is not the code's SCROLL
constant (the 64-block generation tile). In this design, "layer scroll"
means Will's; "generation scroll" means the code's. The units nest:
layer scroll (a realm at one z-section) contains REGIONS (100x100, the
record and residency unit); a region overlaps parts of generation scrolls
(64, the Life and rises unit); a generation scroll holds 4x4 CHUNKS (16,
the mesh unit). No unit is re-gridded; borders never seam, because base
generation is a global (x, z) function, not a per-unit one.

1. ADDRESSING

1.1 The address of a block. Book 2, chapter = the realm number, section =
the z-layer, scroll = the layer record. At design time exactly one geometry
scroll exists per (chapter, section) and its number is 1 (derivation
D-WG-1). A block's full address is the layer address plus its in-scroll
offset: the region coordinate and the in-region block offset.

  chapter(realm)  = the realm's row number in the REALMS table (D-WG-3):
                    1 nova, 2 ashfall, 3 ni-knight, 4 logos, 5 elven,
                    6 orchid, 7 halycon, 8 delta, 9 willow, 10 plain,
                    11 trust, 12 workshop, 13 blade-guide, 14 jenny-codex.
  section(y)      = floor(y / 64) + 1;  by = y - 64 * (section - 1).
                    (A section is WORLD_H = 64 tall — the shipped column.)
  region i (x)    = floor(x / 100) + 1; bx = x - 100 * (i - 1).
  region j (z)    = floor(z / 100) + 1; bz = z - 100 * (j - 1).
                    (A region is 100x100 blocks — ruling, EE ~1632; the
                    same REGION = 100 and SECTION height 64 in every
                    realm — ruling 2, same scale for continuity.)

Written: 2.<chapter>.<section>.1 + region (i, j) + offset (bx, by, bz).
As a 9D coordinate (the EE ~1632 direction — 9D maps to 3D):

  2.<chapter>.<section> / 1.<i>.<j> / <bx>.<by>.<bz>

and the mapping back is exact: realm = chapter's table row; x = (i-1)*100
+ bx; z = (j-1)*100 + bz; y = (section-1)*64 + by. A REGION is named by
its triplet (i, j, section) — three numbers, 1-indexed: each 3-digit
coordinate is a new region (EE ~1632), reconciled with the layer scheme as:
the region (i, j, section) lives in exactly one layer scroll, the scroll
at book 2 / chapter / section / 1, at in-scroll offset (i, j).

Worked examples. The Deep Stone (Nova, block (60, 6, 35)): chapter 1,
section 1, region (1, 1), offset (60, 6, 35) — 2.1.1/1.1.1/60.6.35. The
fox's spawn (Nova, (8, y, 8)): 2.1.1/1.1.1/8.<y>.8. A far block in Ashfall
at (250, 70, 130): chapter 2, section 2 (by 6), region (3, 2), offset
(50, 6, 30) — 2.2.2/1.3.2/50.6.30.

1.2 The domain and the starting edge. Addresses exist only for x, z, y >=
0 — indices start at 1 in every axis, and below index 1 there is nothing:
no region (0, j), no section 0, no negative block. In play, the player
meets the edge as the First Edge: a bedrock-class face generated along the
x = 0 and z = 0 planes of every realm (in regions (1, j, s) and (i, 1, s)
respectively), part of base generation, not an inscription. Arrival (8, 8)
stands 8 blocks from the corner of the world in region (1, 1, 1); the
whole endless realm opens in the positive directions from there. What the
edge looks like where a player digs or climbs against it inside section 1
is generation's business (the face is the boundary made visible); whether
the carve path can bite it is pinned by the WG-1 slice against the shipped
bedrock treatment, whichever that proves to be — checked, not assumed.

1.3 Two coordinates, two jobs. The realm's subspace coordinate (coord[] in
REALMS — Nova 1.1.1/1.1.1/1.1.1, the Jenny Codex 8.6.7/5.3.9/7.3.6) keeps
doing what it does today: realm colour and terrain deltas derive from it
(F-GAME-7 untouched). The chapter number is the realm's book 2 address and
drives nothing else. Nobody merges them.

2. GENERATION

2.1 The pure function. BASE(address) is a pure function of the full
address: same address, same base blocks, forever, on every client — the
guarantee the realm fingerprints already pin for the starting scrolls.
For section 1, BASE is exactly the shipped pipeline: heightAt /
baseBlockAt / genChunk over REALM_GEN, with state (Life, growth,
overrides, inscriptions) layered over base by the shipped laws. For
sections >= 2, BASE is the sky rule (2.4). Player state never enters
BASE; inscriptions layer over it (section 6).

2.2 What a generated region contains. Terrain: the realm's REALM_GEN
formula, continuous across region borders by construction (the formulas
are global in (x, z); a region border is a bookkeeping line, never a
terrain seam). Sand: the realm's material mix as shipped (strata bands,
logos mix "sand", SANDSTONE read as TILE.SAND warm gold under the EE 1616
presence fix) — material behaviour is address-independent; warmth (XS-1)
and melt (XS-2) state lives per block in the region's state record, so a
melt pool in region (3, 2, 1) is that region's inscription, kept with the
region. Monsters: by realm temperament — the shipped rise functions
(huskRises, flickerRises, stratumRises, and kin) stay keyed (seed, sx, sy)
over generation scrolls; a region's monster set is the rises of the
generation scrolls overlapping it, placed by the shipped hash idiom,
under REALM_SURFACE_CAP = 32 standing per realm. Quest givers, items,
and crafting tables are NOT generated: placed content is placed (section
3), in starting regions only.

2.3 When generation happens. A region is RESIDENT when the fox stands in
it or in any of its 8 neighbours (HORIZON = 1 region — a 3x3 residency of
300x300 blocks), or when a rift landing targets it (pre-generated during
the transit walk, so a landing never pops in). Residency is the act the
EE ~1632 direction names — level data "added as the player explores":
before first residency a region exists only as its address, the pure
function unmaterialized; at first residency its state record opens
(section 6) and its chunks generate on the shipped mesh path (RENDER_R
chunks inside resident regions). Nothing generates beyond the ring: no
speculative generation ahead of exploration. Chunks straddling a region
border read both regions' state — genChunk already reads "the scroll
states it touches", plural; the mechanism exists.

2.4 Z-sections. Digging and climbing stay inside a section's 64 blocks
until the fox crosses y = 64 * section: section s + 1 generates on
approach under the same residency rule, without bound (ruling 3).
Sections >= 2 generate by the sky rule: open columns dressed per
REALM_GEN.mode (ridge realms throw strata echoes and shards; roll realms
grow crystal under the growth law — generation reads the growth level, so
nothing pops in or out, per the module header's physics note). The
dressing catalogue per mode is WG-3's build-time design work, named here
as owed, not invented here. Addressing is gravity-independent: a flipped
realm's vault underside (CEIL_Y) is a section-1 fact; its sections
address identically. Downward: there is no section 0 (D-WG-2) — section
1's floor at y = 0 is the starting edge turned downward; depth is the
64 blocks of whichever section the fox stands in, height is unbounded.
The asymmetry is the letter of the rulings (unbounded HEIGHT; a starting
edge at the 1-index boundary); the two-sided alternative is named in
section 7 for Will's correction.

3. MIGRATION — THE PLAYED GAME DOES NOT MOVE

The shipped realms become the starting layers of their chapters by
identity: every shipped block keeps its (x, y, z); every shipped formula
keeps its inputs; every realm's fingerprint must hash byte-identical
before and after (the suite's existing pins are the falsifier — if a
fingerprint moves, the migration is wrong, full stop).

Lands where, exactly:
- Terrain of all 14 chapters, x, z >= 0, y in [0, 64): section 1, blocks
  identical. Region (1, 1, 1) of each realm holds its Arrival (8, 8).
- Nova (chapter 1), region (1, 1, 1): the Dungeon footprint, the Deep
  Stone at offset (60, 6, 35), ITEM_SPOTS (sword, lance, bright, ward),
  the giver stands in Nova, the muffin spots, the gummy ground.
- Ashfall (chapter 2), region (1, 1, 1): swift spot, its Arrival, the
  1-4-9 bridge's home end.
- The Workshop (chapter 12), region (1, 1, 1): both crafting tables at
  offsets (5, ., 8) and (11, ., 8); its palette exception (workshopPalette)
  remains its generation rule — chapter 12's rows in the generation table
  name its special generator, as REALM_GEN's silence does today. Same for
  the Blade Guide (13) and the Jenny Codex (14): special generation,
  same grid, same scale.
- Scroll-state records re-key by containment: a Life cell is 2 blocks;
  region borders fall on multiples of 100 (even), so no cell straddles a
  region border; each cell carries its global cell coordinates (the
  DUNGEON already addresses the guardian by global Life-cell coords) into
  the region record that contains it. Overrides, already keyed by
  absolute (x, y, z) per realm, re-key by the block's address unchanged
  in content.

Two changes are real, and are named rather than smoothed:
(a) THE EDGE. Terrain that today's formulas generate at x < 0 or z < 0
    stops generating; the First Edge stands there instead. All placed
    content is in the positive quadrant (section 0), so what a player
    loses is open procedural ground west and north of Arrival — the cost
    of the ruled boundary, taken openly.
(b) PLACEMENT RE-BASE. Homecoming placements today live on a grid over
    [-16, 80)^2 (COLLECT_GRID_MIN = -16); negative cells have no address
    under the scheme. The placement RULE is preserved verbatim (start =
    the house hash of the registry id, mod 9216; probe forward by stride
    613 in registry order; clear of the Arrival clearing, Chebyshev > 7
    from (8, 8)); the grid origin moves to the 1-index corner: cells
    [0, 96)^2, entirely inside region (1, 1, 1) with 4 blocks to spare.
    Expected effect: a (+16, +16) translation for most characters, with
    probe-order differences near the clearing. WG-1 ships the exact
    old-to-new table for all 609 home-realm placements as its evidence.
    The per-user collection scroll — who has come home — does not change
    at all; only where the unmet stand.

4. PORTALS AND RIFTS — BOOK 3

4.1 The record. Portals live in book 3 under the same scheme: a rift
record stands at the address of its HOME end's layer — book 3, chapter =
the home realm's number, section = the home end's z-section, scroll 1,
in-scroll offset = the home end's region (i, j). The record's content:
id; kind (ring | tunnel | viewport); tune (for ruled destinations);
endA and endB, each a full 9D address plus its landing block; floorY for
bore stamping (tunnel kind — the shipped precedent: genChunk stamps a
tunnel's bore from the floorY stored at craft time). A rift's two ends
may stand in different chapters; the record lives at endA (the home end,
the end whose region the record is filed under) and names endB in full.

4.2 The merge. When a region becomes resident, the engine resolves every
book 3 record with either end in that region and stamps the rift's
geometry on the generation path — ring footprint, bore, viewport frame —
exactly as genChunk already stamps tunnel bores from stored records, and
as Subspace already holds the resolved set (this.tunnels, this.riftLinks,
this.geo — "the chart's record, replayed"). The chart becomes book 3,
formalized. Consequence, answering the EE 1617 portal diagnosis head-on
("no portal exists in any realm to be found — openRift is only ever a UI
act"): a standing rift's ring is IN the region's geometry whenever the
region is resident — a door in the world, findable on foot, not a menu
act. Portal integration slice 1 (built, EE 1617: arrivals tell the truth)
is untouched; WG-4 carries the integration design's remaining slices.

4.3 The ruled codes, re-expressed — destinations unchanged:
- 1-4-9 (the bridge): standing record, endA Nova region (1, 1, 1), endB
  Ashfall region (1, 1, 1), bidirectional as shipped (in Nova it crosses
  to Ashfall; in Ashfall it crosses home).
- 168: endB the Workshop, chapter 12, region (1, 1, 1), landing its
  Arrival. (The nod is never stated in-game, as ruled.)
- 666: endB the Blade Guide, chapter 13, Arrival.
- 867 and 539: two tunes, one endB — the Jenny Codex, chapter 14,
  Arrival (the Call and the Weave, as recorded).
- 314: endB the origin realm crossing — Nova, chapter 1, Arrival (the
  recorded reading, kept).
- The realm map's crossings (PORTAL_ORDER's eleven): standing records,
  endB the destination realm's Arrival, as the shipped crossing set
  resolves today (crossHomeToNova's rule included).
- Crafted tunnels and the Workshop's viewports (F-GAME-57) migrate as
  records of their kinds, filed under their home ends.

4.4 Landings. For every table destination the landing is the destination
realm's Arrival — block (8, heightAt + 1.01, 8), region (1, 1, 1) — the
shipped behaviour, not a derivation; the return ring stands behind the
landing per the shipped ring geometry, and slice 1's per-realm arrival
lines fire keyed by realm, with the arrival record gaining the region
triplet. Derivation D-WG-5 covers the case that does not exist yet: a
rift addressed to a generated region lands at that region's arrival
analog, block ((i-1)*100 + 8, surface + 1.01, (j-1)*100 + 8) — Arrival's
pattern repeated per region, as ruling 2's same-scale continuity
suggests. Invariant, from the ruling: realms are only ever connected by
rifts — walking a region border loads the same chapter's next region;
the generator's realm never changes on a border crossing, by
construction (region keys carry their chapter).

5. COLLECTIBLES — SPAWNS IN EVERY REALM, AND THE ACHIEVEMENT

5.1 The count, named. The ruling says "all 10 realms". The shipped map
offers ELEVEN realms — Nova Prime plus the ten ranch-named realms (the
REALMS header's own words: "Nova Prime is home. The other ten take the
names of the first ten ranch nodes") — and REALMS holds 14 rows with the
three tune-only realms. This design does not silently pick a number:
COLLECTIBLE_SPAWN_REALMS is a TABLE (here, and in collectibles.js when
built) whose default is the 11 map realms. Nova is in by default because
Homecoming already stands characters in Nova today; leaving Nova out
would delete shipped spawns, moving the played game. If Will meant the
ten ranch-named realms, the correction is one table row; if the tune-only
chapters should hold spawns too, that is also one row each. The realm set
is data, never a constant — the same table shape REALMS and REALM_GEN
already use, so a future realm joins by adding rows, not by editing code.

5.2 The spawn rule. One spawn per (collectible, realm) — the plain
reading of "spawn points in all realms for each of our collectibles"
(609 collectibles x 11 realms = 6,699 spawn points). The roster is not
partitioned across realms; each realm holds the whole roster, scattered
by the rule below. (The partition alternative contradicts "for each" and
is set aside, named here so the choice is visible.)

The derivation is the shipped placement rule, generalized one step:
- Field: the realm's starting region field, cells [0, 96)^2 inside region
  (1, 1, 1) — the shipped Arrival field, re-based per section 3(b).
  Spawns are starting-region content in every realm (derivation D-WG-4):
  the shipped rule is "placements live on the ground around Arrival",
  and the ruling generalizes the realms, not the field.
- Start cell: for the collectible's HOME realm (its registry realm), the
  shipped rule verbatim — collectFnv1a64(registry id) mod 9216, the
  house hash (FNV-1a 64-bit, identical to the gateway's). For every AWAY
  realm: collectFnv1a64(realm seed + "|" + registry id) mod 9216 —
  deterministic per (collectible, realm), from the realm's own seed.
- Probe: forward by the shipped stride 613, in registry order (by k),
  against the realm's taken set, clear of the Arrival clearing
  (Chebyshev > 7 from (8, 8)) — as shipped. Capacity: 9,216 cells >= 609
  entries per realm; the shipped termination argument holds.
- Standing: on the realm's generated ground through surfaceStandY, as
  shipped — nobody floats or sinks, in any realm.
- Met state: the per-user collection scroll in nova-phox-world remains
  the single truth. A collectible met in any realm is met everywhere
  (the gateway's check-and-set already enforces once-ever); its away
  spawns thereafter stand in their met presentation — they greet as
  home, offer no second meeting, write no second record.

5.3 The achievement, on find. The find itself is the shipped Homecoming
meet: proximity (COLLECT_MEET_RANGE = 3.2 blocks) at an unmet spawn, then
POST /api/v2/collect — the existing gateway path, check-and-set. The
achievement is that find's DISPLAY, and it is strictly downstream of the
record (the falsifiable shape: no gateway acceptance, no achievement —
the display never runs ahead of the truth):
- Toast, in the shipped BEAT toast idiom (the BEAT-sandskill precedent —
  a named, timed toast): "Achievement — <name> has come home · <n> of
  609", n = the player's collection count after this find, read from the
  collection view; a second line names the place: the realm's name and
  the region triplet ("Ashfall Haven · region 1.1.1") — the coordinate
  made visible at the moment of finding. ACHIEVEMENT_TOAST_MS = 4000
  (a design constant in the toast idiom, chosen here, not found in code).
- Joy's meet beat fires with the toast — the Homecoming beat vocabulary
  already in the narration queue — not instead of it.
- Score: SCORE_WEIGHTS holds no meet weight today (cross 100, tune 25,
  scar 50, pickup 40, break 10, daily 300, quest 500, grant 250, giver
  75). The design PROPOSES a WAL op "meet" at 40 on the pickup precedent,
  written by the glue at the same moment as the gateway call — flagged
  F-WG-2 (section 7): a score weight is a ruling-shaped choice, and the
  achievement does not depend on it.
- Records written: the gateway's collection-scroll entry (the existing
  truth, with realm and region of the meeting added to its detail) and
  the WAL segment. If the gateway refuses or the call fails, no
  achievement displays; the meet re-offers on next proximity.

6. PERSISTENCE — FLAGGED DERIVATION D-WG-6, HELD FOR WILL'S CORRECTION

The ruling says world geometry IS in book 2. This design reads that as:
the world's ADDRESSING and its INSCRIBED STATE live in book 2; base
generation is a pure function of the address and is never written out.
Writing base blocks would store the function's output, not the world —
and would forfeit the fingerprint guarantee (two clients agree because
they compute, not because they copy). If Will wants full block storage,
the addressing already supports it (every block has an address); the cost
is named: up to 100 x 100 x 64 block values per region-section, against
delta-only inscriptions. The choice is his; the design proceeds on the
delta reading and says so.

What writes, on the delta reading: inscriptions only — carve and scar
overrides, chisel shaping, glass set by the set act (XS-3), Life and
growth state at region granularity, tunnel and rift geometry records
(book 3, section 4). The write path, sketched: client -> gateway
login-token write path (the in-game idea door's precedent, inside its
~115/min budget) -> the SQ-hosted world phext (the phext-lattice resident
world the world.js header already names as the plan's step) -> book 2,
the layer's chapter.section, scroll 2: the layer's INSCRIPTION RECORD
(scroll 1 is the plane's address and is never written). Inscription
segments key by region triplet, in WAL order — the wal array's on-disk
form. Read path: at residency, the client fetches the layer's inscription
record and replays it over base — the Subspace override/geo replay that
already exists ("resolved shared geometry... replayed"). Sync: segments
flush at region unload or at 32 pending segments, whichever first (a
design constant, chosen here). A failed write never blocks play: the
segment stays in the local WAL and retries — records lead, sync follows.
Met truth is NOT book 2 state: the collection scroll stays in
nova-phox-world, untouched.

7. DERIVATIONS AND FLAGS — EVERYTHING NOT RULED, IN ONE PLACE

- D-WG-1 (addressing): one geometry scroll per (chapter, section),
  numbered 1; regions addressed in the in-scroll offset. Grounded in the
  ruling's own shape (a scroll IS one layer of a realm) and the design
  brief's address-plus-offset framing.
- D-WG-2 (z asymmetry): sections stack upward without bound; no section
  0; section 1's floor is the downward edge. Alternative, if Will wants
  depth without bound: a second addressing convention for below — his
  correction names it and the scheme extends; it is not assumed here.
- D-WG-3 (chapters): chapter numbers are the REALMS table's row order,
  1..14, as listed in section 1. Adding a realm appends a chapter.
- D-WG-4 (spawn field): spawns live in each realm's starting-region
  Arrival field, not scattered across generated regions. The scatter
  alternative (a spawn's region itself derived from the hash) is named
  for Will's correction; it is not built on here because the shipped
  placement design's stated rule is the Arrival field.
- D-WG-5 (generated-region landing): a rift addressed to a generated
  region lands at the region's (8, 8)-analog arrival. No such rift
  exists yet; the rule waits for one.
- D-WG-6 (persistence): section 6 — base never written, inscriptions
  write per layer to book 2 overlay records. The largest derivation in
  this design; WG-6 does not build until Will rules on it.
- F-WG-2 (score): the proposed "meet" weight of 40 rides the pickup
  precedent; the achievement stands without it.
- THE COUNT (not a derivation — a discrepancy): "all 10 realms" against
  the shipped 11 map realms (14 REALMS rows). Answered by table in
  section 5.1; Will's correction costs one row.

8. SLICES — ORDERED, PROVING FIRST

- WG-1 ADDRESSING (behaviour: record-keeping only, plus the First Edge).
  The realm table gains chapter numbers; pure address functions
  (blockAddress / addressBlock) with round-trip pins over the starting
  regions and this design's worked examples; scroll-state re-keying by
  containment; the First Edge in base generation for border regions;
  the placement re-base with the full old-to-new diff table for all 609
  home-realm placements. Fixture F-GAME-99. Bar: all 11 realm
  fingerprints byte-identical; round-trip identity everywhere pinned;
  the diff table shipped as the slice's evidence.
- WG-2 PROVING SLICE — NOVA BEYOND ITS STARTING REGION. Residency ring,
  region state records, generated-region terrain / sand / monster rises
  in Nova's regions (2, 1, 1) and (1, 2, 1). Fixture F-GAME-100. Bar:
  walk east across x = 100 and south across z = 100 from Arrival —
  terrain continuous, rises fire, no seam, no pop-in past the ring;
  region (1, 1, 1)'s fingerprint unchanged. Closes only on Will's played
  verdict, like every fixture.
- WG-3 ALL CHAPTERS + SECTIONS. Residency and generation in all 14
  chapters; sections >= 2 on climb and flight, with the per-mode sky
  dressing catalogue as this slice's own design work. Fixture
  F-GAME-101.
- WG-4 BOOK 3 RIFTS. The standing rift table becomes book 3 records; the
  runtime merge on residency; the ruled codes re-expressed. Fixture
  F-GAME-102. Carries F-GAME-52's remaining integration bar (the portal
  integration design's slices 2-3: the tunnel runs where the ring
  points; one door, honestly kept).
- WG-5 SPAWNS + ACHIEVEMENT. The realm-keyed spawn derivation, away
  spawns in every table realm, the achievement beat of section 5.3.
  Fixture F-GAME-103.
- WG-6 PERSISTENCE — GATED on Will's ruling on D-WG-6. Inscription
  overlays sync to book 2 layer records over the gateway/SQ path;
  region state survives across clients. Fixture F-GAME-104.

9. FIXTURES TOUCHED — ANNOTATED, NONE SILENTLY REWRITTEN

- F-GAME-52 (portals connect realms; integration failed on the played
  path, slice 1 built): WG-4 carries its remaining bar; slice 1's
  arrival truthfulness is preserved verbatim and keyed as before.
- F-GAME-3 (portals are carved geometry): the book 3 merge formalizes
  it — rift geometry becomes region generation. Bar unchanged.
- F-GAME-7 (realm colour derives from the rift coordinate): untouched;
  section 1.3 keeps the derivation coordinate and the chapter address
  apart on purpose.
- F-GAME-8 (every rift world has its own terrain): extended by WG-3 —
  terrain character per chapter and, in the sky, per section. Its bar in
  starting regions is unchanged.
- F-GAME-47 (168 to the Workshop): destination unchanged; its record is
  re-expressed in WG-4.
- F-GAME-57 (Workshop viewports): the viewport becomes a book 3 record
  kind in WG-4. Behaviour unchanged.
- F-GAME-64 and F-GAME-77..82 (ExoSand): material behaviour is
  address-independent — no XS formula changes. XS-3 (the set) is WG-6's
  first inscription class; XS-6 (realm thermal character) reads the
  realm's chapter table as it reads REALM_GEN today.
- F-GAME-84 (quest givers): stands are starting-region content at
  identical blocks (section 3). Generated regions hold no givers —
  placed people are placed, not generated.
- F-GAME-11 (the shipped roster is the design roster): the roster is
  unchanged by WG-5 — 609, same registry. Spawns multiply; the roster
  does not.
- F-GAME-13 (a second account collects its own): untouched — the
  per-user collection scroll remains the truth.
- F-GAME-15 (the collection surface tells the truth): WG-5 extends its
  surface with the achievement and per-realm spawn state; the fixture
  gains the achievement's falsifier — no gateway acceptance, no display.
- F-GAME-74 (the Homecoming book is visual): the book's per-character
  entry gains the realm and region of the meeting from the gateway
  record. Display work stays the book slice's own; annotated, not
  absorbed.

10. BOOK 4 — CROSS-REFERENCE (EE 1655)

Will (EE ~1660): "allocate book 4 for trace recollection of chemistry." The scheme of section 1 gains a fourth book: book 4 holds traces of chemistry events, addressed exactly as this chapter addresses geometry — chapter = the realm number (section 1.1's table), section = the z-layer band of the worked voxel, scroll = the layer's trace record (derived as scroll 2, the written-record position book 2 already uses for its inscription record; scroll 1 stays the unwritten address plane). Book 4 changes nothing in books 2 and 3: no geometry, no inscriptions, no rift records live there — traces only, written over the section 6 gateway path's sibling lane. The full design — the trace record and its field digest, the write budget, the recollection readers, and the flagged question of whether recollection ever feeds back into chemistry — is the chemistry chapter's: design.6duml Appendix L section 9, derivations D-CH-18 to D-CH-22, graph nodes 1.2.15/11.1 to 1.2.15/13.1. It is cross-referenced here, not folded, so the book scheme reads whole in one place.

11. BOOK 6 — CROSS-REFERENCE (EE 1708)

Will (EE ~1710): "the stars and galaxies above render from the world geometry below, allocate book 6 for them." The scheme of section 1 gains a sixth book: book 6 holds the stars and galaxies — the sky, rendered from the world geometry below, which is this chapter's book 2 record read upward. Book 6 changes nothing in books 2 to 5: it adds no geometry, no rifts, no traces, and nothing of the player's own — the sky is the world's, derived from the geometry the world already holds. The full entry — the allocation, the resonance with the Atlas's address-space cartography (D-AT-2), and the flagged derivations it opens (D-AT-18..20 on the Atlas's reading, D-B6-1..2 on the book itself) — is the Atlas chapter's: design.6duml Appendix N section 9, graph chapter 19 (nodes sky, 1.2.19/2.1 to 1.2.19/6.1). Refined the same hour (Will EE ~1711): the sky is global state reflected back to the player, a map, but twisted and warped by internal chemistry; the player sees subspace; the sky shows reality — the warp is not a falsification, and the per-place reading of whose geometry renders a sky (D-AT-20) is corrected by it. It is cross-referenced here, not folded, so the book scheme reads whole in one place.

12. BOOK 7 — CROSS-REFERENCE (EE 1781)

Will (EE ~1780): "the flux capacitor enables time travel, obviously. add book 7 for snapshots, which are produced automatically before major events." The scheme of section 1 gains a seventh book: book 7 holds snapshots — records produced automatically before major events. Book 7 changes nothing in books 2 to 6: it adds no geometry, no rifts, no traces, nothing of the player's own, and no sky. The flux capacitor — a Workshop crafted item (EE 1762) — enables time travel; book 7 is where the snapshots time travel answers to stand. The full entry — the allocation, the production law, the capacitor's standing, the standing resonance with Hardcore's golden viewport (which already holds the moment of death, EE ~1434; whether book 7 is where it lives is flagged, not decided), and the flagged derivations it opens (D-B7-1..5) — is the Workshop chapter's: design.6duml Appendix M section 8, graph chapter 20 (nodes snapshots, 1.2.20/2.1 to 1.2.20/4.1). It is cross-referenced here, not folded, so the book scheme reads whole in one place.

13. BOOK 8 — CROSS-REFERENCE (EE 1797)

Will (EE ~1796): "deaths in book 7 and hardcore full snapshots in book 8." The scheme of section 1 gains an eighth book: book 8 holds full snapshots, and they are Hardcore's. Book 8 changes nothing in books 2 to 7: it adds no geometry, no rifts, no traces, nothing of the player's own, no sky, and no normal-mode snapshot. The same ruling settles the death record into book 7 — the cause and coordinate of each death is book 7 content (design.6duml Appendix M section 8, where D-B7-5's standing narrows to match: the record's home is ruled; whether the golden viewport reads from book 7 stands flagged). The full entry — the allocation, the ruled content, and the flagged derivations it opens (D-B8-1..4) — is the Workshop chapter's: design.6duml Appendix M section 9, graph chapter 21 (nodes fullsnapshots, 1.2.21/2.1 to 1.2.21/3.1). It is cross-referenced here, not folded, so the book scheme reads whole in one place.
