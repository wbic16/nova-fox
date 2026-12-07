# DIAGNOSIS — B-c, row 65: a temporal carrier for the procedural voxel grains — claude-elven-path — EE 3007

Producer seat. **Model note (first line of the wave's request): this console reports Sonnet 5.5 (`claude-sonnet-5-5`), not Opus.** Built anyway.
Standing approval (Will, 2026-12-02): "Go ahead: build and test nova-fox repo content on aletheia-core."
Ruling: W-6 (EE 2817, AMENDMENT-EE2817.md — **not on this node; I know it only from the brief**): a real temporal carrier is built for the grain field; "never stored" stands as a storage rule only.
Base: `origin/exo` head **80250d3** (fetched first). Branch `ee3007-bc-grains`, tree `builds/demo324` = copy of `builds/demo320` (via `copy-tree.sh`). Marks: **[READ]** = read in this tree; **DERIVED** = my extrapolation.

## 1. Where the grain field is (the seams)
- **Generation (world.js 2856–2892) [READ]:** `sandGrainHash(realm,x,y,z)` = `kernels.hash(seed|grain|x,y,z)`; `sandGrainGlint` (hash byte 3 ≥ 0.92 → lift 0.05, ≈8% of cells), `sandGrainMix` (per-channel tint jitter ±0.06 + glint), `sandGrainPacking` (hash>>>28 & 3, class 0..3). Pure, address-only, never stored. **This is the generation purity rule and it is not the issue** (M2 refused this item's fight to presentation).
- **Presentation (game3.js `tintChunkGroup`, ~3601–3690) [READ]:** the mix is folded ONCE per geometry into `rec.base` ("at first sight of a geometry … once: grains cost one hash per sand face per chunk build, never per tick"). Sand top faces and set-GLASS top faces (EE 2214) take it. After that the grains **never change** — the thermal pass (`stepThermal`, the 120 ms family) only multiplies `base` by warmth. Packing class is computed but **has no reader** in the render path. **So the field is a still image: the missing leg is Ti.**
- **Existing temporal precedents [READ]:** `windFor(realm,tick)` (world.js 793: strength = base + amp·(0.6 sin(t/997+φA)+0.4 sin(t/613+φB)), veer on prevailing azimuth) with the comment "readers: motes, the water phase, and windState() **for the sand-grain pass** and the audio bed" — the grain pass was named as a wind reader but never built one; `stepWater` (sin phase), `stepThermal` (120 ms cadence), `stepGlassGlint`.
- **Seams I will use:** `world.js` after `sandGrainPacking` (pure helpers); `tintChunkGroup` fold (record the tracked faces) + a new `stepGrains(now)` in `animate()` beside `stepThermal`; `NOVA_FOX3` read handle `grainState()` beside `windState`.

## 2. The carrier — DERIVED, written before code
**What the grains do, in the world's terms: wind carries loose sand.** The glints (the flat grain faces that catch the sun) are not fixed: they **drift downwind**, loose ground carrying them and packed ground holding them still — sorting by packing class — and a gust carries them faster, calm settles them.

- **Pure helpers (world.js), no clock, no randomness, no storage:**
  - `GRAIN_DRIFT_CELLS_PER_TICK = 1/24` (DERIVED: ≈0.33 cell/s at strength 0.4 on the 20 Hz wind tick).
  - `grainDriftCells(realm, tick)` = R · ∫₀ᵀ strength dt — the **exact closed-form integral of `windFor`'s strength law** (R·[base·T + amp·(0.6·997·(cosφA − cos(T/997+φA)) + 0.4·613·(cosφB − cos(T/613+φB)))]). Monotone because base − amp ≥ 0.1 > the 0.05 clamp and base + amp ≤ 1 for every realm (checked over all 14 realms). Same realm + same tick = same drift on every client (multiplayer agrees without syncing).
  - `GRAIN_MOBILITY = [1, 0.6, 0.3, 0]` indexed by `sandGrainPacking` (DERIVED): class 0 loose … class 3 packed (settled, never moves).
  - `grainDriftOffsets(realm, tick)` → per packing class an integer `{dx,dz}` = round(drift · mobility · prevailing unit vector) (veer ignored — DERIVED).
  - `sandGrainGlintAt(realm,x,y,z,tick,offs?)` = **`sandGrainGlint` of the upwind address** `(x−dx, y, z−dz)` for the cell's own packing class. Generation is untouched: the carrier only *reads the same pure field at a displaced address*. At drift 0 (and always for class 3) it equals `sandGrainGlint(x,y,z)` exactly.
  - `grainFieldState(realm, tick)` → `{tick, drift, offsets, gust}` for the read handle.
- **Presentation (game3.js):** at the fold, for each non-glass sand top face on a class < 3 cell, record `{f, address, pack, gm (baked mix), Lbaked}`. `stepGrains(now)` runs beside `stepThermal` on its **120 ms cadence law**; it computes the 4 class offsets, and **only when an offset changed** (an integer-cell edge, seconds apart — not per frame) re-derives the glint of the tracked faces in chunks within 2 chunks of the fox: `gmNow = gm + (Lnow − Lbaked)·w` on the face's colour base, `applied[f] = −1`, then the existing `tintChunkGroup` re-applies warmth. Chunks outside the radius sync lazily when they come near (`rec.grainKey`). **Set glass is frozen sand: it is never tracked.**
- **Sm (smell, M3 vocabulary):** the drifting glint's lift wears the **S-EARTH** scent class — `SCENT_CLASSES[scentClassForBlock("SANDSTONE")]` — as per-channel weights `w` (`w = 0.35 + 0.65·(channel/255)` — 65% the S-EARTH hue, 35% white; it tints the glint's CHANGE only, never fog/sky/terrain/light). No new class, no new table.
- **To (touch, M4 vocabulary):** when the **fox's own cell's** class offset shifts (grains pass under the paws) and the fox stands on loose sand: `sfx.impactSound(materialForBlockName("SANDSTONE") → M6, "A9", 0.2)` — the shipped scattered-grains envelope, counted in `sfx.stats.grainTouches`.
- **So (sound, M5 vocabulary):** at a **gust edge** (`windFor(...).gust` false→true) with the fox on sand: `sfx.impactSound("M6", "A10", 0.3)` — the shipped held-hum envelope (the field lifting as a whole), counted in `sfx.stats.grainGusts`.
- So/To/Sm add **no table rows and no new material/class/envelope**: M4_ROWS (pinned at 75) and the M5 tables are not edited; the legs are one small block `GRAIN-CARRIER` that resolves through `materialForBlockName`, `impactSound`, and `scentClassForBlock`.
- **Not a shimmer:** nothing is randomised or phase-flickered; each glint is a real sand grain face that *is at a different cell* a few seconds later, sorted by how loosely the ground is packed, sped by the wind's own law.

## 3. Pins — pre-registered before the build (fail-on-baseline)
Harness/unit pins in `grain-pins.mjs`, run against the baseline (demo320) and the new tree.
- **PIN-GRAIN-1 (the carrier exists and is state):** `grainFieldState(realm, tick)` returns a drift that is **strictly increasing** across ticks at every realm, and `sandGrainGlintAt` over a 40×40 window at tick 0 vs tick 6000 differs on ≥ 1 loose cell. FAIL on baseline (no carrier).
- **PIN-GRAIN-2 (settling/sorting by packing):** over a long tick, class-3 cells' glint is identical to `sandGrainGlint` at every tick (settled); class-0 offset magnitude > class-1 > class-2 > 0 (strict), per realm.
- **PIN-GRAIN-3 (wind-keyed):** `grainDriftCells` over a gust window (high `windFor` strength) is strictly greater than over a calm window of equal length; `grainDriftCells` equals a numerical Σ of `windFor` strength × rate within 1%.
- **PIN-GRAIN-4 (rest = baseline):** at tick 0 the carrier reproduces the shipped `sandGrainGlint` on every sampled cell exactly (the shipped look is the carrier's origin).
- **PIN-GRAIN-5 (cadence law, not a timer):** the step is a function called from `animate()` beside `stepThermal`, gated `now − at < 120`, with no `setInterval`/`setTimeout` and no `Math.random` in the GRAIN-CARRIER block or the world helpers.
- **PIN-GRAIN-6 (So/To/Sm adjacency):** the block resolves To through `materialForBlockName("SANDSTONE")` + `impactSound(…"A9"…)`, So through `impactSound(…"A10"…)` at the gust edge, Sm through `scentClassForBlock("SANDSTONE")`/`SCENT_CLASSES`; `M4_ROWS` count and every M4/M5 table are unchanged; no new material/class literal is introduced.
- **PIN-GRAIN-7 (GUARD — generation byte-identical):** `sandGrainHash`, `sandGrainGlint`, `sandGrainMix`, `sandGrainPacking` over ≥ 5000 sampled addresses across all realms produce the **same bytes as the baseline module** (hash of the output stream equals the value from demo320's world.js, computed by importing both). Also: no storage — no new write to any scroll/override/eco store from the carrier.
- **PIN-GRAIN-8 (frozen glass / bounded):** set-glass faces are never in the tracked list; the step touches ≤ `GRAIN_CARRIER_RADIUS` chunks and exits with no work when no class offset changed.
- Evidence classes: pins 1–8 are harness/unit (pure helpers + source structure + stubbed step); **the on-screen look and the sound are HUMAN-EYES / HUMAN-EARS — not claimable here.**

## 3b. Pins added while building (registered here before they were first run against the baseline)
- **PIN-GRAIN-9 (the real step):** the real `stepGrains` source run against a stubbed chunk: rest = the baked look; a call inside 120 ms does nothing; after the wind has carried the field the loose faces' colours change, exactly where the glint changed; one chunk re-tint per move; a call inside the same cell edge does no work.
- **PIN-GRAIN-10 (GUARD, nothing else moved):** `world.js` with the `GRAIN-WORLD` block cut out hashes to the pre-carrier `world.js` (sha 2380a051…b80b9). This earned a named re-pin of the two standing `world.js` sha guards (F-GAME-143 P10 and EE 2448 P9): their sha is now 0a93db33…25f5, with the carrier named as the changer and PIN-GRAIN-10 proving it is the only change.

## 3c. Outcomes (baseline = demo320, untouched; new = demo324)
`node grain-pins.mjs <tree> ../demo320`: baseline **1 passed, 9 failed** (PIN-GRAIN-7 is a GUARD and holds on both trees, by design); new tree **10 passed, 0 failed**. PIN-GRAIN-1…6, 8, 9, 10 are FAIL→PASS. Unit suite: baseline demo320 3926 passed / 0 failed; demo324 **3936 passed / 0 failed, twice** (3926 + 10 pins).

## 3d. Findings the build turned up (observations, not decisions)
1. **The shipped fold only visits chunks the thermal pass has touched.** `tintChunkGroup` has one caller (`applyThermalTint`, warm chunks + last tick's), so the grain mix is baked only into chunk geometries the fox's warmth has reached — the comment "cold sand wears them too" holds only for chunks warmed once. The carrier moves exactly what is presented (it works on the same records); I did NOT widen the fold to cold chunks (that would change the shipped look and cost every sand chunk). Falsifier for a verifier: stand on sand, then look at a far chunk the fox never warmed — it will show no glints at all, drifting or not.
2. `sandGrainPacking` had no render reader before this; it now has one (the carrier's mobility class).
3. The fox's own packing class for the To leg is read at y = `groundHeightAt + 1` (the top-face plane the fold hashes at) — DERIVED from reading the mesher; not visually verified.
4. The drift is ~0.33 cell/s at strength 0.4 (≈ 20 cells in a minute): a glint moves a cell every 3 s on loose ground — slow by design (a sorting, not a shimmer). The glint lift is only the shipped +0.05, so the motion is subtle; **how it reads on screen is HUMAN-EYES and was not seen** (no browser).

## 4. Not done / stops
- Jenkins e2e and stress rung 4: BLOCKED — browser stop (producer level; the consumer runs the gate). No browser automation of any kind.
- No staging, no stamp, no awsbox. NF_SHIP_EE left exactly as shipped (`NF_SHIP_EE:2992` appears once).
