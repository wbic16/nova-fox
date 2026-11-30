# VOXEL-CHEMISTRY-DESIGN — the internal six dimensions, and what shaping wakes

Design pass EE 1654 (computed clock). Canonical home: design.6duml
(graph chapter 1.2.15, this text as Appendix L). This .md is the
working copy generated from Appendix L; the 6DUML is canonical.

**DESIGN ONLY.** No build is dispatched from this pass, no fixture is
inscribed. The model below is a set of flagged derivations held for
Will's correction; the first slice (§6) is a proposal that waits on
that correction.

Will's doctrine (EE ~1654, verbatim, in sequence):

> "6D of the 9D voxels are internal structure that leads to chemistry"
> "blocks interact in strange and new mysterious ways when shaped"
> "based upon their internal chemistry"

**Correction (EE 1655).** Will (EE ~1659, verbatim): "chemistry
works holographically, it's based upon all of the neighboring
blocks and monsters and players. nonlocal effects within a 10
block radius" — D-CH-7 (pairwise) is **corrected and superseded
in place** by the holographic field read (D-CH-11); D-CH-12 …
D-CH-17 derive what changes downstream; VC-S1 is revisited as
VC-S1R. Full text: §8. Everything else in the EE 1654 pass
stands uncorrected so far (§8.3).

---

## 1. The standing ground, re-read

- **§0.5 of the ExoSand design** records the axiom "voxels are 9D"
  (Will, EE ~1565) and reads it, precisely, as: *a voxel's full
  address is its realm's 9D coordinate plus its local position* —
  the realm's nine components (three phext triplets, carried in
  world.js `REALMS` / `realmCoord`) identify the voxel in phext
  space; the local (x, y, z) positions it in 3D inside the realm.
  The design explicitly does **not** claim nine local spatial axes.
- **D-1 (open):** is local position *appended* to the realm's 9D
  address, or *woven* into it — local coordinates occupying
  components of the nine? The record established the appended
  reading only.
- **D-2 (open):** does neighbourhood in the 9D space have play
  meaning — voxels in different realms standing adjacent in 9D
  while distant in local 3D? No voxel-level cross-realm adjacency
  exists in the record.
- **D-3 (open):** address-level shaping — whether "shaping
  subspace directly" eventually means players work the address
  itself. Beyond the record, unruled.
- **Grains (shipped EE 1648–1653, design.6duml ch. 13):** each sand
  voxel carries a grain field derived deterministically from its
  full address — `sandGrainHash` = kernels.hash of the realm seed
  (the 9D rift coordinate's name in generation), the grain tag, and
  the local (x, y, z). `sandGrainMix` is the aggregate read
  (per-channel tint jitter ±0.06, glint lift +0.05 at hash fraction
  ≥ 0.92); `sandGrainPacking` is a class 0..3. Never stored, never
  textured; cached only inside the active set. Behaviour seams were
  designed, not built: set glass (XS-3) takes the **mean grain mix
  of its melt pool**; glass-fruit hue (XS-5) reads the same mean;
  packing has **no seam** in the direction-free melt rule (D-GR-G3).
- **The melt/glass/fruit rules as they stand:** warmth (XS-1,
  shipped) is a tint, never a remesh; the melt (XS-2, shipped) is a
  flux-costed verb (Backslash; FLUX_PER_DEFEAT 10, MELT_FLUX_COST 5)
  that slumps toward the lowest neighbour, |delta| ≤ 2, under a
  snapshot rule that makes melt order outcome-free for heights; the
  **set (XS-3) is designed, not built — no set/cool verb exists in
  the tree** — and its ruling is that *glass shaping generates
  powerups*, with the **powerup kinds still open**; glass fruit
  (XS-5) grows where a pool finishes setting undisturbed, its use
  unruled. `tryShapeStrike()` exists as a hook and yields nothing
  (the quest-giver record's G6 gap). The standing material of a
  cell is judged by `chiselYield` / MATERIAL_DEFS — a type table,
  not a per-voxel nature.

## 2. What Will's statement changes, and what it confirms

**Confirms:**

- The 9D is real and load-bearing — the §0.5 axiom stands, and the
  design's refusal of nine local spatial axes stands with it: only
  three of the nine are place.
- Shaping is where the depth lives. §2.6 already teaches shaping
  as the core learned skill; the doctrine says the shaping verbs
  are also where the world's hidden structure becomes behaviour.
- Determinism from the address. Nothing in the statement asks for
  stored per-voxel state or random rolls; the grains discipline —
  a pure function of the address, identical on every client — is
  the only machinery in the record that could carry it.

**Changes:**

- **The nine are the voxel's own, and they split 3 + 6.** Under
  the §0.5 reading, the nine components belonged to the *realm* —
  every voxel in a realm shared the same nine, and the voxel's own
  contribution was its appended (x, y, z). Under the doctrine, six
  of the voxel's nine dimensions are *per-voxel internal
  structure*: what the voxel **is**, varying from voxel to voxel
  inside one realm, inside one material. The voxel stops being a
  typed cell at an address and becomes a small structured thing
  whose nature is six-ninths of its identity.
- **D-1 is superseded as a question, if the split is confirmed.**
  "Appended or woven?" asked where the local position sits
  relative to the realm's nine. The doctrine answers a different
  question: the local position **is** three of the voxel's nine —
  the external three. What remains open is the relation between
  the voxel's nine and the realm's nine (D-CH-1 below), and
  whether the internal six are components of the voxel's phext
  address (woven — the address *is* the nature) or derived from it.
- **Interactions gain a second input.** Every shipped interaction
  reads surface facts: material type, heights, warmth, flux. The
  doctrine adds a hidden input — internal structure — so two
  voxels of the same material, at different addresses, can
  legitimately behave differently when shaped. That is the
  mechanism under "strange and new mysterious": not randomness,
  but a variable the player cannot see directly.
- **XS-3's open item gains a candidate answer.** "Powerup kinds
  still open" has waited since EE 1539. If shaped glass generates
  powerups *based upon its internal chemistry*, the kind is read
  from the chemistry of what was shaped — the table is replaced
  by a derivation (D-CH-10, flagged, not ruled).

**Where his words end:** the statement names no components, no
element names, no reaction table, no numbers, and no readout. It
does not say whether chemistry belongs to all materials or to sand
first (the design reads "blocks" generally, sand first in slices
because sand is the shaped material — flagged). It does not say
players ever *see* the internal six directly; §5 holds they must
not — a readout panel would end the mystery and break the dopamine
rule that discovery happens in the world, not in menus.

**Supersession note (EE 1701):** the sentence above is true of
the EE ~1654 doctrine statement, and it stood as this design's
holding — the internal six unnamed, naming reserved as Will's
act — until Will acted. At EE ~1702 he named them: "the 5
parts of chemistry" (Earth, Air, Wind, Water, Heart; the Five
of ch. 18, Appendix O). The unnamed holding is superseded in
place wherever it stood (§4 D-CH-4, §8.3, node 1.2.15/2.1);
the ruling and the relation it leaves open are recorded at
§10. What the naming does not touch: the doctrine itself —
six of the nine are internal structure that leads to
chemistry — and §5's law, which bars a readout of a block's
values, not the names of chemistry's parts.

## 3. Where grains sit: the surface expression (D-CH-2)

The grains model and the doctrine describe the same voxel from two
depths, and the design holds them as **one derivation, two
readers**:

- The **internal structure** is the deep read: a six-component
  vector (§4), derived from the voxel's full identity, read by
  interactions at shaping events.
- The **grain field** is its surface expression: the tint jitter,
  the glint population, and the packing class are what the
  internal structure looks like when light hits it. The shipped
  grain hash mixes only address data (realm seed + position); the
  chemistry read needs the same inputs read deeper — more hash
  bytes, a different tag — not a second stored field.

This reading keeps the shipped code honest (grains as built are a
projection, and the projection does not change) and gives the
player a *tell channel that already exists*: the glinting cells
(≈8% of sand faces) are visibly special before any chemistry is
built. If Will corrects this — grains as a separate, shallower
layer with chemistry derived independently — the design's slices
survive; only the tell mapping in §5 changes.

## 4. The model — derivations held for Will's correction

Every item below is a **derivation**: the design's best reading of
three sentences, named so Will can strike or amend each one
separately. No number in this section is Will's.

- **D-CH-1 — the split and the two nines.** A voxel's nine =
  **3 external** (its local position — where it is) + **6
  internal** (what it is). The realm's 9D rift coordinate remains
  what it already is in shipped code — realm context: the seed
  every derivation in the realm reads, the source of its colour.
  The voxel's internal six are derived *under* that seed, so
  realm character enters chemistry the way it already enters
  colour and grains. Open either/or, flagged: whether the
  internal six are literally components of the voxel's phext
  address (two of its three triplets — see D-CH-4) or a derived
  shadow of the address. The engine never stores them either way.
- **D-CH-2 — grains are the projection.** As §3: one derivation,
  two readers; render reads the projection (mix, glint, packing),
  chemistry reads the vector.
- **D-CH-3 — derivation, not storage.** The internal vector
  I(v) is a pure function of the voxel's full identity — realm
  seed, local (x, y, z), standing material, and an `interior`
  tag — through the same kernels.hash the grains and worldgen
  already trust (JS/wasm agreement is shipped fact). Six
  components, each a hash byte read as a fraction in [0, 1).
  Evaluated on demand at shaping events only; cached, if at all,
  only inside the active set, exactly as grains are. Multiplayer
  agreement is free: same address, same vector, every client.
- **D-CH-4 — two triplets of nature.** Phext addresses come in
  triplets, and the voxel's nine reads as three: **one triplet of
  place** (the external x, y, z) and **two triplets of nature**
  (the internal six). The design offers no names for the six
  components. Naming them — if they are ever named — is Will's
  act, the way the letter table and the portal codes were his;
  the design will not invent an element table under his doctrine.
  **Status: the unnamed holding SUPERSEDED by Will's ruling
  (EE ~1702, recorded EE 1701).** Will named the parts of
  chemistry: Earth, Air, Wind, Water, Heart (§10). The two
  triplets stand as structure — this derivation's claim was
  the triplet shape, not the silence — and the design still
  invents no table: the names are his, their relation to the
  six dimensions is D-CH-23, open.
- **D-CH-5 — material is the coarse read; chemistry varies
  within it.** The standing type (MATERIAL_DEFS, judged by
  `chiselYield`) stays the coarse fact: sand is sand, stone is
  stone. The internal vector varies *inside* a material — it does
  not, in this model, transmute one material into another. Two
  sand voxels are the same material with different natures. This
  keeps every shipped judgement (yields, flux rates, passability)
  untouched and puts all the strangeness in behaviour-under-
  shaping, where Will's sentence puts it: blocks interact
  strangely *when shaped*, not when merely named.
- **D-CH-6 — unshaped adjacency is inert.** Blocks standing next
  to each other do nothing, forever. Chemistry wakes only at a
  **shaping event**: a melt press, a set (when XS-3 lands), a
  shape strike, a chisel stroke — a moment where a player works a
  voxel and its neighbours are read. Three reasons, all from the
  record: the standing world must stay stable (the shared geometry
  record is a promise); per-tick field simulation is the cost
  shape the ExoSand hard rule already refuses; and a reaction
  that fires on its own cannot be *discovered by experiment* —
  discovery needs an act the player chose and can repeat.
- **D-CH-7 — pairwise at the event; no fields, no cascades.**
  At a shaping event, the worked voxel's vector is read against
  each spatial neighbour's vector — pairwise, at that moment,
  nowhere else. No diffusion, no field, no chain: a reaction
  never triggers a second reaction in the same event. Cascades
  are how "strange" decays into "unreadable"; if they ever come,
  they come as their own ruling. (D-2 note: this model reads
  *spatial* neighbours with *internal* vectors. Whether internal
  *nearness* — two voxels whose vectors are close, wherever they
  stand — has play meaning is D-2 wearing new clothes, and stays
  open exactly as D-2 does.)
  **CORRECTED (EE 1655) — superseded in place by D-CH-11
  (§8).** Will (EE ~1659, verbatim): "chemistry works
  holographically, it's based upon all of the neighboring
  blocks and monsters and players. nonlocal effects within
  a 10 block radius." The text above stands as the
  historical derivation; do not build from it.
- **D-CH-8 — thresholds make phases.** A pair's read is compared
  against a threshold: below it, nothing — the shaping proceeds
  exactly as shipped. Above it, the outcome is a **third state**
  neither input shows alone: not sand behaviour, not neighbour
  behaviour, but a product. Phase-like, not graded — chemistry
  that merely scales a number is a stat, not a mystery. Every
  threshold in any future slice is a flagged derivation at the
  time it is proposed; this pass sets none.
- **D-CH-9 — set glass inherits the mean internal vector.** The
  grains seam already designs set glass to take the mean grain
  mix of its melt pool. Under D-CH-2 that sentence deepens for
  free: the glass takes the pool's **mean internal vector** —
  the mix is its projection — so shaped glass *has* a chemistry,
  read from the sand it was. Glass-fruit hue (XS-5) reads the
  same mean. A sculpture is then not a special object in a new
  way: it is ground whose nature remembers being a pool.
- **D-CH-10 — powerup kinds read from chemistry (proposal).**
  XS-3's ruling stands: glass shaping generates powerups. The
  open kinds item closes, under this derivation, by reading the
  kind from the shaped glass's internal vector (D-CH-9) instead
  of from a table: same glass shape, different pool, different
  gift. Flagged as the derivation most likely to need Will's
  correction, because it spends his open item.

## 5. How strangeness stays legible

The acceptance shape is the dopamine design's: **feedback loops
to discover** — and a discovered loop must close, never be teased
without closing. Chemistry is discoverable exactly when it is:

- **Deterministic.** Same addresses, same act, same outcome —
  every client, every run, forever. An experiment a player runs
  twice gives the same answer; that is what makes it an
  experiment and not a dice roll. (The grains already live under
  this law; chemistry inherits it.)
- **Told before it is paid.** Every reaction needs a **tell** —
  a sign readable *before* the act commits, so the player can
  form a hypothesis: the glint population is the standing tell
  channel (cells whose projection glints are cells whose vector
  runs high in the read the glint byte carries — the precise
  mapping is a slice-level derivation, flagged there). Warmth
  tint and the audio bed are the other two tell channels the
  game already owns. A reaction with no tell is a jump scare,
  not a discovery.
- **Named after the fact, never before.** The teaching pattern
  is the game's own (§2.6, the fruit's "meet first, book
  second"): the guide names a reaction when the player first
  triggers it — Joy's cue class already does this for the melt
  ("whoa! you made sand melt!"). No panel, no recipe list, no
  wiki table inside the game. What players write down outside
  the game is theirs.
- **Repeatable at will.** The inputs are addresses and acts;
  both are always available. A player who finds a strange pair
  can show it to another fox on the spot — the greeter pattern
  (embodied, in the world) carries chemistry socially the same
  way it carries guidance.
- **Recorded where problems surface.** A chemistry event is a
  natural telemetry event (ch. 12's classes already carry
  anomaly and collect); if a reaction ever misbehaves in the
  wild, the detectors see the same event stream the players
  caused. One line only — the wiring is that chapter's, when a
  slice lands.

## 6. The smallest first slice — PROPOSAL, awaiting correction

**VC-S1 (proposed): the resonant melt.** One material, read two
ways; one interaction; one tell. It uses only shipped machinery
(the melt verb, the grain field) and no unbuilt verb.

- **The pair:** two adjacent sand voxels — the pressed cell and
  one spatial neighbour — whose internal vectors **resonate**:
  the pair-read (D-CH-7) crosses the slice's threshold. Same
  material, different natures: the strangeness is that
  identical-looking sand answers a melt differently *by
  address*.
- **The interaction:** when a melt press lands on a resonant
  pair, the neighbour melts with the pressed cell — one extra
  cell, exactly one, no cascade (D-CH-7) — under the same
  snapshot and slump rules as any melt. Nothing else in the
  melt changes: cost, flux, teaching, cue caps all as shipped.
- **The tell:** the resonant neighbour is readable before the
  press — it stands in the glint population, and (slice
  derivation, flagged) warms a breath faster when the fox stands
  on the pressed cell, riding the XS-1 warmth tint. The player
  learns: *glinting sand beside my sand goes together* — then
  hunts glint to reproduce it anywhere.
- **What it proves:** the internal vector exists per-voxel
  (D-CH-1/3), is read pairwise at a shaping event (D-CH-6/7),
  crosses a threshold into a third behaviour (D-CH-8), and is
  discoverable through an existing tell (§5) — the whole model
  in one press, falsifiable in one replay: melt beside glint,
  watch two cells go; melt beside plain sand, watch one.
- **Retroactive seam:** the grains pass recorded that packing
  had no seam in the direction-free melt rule (D-GR-G3).
  Resonance gives the internal read its first seam without
  touching the slump rule itself.
- **Held, not proposed:** VC-S2 would ride XS-3 — set glass
  carrying its pool's mean vector (D-CH-9) and powerup kinds
  read from it (D-CH-10). It waits on XS-3's verb *and* on
  Will's correction of D-CH-9/10, in that order.

**Revisited (EE 1655):** VC-S1 does not survive the
correction unchanged — its proof claimed the pairwise read.
The revised proposal is **VC-S1R**, the field-read resonant
melt (§8.2).

**This pass inscribes no fixture and dispatches no build.**
VC-S1's threshold, its tell mapping, and its pair-read are
slice-level derivations that get written — and flagged — only
after Will corrects the D-CH list above.

## 7. Open, by name

- D-CH-1 … D-CH-10 — Will's corrections, each severable.
- D-CH-11 … D-CH-17 (EE 1655) — the holographic correction's
  derivations; D-CH-7 superseded by D-CH-11 on Will's word
  (EE ~1659).
- D-1 — superseded *if* D-CH-1 is confirmed; the §0.5 text stays
  as the historical reading either way.
- D-2 — re-opened in internal dress (internal nearness as play
  meaning); unruled.
- D-3 — untouched: chemistry is shaping *by* the address's
  nature; players working the address itself remains beyond the
  record.
- The six components' names — Will's, if ever.
- Whether chemistry extends past sand to every material, and in
  what order — his sentence says blocks; the slices say sand
  first; the rest is his.

## 8. Book 4 — trace recollection of chemistry (EE 1655)

Canonical text: design.6duml Appendix L §9 (this working copy's
§8 is that section's mirror; Appendix L §8, the holographic
correction, is recorded in the 6DUML and its graph chapter —
this copy gains the book 4 section ahead of a full
regeneration).

Will (EE ~1660, verbatim): "allocate book 4 for trace
recollection of chemistry." The allocation is his; the
particulars below are derivations **D-CH-18 … D-CH-22**, held
for his correction. DESIGN ONLY — no fixture, no build.

- **D-CH-18 — the allocation and the scroll reading.** Book 4
  of the world phext is reserved for chemistry traces — the
  world's own memory of its chemistry. Addressing mirrors
  books 2/3: chapter = realm, section = the worked voxel's
  z-layer band. The scroll is *derived* from the scheme:
  book 2 gives each layer two scrolls — scroll 1, the
  plane's address, never written (D-WG-1), and scroll 2, the
  layer's inscription record (Appendix E §6). Book 4's layer
  carries one record of the same kind, so the trace record
  is **scroll 2** of its (chapter, section); segments key by
  region triplet in event order, as book 2's inscriptions
  do. Book 4 holds no geometry and no rifts — traces only.
- **D-CH-19 — the trace record; the field as a digest.** One
  trace per chemistry event, holding: (i) the event — verb,
  the worked voxel's full identity (book 2 address +
  standing material), the shaper (a player's permanent
  number and home coordinate; a monster's kind and address
  where a monster ever shapes — flagged, no such verb
  exists); (ii) the field as read, **in digest form** — the
  radius-10 field runs ≈1.6–9.3 × 10³ blocks, and a full
  dump per event would make the trace book outweigh the
  world: the digest records the composition summary and
  aggregate the event's own read computed (D-CH-17), every
  monster and player in the radius named in full, and the
  **deciding blocks** (threshold crossers, landing
  candidates, the landing) with address and vector. The
  trade-off is flagged: deciding content recovers exactly,
  undeciding bulk only in aggregate — and any field can be
  re-derived from addresses (D-CH-3) plus book 2's
  inscriptions, so nothing recollection needs is lost;
  (iii) the readings that decided it, near-misses included;
  (iv) the outcome at its addresses, nonlocal landings
  first-class, cross-referenced to the book 2 inscription
  carrying the change; (v) the stamp — event EE, build EE,
  radius metric in force (D-CH-15).
- **D-CH-20 — write path and budget.** The client writes
  over the gateway's login-token write path to the
  SQ-hosted world phext — book 2 inscriptions' sibling lane,
  one shared ~115/min budget (inscriptions win a crowd —
  flagged). Two readings of *when*, flagged for Will: (a)
  every shaping event, null traces included; (b) **chemistry
  events only** — the field read and it mattered, with
  read-and-fell-short events flushed as near-miss traces.
  The design proceeds on (b). Flush at region unload or 32
  pending segments (book 2 §6's constant, reused); scrolls
  roll to the next number when full, never delete; **a lost
  trace never blocks play** — records lead, sync follows.
- **D-CH-21 — recollection, and the boundary with
  telemetry.** Three readers: the **experiment analysis**
  (field → reading → outcome compared across traces), the
  **guide naming an interaction after the fact** from the
  player's own trace (§5's law), and the **telemetry
  cross-check** (ch. 12's detectors flag from the
  operational stream; book 4 is the second witness). The
  boundary, named: book 4 is the world's own memory —
  in-world, addressed, permanent; telemetry is operational
  detection — out-of-world, per-build, sampled, allowed to
  forget. Telemetry asks *did something go wrong*; book 4
  asks *what happened here, and what was the world made of
  when it happened*. Neither substitutes for the other.
- **D-CH-22 — feedback into chemistry: FLAGGED, NOT
  ASSUMED.** Whether a field read ever reads book 4 — ground
  answering differently because it remembers being worked —
  is not derived and not built on. The pull (D-CH-9's glass
  already carries its pool's past) and the cost (feedback
  breaks *same field, same act, same outcome* unless the
  traces are part of the agreed field — a synchrony problem
  before a chemistry one) are both recorded. The design
  proceeds as if the answer is no, until Will rules:
  chemistry reads the world as it stands; book 4 remembers
  it; the remembering does not yet reach back.
- **The experiment hook.** Will (EE ~1660): "we'll
  experiment a bit." The experiment build writes its traces
  to book 4 **from its first run**, in its sandbox world
  phext, under this addressing and record shape — so the
  playground's evidence is the same record live play will
  produce, and no experiment-only trace format exists.

## 8. Correction (EE 1655) — chemistry is holographic

Will (EE ~1659, verbatim):

> "chemistry works holographically, it's based upon all of the neighboring blocks and monsters and players. nonlocal effects within a 10 block radius"

This correction lands on the model at exactly one joint and
re-derives everything downstream of it. It is recorded here,
appended; the EE 1654 text above is not rewritten, and D-CH-7
is corrected in place in §4's list by a marker, its original
text standing.

### 8.1 D-CH-7 — CORRECTED, superseded in place

D-CH-7 as written (EE 1654): "**D-CH-7 — pairwise at the
event; no fields, no cascades.** At a shaping event, the
worked voxel's vector is read against each spatial
neighbour's vector — pairwise, at that moment, nowhere else.
No diffusion, no field, no chain: a reaction never triggers a
second reaction in the same event."

**Status: CORRECTED by Will's words (EE ~1659).** The pairwise
read is superseded. Chemistry is not a sum of pair-reads and
does not travel by adjacency. The replacement is D-CH-11
below. Two halves of the old derivation his sentence does not
reach — the read stays a single moment's read at the event
(no per-tick field simulation; D-CH-6 stands), and no
reaction triggers a second reaction inside the same event
(the no-cascade half) — are carried into D-CH-11 as standing
constraints, named as carried, not as re-derived. His
sentence rules the field's *shape*; it does not speak to
tick-simulation or chaining, and the design does not pretend
it does.

### The corrected model — derivations D-CH-11 … D-CH-17

Every item below is a derivation from the correction, flagged
for Will's next correction, severable like the first list. No
number below is Will's except the radius: **10 blocks is
his.**

- **D-CH-11 — the field read (replaces D-CH-7).** At a
  shaping event, the chemistry reads the **whole
  neighbourhood within a 10-block radius** of the worked
  voxel: every block's internal vector in that volume, plus
  every monster in it, plus every player in it. The read is
  **holographic**: the field is the input as a whole — the
  outcome is a function of the field's total composition,
  not a sum of pairwise terms, and not reducible to them.
  Effects are **nonlocal within the radius**: a shaping
  outcome may land on a block that does not touch the worked
  voxel, anywhere inside the 10. Carried from D-CH-7,
  uncorrected by the sentence: the read happens at the event
  only, and a reaction never triggers a second reaction in
  the same event.
- **D-CH-12 — what monsters contribute (open).** His sentence
  puts monsters in the field; it does not say what they
  contribute. Two readings, flagged, not chosen:
  (a) *kind and state* — the monster's kind, and live state
  the game already carries (the guardian's phase, aggro,
  health), read the way a material is read: coarse facts the
  field knows.
  (b) *their own internal vectors* — monsters as 9D beings
  in the same sense as voxels: a per-monster internal six,
  derived from the monster's identity the way I(v) is
  derived from a voxel's, so two monsters of one kind can
  differ chemically as two sand voxels do.
  The design notes that (b) is the reading consistent with
  the doctrine's grain — his sentence gives monsters the
  same standing in the field as blocks, and blocks
  contribute vectors — but consistency is the design's
  argument, not his words; the choice is his. Under either
  reading, a monster's contribution is read at the event
  from state every client already agrees on, or the field
  read cannot be deterministic (D-CH-16).
- **D-CH-13 — what players contribute (open).** Two readings:
  (a) *presence alone* — a player in the radius is a fact of
  the field, the same for every player: a fox-shaped weight.
  (b) *identity* — under the identity system every player
  carries a 9D home coordinate and a permanent number; the
  reading is that this is the player's chemical signature —
  the player enters the field the way a voxel does, by
  *what they are*, not merely *that* they are. Reading (b)
  makes a shaping outcome depend on *who stands nearby*,
  which is the stranger and more social chemistry — and the
  one that makes the greeter pattern (§5) chemical as well
  as social: who you shape beside changes what shaping does.
  Flagged, not chosen. Under (b) the signature is the public
  identity (home coordinate, number) — data every client
  already holds for every fox it can see — never account
  data.
- **D-CH-14 — falloff (open; two readings, no invention).**
  His sentence bounds the field at 10 blocks and says
  nothing about weight inside it. (a) *Uniform within 10*:
  the field is the field; a block at distance 9 counts as a
  block at distance 1, and distance 11 is silence — the
  holographic reading in its purest form, the whole as input,
  not a gradient. (b) *Graded*: contribution falls with
  distance inside the radius (the falloff curve itself a
  further derivation, unset). One recorded consequence of
  each, for his correction: under (a), moving one block can
  flip a field across a threshold wholesale — strangeness
  arrives in steps; under (b), outcomes shade continuously
  and thresholds are crossed by degrees. Not chosen.
- **D-CH-15 — radius shape (open).** "10 block radius" names
  a distance, not a metric. Three candidate metrics,
  flagged: sphere (Euclidean distance ≤ 10 — the plain
  reading of "radius"), cube (Chebyshev — the block-world
  reading: every cell whose coordinates each differ by
  ≤ 10), cell-distance (Manhattan — the pathing reading).
  The volume differs nearly sixfold between the smallest
  (Manhattan, ≈ 1.6 × 10³ cells) and the largest (cube,
  21³ = 9,261 cells); the sphere stands between
  (≈ 4.2 × 10³). The choice is a cost fact (D-CH-17) as
  much as a feel fact. Not chosen.
- **D-CH-16 — nonlocal effects, bounded for legibility.**
  His sentence licenses an effect to land anywhere in the
  radius; the dopamine acceptance shape (§5) bounds *how*,
  as derivations: (i) the landing is a deterministic
  function of the field — same field, same act, same
  landing, every client, every run; an experiment repeats
  or it is not an experiment. (ii) The landing set is small
  and named per reaction at slice time — a slice proposes
  *which* blocks an effect may land on (e.g. blocks whose
  own vector crosses the reaction's threshold), never
  "anywhere the field reaches". (iii) The tell must cover
  the landing, not just the worked voxel: a player must be
  able to read, before the act, that *those* blocks are
  implicated — the glint channel already marks special
  cells at any distance the eye can see, which is what
  makes a nonlocal tell possible at all. (iv) No cascade
  (carried): a landed effect is a shaping *outcome*, not a
  new shaping *event*; it wakes no second read. What
  nonlocality may never do, under any reading: act outside
  the 10, act on unshaped standing ground between events,
  or depend on anything not in the agreed field.
- **D-CH-17 — cost shape.** The field read is the expensive
  sentence in the doctrine, and the micro-opt discipline
  (design.6duml ch. 13) prices it: the volume is
  ≈ 1.6–9.3 × 10³ cells depending on D-CH-15, each cell's
  vector a hash evaluation — the grains bench measured
  aggregate derivation at ≈ 0.9 µs per face, so a full
  field read lands in single-digit milliseconds at event
  time. A shaping event is a player-paced act, not a
  per-tick cost, and the budget holds. Rules carried from
  the grains and melt discipline: evaluated **at the event
  only**, never per tick; the field summary is computed
  once per event and shared by every outcome of that event;
  block vectors are pure functions (D-CH-3), so no storage
  grows; monsters and players are the few live entries,
  read from agreed state. One honest consequence: a shaping
  event's cost now depends on where it happens — the read
  is over the world as generated, and ground not yet
  generated contributes nothing. Whether the field should
  force-generate its volume is a worldgen question, flagged
  here, not assumed.

### 8.2 VC-S1 revisited under the corrected model

**VC-S1 as proposed does not survive unchanged.** Its bar was
"proves the pairwise event read" — and there is no pairwise
read anymore. A slice whose proof demonstrates pairs would
prove a model Will has corrected away. What survives is its
material, its verb, and its tell; what changes is the claim:

**VC-S1R (revised proposal): the resonant melt, field-read.**
One melt press; the field within 10 is read whole (D-CH-11);
when the field's composition crosses the slice's threshold,
the melt takes **one additional cell inside the radius** —
not necessarily adjacent: the nonlocal landing (D-CH-16),
chosen by the slice's named rule (proposal: the in-radius
sand cell whose own vector stands highest in the read the
glint byte carries — the same tell channel, so the landing
is readable before the press). Exactly one extra cell, no
cascade, slump/cost/teaching as shipped.

- **Why this is the smallest honest slice now:** it is the
  least behaviour that cannot be explained by the old model.
  An adjacent extra melt could still be a pair effect
  wearing field clothes; a melt landing three cells away,
  across untouched sand, with the field's composition as
  its only cause, is the holographic claim in one replay —
  falsifiable the same way: same field, press, two cells
  go; change the field (a fox steps out of the radius, a
  monster wanders off), press the twin spot, one cell goes.
- **What it proves:** the field read exists (D-CH-11), the
  landing is nonlocal and bounded (D-CH-16), the threshold
  still makes a phase (D-CH-8), and the tell covers distance
  (§5). It deliberately does **not** prove D-CH-12/13: the
  slice's threshold is set on block composition alone, so
  the slice stands whichever way monsters and players are
  ruled — their contribution is the *next* slice's
  question, and VC-S1R's replay protocol includes the
  field-change test above precisely so a later slice can
  turn those terms on and watch the same press change its
  answer.
- VC-S2 is unchanged in its holding pattern: behind XS-3's
  verb and Will's correction of D-CH-9/10, in that order.

### 8.3 What stands uncorrected

The correction touches D-CH-7 and its downstream only. These
stand as written at EE 1654, uncorrected so far, and this
appendix does not amend them: **D-CH-1** (the 3 + 6 split
and the two nines), **D-CH-2** (grains as the projection —
one derivation, two readers), **D-CH-3** (derivation, not
storage), **D-CH-4** (two triplets of nature, unnamed),
**D-CH-5** (material the coarse read; chemistry varies
within it), **D-CH-6** (unshaped adjacency inert; chemistry
wakes only at a shaping event), **D-CH-8** (thresholds make
phases), **D-CH-9** (set glass inherits the mean internal
vector), **D-CH-10** (powerup kinds read from chemistry),
and §5's legibility law entire. §7's open list gains
D-CH-11 … D-CH-17. The D-2 note that rode inside the old
D-CH-7 is retired with it: the holographic field is a
spatial field read internally, and internal *nearness*
without spatial nearness remains exactly as open, and
exactly as unruled, as D-2 always was.

**Postscript (EE 1701):** one word in this section's list is
superseded since it was written — D-CH-4's "(two triplets
of nature, unnamed)". At EE ~1702 Will named the parts of
chemistry (Earth, Air, Wind, Water, Heart; §10), and the
unnamed holding is retired in place at D-CH-4 itself. The
triplet structure stands uncorrected; the rest of this
section stands as written.

## 10. The parts of chemistry are named (EE 1701)

Will (EE ~1701, verbatim, the complete message): "Earth,
Air, Wind, Water, Heart" — recorded as ch. 18 and Appendix
O, where derivation D-EL-4 held the naming question open:
are the Five that naming, or a separate order?

Will (EE ~1702, verbatim, the complete message): "the 5
parts of chemistry."

**The ruling:** the Five are the parts of chemistry —
Earth, Air, Wind, Water, Heart. The naming this appendix
reserved as Will's act (§2, D-CH-4) has happened, from him.
The unnamed holding is superseded in place wherever it
stood: §2's closing account, D-CH-4, §8.3's list, and node
1.2.15/2.1 — each marked, none rewritten. Appendix O's
D-EL-4 is CORRECTED in place (§3 of that appendix), and
its §4 tension updated to the post-correction state.

**What the ruling does not alter:** the voxel doctrine
itself. Will's earlier statement stands exactly as given
(EE ~1654): 6D of the 9D voxels are internal structure
that leads to chemistry. The split (D-CH-1), the triplets
(D-CH-4 as structure), the field read (D-CH-11), and every
other derivation in this appendix stand as they stood;
this section adds names, and one open derivation.

- **D-CH-23 — five parts, six dimensions: the relation
  (OPEN, flagged, not chosen).** Both counts are Will's:
  six internal dimensions (EE ~1654) and five parts of
  chemistry (EE ~1702). His sentences do not state how
  they stand to each other, and this design does not
  choose. The candidate shapes, listed neutrally:
  (a) *structure and read* — the six dimensions are the
  structure; the five parts are what the structure reads
  as: a block's chemistry is its six, spoken in the five's
  terms, the way grains are the same vector in the
  render's light (D-CH-2). (b) *distribution* — the parts
  are distributed across the dimensions: a part may span
  or weight several dimensions, one dimension may stand
  outside the parts, or one part may hold two dimensions
  (the arithmetic readings of Appendix O §4 live here).
  No 1:1 seating is implied by the counts. (c) *two views
  of one thing* — parts and dimensions are two true views
  of a single underlying nature, neither reducible to the
  other, the way the realm's nine and the voxel's nine
  are both real (D-CH-1's standing question). The
  mismatch is data, not an error: it is the shape of what
  Will has said so far, and it stays open at exactly this
  size until he speaks to it. §7's open list gains D-CH-23.

  **Status: ANSWERED by Will's words (EE ~1709, recorded
  EE 1708).** Will, in full: "six dimensions, the sixth
  part is synthesis, the holographic union of the other 5,
  separate from each individually, together balanced."
  Chemistry has SIX parts. The roster is complete: the
  five named above — Earth, Air, Wind, Water, Heart — and
  the sixth part, **Synthesis**: the holographic union of
  the other 5, separate from each individually, the five
  together balanced in it. The count mismatch this
  derivation carried is closed by completion, not by
  mapping: six parts now stand against six internal
  dimensions because there are six parts, not because any
  part was seated on any dimension. The candidate shapes
  above (structure and read, distribution, two views)
  are retired as answers to the count question; what they
  were reaching for — how parts and dimensions stand to
  each other — reopens at exactly its own size as D-CH-24
  and D-CH-25 below.

- **D-CH-24 — six parts, six dimensions: the seating
  (OPEN, flagged, not chosen).** Will's sentence (EE
  ~1709) counts the parts and the dimensions together —
  six and six — but does not seat them: it does not say
  which dimension, if any, belongs to which part. The
  seating this design does not choose: (a) *1:1* — a
  dimension per part, the sixth dimension carrying
  Synthesis, the two phext triplets of D-CH-4 reading as
  the parts' own seats. (b) *unseated* — parts and
  dimensions are parallel counts of one nature, related
  as wholes, with no per-dimension assignment at all:
  Synthesis seated nowhere because it is the union of the
  rest, not a sixth coordinate. (c) *partial* — some parts
  seated, some spanning, as the arithmetic readings of
  Appendix O §4 once sketched for five. The counts match;
  the seating is data Will has not yet given, and it
  stays open at exactly this size until he speaks to it.

- **D-CH-25 — Synthesis and the field (OPEN, flagged
  resonance, not a mechanism).** D-CH-11 already reads a
  shaping event's outcome as the whole field's total
  composition within 10 blocks — a holographic read, the
  field taken as one thing, not a sum of pair-reads.
  Will's word for the sixth part is *the holographic union
  of the other 5*. The resonance is flagged, not built:
  is Synthesis the part a shaping event actually reads
  and writes — the field's union, the five composing it,
  outcomes landing where the union says — with the five
  parts read individually only where the design already
  reads them (grains, tells, the Atlas)? Or is Synthesis
  a part like the others, present in a block's own
  vector, and the field's union a separate fact that
  merely rhymes with it? No mechanism is derived here;
  VC-S1R and every other derivation in this appendix
  stand exactly as written, unbuilt on this question.

§7's open list gains D-CH-24, D-CH-25.
