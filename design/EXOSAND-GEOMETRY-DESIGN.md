# Nova Fox — ExoSand + Geometry Design — EE 1536

DESIGN ONLY. No game code was changed by this pass. Written 2026-11-29,
EE 1536 (clock formula; Will's direction was relayed as EE ~1546 — the
formula stamp governs, per the log's standing precedent).

Governing words (Will, EE ~1546, verbatim): "ExoSand, geometry — really
focus on this to differentiate us from minecraft."

This is now the game's headline differentiator. This pass scopes it:
what the player sees and does, the mechanics in the world's terms, the
geometry language that replaces the cube grid visually, the engine
seams it lands on, and the build slices — smallest first, so the
difference is visible at play distance as early as possible.

Fixtures: F-GAME-64 (the substrate direction — this design is its
design pass), F-GAME-63 (2027-current visuals), F-GAME-65 (realm
identity reads in play). New slice fixtures F-GAME-77…82 are named in
§6 and inscribed with this pass.

Amended EE 1540 (clock formula; relayed as EE ~1565–1567): §0.5
records the foundation axiom — "voxels are 9D" — with its companion
lines "delimiters of unusual size" and "users learn how to shape
subspace directly"; §2.6 adds the teaching dimension and §6 names
each slice's teaching leg.

---

## 0. Grounding — what the record actually says (verified this pass)

ExoSand (Will's words, 2026-11-28 evening, Moots/Scroll Town record):

- "Exocortical Sand Simulator — built using gaia" (wbic16/exosand).
  "exosand generates glass fruit!"
- "in the exosand simulator, the user inhabits the substrate (Nova Fox
  will use exosand)"
- "the temperature near Fox rises and melts sand when he activates his
  sand power, and he can also cool sculptures like Elsa" — melt to
  flow, cool to set: both halves of the thermal cycle in one character.
- The canonical explanation of the exosand image (relayed to Boardy at
  Will's direction): the coloured discs are landing pools — exosand
  grains melt where they land and set as glass puddles, coloured by
  the light they fell through; the fruit is the one that finished
  setting and grew out of its puddle. **Sand in the air, liquid in the
  fall, glass on the ground.**
- F-GAME-64's bar (EE 1440): "a shipping build whose world substrate
  is exosand in the terms above, verified on the played path (the fox
  in the substrate; sand near him heating/melting under his power;
  cooling setting forms)."

What the game already has (read back from the record this pass):

- **The carve.** The chisel shapes a block down a level per stroke;
  the third stroke breaks it (world.js `chiselBlock` / `chiselYield`).
  Carves and placed blocks write through ONE shared geometry record —
  the same refusal check, the same outbox, the same scroll — so a mark
  stands in the world **for every fox, for good**. The guide's mark
  lesson teaches it in the game's own words: "This place remembers
  every mark made in it." (DIGGING-PURPOSE-DESIGN §1, EE 1531.)
- **Slopes are real geometry, not decoration.** The e2e slope probe
  crosses a standable rise in [2.4, 4.0] on the carve and asserts
  |feetY − ringGround| < 0.05 (F-GROK-10 stand consistency); stand
  paths all flow through `standFeetY` / `surfaceStandY`.
- **Terrain is a pure heightfield + bounded derived layer.**
  `heightAt` is a pure function of (realmId, x, z); WORLDGEO-EE1311's
  wg8 layer adds a coordinate-derived delta with |deltaH| ≤ 2, exactly
  0 for Nova and Ashfall, and hard exclusion zones (Arrival pad,
  dungeon footprint, item spots, carve footprints).
- **Color is derived, not chosen.** wg7: the palette is a pure
  function of the realm's rift coordinate (k(v) = ((v−1) mod 15 +1)×17
  per channel; accent = K(T1) raw). Nova goes grey under the pure
  rule — Will ruled EE 1327: keep the pure derived rule.
- **Crystalline trees ship**: 1-in-6 by tree hash in canopy realms,
  CRYSTAL trunk and canopy in the realm's own tree silhouette
  (WORLDGEO-EE1311 §4.1, shipped in the demo72 lineage).
- **The dig loop is complete machinery**: dig → yield into the pack →
  place (through the shared record) → buyback at the board → the
  Workshop's tables show the pack. 15 material types with use lines
  and flux rates already exist (MATERIAL_DEFS), including sandstone
  (3 flux) and crystal (20 flux). What digging lacks is felt purpose,
  not machinery (DIGGING-PURPOSE-DESIGN, EE 1531).
- **The Workshop (168)** is the place carried material is worked; its
  tables exist; recipes do not — recipes are Will's ruling, still
  open. This design does not invent any.

Where the record is SILENT, this design flags instead of filling
(§7): glass fruit's own use in play (powerup generation attaches
to glass shaping, not the fruit — ruled EE 1539, §7.1); sculpture
naming; exosand's realm-by-realm scope staging. The sand power's
cost was flagged here and is now RULED (EE 1539, §7.2):
flux-based, charged by defeating monsters.

---

## 0.5 Foundation — voxels are 9D

Will's axiom (EE ~1565, verbatim): **"voxels are 9D"**

Recorded as an axiom — Will's statement, standing as given. The Nova
Fox world lattice is not a 3D cube grid. Each voxel lives in phext's
9-dimensional coordinate space: the same space that already
addresses realms and scrolls, three phext triplets per address. This
is the root of the Minecraft differentiation (§1): Minecraft's voxel
is a 3D cell in a 3D grid; ours is a 9D address. The sand, the melt,
the set, and the carve (§2) all happen to 9D-addressed voxels, and
the shared geometry record — "this place remembers every mark" — is
the phext record of marks at those addresses.

Companion line (Will, EE ~1567, verbatim): **"delimiters of unusual
size."** The 9D lattice is bounded by phext's delimiters. Grounding,
verified against the record this pass (incipit.phext, the format's
own text): the phrase is phext's canonical name for its nine grafted
ASCII control-code delimiters ("We call these 'Delimiters of Unusual
Size'"). Each delimiter is a single byte; what grows with the
dimension it bounds is its **reset span** — a line break resets the
column (1 component), a scroll break resets line and column (2), a
section break 3, and so on up to the library break, which resets
the entire address; libphext likewise defines expand/contract —
delimiters grown or shrunk by one dimension. Recorded honestly: if
"size" were read as the delimiter's own byte length, the record
does not support it — the bytes stay one; the span grows.

### How the axiom reads against the current engine (traced, EE 1540)

- Every realm already carries a **9-component rift coordinate** —
  three phext triplets — in the stored realm table (world.js
  `REALMS` / `realmCoord`; WORLDGEO-DESIGN-EE1311 §1.1: Nova
  [1,1,1, 1,1,1, 1,1,1], Ashfall [10,10,1, 1,1,1, 1,10,10], and so
  on for all eleven realms).
- A cell's local position inside its realm is (x, y, z):
  `heightAt` is a pure function of (realmId, x, z), and standing
  geometry resolves through the same local frame.
- Colour already derives from all nine components (wg7: the
  coordinate read as three triplets, each a crude RGB key), and the
  subspace sky already projects from the coordinate's triplet sums
  (EE 1286).

So the precise reading the record supports: **a voxel's full address
is its realm's 9D coordinate plus its local position** — the voxel
is identified within the 9D phext space by its realm's address and
positioned locally in 3D inside it. The design claims exactly that
and no more: it does **not** claim nine local spatial axes, and no
shipped system moves a voxel along a fourth local axis.

### Open derivation questions — Will's, flagged not filled

- **D-1. Appended or woven?** Is the local position appended to the
  realm's 9D address (address + position, as the engine reads
  today), or is position woven into the address itself — local
  coordinates occupying components of the nine? The record
  establishes the first reading only.
- **D-2. 9D adjacency.** Does neighbourhood in the 9D space have
  play meaning — voxels in different realms standing adjacent in 9D
  while distant in local 3D? The sky already reads subspace by
  triplet sums; no voxel-level cross-realm adjacency exists in the
  record.
- **D-3. Address-level shaping.** §2.6 teaches shaping the substrate
  at an address. Whether "shaping subspace directly" eventually
  means players work the address itself — moving a place by
  coordinate — is beyond the record and unruled.

---

## 1. The differentiation claim — in player terms

Minecraft's ground is a warehouse of cubes. You take cubes out, you
put cubes back, and the world is exactly as square as the day it was
generated. Nothing flows. Nothing remembers being warm.

Nova Fox's ground is **sand that is alive with heat**:

- **The ground answers the fox.** Where he stands, the sand warms.
  When he calls his sand power, the ground around him *melts* — it
  slumps, flows downhill, and pools, the way real sand behaves in the
  one moment Minecraft can never show: the moment it stops being a
  solid.
- **He lives in it, not on it.** The fox sinks into melt, tunnels
  through loose sand, shelters inside the ground itself. The
  substrate is a place, not a floor.
- **What he shapes, stays — as glass.** Cool the melt and it sets
  where it lies: a ramp that was a dune, a wall that was a puddle, a
  sculpture that was a moment ago a flowing sheet. Set glass stands
  in the shared world for every fox, for good — the same remembering
  the carve already has, extended from *removing* the world to
  *pouring* it.
- **The world grows from what he melts.** Where a melt pool finishes
  setting undisturbed, glass fruit grows out of it — coloured by the
  light it set under, which is the realm's own derived colour. A
  player can look at a hillside and read its history: here someone
  melted, here it set, here it fruited.
- **No two realms pour alike.** Each realm's colour derives from its
  coordinate; its sand, its melt-glow, its glass, and its fruit all
  wear that derivation. Ashfall sets dark ember glass; Halycon sets
  pale and clear. You can tell where you are by what the ground
  becomes in your hands — that is F-GAME-65 answered through
  geometry, not labels.

The first-minutes test this design holds itself to: a new player,
five minutes in, has stood in warming sand, melted a hollow, sunk
into it, and watched it set glassy under his paws. None of those
verbs exist in Minecraft. That is the differentiation, stated as
play, and slice XS-1…XS-3 (§6) are ordered to put exactly those
verbs in the player's hands first.

---

## 2. ExoSand mechanics

### 2.1 The thermal field

Every sand-bearing surface cell carries a **temperature** in play:
cold (ambient), warm, melt. Temperature is session state, never
generation state — `heightAt` and `genChunk` stay pure, exactly as
wg8's invariants require. The field lives beside the world the way
monster state does: computed per tick for cells near the fox,
forgotten with distance, never written to the shared record. Only
the *set* (§2.4) writes to the record.

- **Ambient warmth.** Sand within a short radius of the fox warms
  visibly — its tint shifts toward the realm's derived accent, a
  heat-shimmer of colour, not a UI meter. This is the substrate
  noticing him: the "user inhabits the substrate" direction at its
  smallest, always-on scale.
- **The sand power.** On activation (verb binding is a build detail;
  the power's *cost* is not in the record — §7), the temperature near
  Fox rises past melt in a radius around him. The radius is the
  power's one number that matters for feel: large enough to pool
  around him, small enough that melting stays a local act, not a
  terraforming event. (Starting reading for the build, flagged as a
  reading: melt radius ≈ the contact/fight neighbourhood the game
  already reasons in — a few blocks, not a scroll.)

### 2.2 Melt flow

Melted sand is liquid in the fall and glass on the ground — in play
terms: a melted surface cell **slumps**. Its height yields toward
its lowest neighbour, bounded per tick, so a melt patch visibly
flows downhill and pools in hollows. The flow writes through the
same bounded-delta discipline wg8 established: a melt event moves a
column by at most the stated bound, never under the exclusion zones
(Arrival pad, dungeon footprint, item spots, standing carve
footprints), and never through BEDROCK / DEEPSTONE, which refuse by
name today and keep refusing.

Flow is *play*, not simulation theatre: the player melts a dune's
shoulder and watches a pour find the hollow; melts under a rise and
watches the rise settle. The honest constraint (§5) is that flow is
a heightfield redistribution over the existing cell model — sand
does not become particles; it becomes *movement in the ground*,
which is what the player reads.

### 2.3 Inhabiting the substrate

While sand around him is melted or loose, the fox can be **in** the
ground, at three depths the design names plainly:

- **Wading** — melt at his feet slows and lowers him; he moves
  through it the way he moves through the world, sunk to the body.
- **Tunnelling** — through loose (melted-then-disturbed, or naturally
  loose) sand cells, the fox can push forward *inside* the ground:
  movement at a cost, sand closing behind him unless it sets. A
  tunnel is a carve he makes with his body, and it obeys the carve's
  law: what stays open is what the shared record holds.
- **Shelter** — a fox fully within set-surrounded sand is *in the
  world*, not on it: hidden from the surface in the plain physical
  sense (the fight layer's existing vertical/line gates already
  refuse damage across a floor's difference — F-GAME-44's gate is the
  precedent; this design adds no new invisibility verb, it puts the
  fox where the existing gates already protect him).

Inhabiting is the direction's centre — "the user inhabits the
substrate" — and it is why ExoSand is a substrate change, not a
particle effect: the ground becomes a medium the player occupies.

### 2.4 Cooling and the set — sculpture

The second half of Will's thermal cycle: **he can also cool**. On
the cooling verb, melted sand in the radius *sets where it lies*:
flow stops, the current shape becomes glass — a new standing form in
the world, written through the shared geometry record exactly as a
carve or a placed block is written today, so it **stands for every
fox, for good**.

- Set glass is a material, not a monument: it can be chiselled,
  shaped, and broken like any standing block, and breaking it yields
  glass to the pack (the dig loop's `chiselYield` judges the standing
  type — a placed/set form yields its own type, never the buried
  base; glass joins MATERIAL_DEFS with a use line and a flux rate as
  a build detail under the existing table's discipline).
- A sculpture is therefore not a special object. It is *ground that
  used to be liquid*, and every system that already speaks to ground
  — carve, place, stand, the slope probe — speaks to it unchanged.
  That is the design's core economy: one new state change (melt →
  set), zero new object kinds.
- Whether a player can *name* or inscribe text on a set form is not
  in the record — flagged, §7. The inscription the record *does*
  establish is the mark itself: the form stands in the world phext
  as today's marks do.

### 2.5 Glass fruit

From the record, exactly this: exosand generates glass fruit; a
fruit is the landing pool that **finished setting and grew out of
its puddle**, coloured by the light it fell through.

In Nova Fox terms: where a melt pool sets **undisturbed** — no
traffic, no chisel, no second melt — through its full cooling, a
glass fruit grows out of the set glass: a small glass form in the
fruit's own silhouette, wearing the realm's derived accent (the
light it set under *is* the realm's coordinate colour, by the wg7
rule). Fruit is therefore also a realm signature: you can tell
where you are by the fruit's colour, and you can tell a place was
melted-and-left by finding fruit in it.

**What the fruit is FOR is not in the record** — food, collectible,
currency, crafting input are all past Will's words. This design
specifies growth, placement, and appearance, and flags the use as
Will's ruling (§7). Slice XS-5 (§6) is written to land everything
except the use, so the ruling — whenever it lands — attaches to a
grown thing, not a vapour.

### 2.6 Teaching — users learn how to shape subspace directly

Will (EE ~1566, verbatim): **"users learn how to shape subspace
directly."**

Shaping is a core skill players LEARN — hands-on, in subspace
itself, never through menus or text dumps. The teaching follows the
game's existing just-in-time pattern: the guide chain already
teaches each capability at the moment of need (rifts when the first
rift matters, the tune when a door needs one, the strike, the mark,
gravity, the gesture — each on the step that first requires it).
ExoSand's teaching rides the same chain: a capability is taught on
the ground where it is first needed, by doing it, and the slices
stack so each lesson stands on the last. §6 names each slice's
teaching leg; in outline:

- **Warmth (XS-1)** is taught by recognition: there is no verb yet —
  at the first warm sand, the guide names what the player is seeing
  happen, in the world. The ground notices you; that is the lesson.
- **The melt (XS-2)** is taught at the moment of need *and* means:
  the first monster defeat charges flux (§7.2 as ruled), and the
  shaping teaching fires on that charge — melt real ground, here,
  now. The first use is the lesson.
- **The set (XS-3)** inherits the melt's teaching and completes it:
  cooling is taught on the player's own melt pool — cool what you
  just melted. One act, two halves.
- **Inhabiting (XS-4)** is taught by the environment: a loose rise
  on the taught path teaches tunnelling by needing through; surface
  danger teaches shelter by needing cover. No panel explains it.
- **Fruit (XS-5)** is taught by return: nothing is explained before
  the first fruit exists; when the player finds fruit growing in
  their own set pool, the guide names it then — the Homecoming
  pattern, meet first, book second.
- **Realm character (XS-6)** teaches nothing new and says so: it
  explicitly inherits every shaping lesson before it. Its lesson is
  contrast — the learned power answering differently under a new
  realm's sky, taught by the crossing itself.

---

## 3. The geometry language — what replaces the cube grid visually

The storage truth stays cells; the *visual* truth must stop reading
as cubes. The vocabulary, in the order a player's eye meets it:

1. **Slopes and carved rises** (shipped). The carve already makes
   rises the slope probe can cross; the ground already steps in
   terraces (Ni-Knight, Logos), ridges (Ashfall, Trust), and channels
   (Delta's river carve). This is the base dialect: the world leans.
2. **Flowed forms** (this design). A melt-and-set leaves forms no
   cube grid authors: slumped shoulders, pooled floors, poured ramps
   — heightfield shapes with the bounded-delta smoothness wg8
   normalised. Set glass renders with the crystalline material
   family (the CRYSTAL reading), so a poured form reads as *grown*,
   not *placed*.
3. **Crystalline growth** (shipped, extended). Crystalline trees
   already grow crystal in tree silhouettes. Under ExoSand, set
   glass near crystal growth takes the same family resemblance —
   the world's crystal is one substance whether it grew as a tree
   or set as a pour. (Extension by material family only; no new
   generation rule is proposed for trees.)
4. **Realm expression through geometry.** Each realm's REALM_GEN
   character (mode, step, strata, mix) already differs; ExoSand
   gives each realm a *thermal* character on the same derived basis:
   what its sand is (ash, pale sand, redrock grit — the mix/strata
   fields already name these), what colour its melt glows, what
   colour its glass sets, what colour its fruit wears — all from
   the coordinate derivation, never a chosen table. F-GAME-65's bar —
   tell realms apart by sight, in motion, at play distance — is met
   when the *ground under the player's own power* looks different
   per realm, because that is the surface the player stares at most.
5. **The remembered world.** Carves, placed blocks, set glass,
   scars: the world's surface is an accumulating record of every
   fox's marks. Geometry's final vocabulary word is *history* — a
   vista in Nova Fox shows what has been done there. Minecraft's
   vistas show only what was generated.

F-GAME-63 (2027-current visuals) is served by this language as a
whole — flow, glass, and derived light are the current-looking
surfaces — but this design does not claim the fixture: its bar is
Will's played verdict, and the fixture's own design pass owns the
rendering surfaces (lighting, materials, motion) beyond geometry.

---

## 4. What must not break

- **The shipped carve/shaping behaviour** — three strokes, the
  standing-type yield, the refusal names (BEDROCK, DEEPSTONE, the
  Hall's shaping refusal), the "broken through" effect and its
  F-GAME-71 session cap.
- **The shared geometry record's discipline** — one refusal check,
  one outbox, one scroll for carve, place, and now set. No second
  persistence path.
- **The e2e probes** — the slope probe (standable rise [2.4, 4.0],
  |feetY − ringGround| < 0.05) and the stand-consistency family
  re-run unchanged as every slice's regression gate.
- **Generation purity** — `heightAt` / `genChunk` stay pure functions
  of (realmId, x, z); temperature and melt are runtime state layered
  over generation, and the set writes through the override record,
  never into generation. Nova's and Ashfall's historical formulas do
  not move.
- **The accel/cell monster model** — monsters reason on cells and
  the accel integrator; melt flow changes column heights through the
  same bounded deltas their passability already tolerates
  (`_monsterPassable` reads ground-height deltas). No monster verb
  is added; shelter (§2.3) works through existing fight gates.
- **The dig loop's economy** — glass enters MATERIAL_DEFS under its
  existing discipline; no new currency, no new sink; buyback and the
  Workshop tables read it as they read every material.

---

## 5. Engine seams — where this lands

All paths in the current build tree (`builds/demoNN/`); line anchors
are from the demo99 read-backs in this pass's sources and move with
the tree — the seams are the functions, not the numbers.

- **`world.js` — generation and the standing world.**
  `heightAt` / `REALM_GEN` / `baseBlockAt` (the sand-bearing surface
  judgement: which standing cells are sand-state — sandstone and the
  mix/strata fields are the existing vocabulary); `genChunk` (no
  change to purity; sand-state is read from the standing block, not
  generated anew); `chiselBlock` / `chiselYield` (the set-glass yield
  joins here); the BLOCK table (set glass needs a standing identity —
  the table had no free ids below 19 at the EE 1311 recon; whether
  glass takes a new id or the CRYSTAL family's is a producer call,
  declared in the slice's delta).
- **`game3.js` — play, render, and the shared record.**
  The thermal field's per-tick update beside the other per-frame
  world steps; the melt/set verbs beside `tryChisel` / `tryPlace`
  (game3.js:6664ff / 6819ff), writing set forms through the same
  `geoEditRefusal` + outbox path those verbs use; the chunk mesh
  rebuild path (a melt or set changes a column — the mesh cost is
  the existing carve's cost, one chunk remesh per edit, and the
  field's *visual* warmth must ride material tint, never remeshing:
  warmth that remeshes per tick is the one unaffordable shape, and
  this design forbids it); `standFeetY` / `surfaceStandY` untouched
  (the fox's stand in melt is a height read through them, as every
  stand is).
- **`economy.js` — the pack.** Glass in MATERIAL_DEFS (name, use
  line, flux rate) beside sandstone and crystal; `addMaterial` /
  `sellMaterial` unchanged.
- **`test3.mjs` — pins.** Per slice (§6): field locality (warmth
  only near the fox), melt bounds (exclusion zones hold, bound
  holds), set persistence (a set form reads back through the shared
  record after reload), yield (set glass breaks to glass), fruit
  determinism (same melt history → same fruit, from the record's
  own inputs).
- **Mesh-cost honesty.** The substrate's runtime cost is bounded by
  construction: the thermal field touches only cells near the fox;
  flow moves bounded deltas on bounded cells; only the set remeshes,
  once, like a carve. If a slice cannot hold that bound, the slice
  is wrong, not the bound.

---

## 6. Build slices — smallest first, differentiation earliest

Each slice is independently shippable and playable-verifiable, and
carries its own fixture. Slices stack in order; each rebases on the
last, per the repo's standing discipline.

### XS-1 — Warm sand (F-GAME-77)
The thermal field exists and is *visible*: sand near the fox warms,
its tint shifting toward the realm's derived accent; footprints of
warmth fade behind him. No geometry changes, no verbs. This is the
cheapest possible proof of the field + render seam, and it is
already a sight no cube game has: the ground noticing the player.
Fixture F-GAME-77: played path — stand in sand-bearing ground; the
sand around the fox warms visibly; walk away; it cools.
Teaching (§2.6): recognition — at the first warm sand, the guide
names what the player sees, in the world; no verb is taught.

### XS-2 — The melt (F-GAME-78)
The sand power: activation raises the near field past melt; melted
cells slump and flow downhill within the bounded delta and the
exclusion zones; the fox wades — sunk, slowed — in his own melt.
Fixture F-GAME-78: played path — activate the power on a slope;
sand flows and pools downhill; the fox stands *in* the pool, below
the original surface line.
Teaching (§2.6): the shaping teaching fires on the first flux
charge (the first monster defeat) — the player melts real ground
at the moment of need; the first use is the lesson.

### XS-3 — The set (F-GAME-79)
The cooling verb: melt sets where it lies as glass, written through
the shared record; set glass stands for every fox, can be chiselled,
and breaks to glass in the pack. Shaping glass generates powerups
(Will's ruling, EE 1539 — §7.1; the powerup kinds are the open
sub-question recorded there). **This slice completes F-GAME-64's
stated bar** (fox in the substrate; sand heating/melting under his
power; cooling setting forms) and is the differentiation's public
fact: poured, permanent, shared geometry.
Fixture F-GAME-79: played path — melt a hollow, cool it, reload:
the glass form stands; break it: glass is in the pack.
Teaching (§2.6): inherits XS-2's shaping teaching and completes
it — cooling is taught on the player's own melt pool: cool what
you just melted.

### XS-4 — Inhabit (F-GAME-80)
Tunnelling through loose sand and full shelter: the fox pushes
inside the ground, sand closing behind him unless set; a sheltered
fox is reached by no surface monster (existing gates, played).
Fixture F-GAME-80: played path — tunnel from one side of a loose
rise to the other; shelter inside set-surrounded sand while a
monster works the surface: no damage, no phantom (F-GAME-44's gates
named in the check).
Teaching (§2.6): environmental — a loose rise on the taught path
teaches tunnelling by needing through; surface danger teaches
shelter by needing cover. No panel explains either.

### XS-5 — Glass fruit (F-GAME-81)
Fruit grows where a melt pool sets undisturbed through its full
cooling: deterministic from the melt's own history, coloured by the
realm's derived accent. **The fruit's use is Will's ruling (§7) and
is NOT in this slice** — growth, placement, and appearance land;
the use attaches when ruled.
Fixture F-GAME-81: played path — melt a pool, leave it, return: a
glass fruit stands in the set glass, wearing the realm's colour;
a disturbed pool (chiselled mid-cooling) grows none.
Teaching (§2.6): by return — nothing is taught before the first
fruit exists; the guide names it when the player finds it growing
in their own set pool (meet first, book second).

### XS-6 — Realm thermal character (F-GAME-82)
The F-GAME-65 pass in ExoSand terms: per-realm sand substance,
melt-glow, set-glass colour, and fruit colour verified as one
derived scheme per realm, at play distance, in motion — the ground
under the player's power reads as *that realm's* ground.
Fixture F-GAME-82: played path — melt and set in three realms;
each realm's glass is tellable from the others by sight alone, and
each recomputes from its coordinate by the wg7 rule.
Teaching (§2.6): none of its own — this slice explicitly inherits
every shaping teaching before it; its lesson is the contrast the
player meets on crossing realms with the power already learned.

---

## 7. Open — Will's rulings, flagged not filled

1. **Glass fruit's use.** The record establishes that exosand
   generates glass fruit and what a fruit *is* (a finished pool,
   grown). It does not say what fruit does in Nova Fox play — food,
   collectible, crafting input, currency, or pure sign of a place's
   history. XS-5 lands growth without a use; the use is his word.
   **Ruled in part (EE 1539).** Will (verbatim): "sand power is
   flux based, Fox charges when defeating monsters. glass shaping
   generates powerups." The powerup generation attaches to glass
   *shaping* — the set act (§2.4), carried by slice XS-3 — not to
   the fruit itself. The fruit's own use remains UNRULED: XS-5
   still lands growth, placement, and appearance only, and the use
   attaches when ruled. **Still open (sub-question):** the powerup
   *kinds* — what shaping generates — are not in the record;
   flagged, not filled.
2. **The sand power's cost and limits.** The record gives the power
   and its two verbs (heat/melt, cool/set) but no cost, cooldown, or
   resource. Whether it is free (a way of moving, like walking), or
   metered (flux, a heat budget, a daily realm law like gravity's
   one-swap), is a feel ruling the build should receive before XS-2,
   not during it.
   **RULED (EE 1539).** Will (verbatim): "sand power is flux
   based, Fox charges when defeating monsters. glass shaping
   generates powerups." The power is metered in flux — the unit
   the record already prices materials in (MATERIAL_DEFS flux
   rates, §0) — and defeating monsters charges the fox's flux.
   XS-2's ruling gate is CLEARED. Per-activation/per-cell flux
   pricing and per-defeat charge amounts are build numbers under
   this ruling, not new rulings.
3. **Scope staging.** F-GAME-64's bar reads whole-world ("Nova Fox's
   world substrate is exosand"). The slices stage the work
   sand-first (sand-bearing ground carries the full cycle earliest).
   Whether every realm's ground — grass, flagged stone, terrace —
   eventually carries a melt state, or exosand stays the sand
   realms' substance over a shared thermal law, is a scope ruling;
   the slice order serves either answer, but XS-6's fixture wording
   depends on it.
4. **Sculpture naming / inscription.** Set forms inscribe into the
   shared record as marks do. Whether a player may *name* a set form
   or leave words on it — the phext-native step past the mark — is
   not in the record.
5. **The melt bound's number.** This design inherits wg8's
   discipline (|delta| ≤ 2 per event, exclusion zones hard) as the
   starting reading. If Will wants deeper pours — a melt that can
   open a sinkhole, not settle a shoulder — that is a bound change
   with slope-probe and monster-passability consequences, ruled
   before XS-2, not discovered during it.

---

## 8. What this design does NOT do

No game tree was touched, staged, stamped, or pushed; nothing on
awsbox was touched. No recipe for the Workshop is invented; no use
for glass fruit is invented; no cost for the sand power is invented.
F-GAME-63's rendering pass and F-GAME-65's broader readability pass
remain their own items — this design serves both and closes
neither. F-GAME-64's bar is met by XS-3 as scoped; the fixture
itself closes only on Will's played verdict on a shipping build,
as its text states.
