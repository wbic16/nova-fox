# DIAGNOSIS — Row 65, Procedural voxel grains: the taste→shape (Ta) leg (EE 3272; built EE 3279)

Producer: claude-ashfall-haven, on Opus 5.5 (`claude-opus-5-5`). The console reports Opus, not Sonnet.
Branch: `ee3272-row65-ta`. Tree: `builds/demo356`, copied from demo345 (live, NF_SHIP_EE:3153) at exo `e52e4d5`.

## The row before this item

The census verdict (PACKET-4, demo333, quoted in the brief) is **NOT: missing exactly one leg, Ta.**
- Si: `tintChunkGroup` bakes `sandGrainMix` into sand and glass top faces.
- So: `playGrainVoice` sounds A10 at gust onset.
- To: `playGrainVoice` sounds A9 when the fox's packing class shifts a cell.
- Sm: `grainScentWeights` colours the drifting glint lift 65% S-EARTH.
- Ti: `grainDriftOffsets`, `sandGrainGlintAt` and `stepGrains` (120 ms) carry the field.
- **Ta ✗:** the packing class drives mobility only. No shape is rendered from it.

I re-read demo345 before building, and it confirms the verdict.
- `sandGrainPacking` (world.js) is read in exactly two places: the carrier's offset choice (`sandGrainGlintAt`, via `GRAIN_MOBILITY`) and the To edge in `stepGrains`.
- Neither draws anything.
- The only visible grain output is a uniform 0.05 colour lift on the whole face, which is a colour, not a shape.
- So the row was **not** already complete, and a real seam exists: the carrier's own step and the sand top faces it tracks.

The census RESULT.md the brief names (`nova-fox-restructure/immersion-census-ee3080/RESULT.md`) is **not committed to exo** at `e52e4d5`. A search of the tree finds no `immersion-census*`. I worked from the verdict as the brief quotes it, and did not hunt for the file (Rule 15).

## The new leg: Ta, the packing class drawn as shape

**Rule (GROK-1C):** class sets the silhouette family, state sets the deformation, fill sets the measure.

| GROK-1C term | this leg |
|---|---|
| Family | **ANGULAR** (hold, guard, measure). Each glint of the grain field is a flat square plate lying on the sand top face. |
| Measure | `1 − GRAIN_MOBILITY[pack]`: how firmly that ground holds its grains. This is the same number that drives the drift. |
| Side | `0.25 + 0.55 × measure`. Class 0 (loose) 0.25, class 1 0.47, class 2 0.635, class 3 (packed) 0.80 of the cell edge. |
| Verb FILL | The wind carries a glint onto a cell, and its plate grows to that cell's measure. |
| Verb SHRINK | The wind carries a glint off, and its plate goes back to nothing. |
| Pace | Each FILL and SHRINK takes 4 steps of the carrier's 120 ms cadence (about 0.5 s), so it is seen happening, not popped. |

- No sixth verb, no new class, no new colour, no new table row.
- The plate colour is the carrier's existing S-EARTH glint weights (`xsGrainW`): the same smell, the same kind of thing.

**What the player reads.**
- Loose sand wears small flecks that the wind keeps moving: they FILL in downwind and SHRINK out upwind.
- Packed sand wears broad plates that never move (class 3 has mobility 0, so its glint and its plate are fixed).
- The shape tells the player which ground is loose before they step on it. It is the same distinction the To voice (A9) sounds under the paws.

**It is the grains' own.**
- Plates are drawn only where `sandGrainGlintAt` glints, at the grain field's own address, sized by that cell's own `sandGrainPacking`.
- They lie only on the column's walking surface (`groundHeightAt + 1`). They never appear on set glass (frozen sand never drifts) or on a platform or roof above sand.
- It is not a HUD glyph: no DOM, and it is in the live `scene`. It is not another feature's mesh: it is its own `grain-plates` mesh, built from nothing but the grain field.

## Per-leg evidence: the named sites and the player path

| leg | site (file + symbol) | player path that invokes it |
|---|---|---|
| **Ta (new)** | `builds/demo356/game3.js` block `GRAIN-TA-GAME` (L3783–3955). Pure law: `grainPlateMeasure`, `grainPlateSide` (L3812), `sandGrainPlateAt` (L3816), `grainPlateVerb`, `grainPlateStep` (L3823). Runtime: `grainPlateCellsOf` (L3836), `createGrainPlates` (L3858), `stepGrainPlates` (L3887), `grainPlateStats` (L3950). | The frame loop calls `stepGrainPlates(now)` right after `stepGrains(now)` (L20395) on every frame, 120 ms gated. It reads the carrier's `grainDriftOffsets` at the live tick and draws plates on every sand top face within `GRAIN_CARRIER_RADIUS` (2) chunks of the fox. A player standing on or looking at sand in any realm sees them. Readable in play as the `grainPlates` hook (L21737). |
| Si, So, To, Sm, Ti | Unchanged: `tintChunkGroup`, `stepGrains`, `playGrainVoice`, `grainScentWeights`, and world.js `GRAIN-WORLD`. | As shipped. PIN-GRAIN-1..10 still green. PIN-GRAIN-TA-7 holds that the carrier block and the grain fold contain no plate code. |

**Played (MCP play server only, EE 3278–3279).**
- I booted demo356 from the tree, dismissed the guide, walked (`nf_move_to`) from Arrival (8.5, 18, 8.5) onto the Nova sand at (12.2, 17, 4.8), and looked down with `nf_look`.
- An offline scan of `isSandBearingAt` put the nearest sand columns at (11, 5) and (10, 4), height 16.
- Three screenshots about 4.4 s apart, at dusk and night: `nova-fox-restructure/row65-ta-ee3272/play-demo356-sand-night-{0,1,2}.png`.
  - Pale square plates of differing sizes lie flat on the sand.
  - In an earlier run on the same path (those shots were not kept), the large centre plate was gone 9 s later, and a smaller fleck had appeared elsewhere.
- demo345, booted on the same path, showed bare sand with no plates. That shot was viewed and not kept.
- `diag` (exceptions and console errors) was empty on every boot, so the plate material, which carries the DARK-BASE shader, compiled and ran live.
- The script is `play-p1.mjs` in the same folder.
- How the plates read to a human eye is **HUMAN-EYES**, Will's call. It is not claimed here.

## Surfaces

- **Visuals:** the plates. This is the row's own surface, so the strict reading is satisfied there.
- **Gameplay:** the plates show which ground is loose (moving) and which is packed (still). The mechanic is the shipped `GRAIN_MOBILITY` and is unchanged. This item makes it readable; it adds no new rule.
- **Audio:** no new cue. The shipped To voice (A9 on a packing-class shift under the paws) already sounds the same class the plates show.
  - GROK-1C's optional family motif ("first reveal of each family plays a two-note motif") is not built here.
  - It is a separate, family-wide feature that ANGULAR shares with ward, block and credit. A per-row build would duplicate it. Named, not built.

## Choices (DERIVED) and what was refused

- **The law lives in game3.js, not world.js.** world.js is held byte-exact by six standing guards (P10 F-GAME-143, P9 EE2448, PIN-GRAIN-10, PIN-SLEEP-7, PIN-KF-8, PIN-GUARDIAN-8). A first cut put the law in world.js's GRAIN-WORLD block, and five of those guards failed.
  - Rather than re-pin five guards that every queued branch also edits, I moved the law into game3.js's GRAIN-TA block.
  - world.js is now byte-identical to demo345's (pinned: PIN-GRAIN-TA-W). No guard is re-pinned.
- **One mesh of flat quads**, capped at 2048 (the 5×5-chunk window at the 8% glint rate needs about 500).
  - Writes and the upload happen only when a plate is changing.
  - The mesh has an identity transform, so the DARK-BASE floor's object-normal read is correct. The plates go dark with the ground, by the same law.
- **Refused:** recolouring the face (that is Sm's channel, already shipped), animating the voxel itself (GROK-1C's block rule keeps the voxel for dig, place and break), and any per-plate random. Everything is a pure function of the address and the tick.

## Pins (grainta-pins.mjs, run inside test3.mjs)

- **PIN-GRAIN-TA-1:** side is strictly increasing over classes 0..3, equals MIN + (MAX−MIN)(1−mobility), and runs from 0.25 to 0.8.
- **PIN-GRAIN-TA-2:** a plate exists exactly where the carrier glints, and its side equals the cell class's side. Checked over 576 addresses × 4 ticks × 7 realms (16,128 reads).
- **PIN-GRAIN-TA-3:** the only verbs are FILL, SHRINK and HOLD. Each FILL or SHRINK takes exactly 4 monotone steps, with no overshoot.
  - This pin caught a float-residue fifth SHRINK step in the first law, which I fixed.
- **PIN-GRAIN-TA-4 (Ti on the shape):**
  - in every realm, at least one loose cell's plate differs between tick 0 and tick 72000;
  - packed cells' plates are the same at every tick.
- **PIN-GRAIN-TA-5 (the real step draws them):** the real `stepGrainPlates`, run against a stubbed scene and chunks.
  - It adds one mesh, once.
  - Every quad is a flat square on the sand surface, with the side `sandGrainPlateAt` gives for its cell.
  - Set glass, side faces, a full platform layer above the sand, a far chunk and another realm's chunk all draw nothing.
  - After the wind carries the field, plates FILL and SHRINK, and the quads follow.
  - A call inside 120 ms does no work.
  - Mutation check: removing the surface-height test fails this pin.
- **PIN-GRAIN-TA-6:** wired after `stepGrains` in the frame loop, as a lit Lambert mesh in `scene`, with `xsGrainW` and `applyDarkBase`, and no DOM or HUD.
- **PIN-GRAIN-TA-7 (guard):** no store writes and no chunk-colour writes, and the carrier and the fold carry no plate code.
- **PIN-GRAIN-TA-B:** demo345 fails all seven by name.
- **PIN-GRAIN-TA-W:** world.js is byte-identical to demo345's.

## Permission prompts

None appeared. I answered none.
