# DIAGNOSIS — Row 161 So+To+Sm+Ta+Ti (EE 4754, producer: claude-ashfall-haven, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-6, demo333)
Row 161 — Worldgen, large-scale caves and mountains — NOT, missing So, To, Sm, Ta, Ti.
- Si ✓ mountainLiftAt (MOUNTAIN_CELL 112, MOUNTAIN_PEAK_LIFT 17) + the cave carve, rendered as terrain. Not re-claimed.
- Ta ✗ "no shape-language class exists for terrain".
- So/To/Sm ✗ no cave or mountain sound, contact or scent.
- Ti ✗ generation is static.

## Record check (EE 4754)
- `cadence/CADENCE.md:488`: "Worldgen: large-scale caves and mountains (demo287 → demo288) … SHIPPED AND DEPLOYED LIVE EE 2456". That is the ship of the generation itself (Si), **not** a landing of So/To/Sm/Ta/Ti. **No landing found for any of the five legs.**
- grep in base game3.js for `ROW161|row161|terrainVoices|r161Terrain`: 0 hits.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved. Branch `ee4754-row161-sotosmtati` cut from it.

## The sites — LOCATED (world.js read, never written)
- **Mountains:** world.js `export function mountainLiftAt(realmId, x, z)` (:2291). The lift is 0..MOUNTAIN_PEAK_LIFT (17) from `mountainField` (vnoise at MOUNTAIN_CELL 112); it is 0 in the Workshop, in flat realms (amp+amp2 ≤ 3) and in the Arrival basin (Chebyshev ≤ 72, tapered to 96).
- **Caves:** world.js `export function caveBlockAt(realmId, x, y, z, h)` (:2489). It returns BLOCK.AIR inside a gallery, using `caveIntervalsAt`'s memoised per-column intervals (galleries 5 tall, radius 2.3, floors 8–10 below the lifted surface amidships).
- **The player's position:** `state.pos` (x, z the column; `floor(pos.y − 1.01)` the ground block, +1 the feet cell, the openRift feet convention).
- **The seam:** game3.js `row161ReadTerrain()` (ROW161-RUNTIME :17730) reads `mountainLiftAt(state.realm, bx, bz)`, `caveBlockAt(state.realm, bx, feetY, bz, h) === BLOCK.AIR`, `heightAt` (h, for the rock overhead) and `baseBlockAt` (the ground block). It re-reads only when the realm, column or feet cell changes. `row161StepTerrain(now)` runs in **animate()** (:30686). Generation is untouched, and PIN-R161-5 checks that world.js carries no ROW161 code.
- **Large terrain:** a cave (the feet cell carved; this wins) or a lifted cell (lift > 0). Unlifted, uncarved ground is not this row's and gives a null frame.
- M4_ROWS[161] stays `seam: null` ("no generated-terrain identity or rockfall event at any contact seam"), byte-identical. This row seams the traversal itself with its own record ROW161_TOUCH.

## Per-leg evidence (all keyed to the fox's meeting with the large terrain)

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **Ta (NEW)** | `row161TerrainFrame(input)` (ROW161SOTOSMTATI pure block :7839). **Quantities the terrain itself carries:** on a range, **lift / MOUNTAIN_PEAK_LIFT**; in a cave, **depth / ROW161_CAVE_DEPTH** (10, the carve's own amidships depth). Both are in twelfths, at least 1. GROK-1C's own rule for terrain ("blocks carry no per-class silhouette … a block's SHAPE state is the voxel itself") gives `shapeRecipe("block")` → **ANGULAR** cube, verb **FILL**. Drawn as the 12-segment **ground mark** around the fox's feet block, lit to the measure. PIN-R161-1 exercises a real lifted column (lift 8 in Ashfall) and a real carved cave cell (depth 6) found through world.js's own routes. | Walk onto a range's flank or into a cave gallery → animate() → `row161StepTerrain`. |
| **Sm (NEW)** | `scentClassForBlock(the block the fox stands on)`: the terrain's own kind through GROK-1B's block rows (a range's stone S-STONE, its grass S-GROWTH, a cave floor its block). A state-marked class is refused. The hex comes only from SCENT_CLASSES, with no hex literal. Drawn on the ground mark's segments at `SCENT_UI_ALPHA_MAX`. | Same. |
| **Ti (NEW)** | `row161Edge` + `row161Stage` on **animate()'s frame clock**. On entering large terrain (or switching range/cave) the mark lights one segment per **ROW161_STEP_MS (150 ms)** up to the measure. On crossing a twelfth band it re-stages from where it stood (a fall drops at once). It **holds** while the fox stays on large terrain, and **fades over ROW161_FADE_MS (600 ms)** on leaving, then hides. Generation never varies; only the meeting is staged. | Same, every frame. |
| **So (NEW)** | `playRow161(kit, f)`, the landform's own voice. **On a range:** a bandpass wind through the shipped `kit.noise` at the realm WHISTLE degree = twelfths, from WHISTLE_BASE_HZ/4: 220 Hz low on the flank up to 988 Hz at the peak. **In a cave:** a triangle rock hum through `kit.tone` at the stone body (IMPACT_MATERIALS.M3 bodyHz), lowered by the depth share (118 → 71 Hz). Level and length grow with the share. It fires on **entering** large terrain and on **crossing a twelfth band**, only once the audio context exists (after unlock), at most once per ROW161_VOICE_GAP_MS (400 ms). Counted in `sfx.stats.terrainVoices161`. No footfall, strike or beat is re-labelled (pinned). | Same edges. |
| **To (NEW)** | Own record `ROW161_TOUCH` = {A8 step, force 0.2 + 0.3·share} on the ground block under the fox (`materialForBlockName`), through `sfx.impactSound`, at the same edges. Counted in `sfx.stats.r161TerrainTouches`. | Same edges. |

## Rejected alternatives
1. **Making the landform itself time-varying (breathing lift, shifting caves):** REJECTED, explicitly barred. Generation is static.
2. **A new "terrain" shape class or scent row:** REJECTED. GROK-1C's own block rule covers terrain, and GROK-1B's block rows give the ground's class.
3. **Sounding every frame or every block stepped on a range:** REJECTED as a nuisance and as a neighbour of the fox's own footsteps. Only the meeting (enter) and a band crossing sound.
4. **A cave depth scale from an unexported internal:** world.js's CAVE depth profile is internal (not exported), so ROW161_CAVE_DEPTH = 10 is named DERIVED from the carve's documented 8–10 amidships depth rather than imported.

## Named deviations and risks
- **Arrival basins never sound:** they are unlifted by design (Chebyshev ≤ 72), as are flat realms and the Workshop. The legs meet the ranges beyond, and the caves anywhere a gallery is entered.
- **Inverted gravity:** the feet-cell convention follows `floor(pos.y − 1.01)` (the openRift convention) and is not mirrored under inverted gravity.
- **Dead or in transit:** the step is skipped (no edge is recorded mid-crossing).
- **Baselines not obtained:** demo363 and demo368 are not on this node or in any git ref, and the hub is down. demo306/316/320/324/326/329/330/331/345 were restored from the local ref `ee3272-row65-ta` (untracked); demo356 was already present. So PIN-R161-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine origin/exo 448a64f `game3.js`. PIN-R161-0..6 FAIL by name and PIN-R161-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, and browser automation is barred. Evidence is the code path plus executing pins: the pure block is extracted and run against real worldgen output, and the runtime wiring is string-pinned.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369, baselines as above)
- Pristine (origin/exo 448a64f, recorded at EE 4731 on a clean restore; base unmoved): **4571 passed / 77 failed**. All 77 belong to the baseline-absent set.
- This tree, run 1: **4579 / 78**. Run 2: **4579 / 78**, identical failure set. Delta: +8 passes (PIN-R161-0..6, G) and +1 fail (PIN-R161-B, baseline absent); otherwise identical to pristine (diffed).
- `node --check` passes on game3.js, test3.mjs and row161sotosmtati-pins.mjs. NF_SHIP_EE appears once, still `NF_SHIP_EE:4517`. Loader rebuilt with `build3.py --lite`. world.js and page3.html are untouched.
