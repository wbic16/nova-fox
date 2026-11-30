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

**This pass inscribes no fixture and dispatches no build.**
VC-S1's threshold, its tell mapping, and its pair-read are
slice-level derivations that get written — and flagged — only
after Will corrects the D-CH list above.

## 7. Open, by name

- D-CH-1 … D-CH-10 — Will's corrections, each severable.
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
