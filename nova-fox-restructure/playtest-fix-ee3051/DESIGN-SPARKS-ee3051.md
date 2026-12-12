# DESIGN — SPARKS: the fox sheds sparks of light as it moves (EE 3051)

Producer: claude-ni-knight (Opus 5.5). Branch `ee3051-sparks`. Tree `builds/demo334` (a copy of demo325, exo head `c6c9084`). This note was written before any code.

**Feedback (Will, played at EE 3046, verbatim):** "the player should drop sparks of light wherever they go". Rule 12: the feedback is the authorization.

**Design of record it builds on:** `nova-fox-restructure/lighting-ee2819/DESIGN.md` §L3. That is pooled PointLights, POOL_K = 4, and `derateK` bounding lit + standing ≤ 9. As shipped in demo325 it lives at game3.js `L3-POOL-CORE` / `L3-POOL-RUNTIME`. BIOLUM (EE 3007) already adds a second candidate family (LIVING) to the same pool.

Every number below is **DERIVED**, which means unseen: this producer has no browser. The relations are pinned; the values are tuning.

## 1. What the player sees

While the fox moves, small points of light are born at its feet. Each one drifts upward a little, dims and shrinks, and is gone within about a second. The trail behind a running fox is a short comet tail. A walking fox leaves a sparser one. When the fox stops, no new spark is born. The last ones finish their fade and the ground is dark again within one lifetime.

At night the trail also casts a faint real light at the fox's heels, through one L3 pool slot, when the pool has a slot to spare.

## 2. Rate (DERIVED): per distance travelled

- **Emission is per block travelled, not per second.** `SPARK_SPACING = 0.35` blocks: one spark per 0.35 blocks of the fox's movement, measured in 3D from frame to frame (`state.pos`), so falls and jumps count as movement.
  - Why per distance: the rate is tied to motion itself. Zero motion gives zero sparks by construction (§5), and the trail's density along the ground is the same at any speed.
- **Rates that follow from it** (fox speeds from game3.js `updatePlayer`):

  | Gait | Speed (blocks/s) | Sparks per second |
  |---|---|---|
  | walk | 4.4 | ≈ 12.6 |
  | run | 6.8 | ≈ 19.4 |
  | swift run | 9.18 | ≈ 26.2 |

- **Motion threshold.** A frame whose speed is under `SPARK_MIN_SPEED = 0.25` blocks/s counts as still. It adds nothing, and the carried distance (the remainder toward the next spark) is cleared. Sub-pixel settling of the feet can therefore never add up to a spark.
- **Discontinuity guard.** A frame displacement over `SPARK_JUMP_BLOCKS = 3` is a relocation (a rift crossing, respawn, or Arrival return), not movement. It emits nothing and clears the remainder. A rift crossing does not spray a line of sparks across the gap.
- **Burst cap.** At most `SPARK_MAX_PER_FRAME = 4` births per frame. A swift fox at the 100 ms dt clamp moves 0.92 blocks, which is 2.6 sparks, so the cap is never reached in play. It only bounds a pathological dt.
- **Placement.** Sparks born in one frame are spaced evenly along that frame's segment, at the feet plus `SPARK_BIRTH_Y = 0.15`. A fast frame leaves a line, not a clump.

## 3. Lifetime and fade (DERIVED)

- **Lifetime band: 750–1050 ms.** Each spark's life is `SPARK_LIFE_MS = 900` ± `SPARK_LIFE_JITTER_MS = 150`. The jitter comes from a stable hash of the spark's birth sequence number, so it is deterministic and testable.
  - Why 900 ms: half the M2 row-37 stroke trail's 1800 ms (`STROKE_FADE_MS`). A spark is a quicker thing than a drawn line. At run speed the trail is about 6 blocks long behind the fox, which stays inside the near view.
- **Fade.** Brightness is `(1 − age/life)²`, an ease-out. It is bright at birth, gone at end of life, and is 0 exactly at `life`.
  - Size: a constant `SPARK_SIZE` of 0.22 blocks (size-attenuated). One `THREE.Points` material carries one size for every point, and the fade rides brightness alone, which is what an additive point reads as.
  - Rise: `SPARK_RISE = 0.6` blocks/s upward (sparks of light lift).
- **Pool size.** The visual pool is a fixed ring of `SPARK_MAX = 48` points. It is enough for the swift-run steady state (≈ 26.2/s × 1.05 s ≈ 28 live). When it is full, the oldest spark is overwritten. That never happens below about 45 births per second.

## 4. Colour source (DERIVED, one source, named)

**The realm palette's `accent`**: `paletteFor(state.realm).accent`, read at realm entry, never per spark.

- Why this source: a spark is the fox's light in that place. Each realm's sparks wear the realm's own coordinate-derived accent, the same colour family its sky, crystal light (`accent2`) and UI accents come from. Every realm already has one.
- It costs nothing per frame, and it changes when the realm changes.
- **Lifted to a light colour** (`sparkRgbFrom`, pure). The accent is a raw coordinate colour and can be dark, and a dark additive point is invisible. So the accent's hue is kept, its brightest channel is scaled to 1, and the result is mixed 25% toward white.
  - A near-black accent (brightest channel < 8/255) has no hue to keep and gives a warm white (1, 0.96, 0.88).
  - This is still one source: every spark colour is a function of the realm accent alone.
- The alternatives were rejected:
  - The ground's scent class needs a block read per spark.
  - A fixed fox colour would ignore the place.

## 5. Stillness: no movement, no sparks

This is the standing doctrine (EE 3050 meta rule: "stillness is exiled in all reference frames"). A trail that burned while the fox stands still would contradict it.

- **Births require motion:** speed ≥ `SPARK_MIN_SPEED` and accumulated distance ≥ `SPARK_SPACING`. A still fox accumulates nothing and births nothing.
- **What is left behind finishes its fade.** That is not a burning trail; it is the last motion fading. At most 1050 ms after the fox stops, there are zero live sparks. The cast light leaves with them (§6), and the per-frame step then returns after the emitter's distance compare (§8).
- **No light at rest:** zero live sparks gives a trail strength of 0. The pool slot is marked `leaving` and fades out over the pool's own 250 ms.

## 6. Cast light: drawing from the L3 pool without breaking the derate bound

- **The visual sparks are not lights.** They are one `THREE.Points` object (additive blending, vertex colours) created once. A Points object is not a PointLight or SpotLight, so it does not enter `countStandingLights`. **No spark code creates a light.**
- **One trail candidate, spare capacity only.** At each L3 re-pool, the trail offers one candidate, `{ id: "SPARK:trail", block: "SPARK" }`, at the centroid of the live sparks.
  - It is offered only if the trail is alive and the phase casts light (§7).
  - It is added to the selection only when the glow and living selection left a slot free: `sel.ids.length < kEff`.
  - Glow clusters and creatures always win the pool, so the trail never displaces Will's crystal or ember light.
  - The trail is the third family in the pool, after BLOCK (L3) and LIVING (BIOLUM).
- **The bound.** The selection is never longer than `kEff = derateK(POOL_K, standingOther)`. So lit pool slots + standing ≤ 9 holds exactly as L3 pinned it, and the trail can only fill what derateK already allows.
- **Per frame, in the pool's own loop:**
  - A SPARK slot follows the trail centroid, as a LIVING slot follows its creature.
  - Its intensity is `SPARK_LIGHT_I` 0.5 × trail fullness × phase gain × L6 `glowFactor`.
    - Trail fullness is live/20, capped at 1.
    - At night that is 0.5 × 1 × 1 × 1.5 = 0.75. This is below BIOLUM's night living light of 1.2: a spark is a lesser light than a living creature.
  - It goes `leaving` the moment the trail is empty or the phase stops casting light.
- **Colour:** the slot takes the trail's colour, the realm accent, through the pool's free-slot colour line, beside the LIVING branch.

## 7. Day treatment

The sparks must not wash out daylight.

- **No cast light by day.** At L6 c = 1 (day) the trail offers no pool candidate. A day trail adds no PointLight brightening to a sunlit scene. The Workshop reads as day, by L6's ruled exception, the same as in BIOLUM.
- **Visual gain by phase** (`SPARK_PHASE_GAIN`, by L6 c):

  | Phase | c | Gain | Cast light? |
  |---|---|---|---|
  | dawn | 0 | 0.7 | yes |
  | day | 1 | 0.45 | no |
  | dusk | 2 | 0.8 | yes |
  | night | 3 | 1.0 | yes |

  - The sparks are additive points, so a spark adds at most gain × the accent to the pixels it covers.
  - By day, at 0.45, a spark is a soft fleck over the sunlit ground, not a bright smear.
  - At night it reads at full strength, as the feedback asks: sparks *of light*.
- **Nothing in L6 is touched.** The day treatment reads the phase; it never writes it.

## 8. CPU discipline

- The step rides the frame loop beside `stepStrokeTrail`. When nothing is alive and nothing is born, it returns right after the emitter's one distance compare: no buffer writes and no upload. PIN-SPARKS-3 counts the uploads at rest and requires zero.
- Buffers are allocated once (48 × position/colour floats). There is no per-frame allocation.
- The upload is flagged only on a frame that changed something.
- The pool side adds work only at a re-pool (≤ 2/s), plus one position/intensity write per frame for the one slot, and only while that slot holds the trail.

## 9. Pins (pre-registered; the build adds them to test3.mjs and passes them)

- **PIN-SPARKS-1:** a moving player emits sparks at the design's stated rate, sampled in the played path.
  - The pure emitter is driven along a sampled path at walk, run and swift-run speeds at 60 fps.
  - The births per block over the path equal 1 / `SPARK_SPACING` ± one spark.
  - Births per second match speed / `SPARK_SPACING` for each gait.
  - The emitter is wired into the frame loop.
- **PIN-SPARKS-2:** each spark lives and fades inside the design's stated lifetime band.
  - Every life is in [750, 1050] ms.
  - Brightness is 1 at birth, strictly decreasing, and 0 at its own life and after.
  - The runtime reclaims a spark at end of life.
- **PIN-SPARKS-3:** a still player emits no sparks.
  - Zero displacement, sub-threshold jitter, and a relocation jump all give zero births.
  - After the fox stops, the live count reaches 0 within 1050 ms.
  - With no live sparks, the trail offers no pool candidate.
- **PIN-SPARKS-4:** with sparks active, lit + standing lights stay ≤ 9.
  - This runs in the real L3 runtime with a fake THREE, standing lights 3..15, block clusters, and an active trail.
  - Lit pool slots stay ≤ kEff, and lit + standing ≤ 9.
  - The trail takes only spare capacity: with K_eff clusters in range, the trail gets no slot.
  - No SPARKS code creates a PointLight or SpotLight.
  - By day the trail offers no candidate.
- **PIN-SPARKS-5:** the item's own unit section is green in-tree before merge-ready. The full suite is run twice in demo334, and the result is recorded in the MR entry.

Each of PIN-SPARKS-1..4 fails on the pristine demo325 tree: no SPARKS block exists there.
