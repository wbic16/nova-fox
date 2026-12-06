# DIAGNOSIS — BIOLUM (EE 3007) — claude-quacked-hill (Opus producer seat)

- **Console model:** Opus 5.5 (`claude-opus-5-5`), so no Sonnet note.
- **Base:** origin/exo `80250d3847078475a6085701f462d090986fcbcb`, fetched and equal to the wave-open head.
- **Branch:** `ee3007-biolum`.
- **Tree:** `builds/demo321`, a copy of demo320. demo321 was free in the clone and on every remote branch.
- **Line references:** every line below was read in demo321 before any edit. G: is game3.js and W: is world.js; these are pre-edit line numbers, which equal demo320's.

## Environment
- **Missing assets package:** a fresh clone lacks the generated `assets/2992/` package (git-ignored, GATE-RULES rule 6).
  - I regenerated it with `python3 build3.py --lite`, the L1/M6/BA-1 precedent. Result: `assets/2992/: 56 files + manifest.json`.
  - index.html, lite.html and `_built_module3.mjs` were sha256-identical before and after.
  - The stale `assets/2924/` copied over from demo320 was removed before that.
  - The hub route was not used; this seat may not SSH there.
- **GROK-1B not on this node:** `nova-fox-restructure/immersion-gate-program-ee2816/` (where the brief places GROK-1B) is **absent from this node's clone**, and I searched the filesystem to depth 5. The colour source is the vocabulary *as shipped* by M3 in world.js (W:358-430: `SCENT_COLORS`, `SCENT_CLASSES`, `SCENT_KIND_CLASS`, `SCENT_BLOCK_CLASS`), which carries the GROK-1B rulings in its own comments. Nothing there is extended.
- **No platform permission prompt** was met.
- **Baseline (before any edit):** **3926 passed, 0 failed.**

## Seams found
1. **L6 phase (W:599-720).**
   - `lightPhaseFor(ee)` gives `c = EE mod 4`.
   - The phase table `L6_PHASES` (W:620-625) gives c=3 night: `moonFactor 0.18`, `lampFactor 1.6`, `glowFactor 1.5`. c=0/1/2 carry factor 1 and moon 0.
   - `phasedLightFor` gives the moon as `rec.sunI × 0.18`. The brightest record sunI is nova's 1.6 (W:267), so the moon is 0.288.
2. **L6 applied (G:6619-6650).**
   - `phaseEE`, `l6GlowFactor` and `l6LampFactor` are set by `l6SyncPhase`.
   - `stepPhase` re-applies the palette, **re-meshes every chunk** (`l6RemeshAll`, which also drops the glow registry) and re-lamps at each EE step.
   - So a mesh-time decision follows the phase with no new trigger.
3. **The L3 pool (G:6255-6475).**
   - `POOL_K = 4` and `DYNAMIC_LIGHT_CAP = 9`.
   - `derateK(K, standingOther)` returns `min(K, 9 − standing)`.
   - `selectPool` applies R0–R4 (hysteresis 1.5, range 40).
   - `createGlowPool` creates the only pool lights, once, at init (G:6525).
   - `stepGlowPool`: re-pools every ≥500 ms on movement or registry change; counts standing non-pool lights by a scene traverse; selects `kEff` clusters; hands each to a free slot (position and colour set while the gain is about 0); fades over 250 ms. Its per-frame intensity line multiplies by `l6GlowFactor`.
   - The cluster shape is `{id, block, n, pos}`.
4. **L4 `eyeShine` hook (W:977-990).**
   - `NOCTURNAL_KINDS[kind].eyeShine = {hex: SCENT_COLORS[kind], factor: 1.5}` for flicker, withe, thicket, pillar and mesa.
   - **No reader in game3.js** (`grep eyeShine` finds only world.js). The hook was data-only, and BIOLUM is its first reader.
5. **Monster render.**
   - `buildMonsterMesh` (G:7572): every material goes through `mat()` with `userData.baseEI`.
   - The eye material is at G:7603-7611 and is flagged `isEye` only for the guardian.
   - `userData.baseColor` and `baseEmissive` are kept (G:8604-8608).
   - `syncMonsterMeshes` (G:9187) writes, per frame:
     - the opacity and CX5-3 intensity line `baseEI × ((revealed||hitLit) ? 2.4 : 1)` (G:9288)
     - the hit-heat colour loop, where heat > 0 owns the emissive
     - the Q1/M3 scent halo, which lerps the emissive toward the kind hex by `sk = scentHaloK(tier, dist)` while `heat <= 0` (G:9318-9334)
   - The glow therefore rides after the halo, under the same yield.
6. **Mesher (G:7221-7366).**
   - There are three buckets (opaque / glow / glass). The glow bucket's material is emissive white at 0.55.
   - The bucket loop `["opaque", "glow", "glass"]` is **pinned verbatim** (T:22182), so the new `living` bucket is built in its own block after the loop, and the pinned line is untouched.
   - Chunk materials register in `chunkMats` for realm palette swaps. Those swaps re-set `map`/`emissiveMap`/`color` and never touch `emissive`, so the S-GROWTH emissive survives a swap.
7. **Growth referents.**
   - S-GROWTH kinds: moss, thicket, undercut and withe (W:412-421).
   - S-GROWTH blocks: GRASS, MOSS, LEAF and WOOD (W:428).
   - MOSS (W:48, id 17) is a realm surface block (the willow realm's surface, G:5221) and also patches at lush terrain (G:6869).
8. **The lamp.** `lampIntensity()` (G:12468) is `(bright ? 3.4 : 2.4) + ladder bonuses`, applied × `l6LampFactor` (G:12356). The minimum night lamp is 3.84.
9. **Workshop.** `viewLight` (G:6596) exempts the Workshop from the phase (L6's ruled exception), so BIOLUM treats the Workshop as c=1: no glow.

## What was built (see DESIGN-BIOLUM-ee3007.md for the law)
- **Pure block** `// BIOLUM-BEGIN … // BIOLUM-END` (after `stepPhase`): `biolumStrength`, `biolumBodyRecipe`, `biolumMossRecipe` and `biolumLivingCandidates`, plus the constants.
- **Wiring:**
  - `biolumPhaseC` (with the Workshop exemption).
  - `biolumApplyBody`, called after the halo in `syncMonsterMeshes`.
  - `biolumLivingNow`, read at re-pool. It joins `S.clusters` into the same `selectPool(…, S.kEff, …)`.
  - LIVING slots take the kind hex, follow the creature's mesh, and fade when it is gone. Their intensity is set after the shipped intensity line, which stays verbatim.
  - The mesher's `living` bucket for MOSS faces.
  - `eyeMat.userData.biolumEye` and `g.userData.kind` in `buildMonsterMesh`.
- **Files:** game3.js, test3.mjs and **l6-pins.mjs** (see below). world.js is **not edited**.

## Corrections during the build (recorded exactly)
1. **PIN-L2-w1 (a standing source pin) failed on my first wiring.**
   - The pin requires the literal `b === BLOCK.GLASS ? geo.glass : geo.opaque`. My first edit had nested the moss branch inside that expression.
   - **Fix:** the shipped bucket expression stands verbatim as `bucket0`, and the moss routing is a separate line after it.
   - PIN-BIOLUM-5's seam string was updated to match (`const bucket = biolumMoss && b === BLOCK.MOSS ? geo.living : bucket0;`). It still fails on the pristine tree, which carries no BIOLUM code.
2. **The L3 runtime pins crashed** (`ReferenceError: biolumLivingNow is not defined`).
   - Those pins lift `stepGlowPool` into a bare test environment.
   - **Fix:** the call is `typeof`-guarded (`typeof biolumLivingNow === "function" ? biolumLivingNow() : []`), the same idiom the shipped line uses for `l6GlowFactor`. PIN-BIOLUM-5's string was updated to match.
3. **PIN-NOC-1 (in `l6-pins.mjs`, run by test3.mjs) failed.**
   - Its last clause asserted `!/eyeShine/.test(game3.js)`, meaning "the hook is DATA only … L4 lands the flare later".
   - This brief names L4's eyeShine hook as bioluminescence's eyes component, so BIOLUM **supersedes that clause** by direction. I did not avoid the text match by renaming.
   - The clause is re-pinned: the hook may be read **only inside the pure BIOLUM block**, and nowhere else in game3.js. The roster, day-table and eye-hex parts of PIN-NOC-1 are untouched.
   - `l6-pins.mjs` is outside the brief's expected hot files, and I name it here and in the MR. **It needs consumer acceptance as a pin supersession** (the EE 2873 / M5-118 re-pin class).

## Risks and flags for the consumer
- **No render was seen.** There is no browser at producer level, so every value is DERIVED and unseen.
  - The night look (moss floor brightness, body glow against the night grade) needs a consumer or Will playtest.
  - The tuning constants sit together at the top of the BIOLUM block.
- **Pool competition at night.** Living candidates compete with crystal and ember clusters for the same 4 (or fewer) slots, nearest first. In a crystal-dense spot a creature may get no cast light, though it still glows by emissive.
- **The pool's 500 ms re-pool cadence.** A fast creature may out-run a re-pool. Its slot light follows it every frame regardless, because only selection waits for the re-pool.
