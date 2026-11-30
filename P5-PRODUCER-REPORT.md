# P-5 — Realms with character — producer report

Producer item P-5 under the producer/consumer model (Will, 2026-11-27).
Requirements: REQUIREMENTS-EE1087-BATCH.md, Feature 5. Pulled into
build 42 by Will, EE 1099 ("add as many features as needed to build 42
to get us ready to sell"). Deliverable is a MERGE REQUEST (tree +
commit on exo + entry in DEV-LOOP-LOG.md), never a ship: this producer
does not stage, stamp, or install.

Seed: wbic16/nova-fox@exo head **11d19cd** (demo46 — the P-2 tree:
P-1 geometry + P-2 material on the demo42 lineage), fetched on
aletheia-core before seeding. Area: nf-env `p5realms` (CDP port 9424);
the area's `engine/integration` is replaced with the demo46 tree, the
stack base for this item (stack position 5: P-1 → P-2 → P-3 → P-4 →
P-5 → S-1 → S-2 → S-3).

## What already stood (EE 995, not re-claimed here)

The EE 995 pass gave each realm a terrain profile (REALM_TERRAIN:
mode/base/amp), per-realm palettes, per-realm tree forms (TREE_STYLES
inside genChunk), and per-realm surface thresholds as magic numbers
inside baseBlockAt's if-chains — and it kept Nova Prime's and Ashfall
Haven's historical formulas byte-exact ("the played world does not
move"). What Feature 5 still lacked, and what this item builds:

1. The parameters were **scattered and unrecorded** — three tables
   and a thicket of literals, nothing in the world record, nothing a
   second client (or a reviewer) could verify a realm against.
2. Within-realm variation was still thin: meadow mix salt-and-pepper
   at noise cell 9, boulders dropped by a uniform 0.7% hash, Ashfall
   and Trust Fall wearing **identical strata** (Trust copied
   Ashfall's bands verbatim), and no worn way anywhere — the walk
   from Nova's arrival pad to the Hall's shaft crossed featureless
   meadow.
3. "Every client generates the same realm" was **believed, never
   measured**: no fingerprint, no determinism pin, no route proof.

## Design (written before the code)

### One parameter record per realm — REALM_GEN

A single exported table in world.js, keyed by realm identity,
carrying the whole generation character:

- **verticality** — mode, base, amp, amp2, s1, s2, step (today's
  REALM_TERRAIN values, unchanged; REALM_TERRAIN stays exported as
  this slice of REALM_GEN so existing readers and pins don't move).
- **density** — the realm's feature density (today's TREE_STYLES.p)
  and its tree form (trunk, canopy).
- **block-mix** — surface style (`meadow` | `strata` | `flags` |
  `sand`), the meadow thresholds (lushT, dryT), and the strata
  character (period; phase derived from the realm seed hash).

`realmGenParams(realmId)` returns the realm's record. Authored
character (mode, relief, mix, form) is keyed by identity exactly as
the palettes are; the derived parts (strata phase, patch/cluster
noise fields) are pure functions of the realm's seed. No
Math.random, no Date, no local state anywhere in generation — that
is what "derived from the realm's identity" means here, and it is
why every client generates the same realm.

**Heights do not change — in any realm.** heightAt's outputs are
pinned byte-identical to the pre-P-5 baseline by golden hashes
(captured from demo46 before any edit). Deliberate: P-1's geometry
records name cells against this ground truth, Nova and Ashfall are
played worlds, and the verticality character already authored
(relief amp from 1.2 on Plain View to 17 on Trust Fall) is what the
record now carries. P-5 changes how the ground is *dressed and
verified*, not where it stands.

### The per-realm parameter table (all 11 realms)

| realm | mode | base | amp (relief) | density | canopy | mix |
|---|---|---|---|---|---|---|
| nova (home) | roll | 11 | 7 | .011 | oak, trunk 3 | meadow lush .62 / dry .66; **worn hall path** |
| ashfall | ridge | 9 | 13 | .004 | snags, trunk 3 | strata: ASH cap, REDROCK −2, shale bands period 11 phase 4–5 (historical, untouched) |
| ni-knight | terrace (step 3) | 12 | 9 | .006 | stone pillars | flags: STONE, BRICK every (x+z)%17==0 |
| logos | terrace (step 2) | 11 | 8 | .004 | none | sand: SANDSTONE throughout |
| elven | roll | 11 | 6 | .020 | oak, trunk 4 | meadow lush .45 / dry .66 (shade-dominant) |
| orchid | roll | 11 | 3 | .005 | oak, trunk 3 | meadow lush .75 / dry .66 (moss-sparing) |
| halycon | roll | 12 | 2 | 0 | none (bare) | sand: SANDSTONE throughout |
| delta | channel | 11 | 6 | .009 | oak, trunk 3 | meadow lush .62 / dry .66; riverbed SANDSTONE |
| willow | roll | 11 | 8 | .011 | willow, trunk 4 | meadow lush .55 / dry .66 |
| plain | roll | 12 | 1.2 | .003 | oak, trunk 3 | meadow lush .62 / dry .80 (dry flats) |
| trust | ridge | 8 | 17 | .004 | none | strata: REDROCK cap, shale bands **period 9, phase seed-derived** (was Ashfall's 11/4–5 verbatim) |

Palettes are untouched (EE 995's ruled per-realm palettes stay).

### Recorded in the world record — the realmgen scroll

New scroll **1.1.1/1.1.10/1.1.1** in nova-phox-world (registry N=10,
allocated in docs/SCROLL-REGISTRY.md in the commit immediately
before this tree's, per the allocation rule). Grammar, mirroring
the geometry scroll's discipline:

```
rgen|<realmId>|<mode>|<base>|<amp>|<amp2>|<densityMilli>|<lushC>|<dryC>|<strataPeriod>|<canopy>|<crafter>|<ts>
```

- `parseRealmGenScroll` (defensive, like parseGeometryScroll),
  `resolveRealmGen` (last line per realm wins), `realmGenLine`
  (a pure function of the realm's record + crafter + ts),
  `realmGenAgrees` (every resolved line's parameters equal the
  derived record for that realm).
- game3.js: `BACKEND.genCoord` + `BACKEND.genRows`; boot read-back
  beside the geometry scroll's; `reconcileRealmGen` — for each
  realm whose standing line is missing or disagrees, the fox
  queues the derived line through queueEcoLine (the genesis
  recording: the first fox to boot records the world's character;
  every fox records byte-identical parameters, so the record
  converges and then stands). A tampered line is healed the same
  way on the next boot.
- **Generation never reads the scroll.** The derived record is the
  generator; the scroll is the world's public statement of its own
  character, verifiable by anyone (the probe does). A forged line
  can dirty the record's agreement flag — it can never move a
  hill. This is stated plainly because it is the honest shape of
  the thing: shared state in subspace is the *record*; identity
  derivation is why every client's record agrees.

### Organic variation within a realm

All pure functions of (realm seed, x, z), layered into the base
generation only — P-1's geometry layer still applies after
generation and is never overwritten by it (genChunk order
unchanged: base → Life → trees → scatter → tunnels → geometry →
overrides):

1. **Clustered meadow mix.** The lush/dry choices are modulated by
   a slow patch field, `vnoise(seed|patch, x, z, 26)`: the
   effective lush threshold shifts ±0.15 with the field, so moss
   gathers into meadows and dry sandstone into flats instead of
   salt-and-pepper static. Meadow realms only.
2. **The worn path (nova).** Columns within 1.6 blocks of the
   segment from the arrival pad (8,8) to the Hall's shaft mouth
   (45,31) wear DIRT at the surface — a walked way to the hall,
   dress only, no height change, skipped inside the dungeon
   footprint. `hallPathWear(x, z)` is exported and pinned: it is
   the one intentional change to Nova's surface, and the pins
   confine Nova's whole surface delta to its corridor.
3. **Clustered boulders.** The scatter roll (0.7% hash, unchanged)
   is additionally gated by a cluster field,
   `vnoise(seed|cluster, x, z, 17) > 0.42`: boulders gather along
   the field's ridges — landmarks clump, clearings open. Standing
   stones unchanged.
4. **Trust Fall's own strata.** Period 9 with a seed-derived phase
   replaces the verbatim copy of Ashfall's bands (subsurface only;
   the REDROCK cap and −2 band above it are untouched, so Trust's
   surface and near-surface columns are byte-identical).

### Determinism, measured

`realmFingerprint(realmId)` (world.js): over the home scroll
(x, z ∈ [0,64)), the hash of the height stream and the hash +
histogram of the surface stream, computed against a fresh
Subspace — a pure function of the realm's identity. Pins assert:
two independent generations (two fresh Subspaces, and the probe's
two fresh browser contexts) produce identical fingerprints for
every realm; the 11 realms' fingerprints are pairwise distinct;
the height fingerprint of **every** realm equals the golden
captured from demo46 before this change; Ashfall's full-column
fingerprint is likewise unchanged, and Nova's columns are
unchanged below and above the surface row (the worn path
legitimately re-dresses that row, and only it — pinned by the
columns-excluding-surface golden 38d5355c plus the DIRT
confinement pin; Trust's columns differ only at y ≤ h−3, its
strata band — pinned as such).

### The hall route, verified in every realm

`realmRouteCheck(realmId)` (world.js, pure, fresh-Subspace):

- **Arrival stands**: the arrival column is solid at h with air
  at h+1, h+2 — no realm strands its arrivals.
- **On-foot reach**: a heightfield BFS from the arrival pad
  (climb ≤ 1, fall ≤ 4) reaches the realm's anchor — ashfall: the
  swift charm's ground (13,11); the other nine: open country at
  Chebyshev distance ≥ 56 (the home scroll is traversable, the
  arrival is not stranded); nova: the barrow's apron (below).
- **Nova's cliff face**: sampled round the barrow's ring, every
  face cell between the apron's ground and the hill's top is a
  shapeable block (dirt/stone class — never bedrock, vault or
  brick): the ascent is made by shaping.
- **Nova's hall route** (the one realm with a hall): a 3D
  air-connectivity BFS from the shaft mouth's air cell reaches
  the Deep Stone's neighbour cell (58,6,35) through the shaft and
  the hall interior — the route down exists in the generated
  world, not just in the dungeon's drawing.

**Finding the check caught (EE 1099, measured):** the first draft
asked for an on-foot walk from Nova's arrival to the shaft mouth,
and the terrain refutes it: the least step up across the barrow's
ring is **6 blocks** (measured over every ring-adjacent column
pair — the barrow adds a uniform +7 inside its rect), in the
pristine world and in P-5's alike (heights are identical). There
is no walk-up route onto the hill; the Hall is reached by shaping
— carving steps up a face that is dirt and stone the whole way
round — the game's own thesis, and P-2's block-placing now makes
the ascent buildable as well as carvable. The check asserts
exactly that true route. Recorded here rather than smoothed
over: the requirement's "the hall route exists and is verified"
is met by the route that actually exists.

The unit suite runs all three legs for all 11 realms; the probe
re-runs them in the built page through the `realmRouteState` hook
and requires agreement.

### Composition with the stack

world.js regions touched: the REALM_GEN block (beside
REALM_TERRAIN), baseBlockAt's surface/strata reads, genChunk's
tree-style read + scatter gate, and new sections (rgen grammar,
fingerprint, route check). P-3's and P-4's world.js deltas live in
the monster tick and the tier-2 skills section — disjoint regions;
at merge-ready this delta is re-checked against demo44 (P-4) and
P-3's tree, and re-based if a byte moved. game3.js regions: the
BACKEND coordinate block, the boot read-back chain, one reconcile
function, three probe hooks — all additive, mirroring P-1's.

### Addendum found in the goldens (before any edit)

The pre-change fingerprints (below) exposed one more sameness the
design now answers: **Logos and Halycon had byte-identical surface
streams** (both pure SANDSTONE over the whole home scroll — only
their heights differed). Halycon's mix therefore gains a shale
dusting: on its patch field's high ground (> 0.55) the surface
wears SHALE instead of SANDSTONE — pale slate flats under its pale
light; Logos stays pure gold sandstone. Recorded here so the delta
is a decision, not a drift.

### Golden fingerprints — captured from demo46 BEFORE any P-5 edit

FNV-1a over the home-scroll streams (the exact algorithm
`realmFingerprint` implements): heights = heightAt stream,
surface = baseBlockAt-at-h stream, columns = full columns over
[0,32)². These are the regression pins: **heights must survive
P-5 unchanged in all 11 realms; Ashfall's full columns must
survive; Nova's columns must survive below and above the surface
row** (columns-excluding-surface golden: nova 38d5355c — the worn
path re-dresses the surface row, and only it; trust's columns
change only at y ≤ h−3, the strata band; halycon's surface
changes by the shale dusting above).

| realm | heights | surface | columns |
|---|---|---|---|
| nova | 97a61ca0 | 4e43a92b | 59daea74 |
| ashfall | f33fa565 | 3c9a9dc5 | 36221ca0 |
| ni-knight | 61daf789 | a99912a5 | e44dd447 |
| logos | 027f0665 | 98df2dc5 | e55cf38f |
| elven | 226f274d | de00167f | 654a1de5 |
| orchid | 96ba9b0e | 945e72cc | cd271bcd |
| halycon | 0105c0b2 | 98df2dc5 | f5c53b85 |
| delta | 7e7ee111 | 3abb0525 | 41b4b3a1 |
| willow | 153a093c | 49019682 | bedbf5f8 |
| plain | 03ed7b09 | 567c602c | ca39a559 |
| trust | 79f81cf1 | 3f301dc5 | 427aec8e |

Baseline unit count for this tree (demo46): **606 passed / 0
failed** (P-2's landing count).

## Build record

- Area `p5realms` on aletheia-core (CDP port 9424), seeded from
  exo 11d19cd's builds/demo46 tree (the P-1+P-2 stack base),
  seed-verified by diff before any edit.
- Registry: realmgen allocated **1.1.1/1.1.10/1.1.1** in
  docs/SCROLL-REGISTRY.md, commit **6f4b373** on exo (docs-only,
  pushed, ls-remote verified; next free coordinate now N=11).
- Implementation in world.js / game3.js as designed above;
  generation never reads the scroll (the derived table is the
  generator; the scroll is the public record, self-healing via
  `reconcileRealmGen`).
- First unit run: **627 passed / 3 failed**. The three failures
  were each answered on evidence: (1) the EE 995 surfaces pin
  asserted Halycon ≡ pure sandstone — the sameness the shale
  dusting deliberately ends; the pin now asserts the new truth;
  (2) Nova's full-column golden — the worn path re-dresses the
  surface row inside the column window; the pin now uses the
  columns-excluding-surface golden (38d5355c, captured from
  pristine demo46) so everything below and above the surface is
  still pinned byte-exact; (3) the Nova route leg — see the
  finding above (no walk-up route exists; the check now proves
  the true route: apron walk, shapeable face, air-proven
  descent).

## Gate evidence

- **Unit (hub-side, nf-unit.sh p5realms): 630 passed / 0 failed**
  — the demo46 stack baseline of 606 plus 24 P-5 pins (the record
  itself, the goldens, strata, the worn path's confinement, the
  patch/cluster statistics, byte-identical double generation,
  the geometry overlay's survival, the rgen grammar's defences,
  and the route proof in all 11 realms).
- **Probe (Jenkins nova-fox-e2e-p5realms-probe, build #3):
  SUCCESS — 19 passed / 0 failed.** Context A (named fox,
  token): the reconcile recorded genesis lines for all 11 realms
  on the real realmgen scroll 1.1.1/1.1.10/1.1.1 (crafter
  probe-p5-realms — permanent, the feature working as designed);
  the record agrees in-page, after reload, and the standing lines
  are the probe's own. Context B (fresh profile): agrees from the
  scroll alone; **all 11 realm fingerprints byte-identical to
  A's**; the route proof passes in every realm; Nova's hall and
  face legs prove; no console errors in either context.
  Builds #1–#2 are part of the evidence, not hidden: #1 failed
  when S-1's in-flight probe was squatting CDP port 9424 (this
  area's registry port) under hub load ~27 — the probe moved to
  9441; #2 ran 17/2 with every substantive leg green and only the
  probe's own fixed-iteration reload waits expiring under load —
  the waits became wall-clock (120 s) and #3 is clean.
- **Full e2e (Jenkins nova-fox-e2e-p5realms-full, build #1):
  244 passed / 15 failed** — and the run went the full distance
  (the lineage's characteristic harness abort at 79/8 did not
  fire). Judged against a same-conditions pristine control
  (area `p5base`, untouched demo46 tree, job
  `nova-fox-e2e-p5base-full` build #1: **236 passed / 23
  failed**): 14 of my 15 failure names are shared with the
  control (slope-probe pair, the ship-EE version leg on an
  unstamped tree, two economy drip legs, fox vision, the touch
  family); the control additionally failed 9 names my run
  passed, including the whole baseline portal-crossing family;
  my one unshared name is the known portal defect-2 leg, whose
  defect-1 sibling failed in the control instead. **No new
  failure names attributable to P-5** under the EE 1088
  consumer gate standard.
- **Lite size:** lite.html 1,733,613 bytes raw — under the
  1.9 MB cap (Full index.html 7,263,011 bytes).
- **Composition (checked by diff before landing):** P-5's
  world.js regions (REALM_GEN block, the realmgen § before the
  generation header, baseBlockAt, genChunk's scatter gate) are
  disjoint from P-3's world.js regions (demo46 lines ~287, ~662,
  ~951–1136) and from P-4's (monster tick ~911–966 in its tree,
  the tier-2 §, a tail append); P-3 does not touch game3.js.
  Two named adjacencies for the consumer, both mechanical:
  game3.js's BACKEND literal (P-5's genCoord/genRows lines sit
  immediately after P-1's geoCoord/geoRows lines, which P-4's
  tree also carries) and the reconcile neighbourhood (P-5's
  reconcileRealmGen follows reconcileGeometry; P-4's fight block
  follows its own anchor). No shared line is edited by two
  producers.

## Merge request

**LANDED as a producer tree, EE 1109:** `builds/demo51`,
commit **9543acb837f00f20fcda7d679cca5fe4ae1c652a** on exo
(parent edbc7ac), pushed from a temporary worktree on the hub,
fetch-first, never forced, ls-remote verified; the shared
nf-repo worktree was never touched. The full merge request —
item P-5, tree + commit, base, delta footprint, gate evidence,
composition note, stack position 5 — is appended to
~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md under
"MERGE REQUEST — P-5 — EE 1109". Not a ship: no NF_SHIP_EE
stamp, nothing staged, webroot and Gumroad untouched.
