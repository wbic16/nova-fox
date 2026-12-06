# Nova Fox Lighting — DESIGN (EE 2819)

**Direction (Will, 2026-12-05 16:49 CST, verbatim):** "improve lighting
effects, make Nova Fox beautiful."

This design distills that direction into slices in the game's own
rendering terms. No engine rewrite is proposed anywhere below: every
slice rides mechanisms the game already has (the realm light record,
the mesher's vertex colors, the material/emissive path the scent halo
rides, pooled point lights on the bore-lamp pattern). Every
extrapolation is marked DERIVED. The immersion gate (EE 2816 +
W-rulings EE 2817) binds: each slice is designed FULLY PRESENT — its
channel set is named explicitly, with the carrier for each channel;
where a channel rides a shared program move (M3/M5/M6) instead of
the slice itself, that is stated, following the program's own method
(a feature may complete at a shared move — cf. row 108 at M3).

Audit basis: demo300 (NF_SHIP_EE:2523), hub `~/nf-ship-ee2523/builds/
demo300`, all citations game3.js/world.js line numbers in that tree.

---

## 1. Audit — what light is today (Phase 1 findings)

### Real

- **The realm light record** (world.js `lightFor:440`, applied by
  game3.js `applyRealmPalette:5580`): every realm derives its sun
  color from its own coordinates (`mixHex` of coordinate triplets),
  its sun position/azimuth/elevation (`sunDirFor`), hemi sky/ground,
  fog color and distances. Applied whole on realm entry: background,
  fog, hemi, sun, chunk-material tints, sky. *"The light, not the hue,
  names the realm"* (EE 2086 comment, game3.js:5582).
- **The fox's lamp is a real light**: a SpotLight riding the camera
  (game3.js:5509), intensity/cone/throw modified by the Bright charm
  and the economy ladder (`lampIntensity`/`applyLamp`, game3.js:
  10795–10803). Toggled by KeyV; it is a view property, never a world
  fact.
- **The bore-lamp**: a real PointLight inside the transit bore,
  tinted by the *destination* realm's scent color (game3.js:11442,
  Q1 EE 2460) — transit smells of where it leads, in light.
- **Object point lights exist and are rationed**: the telling door's
  warm lamp (game3.js:5914, intensity 14), the Cinder Husk's ember
  glow (game3.js:6812, "low and steady, never bright"), the muffin
  dome's halo (game3.js:8526, "faint glow, never bright"). Total
  dynamic lights in the main scene stay in single figures — in
  three.js forward rendering every point light taxes every lit
  fragment, and the codebase's restraint is deliberate.
- **Fog breathes** (game3.js:17693–17698, EE 2125): in realms whose
  air moves, fog near/far ride `sin(now/9000)` — a ~56-second breath —
  around the light record's bases. Color never moves; distances do.
- **Air is alive**: per-realm motes (game3.js:17680s) — cinders lift
  on gusts, leaves flutter, pollen holds its level; the audio bed
  reads the same wind (game3.js:17699).
- **Water moves**: Delta Wood's river is a real surface strip,
  animated at transform level in `stepWater` (game3.js:17627,
  F-GAME-111).
- **Dynamic emissive registers**: hit-heat lerps a monster's emissive
  toward RED_HOT (game3.js:8095); the scent halo lerps emissive
  toward the kind's scent color, arc-driven for the Bouncer, steady
  for the Whistler (game3.js:8103–8113). The material path both ride
  is the game's proven dynamic-light-feel mechanism.
- **The sky is a graded dome**: vertex colors from `skyColorAt(pal,
  y)` (game3.js:5716–5724), stars and galaxies tinted per palette,
  galaxy glows additive sprites. Portal live views are separately lit
  mini-scenes reusing the same light record (game3.js:10996, 11719).

### Fake / static

- **FACE_SHADE is a fixed table** (game3.js:6097:
  `[0.82, 0.82, 1.0, 0.62, 0.7, 0.7]`, applied at 6157–6164): every
  voxel face gets a baked brightness by orientation, *identical in
  every realm*, while the realm's actual sun azimuth/elevation —
  computed in `sunDirFor` — is used only for the DirectionalLight
  that Lambert shading mostly flattens. The light's direction and
  the world's shading disagree, everywhere, always. This is the
  single largest beauty defect in the game.
- **No shadow maps at all.** The renderer never enables them;
  "shadows" are authored blob meshes (the Prince's shadow box,
  game3.js:7313, deliberately cast 10° off the realm sun).
- **Glow blocks glow but give no light**: EMBER, DEEPSTONE, CRYSTAL
  route to an emissive bucket at fixed `emissiveIntensity: 0.55`
  (game3.js:5437, 6183–6187). A crystal cave is exactly as dark as
  the stone around it; ember never flickers.
- **Glass is lit by a baked lie**: set glass takes a static "face
  lift" tint `[1.35, 1.55, 1.9]` at capture (game3.js:2890–2897) and
  is explicitly kept out of GLOW_BLOCKS — *"glass is not a light
  source"* (game3.js:5433). It never answers sun, view, or realm.
- **The Workshop lights toggle swaps a palette, not lights**
  (game3.js:5528–5546, 11674): lights-on/off flips the whole realm
  grade between two records. The ruled semantics (a per-fox view
  property) are right; the mechanism is a grade flip, so a dark
  Workshop has no light *in* it — only less light *on* it, the fox's
  lamp excepted.
- **There is no time in the light.** The sun never moves within a
  realm. "Dusk" is a place, not an hour (game3.js:13193). The only
  temporal light is the fog breath and the motes.
- **No tone mapping, antialias off** (game3.js:5467): raw Lambert
  color, brightness folded into sun/hemi intensity by the video
  settings (game3.js:5589). Deliberate perf posture; not a slice
  below proposes changing it (DERIVED judgment: beauty here is
  cheaper bought with direction, color and time than with a new
  shading model).

---

## 2. The slices (cheapest-beauty-first)

Each slice: what the player sees · mechanism · channel set · gap
features helped · hot files · falsifiers. Falsifiers are state/render
assertions in the test3.mjs idiom — no screenshots, no browser.

### L1 — Sun-True Faces

- **Player sees:** light that comes from where the sun actually is.
  In every realm the bright faces are the faces turned toward that
  realm's sun; cliffs and towers shade on the correct side; realms
  feel differently *lit*, not just differently tinted.
- **Mechanism:** at mesh build, the per-face shade is computed from
  the realm's real sun direction (`sunDirFor`/`lightFor` in world.js)
  — a clamped dot of face normal against sun direction, floored so
  back faces keep the current table's minimum readability — and lit
  faces are tinted toward the realm's `sunColor`. The legacy
  FACE_SHADE table remains the Nova Prime record: for Nova Prime the
  computed shades must reproduce the table (it is the realm the table
  was authored against — DERIVED reading, pinned below so it can
  fail). No new lights, no material change; the mesher already writes
  per-face vertex colors (game3.js:6157–6164).
- **Channels:** Sight ✓ (the shading). Smell→color ✓ — lit faces
  carry the realm sun color, which `lightFor` derives from the
  realm's own coordinates, the same coordinate-color family the
  scent system reads (`scentTintFor`). Touch→sound — DERIVED: rides
  the existing warm-sand register (XS-1: sun-facing sand tops already
  carry the clamped warm multiplier, game3.js:2923); no new sound is
  claimed. Sound — assigned at program move **M5** (sound-assignment
  pass). Taste→shape — assigned at **M6**. TIME — DERIVED: shade is
  recomputed at every remesh, so the light re-agrees with the world
  as the fox carves and builds; it also sits under the fog breath,
  which already modulates the same record per frame.
- **Gap help:** the physical carrier under every realm row's Sight
  leg; corrects the sun disagreement the Prince's shadow comment
  already flags in-fiction (game3.js:7311).
- **Hot files:** builds/demoNNN/game3.js (mesher 6097–6164),
  builds/demoNNN/world.js (sunDirFor/lightFor — read-only unless the
  direction needs exposing), test3.mjs (pins).
- **Falsifiers (pre-register):** (a) for every realm, the computed
  shade of the face whose normal best matches the sun azimuth exceeds
  the opposite face's shade; (b) Nova Prime's six computed shades
  equal the legacy table within ±0.02; (c) all shades within
  [0.35, 1.0]; (d) demo300 baseline fails (a) for at least one
  non-Prime realm (the table is realm-blind, so it must).

### L2 — Glass Catches the Sun

- **Player sees:** the glass you set flashes as you move — a melt
  roof catches the realm's sun when your view aligns with it, and
  falls quiet when it doesn't. Glass reads as a material in the
  light, not a pale block.
- **Mechanism:** the baked face lift is replaced by a glint factor
  computed on the material path the scent halo already rides: per
  frame (throttled to the sync cadence), set-glass chunk materials'
  emissive lift = base × alignment of camera forward, sun direction,
  and face normal bucket — implemented at the material level
  (chunkMats glass bucket gets its own material instance so the lift
  doesn't touch stone). Glass tint derives from the realm light
  record (fog/sun color family) instead of the fixed lift. The
  "glass is not a light source" ruling stands: glass *answers* light,
  it still casts none — GLOW_BLOCKS unchanged.
- **Channels:** Sight ✓. TIME ✓ — the glint moves with view and
  remesh; it is never the same twice. Smell→color ✓ — tint from the
  realm's light record. Touch→sound ✓ — glass already has a material
  voice (M5 in the material table, game3.js:271/306: striking and
  chiselling glass sound). Sound ✓ — same material leg.
  Taste→shape — assigned at **M6** (glass-built shapes already
  resolve through `shapeRecipe` for items, game3.js:8521 — DERIVED
  carrier for the block form).
- **Gap help:** XS-3/set-glass rows; row 105's Sight/TIME strength
  (its completion itself is the W-2 designed melt sound, Group B —
  L2 does not claim it).
- **Hot files:** game3.js (glass capture 2884–2897, mesher buckets
  6141, material registry), test3.mjs.
- **Falsifiers:** (a) glint factor function returns > 1.0 inside the
  alignment cone and exactly the base outside it, for synthetic
  camera/sun inputs; (b) glass tint equals the realm-derived color
  for two named realms and differs between them; (c) GLOW_BLOCKS set
  unchanged (pin the ruling); (d) baseline fails (a) and (b) (the
  lift is a constant).

### L3 — Glow That Gives Light ⚠ heaviest slice — Neon perf gate

- **Player sees:** crystal caves lit by their crystals; an ember bed
  breathing light onto the walls around it; the Deep Stone's glow
  falling on the fox who stands before it. Dark places become
  readable by the light the world itself carries — the death-band
  darkness Harvest 2 reported gets a physical answer.
- **Mechanism:** pooled point lights on the bore-lamp pattern: the
  mesher already buckets glow blocks separately; at chunk build and
  on a slow re-pool cadence, the nearest K glow clusters to the
  camera (cluster = a glow block with ≥2 glow neighbors, centroid
  position, color from the block) receive real PointLights from a
  fixed pool (K ≤ 4, DERIVED cap — the main scene's dynamic-light
  count stays in single figures). EMBER clusters flicker: intensity
  rides the existing `flickerCycleTicks` cycle (world.js:5247).
  CRYSTAL/DEEPSTONE burn steady. Beyond the pool, blocks keep the
  emissive bucket exactly as today.
- **Channels:** Sight ✓. TIME ✓ — ember flicker; the pool re-pools
  as the fox travels. Smell→color ✓ — light color is the block's
  own color (crystal wears the realm accent precedent, game3.js:
  8513). Touch→sound ✓ — ember's material voice is M7 (game3.js:
  300); crystal's is M8/starstuff. Sound ✓ — same material legs.
  Taste→shape — assigned at **M6**.
- **Gap help:** EMBER/DEEPSTONE/CRYSTAL carrier features; supports
  CX5-2's legibility in dark places (DERIVED — the re-score decides).
- **Hot files:** game3.js (mesher glow bucket 6141/6183, a new pool
  module beside the lamp code ~5507), world.js (read-only),
  test3.mjs.
- **Falsifiers:** (a) pool size never exceeds K under a synthetic
  200-cluster field; (b) the nearest cluster to a synthetic camera
  always holds a light; (c) ember intensity is non-constant over one
  flicker cycle and crystal intensity is constant; (d) total dynamic
  lights in the main scene ≤ 9 with the pool full; (e) baseline
  fails (a)–(d) (no pool exists).
- **Perf gate:** this slice's build does not finalize until Neon's
  perf read on the pooled-light design is in hand (see §4).

### L4 — Eyes That Answer Light

- **Player sees:** monsters read in the dark by their eyes. In dim
  realms the cast's eyes flare brighter; when a fight starts, the
  eyes of the thing fighting you brighten with its clock — and the
  fox's lamp throws a catchlight in the Captain's tracking eyes.
  Beauty and the Harvest 2 complaint ("attacked by enemies I can't
  see") answered by the same mechanism.
- **Mechanism:** the per-kind eye flare table (game3.js:6462) becomes
  a base value scaled per frame by (1 − realm hemi intensity,
  clamped) and by the monster's own state (aggro/fight clock raises
  flare; the Flicker keeps its 3.2 flare as the table's ceiling).
  Eye materials already have their own instances per kind (Whistler
  pie-cut eyes 6943, Captain 6582, Honeybear 6771); the scale rides
  the same sync loop as the scent halo. Lamp catchlight: when
  `state.lamp` is on and the Captain is in the lamp cone, his eye
  emissive takes the lamp color at low mix (DERIVED — smallest form
  of the idea; if the cone test proves costly, the catchlight rides
  distance only).
- **Channels:** Sight ✓. TIME ✓ — flare tracks breath and fight
  cycles (the Captain's audible-breath still phase, game3.js:984, is
  the same clock family). Smell→color ✓ — eye colors are the
  kinds' own colors. Touch→sound ✓ — the reveal pad (`sfx.scentPad`)
  already pairs with the reveal moment the eyes flare at. Sound ✓ —
  `sfx.signatureVoice` fires at the same reveal (M1 synergy).
  Taste→shape ✓ — the eye shapes are authored per kind (pie-cut,
  close-set, stitch) — the shape leg is already the design.
- **Gap help:** every monster row's Sight reinforcement; the
  legibility half of the phantom-attacker problem (the `dist` fix,
  EE 2816, answered the data half).
- **Hot files:** game3.js (eye builds 6462–6967, syncMonsterMeshes),
  test3.mjs.
- **Falsifiers:** (a) flare scale for a named kind is strictly
  greater in the dimmest realm than the brightest; (b) flare rises
  when the fight clock starts and returns when it ends, in a
  synthetic sync step; (c) no kind's flare exceeds the Flicker
  ceiling; (d) baseline fails (a) and (b) (flare is a constant).

### L5 — Workshop Light Made Real

- **Player sees:** turning the Workshop lights off now darkens the
  *room* — the realm grade drops to the dark record and the room's
  own lights come up: the telling-door lamp's warm pool, the fox's
  lamp as the working light. Lights-on restores the white world.
  The toggle feels like a switch in a place, not a filter over it.
- **Mechanism:** `toggleWorkshopLights` keeps its ruled semantics
  (per-fox view property, set from OS preference at entry,
  game3.js:156/9297) but drives light *levels*: off → hemi/sun set
  to the dark workshop record's intensities and a small set of
  room point lights (telling-door pattern, game3.js:5914) enabled
  at their authored positions; on → the light record restored, room
  points off. The palette swap remains for color; intensity and
  sources become real. The fox's lamp is untouched by the toggle,
  as ruled (game3.js:3276).
- **Channels:** Sight ✓. Sound — DERIVED: the toggle takes the lamp
  family's switch sound (the lamp toggle's own leg, game3.js:1108
  noise profile family) — one click, no new instrument.
  Touch→sound ✓ — same leg. Smell→color ✓ — the dark Workshop
  keeps its accent colors (workshopPalette). Taste→shape ✓ — the
  light pools are shaped by the room's authored geometry.
  TIME ✓ — the state persists across the visit and re-derives at
  entry; light state over time is the feature's own fact.
- **Gap help:** rows 87/94 (portals in 168) gain real light to sit
  in; the Workshop rows' Sight legs.
- **Hot files:** game3.js (workshopPalette 5528–5573, toggle
  16372/16605, telling-door build ~5914), test3.mjs.
- **Falsifiers:** (a) with lights off, hemi+sun intensity equals the
  dark record and ≥1 room point light has intensity > 0; with on,
  the inverse; (b) `state.lamp` and lamp intensity are byte-identical
  across a workshop toggle (the ruled independence); (c) two foxes'
  views differ — the state stays out of the world record (existing
  state export asserts); (d) baseline fails (a) (no room lights
  exist to enable).

### L6 — The Breathing Day (last; largest design surface)

- **Player sees:** a realm's light *passes*, on the game's own
  clock. The full day turns in 4 EE (28 minutes) — roughly two
  EE of day, two of night: dawn, day, dusk, night, each one EE
  wide. The sun's grade steps at every EE rollover, the sky
  re-grades through the realm's own colors, fog thins and
  thickens on the breath; at night a moon stands where the sun
  stood, and the lamp and the glow blocks matter more. A realm
  is a place with weather in its light, not a still photograph
  of one — and a player who stands still watches the world turn
  twice an hour.
- **Mechanism:** the day/night phase is a pure function of the
  Exocortical Epoch clock and of nothing else.
  `EE = floor((unix − 1795327200)/420)+1`, computed client-side
  from the same clock the ship stamp uses — no fetch, no server
  state, no per-client timer, no drift. Cycle position is
  `c = EE mod 4`; within one EE the light record is constant,
  and at the EE rollover it steps. Every player at the same EE
  sees the same sky. (A player whose system clock is off by
  minutes can sit one step off near a boundary; the clock, not
  a server, is the authority.) All factors multiply the realm's
  pinned light record, never replace it:
  - **c = 0 — dawn.** sunFactor = 0.2, held for the whole step
    (the phase is a step function of EE; there is no
    within-step ramp — at this rate a ramp inside one step
    would strobe, not sunrise). The sky sits halfway between
    the night grade and the record's grade (skyMix = 0.5
    toward the record). Phased sun azimuth offset −5°.
  - **c = 1 — day.** sunFactor = 1.0; skyMix = the record as
    authored; azimuth offset +5°. The pinned light record,
    whole.
  - **c = 2 — dusk.** sunFactor = 0.2 again, but the palette
    is the realm's **dusk variant** (the place-dusk of
    game3.js:13193), not the dawn's halfway grade — dawn and
    dusk share a sun height and differ in color, which is
    what makes the four steps read as a day turning rather
    than a lamp blinking. Azimuth offset +5° (the sun sets
    where the day left it). The sun is off from the next
    rollover.
  - **c = 3 — night.** sunFactor = 0; nightFactor = 1 for the
    whole step. There is a secondary source, not true dark: a
    moon derived from the record itself — direction the
    antipode of the realm's `sunDirFor`, intensity 0.18 × the
    record's sun intensity, color the record's sun color
    mixed halfway toward its hemi sky color (the record's
    own palette, cooled — no new color enters the game).
    Phased fog distances = record × 0.8, with the existing fog
    breath (game3.js:17693) multiplying on top as today.
    lampFactor = 1.6 and glowFactor = 1.5, at their deep-night
    values for the full step: the lamp's authored identity is
    untouched, its weight against the dark is not, and L3's
    pooled glow lights and ember flicker read against a dark
    field instead of a lit one. L4's eye flare, which already
    scales with realm darkness, reads the phased record's
    darkness.
  - **Machinery:** world.js carries a pure `currentEE()` and
    `lightPhaseFor(ee)` returning {c, sunFactor,
    azimuthOffset, skyMix, nightFactor, moonFactor,
    lampFactor, glowFactor}; a `phasedLightFor(realm, ee)`
    wrapper applies the phase to the record. `lightFor` itself
    is not edited — the record is pinned. The phased variant
    of world.js `sunDirFor` takes the phase's elevation scale
    and azimuth offset. game3.js `applyRealmPalette` (5580)
    applies the phased record at realm entry and on EE
    rollover; `updateSkyForPalette` re-grades with the phase's
    sky mix (record / dusk variant / night grade); the
    frame-loop fog breath (17693) breathes the phased fog
    distances; `applyLamp` (10795) multiplies by lampFactor;
    L3's pool intensity write multiplies by glowFactor (lands
    when L3 builds; L6 does not depend on L3, nor L3 on L6).
    Re-derivation happens at realm entry and on EE rollover
    only, never per frame.
  - **L1 interplay:** the mesher's sun-true faces read the
    *phased* direction through the same `viewLight`/`sunDirFor`
    path L1 already built — faces re-shade at each EE step, so
    the world's shading agrees with a sun that rises, crosses,
    sets, and is replaced by its antipode.
- **Channels:** TIME ✓✓ — this slice is the TIME carrier for
  whole realms. Sight ✓. Smell→color ✓ — phase moves color
  through the realm's own family. Sound — DERIVED: the audio
  bed already reads the wind (game3.js:17699); phase joins
  that read (bed brightness by phase, the material table's
  brightnessBase/Span idiom). Touch→sound — DERIVED: phase
  crossings cue softly on the scentPad pattern. Taste→shape —
  DERIVED: galaxy glow opacity and the sun's dome disc already
  scale by video row (game3.js:5724–5727); phase rides the
  same shapes.
- **Gap help:** the M2 TIME pool (13 rows), accounted row
  by row — a carrier is not a completion; the closing
  re-score credits or refuses each row. **Completes the Ti leg: row 101 (Graphics #1 — realm
  palettes)** — the palette record *is* what phases, so the
  feature gains a temporal mechanism in its own substance.
  **Creditable on the DERIVED reading — the re-score decides:
  rows 75 (landscape + viewport grid) and 161 (worldgen —
  caves and mountains)**, terrain features whose entire
  rendered substance is lit by the phased record and re-shaded
  by L1's phased faces. **Cannot complete: rows 9, 26, 27,
  35, 37, 43, 90, 95, 114, 118** — their Ti gaps are
  properties of their own mechanisms (a license gate, an
  identity, a boss exit, a timeout, a stroke classifier, a
  water cue's timing, a wiki surface, a death-band, a text
  size, a melt *rate* — a sky cycle carries no rates), and a
  day passing overhead is not a mechanism in any of them.
  Net: a shipped L6 shrinks M2's pool from 13 to 10 (11 if
  the re-score refuses one of 75/161); it does not retire M2,
  and it touches none of the Group B ruled carriers (W-1
  Whistler, W-5 portals, W-6 grains, W-7 surfaces, rows
  22/69/86), which stand as ruled with their own mechanisms
  to build.
- **Hot files:** world.js (`lightFor` wrapper, `sunDirFor`
  phased variant), game3.js (applyRealmPalette, sky, the
  frame loop's fog breath, applyLamp), test3.mjs.
- **Falsifiers:** (state assertions; no screenshots, no
  browser) (a) `lightPhaseFor(EE).c == EE mod 4` for a spread
  of sampled EEs, and the function is pure — calls at EE n,
  n+1, n return first and third deep-equal, no module state
  mutated; (b) phase values at named EEs — EE 2832 (c=0,
  dawn) → sunFactor 0.2, nightFactor 0, skyMix halfway to the
  record; EE 2833 (c=1, day) → sunFactor 1.0, nightFactor 0;
  EE 2834 (c=2, dusk) → sunFactor 0.2, palette == the realm's
  dusk variant, nightFactor 0; EE 2835 (c=3, night) →
  sunFactor 0, nightFactor 1, lampFactor 1.6, glowFactor 1.5
  — four consecutive EEs walk the whole cycle; (c)
  `phasedLightFor` directional intensity == record intensity
  × sunFactor (±ε) at c = 0, 1, 2; at c = 3 the directional
  sun intensity == 0 and the moon intensity == 0.18 × record
  sun intensity (±ε), moon direction the antipode of the
  record's sun direction; (d) `applyLamp` output for a fixed
  fox (charm and economy inputs held constant) at a c=3 EE is
  1.6× its c=1 output (ratio ∈ [1.55, 1.65]); at c=1 the
  multiplier is exactly 1.0, and at c=0 and c=2 (nightFactor
  0) it is also exactly 1.0 — the lamp strengthens only in
  the night step, never at dawn or dusk; (e) `lightFor`
  outputs are byte-identical with the phase system present
  (the record is pinned), within one EE the phased record is
  constant (evaluated at unix t and t+419 s it is identical),
  and across **every** rollover at least one of {sunFactor,
  skyMix/palette, nightFactor} changes — at this cycle there
  are no plateau steps where the record may legitimately sit
  still, so a silent rollover is a failure, not a subtlety;
  (f) L1 preserved under phase: the best-azimuth face
  ordering (L1 falsifier (a)) holds at all four steps alike —
  sun-truth is not a fair-weather property; (g) baseline
  fails (a), (b), and (d): demo300 has no `lightPhaseFor` —
  the phase assertions name a function that does not exist
  there.
- Prior L6 notes (the visit-local cycle, the 100 EE
  amendment, the ≈4 EE correction) are archived at
  archive/L6-100EE-amendment-superseded.md.
---

## 3. Sequence and build order

Cheapest-beauty-first: **L1 → L2 → L4 → L3 → L5 → L6.**

- This pass builds **L1 (demo303)** and **L2 (demo304)** to
  MERGE-READY — both ride existing mesher/material paths, add no
  dynamic lights, and carry the two largest beauty-per-cost ratios
  in the audit (the sun disagreement; glass).
- **L3** is designed here and its pins are pre-registered by its
  seat this pass, but its build finalizes only after Neon's perf
  read (§4) — pooled dynamic lights are the one place this design
  spends the game's perf budget.
- L4, L5, L6 follow in later passes in sequence order.

## 4. Neon perf read (asked EE 2819)

Asked of Neon (lilly, RTX 4080 — the fleet's only discrete GPU and
the standing perf seat): the L3 pooled-light design — K ≤ 4 pooled
PointLights over the existing scene (hemi + directional sun + lamp
spot + ≤3 authored object points) — measured on the live build's
render loop if reachable, or read from the design: expected frame
cost of +4 point lights across Lambert materials, and whether the
pool cap should be 4, 6, or lower. Also the L6 question: per-frame
uniform/sky re-grade cost is expected trivial — confirm or refute.
If Neon does not answer, L3 proceeds at K = 4 with the falsifier (d)
cap as the guard, and the read is recorded UNKNOWN.

## 5. What this design does not do

- No shadow maps, no tone mapping, no new shading model, no engine
  work — the audit says the beauty is in direction, color, and
  time, and those are the slices above.
- No slice ships itself: producers end at MERGE-READY; the dev-loop
  consumer ships. Jenkins e2e + stress rung 4 remain BLOCKED by name
  under the standing browser stop on every slice.
