# Nova Fox — World-Geometry Design (demo72) — EE 1311

DESIGN ONLY. No game code was changed by this stage. Written 2026-11-28 08:54 CST, EE 1311.
Governing words (Will, EE 1244, `FEEDBACK-WORLDGEO-EE1244.md`): "color schemes for
nova fox should derive from the rift coordinate — view numbers as crude RGB keys";
"include better terrain generation — each rift world should include subtle
differences"; "add crystalline trees, gummy bears, and starstuff muffins";
principle: "Nova Fox is special, every design choice reinforces phext."
Fixtures: F-GAME-7 / F-GAME-8 / F-GAME-9 in
`~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md`. The EE 1286 sky ruling
(sky = a realm's projected view of subspace) is NOT reopened; §2 and §3 compose with it.

Annotation (EE 1540, clock formula; relayed as EE ~1565): Will's axiom —
"voxels are 9D" — is recorded as the foundation of the geometry line in
`~/workspace/nova-fox/EXOSAND-GEOMETRY-DESIGN.md` §0.5. This doc's realm
table (§1.1: every realm's 9-component rift coordinate, read as three
phext triplets) is the address space the axiom names: a voxel's full
address is its realm's 9D coordinate plus its local position. Open
derivation questions D-1…D-3 are flagged there, not filled.

---

## 1. RECON — demo71 as shipped (read-only, hub-side)

Source tree: `~/nf-ship71` on aletheia-core (100.88.154.1), HEAD `1742cbf`
("demo71: stamp NF_SHIP_EE:1306"), identical HEAD in `~/nf-gfix`.
DISCREPANCY FLAG: both hub clones report HEAD tree
`e824c3f81326533cba2c092ef30c996da4d7a608`, not the `d924afd` tree named in the
design brief. All line references below are read back from the hub tree at
1742cbf / e824c3f. (`~/nf-repo` on the hub is stale — HEAD cbbafe1, no demo71 —
and was not used.) All paths below are inside `builds/demo71/`.

### 1.1 Realm table — `world.js:86-98` (`export const REALMS`)

| id | name | seed | coord (9-component rift coordinate) |
|---|---|---|---|
| nova | Nova Prime | nova-prime | [1, 1, 1, 1, 1, 1, 1, 1, 1] |
| ashfall | Ashfall Haven | ashfall-haven | [10, 10, 1, 1, 1, 1, 1, 10, 10] |
| ni-knight | Ni-Knight | ni-knight | [10, 10, 2, 1, 1, 1, 1, 10, 10] |
| logos | Logos Prime | logos-prime | [10, 10, 3, 1, 1, 1, 1, 10, 10] |
| elven | Elven Path | elven-path | [10, 1, 1, 1, 2, 1, 1, 10, 1] |
| orchid | Orchid Flow | orchid-flow | [1, 10, 1, 1, 2, 1, 1, 10, 1] |
| halycon | Halycon Vector | halycon-vector | [2, 10, 1, 1, 2, 1, 1, 10, 1] |
| delta | Delta Wood | delta-wood | [3, 10, 1, 1, 2, 1, 1, 10, 1] |
| willow | Best Willow | best-willow | [90, 1, 1, 1, 1, 1, 1, 1, 1] |
| plain | Plain View | plain-view | [3, 1, 1, 1, 1, 1, 7, 7, 7] |
| trust | Trust Fall | trust-fall | [7, 1, 1, 1, 1, 1, 1, 1, 1] |

All 11 have `open: true` as stored. Accessors: `realmById` world.js:99,
`realmCoord` world.js:104 (returns a copy), `subspaceDelta` :110,
`subspaceDistance` :117, `riftRingGeometry` :129 (ring size/facets already a pure
function of the coordinate difference). `ARRIVAL` world.js:141-146: every realm
arrives at block (8, 8).

### 1.2 How realm color is currently applied — CHOSEN palettes (to be replaced)

- Palette constants: `world.js:179-253` — `HOME_PALETTE` (Nova) + `REALM_PALETTES`
  (exactly 10 hand-chosen, ROYGBIV-banded entries, feedback #27 / EE 995) +
  `paletteFor(realmId)` at :251 (falls back to HOME_PALETTE). Fields per palette:
  `void, fog, fogNear, fogFar, hemiSky, hemiGround, hemiI, sun, sunI, accent,
  accent2, hue, sat, tint`.
- Single application path: `game3.js:2809 applyRealmPalette(realmId)` — sets
  `scene.background = pal.void`, `scene.fog = Fog(pal.fog, fogNear, fogFar)`,
  hemisphere light color/ground/intensity, sun color/intensity, and every live
  chunk material's map (per-realm atlas) + `color = pal.tint`.
- Atlas re-skin: `game3.js:2471 atlasForRealm(realmId)` — canvas
  `hue-rotate(pal.hue) saturate(pal.sat)` over the base atlas; home (hue 0,
  sat 1) is the base texture.
- Sky dome gradient: `world.js:3400 skyStopsFor(pal)` / `:3415 skyColorAt(pal, t)`
  / `:3436 atmosphereFor(pal)` — horizon = pal.fog, low = mix(fog, hemiSky, .38),
  high = mix(void, hemiSky, .16), zenith = mix(void, accent, .07); applied by
  `game3.js:2930 updateSkyForPalette(pal)`. Star/galaxy tints come from the palette
  via `atmosphereFor` (starTint, galaxyTint).
- Other palette consumers: portal preview scene `game3.js:5477-5486`, rift ring
  color = destination palette accent `game3.js:5645`, realm-list accent chips
  `game3.js:8283`, hall fog lerp `game3.js:6920-6923`, debug/viewState surfaces
  `game3.js:10820, 10926, 11071-11082` (`palettes()`, `applyPalette()` handles —
  these are the natural played-path read-back points for F-GAME-7).

### 1.3 How terrain is currently generated per realm

- `world.js:678 heightAt(realmId, x, z)` — pure heightfield over block coords:
  two lattice value-noise fields (`vnoise`, world.js:578, cell sizes s1/s2,
  seeded by the realm's seed string via `kernels.hash`) shaped by a per-realm
  mode: `roll` (floor(base + n1·amp + n2·amp2)), `ridge` (ridged noise, min 4),
  `terrace` (quantised by step), `channel` (roll minus Delta's river carve,
  `deltaRiver` world.js:672). Plus the Deep Stone barrow: +7 over the dungeon
  footprint+2 (world.js:702-706, Nova's dungeon only in effect).
- Per-realm generation record: `world.js:604-615 REALM_GEN` — a CHOSEN table
  (mode, base, amp, amp2, s1, s2, step, density, trunk, canopy, mix, lushT/dryT,
  strataPeriod), read via `realmGenParams` :617; `REALM_TERRAIN` :620 is its
  verticality slice. Named differences today: Ashfall/Trust = ridge + strata,
  Ni-Knight/Logos = terrace (steps 3/2), Delta = channel + river, Halycon =
  near-flat pale (amp 2), Plain = flattest (amp 1.2), Elven = densest trees.
  Nova and Ashfall formulas are historical/pinned. The coordinate plays NO role
  in terrain today — the seed string and the chosen table do.
- `world.js:2615 baseBlockAt(...)` dresses each column (mix/strata/patch fields:
  `patchField` :649, `clusterField` :652, `strataBand` :635).

### 1.4 Where world objects / flora are placed

All placement is inside `world.js:2787 genChunk(sub, realmId, cx, cz)` (pure,
deterministic from realm seed + chunk coords):
- Life-grown crystal spines / blooms at cell centres from `sub.growthAt`
  (genChunk, ~:2840-2855): BLOCK.CRYSTAL spines 1-3 high, or CRYSTAL/EMBER bloom.
- Trees (~:2857-2900): per-column hash roll `hash(seed|tree|x,z)` gated by
  REALM_GEN density × grove noise (cell 22); form from REALM_GEN canopy —
  oak (WOOD trunk + LEAF canopy), willow (wider, drooping), pillar (Ni-Knight:
  STONE pillar + BRICK cap), none (Ashfall/Logos/Halycon/Trust). No trees on
  slopes > 1, none in the dungeon.
- Boulders (~:2901-2945): hash roll < 7/1000 gated by clusterField > 0.42,
  STONE (SHALE in Ashfall); standing stone: at most one per scroll, hash-placed.
- Guards already present: `clearOfArrival` (Nova only: x,z ∈ [2,14]²),
  `clearOfItems` (±1 around ITEM_SPOTS, world.js:456-460), dungeon exclusion.
- Blocks available: `world.js:41-49 BLOCK` — AIR 0 … CRYSTAL 13, VAULT 14,
  BEDROCK 15, SANDSTONE 16, MOSS 17, SHALE 18. No free block ids below 19.

### 1.5 How the subspace sky consumes the rift coordinate (EE 1286, settled)

- `world.js:3467 subspaceViewpoint(realmId)`, `SUBSPACE_VIEW_SCALE = 2` (:3466):
  viewpoint = 2 · [c0+c3+c6, c1+c4+c7, c2+c5+c8] (stride-3 triplet sums).
  Nova → (6,6,6); Trust → (18,6,6); Ashfall → (24,42,24).
- Stars/galaxies hold authored subspace positions (`subspaceStars`,
  `SKY_GALAXIES` world.js:3531); `starField` :3508, `galaxyView` :3543,
  `allGalaxyPoints` :3600 project them from the viewpoint onto the dome.
  `game3.js:2947 refreshSkyForRealm` re-projects on realm change.
- Composition requirement for this build: color derivation (§2) and terrain
  derivation (§3) read the SAME source — `realmCoord(id)` — and neither may
  alter `subspaceViewpoint`, the authored subspace positions, or the projection.

---

## 2. F-GAME-7 — the coordinate → color rule (wg7)

### 2.1 The rule (exact, computable by hand)

Read the realm's 9-component rift coordinate `c = realmCoord(id)` as three
phext triplets, in stored order:

- T1 = (c0, c1, c2) — the FIRST triplet
- T2 = (c3, c4, c5) — the SECOND triplet
- T3 = (c6, c7, c8) — the THIRD triplet

Each coordinate number is a crude RGB key — literally a hex nibble, duplicated:

```
k(v) = ((v − 1) mod 15 + 1) × 17        for v ≥ 1;   k(0) = 0
K(triplet) = ( k(t0), k(t1), k(t2) )    as an (R, G, B) byte triple
```

So 1 → 0x11, 2 → 0x22, …, 10 → 0xAA, 15 → 0xFF, 16 → 0x11 (cycles), 90 → 0xFF
(90: (89 mod 15) + 1 = 15). A one-step change in any component changes that
channel by exactly 17 — small, but every surface below is compared as a whole
scheme tuple, and the accent (the most visible surface) carries T1 raw.

Derived palette (all mixes are the existing `mixHex` semantics,
per-channel `round(a + (b − a)·t)`, world.js:3390; `dark(X, f)` means
per-channel `floor(ch · f)`):

| surface (existing palette field) | derivation |
|---|---|
| accent | K(T1), raw |
| accent2 | K(T2), raw |
| hemiSky | mix(K(T3), white, 0.45) |
| sun | mix(K(T3), white, 0.68) |
| fog | dark(K(T1), 0.16) |
| hemiGround | dark(K(T2), 0.14) |
| tint (chunk-material color) | mix(K(T1), white, 0.72) |
| atlas hue / sat | hue = HSL hue angle of accent in degrees (0 if accent is grey); sat = 1.0 if accent is grey, else clamp(HSL saturation of accent, 0.85, 1.10) |
| void | 0x000000 — unchanged (see exemptions) |

The sky dome needs NO new rule: `skyStopsFor` already derives horizon / low /
high / zenith from fog, hemiSky, void and accent, so the dome inherits the
derived scheme through the palette, and the EE 1286 projection (positions)
is untouched. Star/galaxy tints likewise flow through `atmosphereFor`.

Non-color fields are NOT derived and stay per-realm constants carried over
from the current palette records: `fogNear, fogFar, hemiI, sunI`. They are
visibility/lighting magnitudes, not color; the fixture is a color fixture.

Implementation shape (for the producer, not code here): `paletteFor` becomes
`derivedPaletteFor(realmId)` computed purely from `realmCoord` + the retained
non-color constants; `REALM_PALETTES`' color fields and `HOME_PALETTE`'s color
fields are deleted, not kept as an override path. Unknown realm → derive from
Nova's coordinate (same fallback position as today).

### 2.2 Exempt surfaces (and why)

- `void` (scene background / sky zenith anchor): stays 0x000000 for every
  realm — it is the OLED-dark contrast floor the HUD is built on (existing
  design invariant, world.js palette comment), and the zenith stop already
  warms it with the derived accent.
- Authored subspace objects: SKY_GALAXIES' own colors and star white. Under
  EE 1286 these are objects IN subspace with their own identity; tinting them
  per realm happens only through the existing atmosphere tints. Recoloring the
  objects themselves would make the same galaxy a different object per realm.
- The atlas artwork itself: only its hue/sat transform and material tint
  derive (as today); the drawn tiles are the world's shared substance.
- Portal/carve material: bore walls are the two realms' own blocks (geology,
  not palette); the rift RING color already = destination accent, so it
  inherits the derived accent with no new rule.
- Feedback/semantic colors: hit flash, low-HP wash, HUD/UI colors, monster
  colors. These carry player-information meaning, not realm identity.
- The Hall interior (HALL_FOG lerp, game3.js:6920): a fixed interior mood
  that lerps FROM the derived palette — its target stays fixed, its source
  becomes derived automatically.

### 2.3 Worked examples (computed from the stored coordinates by the rule above)

Nova Prime, c = [1,1,1, 1,1,1, 1,1,1]:
accent #111111 · accent2 #111111 · sky key K(T3) #111111 · fog #020202 ·
hemiGround #020202 · hemiSky #7C7C7C · sun #B3B3B3 · tint #BCBCBC ·
sky low stop #303030 · zenith stop #010101.

Ashfall Haven, c = [10,10,1, 1,1,1, 1,10,10]:
accent #AAAA11 · accent2 #111111 · sky key #11AAAA · fog #1B1B02 ·
hemiGround #020202 · hemiSky #7CD0D0 · sun #B3E4E4 · tint #E7E7BC ·
sky low stop #406050 · zenith stop #0C0C01.

Elven Path, c = [10,1,1, 1,2,1, 1,10,1]:
accent #AA1111 · accent2 #112211 · sky key #11AA11 · fog #1B0202 ·
hemiGround #020402 · hemiSky #7CD07C · sun #B3E4B3 · tint #E7BCBC ·
sky low stop #405030 · zenith stop #0C0101.

Trust Fall, c = [7,1,1, 1,1,1, 1,1,1]:
accent #771111 · fog #130202 · tint #D9BCBC (rest as Nova).
Best Willow, c = [90,1,1, …]: accent #FF1111 · fog #280202 · tint #FFBCBC.
Ni-Knight vs Logos Prime (differ only in c2, 2 vs 3): accents #AAAA22 vs
#AAAA33, fog #1B1B05 vs #1B1B08 — the smallest coordinate difference in the
table still produces a different scheme tuple, as the rule predicts.

FLAGGED CONSEQUENCE (Will's to strike): Nova Prime's coordinate is all 1s, so
its derived scheme is neutral grey — the blue palette-v4 home identity does
not survive a pure coordinate rule. This design keeps the rule pure (no home
exception: an exception would fail F-GAME-7's recompute-and-compare check for
Nova itself) and reads the greyness as the coordinate's own statement: at
1.1.1/1.1.1/1.1.1 every channel is at its floor, and color enters as the
coordinate departs from home. If Will wants home to keep blue, the rule — not
a palette override — is what must change, and that is his call at design
review, before wg7 is dispatched.

### 2.4 Fixture properties

Deterministic from the coordinate alone (no seed, no table, no Math.random);
stable on revisit (pure function); different coordinates → different scheme
tuples for all 11 stored realms (verifiable exhaustively in a unit test over
the realm table, including the Ni-Knight/Logos one-step pair).

---

## 3. F-GAME-8 — terrain: coordinate-keyed variation, bounded subtle (wg8)

### 3.1 Starting position (honest)

demo71 terrain already differs per realm by NAMED differences (REALM_GEN
modes/measures, §1.3) and is already stable across revisits (pure functions).
What it does not do: take any input from the rift coordinate, and there is no
machine fingerprint a verifier can compare. wg8 therefore does NOT replace
REALM_GEN (replacing it would move Nova's and Ashfall's historical, pinned
formulas and break the played world). wg8 adds a coordinate-derived layer on
top, bounded so the existing world shifts by at most the stated bound, and
adds the fingerprint check.

### 3.2 The coordinate-derived layer (exact)

From `c = realmCoord(id)`, using the existing `vnoise` (world.js:578) with a
coordinate seed string `coordSeed = "coord|" + c.join(".")`:

```
ampDelta(c)  = (c0 + c1 + c2) mod 3                  ∈ {0, 1, 2}   (blocks)
cellDelta(c) = 22 + 4 × ((c6 + c7 + c8) mod 4)       ∈ {22, 26, 30, 34}
deltaH(realmId, x, z) = round( ampDelta × (2 × vnoise(coordSeed, x, z, cellDelta) − 1) )
heightAt'(realmId, x, z) = heightAt(realmId, x, z) + deltaH(...)
```

Worked values: Nova ampDelta = 3 mod 3 = 0 (Nova's ground does not move at
all — home stays exactly historical); Ashfall ampDelta = 21 mod 3 = 0 (also
unmoved); Trust = 9 mod 3 = 0; Elven = 12 mod 3 = 0; Ni-Knight = 22 mod 3 = 1;
Logos = 23 mod 3 = 2; Orchid = 12 mod 3 = 0, cellDelta 22 + 4×((1+10+1) mod 4 = 0) = 22;
Halycon = 13 mod 3 = 1; Delta = 14 mod 3 = 2; Willow = 92 mod 3 = 2;
Plain = 5 mod 3 = 2, cellDelta = 22 + 4×(21 mod 4 = 1) = 26.
(Realms with ampDelta 0 still differ from each other by their REALM_GEN base —
the layer is an addition, not the only difference.)

Feature-parameter derivation (same spirit, genChunk dressing only):
boulder cluster gate 0.42 → 0.42 + 0.02 × ((c5 mod 5) − 2) ∈ [0.38, 0.46];
grove noise cell 22 → 20 + (c3 mod 5) ∈ [20, 24]. Density, trunk, canopy,
mode, step, strataPeriod stay REALM_GEN's (they are the named differences).

### 3.3 The subtlety bound (verifier-checkable, quantitative)

1. |deltaH| ≤ 2 blocks for every column, by construction (ampDelta ≤ 2,
   |2·vnoise − 1| ≤ 1).
2. |heightAt' − heightAt| ≤ 2 over any sampled grid, and = 0 for Nova and
   Ashfall everywhere.
3. Adjacent-column step: deltaH uses cell ≥ 22, so |deltaH(x+1,z) − deltaH(x,z)|
   ≤ 1; a column's total step vs its neighbour grows by at most 1 over the
   pre-wg8 step.
4. No mode, base, amp, wavelength (s1/s2), step, density or canopy value in
   REALM_GEN changes. The named differences of §1.3 remain the named
   differences; wg8's layer is undulation + dressing variation only.

### 3.4 Invariants that must not break

- Exclusion zones — deltaH = 0 identically where: (a) the Arrival pad,
  |x − 8| ≤ 3 and |z − 8| ≤ 3 around ARRIVAL (all realms, extending the
  existing Nova-only clearOfArrival idea to heights); (b) the Deep Stone
  dungeon footprint + 2 (the barrow zone, world.js:702-706); (c) ITEM_SPOTS
  ±1; (d) any column inside a standing tunnel/carve footprint or the transit
  pocket scroll (carves stamp after generation, but their floor anchoring
  reads heightAt — the ground under a bore mouth must not gain ±2).
- `surfaceStandY` (game3.js:5608) and `standFeetY` (game3.js:5602) formulas
  are NOT touched: under normal gravity stand = heightAt + 1.01, under
  inverted gravity CEIL_Y − 0.01. Because every stand path (arrival, rift
  landing, respawn) calls these helpers, F-GROK-10's consistency holds by
  construction; the exclusion zones keep ring ground identical, so the
  slope probe's |feetY − ringGround| < 0.05 assertion and its standable
  rise in [2.4, 4.0] are re-run as wg8's regression gate (§5).
- Purity: heightAt' remains a pure function of (realmId, x, z) — same state
  in, same blocks out; revisit stability is the same property genChunk
  already guarantees.

### 3.5 Terrain fingerprint (the verifier's named differences)

Per realm, sample heightAt' over the fixed grid x,z ∈ [320, 384) and record
{mode (from REALM_GEN), min, max, mean, distinct-height count, ampDelta,
cellDelta}. F-GAME-8's played check: cross ≥ 3 realms, recompute each
fingerprint from the rule, compare against the live world's sampled heights;
name the differences (mode + fingerprint deltas), not just "looks different".

---

## 4. F-GAME-9 — nature readings (wg9) — READINGS, logged for Will to strike

Per the fixture: "nothing beyond the names is invented silently." Each reading
below is the closest-to-the-name reading; every step past the name is flagged
[INFERENCE]. Will can strike any reading at design review; wg9 is not
dispatched against a struck reading.

### 4.1 Crystalline trees — READING (verbatim as logged)

> Crystalline trees are flora: trees — trunk and canopy in tree form, at tree
> scale, standing where trees stand — whose substance is crystal instead of
> wood and leaf. [INFERENCE: "crystalline" names the material, read against
> the world's existing BLOCK.CRYSTAL; the name alone does not say crystal.]
> They grow from the world's existing tree generation: in every realm whose
> canopy form is oak or willow, a deterministic, coordinate-keyed fraction of
> generated trees (1 in 6, by the tree hash) generate as crystalline trees —
> CRYSTAL trunk and a CRYSTAL canopy cluster in the same silhouette as the
> realm's ordinary trees. In canopy-none and pillar realms they do not
> appear (those realms' named character is treelessness / pillars).
> Encounter: the player walks up to them in ordinary play; they are solid
> world blocks like any tree. Interaction: none proposed — they are scenery
> with collision, exactly as ordinary trees are today. No harvesting, no
> dialogue, no new mechanic. [INFERENCE: that they are non-interactive
> scenery follows from "trees" in this game's existing idiom, where trees
> are scenery; the name does not specify interaction.]

### 4.2 Gummy bears — READING (verbatim as logged)

> Gummy bears are creatures: small bear-shaped beings, at roughly fox-cub
> scale, that live in the world and amble about. [INFERENCE: "bears" is read
> as the creature, not as a bear-shaped candy object; "gummy" is read as
> their substance — soft, translucent, candy-coloured — not as a separate
> mechanic. Either half of that reading is Will's to strike; the name
> supports both a creature and an edible.] They use the existing monster
> stream's substrate (spawn, wander, realm population cap REALM_SURFACE_CAP)
> but are NOT monsters: no fight ticks, no strikes, no HP, no drops. They
> wander slowly in meadow-mix realms (nova, elven, orchid, delta, willow,
> plain — the realms whose REALM_GEN mix is "meadow"), keep clear of the
> Arrival pad, and amble away a few blocks when the fox comes within 2
> blocks. [INFERENCE: the shyness is the minimal behaviour that makes them
> encounterable as creatures rather than furniture; the name specifies no
> behaviour.] Encounter: guaranteed presence — at least 2 gummy bears are
> maintained within the first two scrolls of each meadow realm, so a player
> who explores near Arrival meets one in ordinary play. Interaction: none
> proposed beyond encounter and their ambling away. In particular this
> design does NOT make them edible, strikable, tameable, or collectible —
> each of those would be an invention past the name.

### 4.3 Starstuff muffins — READING (verbatim as logged)

> Starstuff muffins are food: muffin-shaped baked goods made of starstuff —
> the substance of the stars, which under EE 1286 are structures in
> subspace — so a starstuff muffin is a small piece of subspace, baked.
> [INFERENCE: "muffins" is read as food, the plainest reading of the word;
> "starstuff" is read as their material, by the same move as "crystalline"
> above. That they are edible BY THE PLAYER, and that eating does anything,
> is inference past the name and is flagged as such.] Placement: muffins sit
> in the world as placed items, on the ground in the open — deterministically
> placed by the realm seed, 3 per realm in the scrolls around Arrival
> (outside the Arrival clearing, clear of items and trees), in every open
> realm, rendered as a small muffin form with a faint galaxy-tinted glow
> (the derived accent2 of the realm, §2 — starstuff wears the realm's own
> coordinate colour). Encounter: the player finds them by walking the world
> near Arrival; a muffin is visible and labelled by the status board's
> proximity line in the existing item idiom. Minimal interaction proposed
> (the only one): walking over a muffin picks it up and eats it, restoring
> 2 HP, once — it does not respawn in that realm visit's generated chunks
> (placement is a function of the generated world, consumed via the existing
> override mechanism, like other placed things). [INFERENCE: the heal
> amount and the eat-on-pickup form are proposals, not readings; if Will
> strikes the interaction, the fallback reading is muffins as placed world
> items with NO interaction, present and encounterable, which still passes
> F-GAME-9's check as written.]

Cross-cutting guarantee for F-GAME-9's "encounterable in play": none of the
three forms is left to unbounded scatter chance — crystalline trees ride the
guaranteed tree scatter of canopy realms, gummy bears have a maintained
minimum near Arrival in meadow realms, muffins have fixed per-realm counts
near Arrival. A verifier can enumerate all three from generation functions
before playing, then meet them on the played path.

---

## 5. Producer decomposition — three merge-ready deltas for builds/demo72/

Sequence: **wg7-color → wg8-terrain → wg9-nature** (each rebases on the last).

### wg7-color — coordinate-derived palettes (F-GAME-7)
- Files (in builds/demo72/): `world.js` (replace REALM_PALETTES/HOME_PALETTE
  color fields with the §2 derivation inside paletteFor's replacement; keep
  non-color constants), `game3.js` (only if a call site reads a deleted field
  directly — recon says consumers go through paletteFor, so expected: no
  functional change, at most comment updates), `test3.mjs` (re-pin the
  feedback-#27 palette block at test3.mjs:~748-776 and the portal-color pin
  at ~2625, which assert the chosen table).
- Unit tests to add (names): `wg7-derived-palette-recomputes-from-coordinate`,
  `wg7-scheme-differs-for-all-realm-pairs`, `wg7-scheme-stable-pure-on-recompute`,
  `wg7-noncolor-fields-preserved`, `wg7-viewpoint-and-sky-projection-unchanged`,
  `wg7-ni-knight-logos-one-step-difference`.
- Fixture-check method: played path via the existing CDP harness — enter two
  realms (Nova + Ashfall minimum, plus one one-step pair if reachable),
  read back `viewState()` / palette debug surfaces (game3.js:10820, 11079),
  recompute the expected scheme from the stored coordinate by §2.1 in the
  verifier (independent implementation), compare every derived field;
  leave and re-enter one realm, assert identical values.

### wg8-terrain — coordinate-keyed terrain layer + fingerprint (F-GAME-8)
- Files: `world.js` ONLY (heightAt wrapper / deltaH, genChunk dressing gates,
  fingerprint export), `test3.mjs` (new pins; existing heightAt pins at
  ~2472-2512 must be re-checked — Nova/Ashfall heights are unchanged by
  construction, terrace/ridge assertions for other realms shift by ≤ 2 and
  any pin asserting exact heights outside exclusion zones is re-derived,
  not loosened silently).
- Unit tests to add (names): `wg8-deltaH-bounded-by-2`,
  `wg8-nova-ashfall-heights-unchanged`, `wg8-arrival-dungeon-item-exclusions-zero`,
  `wg8-adjacent-step-grows-by-at-most-1`, `wg8-fingerprints-differ-across-realms`,
  `wg8-heightAt-pure-stable-on-recompute`.
- Fixture-check method: recompute §3.5 fingerprints for ≥ 3 realms from the
  rule and compare against live heightAt sampling in the played build; then
  the F-GROK-10 slope/veer probes re-run unchanged as the regression gate
  (|feetY − ringGround| < 0.05, standable rise in [2.4, 4.0] crosses).

### wg9-nature — crystalline trees, gummy bears, starstuff muffins (F-GAME-9)
- Files: `world.js` (crystalline-tree branch in genChunk's tree pass; muffin
  placement table + placement in genChunk; gummy-bear spawn/wander records in
  the Subspace monster-stream idiom), `game3.js` (gummy-bear rendering +
  amble-away step; muffin render + pickup/eat; proximity label), `test3.mjs`.
  Possible new block id: muffin rendered as a form/item, NOT a new BLOCK, if
  the item idiom carries it — producer must state which; a new BLOCK id (19)
  is the fallback and must be declared in the delta.
- Unit tests to add (names): `wg9-crystalline-trees-in-canopy-realms-only`,
  `wg9-crystalline-fraction-deterministic`, `wg9-gummy-bears-minimum-near-arrival`,
  `wg9-gummy-bears-nonhostile-no-fight-records`, `wg9-muffins-three-per-realm-deterministic`,
  `wg9-nature-regenerates-identically`.
- Fixture-check method: generation-side enumeration (genChunk scan + spawn
  records list all three forms with coordinates in ≥ the specified realms),
  then played path: walk to one enumerated instance of each form and confirm
  it is present and encounterable in the rendered world (muffin: pickup
  fires; gummy bear: it ambles; crystalline tree: solid, in view).

### Overlap risks
- All three deltas touch `world.js` and `test3.mjs` — the standing collision
  surface of this repo. Mitigation: strict sequence above; each delta is
  authored against the previous delta's landed tree, never in parallel
  against demo71; test3.mjs pins are stacked (each producer takes the
  previous producer's test file as its base, per the repo's established
  stacking discipline).
- wg7 × wg9: muffins wear the derived accent2 — wg9 must consume wg7's
  derived palette API, never the deleted chosen table. Sequencing wg7 first
  removes the risk.
- wg8 × wg9: crystalline trees and muffins read heightAt — wg9 placement
  must be computed against heightAt' (post-wg8). Sequencing wg8 before wg9
  removes the risk; wg9's enumeration check would catch a stale-height
  placement as a floating/buried muffin.
- wg7 × sky: wg7 changes palette values that skyStopsFor consumes; the
  EE 1286 projection functions are out of bounds for all three deltas.

---

## 6. What this design does NOT do

No game tree was touched, staged, stamped, or pushed; nothing on awsbox was
touched. Open items for Will at design review: (1) the Nova-grey consequence
in §2.3; (2) the three §4 readings, each strikable; (3) the hub tree-hash
discrepancy in §1 (e824c3f read back vs d924afd in the brief).
