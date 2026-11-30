# Atmosphere — lighting, water, air (EE 1649)

Will (EE ~1650, verbatim): "something to add: better lighting, water, and
light atmospheric effects - including the winds of change." This pass gives
F-GAME-63 (graphics aged for 2027) and F-GAME-65 (colors/realms not
noticeable) their content. Fixtures F-GAME-110/111/112 inscribed before the
build. Base: fresh exo `50a1987`, tree demo148 (the EE 1648 ship).

## 0. Ground (demo148, read from the code)

- Palettes are already coordinate-derived (derivedPaletteFor: k(v) rule over
  the rift coordinate's triplets) and applied whole on realm entry
  (applyRealmPalette: void, fog, hemi, sun color/intensity, atlas tint).
  What never changes: the sun's POSITION — fixed (40, 80, 25) in initThree
  for every realm. The light's angle says nothing about where you are.
- Terrain is Lambert + vertexColors; there are NO shadow maps anywhere.
- Water does not exist. Delta Wood's river is a noise-carved channel
  (baseHeightAt − round(3·deltaRiver), deltaRiver a sine band 0..1) with a
  sandstone bed and a fiction cue (F-GAME-85's wash beat reads the channel,
  not a surface). No other realm has water in the record.
- Air: fog is per-realm (palette). No motes, no airborne particles in normal
  play; the only Points systems are sky stars/galaxies and subspace stars.
- The name "winds of change" already exists in the audio bed:
  sfx.windsOfChange() (EE 1100), a gust cue on guardian engage, plus an
  ambient wind loop at gain 0.05. The world system below is what the cue
  was named for; the audio bed becomes a reader of it (§4).

## 1. Lighting (slice 1 — F-GAME-110)

Named decisions:
- L-1: The sun's direction derives from the realm's rift coordinate:
  sunDirFor(realmId) — azimuth from triplet T2, elevation from T3, pinned
  per realm. Applied in applyRealmPalette alongside color/intensity.
  Cost: one vector set per realm entry. Zero per-tick cost.
- L-2: A day grade rides the elevation: sunGradeFor scales sun intensity
  by the sun's height (low sun = longer light, slightly dimmer direct +
  warmer is already in the coordinate sun color). One multiply per entry.
- L-3: Palettes do NOT change. derivedPaletteFor stays byte-identical —
  this slice moves the light, it does not re-palette (fixture leg 3).
- L-4: No shadow maps. The renderer has none and voxel terrain at this
  scale reads by vertex color + fog; a shadow pass is a different budget
  conversation. Named as the slice's deliberate limit, not an oversight.

## 2. Water (slice 2 — F-GAME-111)

The smallest real water system, in the one place water is in the record:
- W-1: waterSurfaceY(realmId, x, z) — delta only. depth = deltaRiver;
  where depth ≥ 0.45 the surface sits at uncarvedHeight − 1 (one block
  below the banks, above the carved bed by up to 2). Everywhere else null.
  Pure, pinned against heightAt.
- W-2: One merged quad strip per chunk (cells from waterCellsForChunk),
  Lambert, color = palette accent2 leaned toward hemiSky, opacity 0.6.
  Foam: cells with depth < 0.65 render pale (vertex color toward white) —
  the shallow edge reads as foam without a texture.
- W-3: Animation is transform-level only: per-frame, live water meshes
  bob ±0.04 on a sine priced by (tick + chunk phase) and opacity breathes
  ±0.06. No remeshing, no per-cell work; the mesh count is the river's
  chunk count in view, nothing else.
- W-4: Flow direction reads from the river field itself: the bob phase
  advances along the deltaRiver gradient, so the shimmer travels
  downstream. (Phase derivation pinned; a true flow map is not needed at
  this scale.)
- W-5: F-GAME-85's wash latch is untouched — it reads the channel, and
  the channel is unchanged. The beat now fires over actual water.

## 3. Light atmosphere (slice 3a — F-GAME-112, air)

- A-1: Motes: one Points system, budget 240, in a 28×10×28 box around the
  camera, vertex-colored from the realm palette's accent lightened.
  Respawn wraps inside the box; no allocation per frame (positions ride a
  preallocated Float32Array).
- A-2: Fog stays exactly as the palette rules it. The atmosphere slice
  adds depth by motion (motes at several depths), not by re-fogging.

## 4. The Winds of Change (slice 3b — F-GAME-112, wind)

A named system, designed as one:
- WC-1: windFor(realmId, tick) — deterministic in (realm coordinate,
  tick): base azimuth from T1, turning one full circle per 65,536 ticks;
  strength = 0.45 + 0.35·sin(tick/997 + φ) + 0.20·sin(tick/613 + ψ),
  φ/ψ from the coordinate, clamped to [0.05, 1]. Same realm + same tick =
  same wind on every client — multiplayer agrees without syncing.
- WC-2: Readers, one wind: (a) motes drift on the vector (this build);
  (b) water bob phase gains a push term along the wind (this build, in
  the water mesh's phase); (c) windState() on the NOVA_FOX3 surface —
  the sand-grain pass reads grain drift from it and the audio bed can
  price its wind loop + the windsOfChange gust from strength (proposed
  to the audio line, NOT built here).
- WC-3 (DERIVATION, flagged for Will's correction): gust fronts — when
  strength crosses 0.85 upward, motes surge (velocity ×2 for ~90 ticks)
  and read as a dust drift crossing the view. The stronger reading —
  wind redistributing ridge sand over time, the world visibly changed by
  wind — is named as a further ruling, not built: it writes world state
  and belongs with the worldgen persistence question (D-WG-6).

## 5. Perf discipline

Every slice's cost is measured in the real client (frame-delta sampling
in Nova and in Delta, before/after) and reported per slice. Budgets:
lighting ~0 (per-entry constants); water ≤ the river chunks in view;
motes one draw call, 240 points. Any slice that costs more than its
budget on the measured client gets named, not shipped silently.

## 6. Slice order and state

Lighting (demo150) → water (demo151) → atmosphere/wind (demo152), three
stacked producer branches off exo, merge-ready, unit pins holding.
Fixtures F-GAME-110/111/112 close only on played verdicts on an
installed carrying build; this pass's real-client stills are the
CLAUDE-PLAYED-class evidence beneath that bar.
