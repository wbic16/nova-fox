# Atmosphere pass — lighting, water, air (EE 1649–1652)

Will (EE ~1650, verbatim): "something to add: better lighting, water, and
light atmospheric effects - including the winds of change." Content for
F-GAME-63 (graphics 2027) and F-GAME-65 (realms not noticeable).
Design: `~/workspace/nova-fox/ATMOSPHERE-DESIGN.md`, folded into
design.6duml chapter 11 + Appendix H (docs repo commit `4060d2b`).
Fixtures F-GAME-110/111/112 inscribed BEFORE the build.
Base: fresh exo `50a1987` (demo148, the EE 1648 ship). Baseline unit
2311/0 (build: `python3 build3.py --lite`, then `node test3.mjs`).

## Ground (demo148, from the code)

- Palettes already coordinate-derived and applied whole per realm; the
  sun's POSITION was fixed at (40, 80, 25) for every realm.
- Water did not exist: Delta's river was a carved dry channel
  (baseHeightAt − round(3·deltaRiver)) with a sandstone bed; the wash
  beat (F-GAME-85) reads the channel, not a surface. No other realm has
  water in the record.
- No motes/air particles in normal play; no shadow maps anywhere.
- "Winds of change" already named an audio cue (sfx.windsOfChange(),
  EE 1100, guardian gust) — the world system is what it was named for.

## Slice 1 — Lighting (F-GAME-110) — branch `ee1649-atmo-lighting`, tree demo150, unit 2317/0

- `sunDirFor(realmId)` (world.js, pure): azimuth from the whole
  9-component coordinate mix, elevation in a 26–62° day band, position
  on the 95-radius. `sunGradeFor` scales intensity 0.88–1.12 by
  elevation. Applied in applyRealmPalette (position + graded intensity).
- Palettes byte-identical (fixture leg 3 holds by construction — no
  palette code touched). No shadow maps: named deliberate limit (L-4).

## Slice 2 — Water (F-GAME-111) — branch `ee1649-atmo-water`, tree demo151, unit 2326/0

- `waterSurfaceY` (delta only): depth ≥ 0.45 → surface at
  heightAt + round(3·depth) − 1 (one below the uncarved bank, never
  below the bed; mid-stream stands clear — pinned both).
  `waterCellsForChunk` + foam band (depth < 0.65 renders pale).
- game3: one merged quad strip per delta chunk (Lambert, vertexColors,
  opacity 0.62), registered outside chunkMats, disposed with its chunk;
  animation is transform-level only (stepWater: bob ±0.045 by chunk
  phase + shared opacity breath). F-GAME-85's latch untouched.
- One pin corrected during the build, recorded here: at the shallowest
  band (carve rounds to 1) the surface block coincides with the bed's
  top block — a foam sheen, not a sunken surface; the pin now asserts
  never-below-bed + mid-stream clear, which is the honest geometry.

## Slice 3 — Air + the Winds of Change (F-GAME-112) — branch `ee1649-atmo-wind`, tree demo152, unit 2333/0

- `windFor(realmId, tick)` (pure): base azimuth from the coordinate,
  one full turn per 65,536 ticks; strength breathes on two slow
  periods, clamped [0.05, 1]; gust flag at ≥ 0.85 exactly.
- Motes: 240 Points, one preallocated Float32Array, one draw call,
  box-wrapped around the camera, palette-colored per realm; drift =
  wind vector × per-mote factor; gusts double the drift (the flagged
  DERIVATION in F-GAME-112 — Will's correction invited; ridge-sand
  redistribution named as a further ruling, not built).
- `windState()` + `atmoState()` probes on NOVA_FOX3: one wind for the
  grain pass and the audio bed to read (audio leg proposed, not built).

All three branches pushed to origin (wbic16/nova-fox), stacked
lighting → water → wind, merge-ready. Producers did not stage.

## Played verification (real client, CDP, hub Playwright Chromium, file:// index.html)

Probe: `atmo-probe.mjs` in this directory (splash dismissed, guide
retired through its own buttons, free play at Arrival).

- demo152 atmoState: **motes 240**, **sunPos [−7.44, 41.65, −85.06]**
  (Nova's derived sun — not the old fixed (40, 80, 25)), sunI 1.408
  (palette 1.6 × grade 0.88). windState live: azimuth 73.4°,
  strength 0.92, gust true at sample time. waterMeshes 0 in Nova —
  correct (delta only).
- Free-play still `atmo-after-freeplay.png`: motes visible as drifting
  specks in the sky over Arrival; HUD/world live. `atmo-before.png` /
  `atmo-after.png` are the matched guide-page pair on demo148/demo152.
- **Delta water in-client: NOT captured this pass** — no session
  reached Delta Wood (crossings run through in-world rifts; the probe
  did not walk the chain). F-GAME-111's played leg rests on its pins
  (surface geometry vs heightAt, foam band, chunk agreement) + the
  shared buildChunkMesh path, and closes on a played Delta session —
  a gamer seat's lane or Will's verdict on an installed build. Named,
  not smoothed.

## Perf (frame deltas, 240 rAF samples, software renderer — relative only)

- Intro state: median 49.9 ms before / 50.0 ms after; p95 83.3 / 83.3.
- Free play: median 100.0 / 100.0; p95 183.3 / 183.4. A third after-run
  sampled 66.7 median — variance dominates; the claim is **no
  measurable cost** from the three slices at Arrival load, which is
  what the design budgets (per-entry constants, one 240-point draw
  call, river chunks only) predict. Hardware-rendered numbers belong
  to the consumer's Jenkins e2e on a carrying ship.

## Fixtures

F-GAME-110/111/112 stand BUILT (status updates appended in the
registry). They close on played verdicts on an installed carrying
build, per the standing rule. F-GAME-63/65 now have their content:
this design + build are the pass those two fixtures waited for;
their bars remain Will's played judgement of the shipped result.
