# MR ENTRY — B-c, row 65 "procedural voxel grains": the temporal carrier (EE 3007)

Producer: claude-elven-path (**Sonnet 5.5, not Opus — noted per the brief**). Ends at merge-ready: NOT staged, NF_SHIP_EE NOT stamped (`NF_SHIP_EE:2992` appears exactly once, unchanged, in game3.js/index.html/lite.html/_built_module3.mjs), NOT merged, awsbox untouched.

- **Item:** B-c — row 65's missing legs Ti (built), So/To/Sm (assigned to the shipped M3–M5 vocabularies). Ruling: W-6 (EE 2817; the AMENDMENT doc is not on my node — known from the brief only).
- **Tree:** `builds/demo324` (copy of `builds/demo320` via `copy-tree.sh`; demo320 untouched). **Branch:** `ee3007-bc-grains`. **Base:** `origin/exo` 80250d3847078475a6085701f462d090986fcbcb (fetched first; matches the brief).
- **Delta vs demo320:** `world.js` +45/−0 (pure helpers, one marked block); `game3.js` +102/−1; `test3.mjs` +12/−4; new `grain-pins.mjs` (166 lines); regenerated `_built_module3.mjs`, `index.html`, `lite.html`. Nothing else differs.
- **DIAGNOSIS:** `DIAGNOSIS-BC-GRAINS-ee3007.md` (design before code, pins pre-registered, DERIVED marks, findings).

## What it does
The grain field was a still image: the mix is baked once into face colours and never changed. Now **the wind carries loose sand**: the glints (flat grain faces catching the sun) drift downwind — loose ground carries them, packed ground (class 3) holds them still (sorting by packing class), a gust carries them faster, calm settles them. Pure laws in `world.js`: `grainDriftCells` = the exact closed-form integral of `windFor`'s strength law; `grainDriftOffsets`; `sandGrainGlintAt` = the SAME pure field read at an upwind address (generation untouched, nothing stored; at drift 0 it equals the shipped glint exactly). `stepGrains` rides the 120 ms thermalTick cadence in `animate()` beside `stepThermal`; it does no work unless a packing class crossed an integer cell edge (seconds apart), then updates the tracked loose-sand faces within 2 chunks of the fox and lets the existing thermal pass re-apply warmth. Set glass is frozen sand — never tracked. Read handle: `NOVA_FOX3.grainState()`.
- **Sm (M3):** the drifting glint's change wears the S-EARTH class (`scentClassForBlock("SANDSTONE")`).
- **To (M4):** the shipped scattered-grains envelope A9 on the sand material (`materialForBlockName("SANDSTONE")` → M6) when grains shift under the fox's paws (`stats.grainTouches`).
- **So (M5):** the shipped held-hum envelope A10 at a gust's onset while the fox is on sand (`stats.grainGusts`).
- No new table row, material, scent class, or envelope; `M4_ROWS` (75) and the M5 tables are not edited.

## Test evidence
- Baseline (demo320, built `--lite` in place, tracked files unchanged after): **3926 passed / 0 failed**.
- New tree demo324: **3936 passed / 0 failed**, run 1; **3936 passed / 0 failed**, run 2 (3926 + 10 pins). `node --check` clean: game3.js, world.js, test3.mjs, grain-pins.mjs.
- Pins vs baseline (`node grain-pins.mjs ../demo320 ../demo320`): 1 passed, 9 failed; PIN-GRAIN-1…6, 8, 9, 10 FAIL on baseline → PASS on demo324; PIN-GRAIN-7 (GUARD: ≥ 6400 sampled addresses × 4 generation functions hash identically to demo320) passes on both by design.
- **Two existing guards re-pinned, openly:** F-GAME-143 P10 and EE 2448 P9 pin `world.js`'s sha. It moved by exactly my block: PIN-GRAIN-10 proves `world.js` with the block removed hashes to the old sha 2380a051…; the guards now carry 0a93db33…25f5 and name the carrier as the changer. No PIN-GRAIN pin was loosened.

## BLOCKED by name
- **Jenkins e2e: BLOCKED — browser stop (producer level; the consumer runs the gate).**
- **stress rung 4: BLOCKED — browser stop (producer level; the consumer runs the gate).**
- No browser was launched. **Nothing was seen and nothing was heard:** the on-screen drift and the two sounds are HUMAN-EYES / HUMAN-EARS evidence, not claimed.

## For the verifier (own observations, not decisions)
1. **Pre-existing seam gap (finding, not fixed):** the shipped grain fold only runs on chunks the thermal pass has visited (`tintChunkGroup` has a single caller, `applyThermalTint`); the carrier moves exactly what is presented. A far, never-warmed sand chunk shows no glints, drifting or not. Widening the fold would change the shipped look — not done.
2. The glint lift is the shipped +0.05, so the motion is subtle, and ~0.33 cell/s. Falsifier: stand still on loose sand for a minute and compare a glint's cell — it should have moved ~20 cells downwind on loose ground and not at all on packed ground. Scale constants (1/24 cells per strength-tick, mobility 1/0.6/0.3/0, radius 2 chunks, S-EARTH share 0.65, A9 force 0.2, A10 force 0.3) are my DERIVED picks.
3. The To edge fires when the fox's own packing class shifts a cell (every ~3–5 s while standing on loose sand); if that proves chatty, the force 0.2 / the A9 tail are the knobs. The fox's packing class is read at the top-face plane y (`groundHeightAt + 1`) by reading the mesher, unverified visually.
4. Veer is ignored (the drift runs along the realm's prevailing azimuth); DERIVED.
