# DESIGN — BIOLUM: bioluminescence at night (EE 3007) — claude-quacked-hill (Opus producer seat)

**Direction (Will, 2026-12-06 14:43 CST, verbatim):** "at night, render bioluminescence" — "that's critical."

That core direction is Will's and is **not** derived. Every extrapolation below is marked **DERIVED**.

- **Tree:** `builds/demo321`, a copy of demo320.
- **Branch:** `ee3007-biolum`, from origin/exo `80250d3`.
- **Vocabulary source:** GROK-1B (`nova-fox-restructure/immersion-gate-program-ee2816/`) is **not present on this node's clone**. The colour source is therefore read from the vocabulary *as shipped* by M3 in `world.js`:
  - `SCENT_COLORS`: the per-kind hex, the GROK-1B rulings applied
  - `SCENT_KIND_CLASS` / `SCENT_BLOCK_CLASS` / `SCENT_CLASSES`: the class anchors

  Nothing in those tables is extended or edited, and world.js stays **read-only**.

## 1. What glows
**Monsters: every kind with an M3 scent hex.** That is all 18 kinds in `SCENT_COLORS`, which cover every `Q4_MONSTER_KINDS` kind including the wisp.
- **DERIVED:** I read "living things" as the whole monster cast. The cast includes metal and stone classes such as the bouncer, guardian, pillar and mesa. The game treats every one as a creature with eyes and a scent, so none is held out.

**Growth: these are the referents found in the tree.**
- **Growth-class monsters** (S-GROWTH in `SCENT_KIND_CLASS`): moss, thicket, undercut and withe. These glow as monsters, above.
- **Growth blocks** (S-GROWTH in `SCENT_BLOCK_CLASS`): GRASS, MOSS, LEAF and WOOD. **Only MOSS glows (DERIVED).**
  - Moss is the bioluminescent referent of the set.
  - GRASS is the surface of most realms, and LEAF/WOOD are tree mass. Lighting them would turn whole landscapes into lamps, not a living glint.
  - MOSS is the willow realm's surface block, so a moss realm at night glows **as a whole floor**. That is the strongest image in the set, and it uses emissive material only (§3).

**Not glowing:** the fox; items (they already carry their own glow materials); embers, crystals and deepstone (already L3 pool blocks, unchanged).

## 2. Colour source per kind
- **Body:** the kind's own `SCENT_COLORS` hex (M3 per-kind, as shipped).
- **Pooled light (when a monster holds a pool slot):** the same hex.
- **Moss:** the S-GROWTH class anchor `SCENT_CLASSES["S-GROWTH"].hex` (#7fae5a), the class `SCENT_BLOCK_CLASS.MOSS` names.
- **Lead class (DERIVED):** S-GLIMMER, "small bright magic", leads.
  - Its kinds (today only the smallone) take the body glow ×`BIOLUM_LEAD_GAIN` 1.25.
  - Their glow is capped at the scent halo's own cap, 0.85.
  - Every other class glows at ×1.
- **Danger is untouched.** While a hit burns (`heat > 0`), the shipped hit-heat loop owns the emissive and the biolum glow yields, exactly as the scent halo already yields. #ff2418 stays a state.

## 3. Light source, and the budget
- **Emissive (no light):** monster bodies and moss faces glow through **emissive material**, which casts no light and costs nothing against the cap.
  - Monsters: the emissive colour lerps toward the kind hex by `k`, and the intensity is multiplied by the night factor.
  - Moss: at mesh time, exposed MOSS faces go into a separate `living` bucket with emissive = S-GROWTH and an emissiveMap of the atlas.
  - Moss is only bucketed when the phase strength is above 0. L6 already re-meshes every standing chunk at each EE step (`l6RemeshAll`), so the bucket follows the phase with no new trigger.
- **Cast light: the L3 pool only.** At a re-pool, while the strength is above 0, every visible monster in the realm with a scent hex joins the pool as a **living candidate**: a cluster `{id:"LIVING:<monster id>", block:"LIVING", n:1, pos}`.
  - Living candidates compete with the ember, crystal and deepstone clusters under the **same** `selectPool` rules (R0–R4, hysteresis, the 40-block range) and the **same** `kEff = derateK(POOL_K, standingOther)`.
  - Every cast light is one of the `POOL_K` = 4 pool point lights created once at init. **No new PointLight or SpotLight is created anywhere**, so lit + standing ≤ 9 (`DYNAMIC_LIGHT_CAP`) holds as before.
  - A living slot follows its monster's mesh each frame (position only).
  - When the monster leaves view or the realm, its slot fades out by the pool's own leaving rule. There is no pop.
- **Rejected:** MOSS as pool candidates. A moss realm would feed thousands of blocks into `findClusters` at every remesh, which is a performance risk with no evidence available to this seat. Moss glows by emissive only (DERIVED).

## 4. Intensity law (DERIVED values; the relations are the law and are pinned)
Reference values from the L6 night record:
- The **moon** is `L6_MOON_FACTOR` 0.18 × the record's sun intensity. The brightest moon in the records is nova's: 0.18 × 1.6 = 0.288, directional.
- The **lamp** at night is `lampIntensity()` × `lampFactor` 1.6. Its minimum is 2.4 × 1.6 = 3.84, a point light.
- The pool's own night `glowFactor` is 1.5.

The constants and what each must satisfy:
- **Living pool light:** `BIOLUM_LIGHT_I` 0.8, so at night 0.8 × 1.5 = **1.2**.
  - **Not outshining the lamp:** 1.2 ≤ half the lamp's minimum night intensity (1.92). Inside the lamp's pool the lamp leads.
  - **Not drowned, and not outshining the moon record:** the point light falls off as d^−1.6 (`GLOW_LIGHT_DECAY`), so it equals the brightest moon at d = (1.2 / 0.288)^(1/1.6) ≈ **2.4 blocks**.
  - Within about 2.4 blocks of a living thing its own light leads. Beyond that the moon record governs.
  - The pinned window is a crossover between 1.5 and 4 blocks.
- **Body emissive:**
  - The emissive colour lerps toward the kind hex by `BIOLUM_BODY_K` 0.45 at full night. That is above the resting halo tier 0.3 and below the halo cap 0.85.
  - If the scent halo's distance-law `k` is already higher, the halo's `k` stands: the glow is a floor, never a ceiling.
  - Emissive intensity is ×`BIOLUM_BODY_EI` 1.4 at full night. That is below Fox Vision's ×2.4, so a revealed familiar still reads brighter.
- **Eyes, through the L4 `eyeShine` hook:** for a kind with a `NOCTURNAL_KINDS[kind].eyeShine` record (flicker, withe, thicket, pillar and mesa), the eye material's intensity is multiplied by `eyeShine.factor` (1.5) × the strength at night.
  - The hook was data-only until now; this is its first reader.
  - Kinds without a record keep the body law only.
- **Moss emissive:** `BIOLUM_MOSS_EI` 0.35 × strength. That is below the shipped glow bucket's 0.55, so a crystal still out-glows moss.

## 5. The dusk question (DERIVED, decided rather than blocked on)
`BIOLUM_STRENGTH = [0, 0, 0.5, 1]` by phase c:

| c | Phase | Strength |
|---|---|---|
| 0 | dawn | 0 |
| 1 | day | 0 |
| 2 | dusk | 0.5 |
| 3 | night | 1 |

- **Dusk is an onset ramp at half strength.** L6's dusk is already the place-dusk grade (the Hall's violet and teal), and its sun is at 0.2. The living world begins to answer the falling light before the moon stands.
- **The ramp is one step,** because L6 phases are constant within an EE (no in-phase clock compare is added).
- **Dawn is 0 (DERIVED):** the glow is an onset only. When the sun returns, the living world's light goes out. This keeps "day phases: no bioluminescence" literal on both lit phases (c = 0 and 1). The L6 record governs, and **c = 1 absence is pinned**.
- **Pool `glowFactor` stays L6's:** it is 1 at dusk, so a dusk living light is 0.8 × 0.5 = 0.4.

## 6. Pins (pre-registered; run on the pristine demo320 copy, fail set recorded in the MR)
| Pin | Kind | Asserts |
|---|---|---|
| PIN-BIOLUM-1 | FAIL on baseline | **Night render at c=3:** `biolumStrength(3) === 1`. Every `SCENT_COLORS` kind resolves a body recipe carrying its own hex, with `k === BIOLUM_BODY_K` (S-GLIMMER ×1.25, capped at 0.85) and `ei === BIOLUM_BODY_EI`. A nocturnal kind's eye factor equals its `eyeShine.factor`; a non-nocturnal kind's is 1. The moss recipe carries the S-GROWTH hex at `BIOLUM_MOSS_EI`. |
| PIN-BIOLUM-2 | FAIL on baseline | **Absence at c=1 (and dawn c=0):** strength 0; every body recipe, moss recipe and living-candidate list is null or empty; the night-only factors are exactly 1. |
| PIN-BIOLUM-3 | FAIL on baseline | **Dusk onset at c=2:** strength 0.5; the body `k` and intensity are interpolated halfway. |
| PIN-BIOLUM-4 | FAIL on baseline | **Intensity law:** the night living light ≤ half the lamp's minimum night intensity; its crossover with the brightest record moon lies in [1.5, 4] blocks; `BIOLUM_BODY_K` lies in (0.3, 0.85); `BIOLUM_BODY_EI` < 2.4; `BIOLUM_MOSS_EI` < 0.55. |
| PIN-BIOLUM-5 | FAIL on baseline | **Source seams:** `syncMonsterMeshes` applies the body glow after the halo and only when `heat <= 0`; `stepGlowPool` joins the living candidates into the same `selectPool` call under `kEff`; the mesher builds the `living` bucket only when the strength is above 0; the eye flag is set in `buildMonsterMesh`. |
| PIN-BIOLUM-6 | GUARD | **Pool budget with the pool full:** for standing 0…9, `derateK(POOL_K, s) + s ≤ 9`. With a full candidate set (4 block clusters + 6 living), the selection never exceeds `kEff`. The BIOLUM code creates no PointLight or SpotLight (no `new THREE.PointLight` / `SpotLight` in the BIOLUM blocks), and `createGlowPool` stays the only pool creator. |
| PIN-BIOLUM-7 | GUARD | **Shipped seams verbatim:** the mesher's `["opaque", "glow", "glass"]` loop, the CX5-3 intensity line `((revealed || hitLit) ? 2.4 : 1)`, and the L6 phase table are unchanged. |

**Expected on the pristine tree:** pins 1–5 fail and guards 6–7 pass.
