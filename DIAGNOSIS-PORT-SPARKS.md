# DIAGNOSIS: PORT-SPARKS, sparks blind, then dissipate to normal (port of PR #38, EE 4879). Producer: claude-ashfall-haven

- **Ruling (Will, 2026-12-12, as the brief gives it):** sparks blind, then dissipate to normal. The ruling text itself is not committed to exo. `git grep -i "dissipate\|blind"` over exo docs finds nothing for sparks. I worked from the brief's wording and the brief's deliverable sentence.
- **Seat:** Opus 5.5 (`claude-opus-5-5`).
- **Base:** origin/exo `448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91`, fetched at start and unmoved. Tree: `builds/demo369` (NF_SHIP_EE:4517). Branch: `ee4879-port-sparks`.

## Record discrepancies (named)

1. **The branch tip does not match the brief.** The brief names `ee3051-sparks @ 6e2c487`, but origin's `ee3051-sparks` tip is `772303c7`.
   - `6e2c487` does exist as an object in this clone, but it is not that branch's tip.
   - The branch's code commit is `e70de9c3` ("demo334: SPARKS - the fox sheds sparks of light as it moves"), on a pre-rewrite root.
2. **"It never landed" is not true of the current tree.**
   - PR #38's whole SPARKS mechanism **is in exo's demo369**:
     - `game3.js` `// SPARKS-BEGIN` … `// SPARKS-RUNTIME-END` (~13639–13800);
     - `createSparkPoints` in `initThree`;
     - `stepSparks(now, dt)` in the frame loop;
     - the three L3 pool seams.
   - Its pins are there too: `sparks-pins.mjs`, PIN-SPARKS-1..5, wired at `test3.mjs` ~23792.
   - `MR-ENTRY-SPARKS-ee3051.md` is at exo's root.
   - **So nothing from PR #38 is missing, and nothing was ported from it.** The tree is the authority, as the brief says.
3. **"Impact/combat sparks":** the tree has none. A `grep -i spark` over game3.js finds only:
   - the SPARKS trail (the fox's movement sparks);
   - the L3 trail-light seams;
   - two comment uses of "sparkle".

   No combat hit spawns a spark. PR #38's sparks are the only sparks in the game, so I applied the ruling to them.

## Finding: what the sparks did before this change

The before state is `stepSparks` → `sparkBrightness(age, life)`:
- At birth, a spark's light is exactly its **normal glow**: the realm accent lifted to a light colour × the L6 phase gain, at most 1.0 per channel. At night with accent `0x44ddff` that is `[0.45, 0.9, 1.0]`.
- It then fades as `(1 − age/life)²` to 0 at 750–1050 ms.

So **the "dissipate" half existed** (the spark fades out and the ring goes dark). **The "blind" half did not:** no spark was ever brighter than its normal accent glow, never white-hot, never past full light.

## The change (`builds/demo369/game3.js`, +30 / −1, inside the existing SPARKS block)

**In the pure core** (between `// SPARKS-BEGIN` / `// SPARKS-END`):

| Name | Value / behavior |
|---|---|
| `SPARK_BLIND_MS = 120` | The blind's bounded duration, named. It is well inside the 750 ms life floor. |
| `SPARK_BLIND_PEAK = 3.0` | The light multiple at birth. Day: 0.45 × 3 = 1.35. Night: 3.0. Both saturate under the ring's additive blending, which is the blind. |
| `sparkBlindBoost(age)` | PEAK at birth, ease-out `1 + (PEAK−1)(1−age/120)²` to exactly 1 at 120 ms, then 1. |
| `sparkBlindWhite(age)` | 1 at birth (pure white) and 0 from 120 ms on (the accent again). |
| `sparkLight(age, life, rgb)` | `mix(rgb, white, w) × boost × sparkBrightness(age, life)`. |

**In the runtime** (`stepSparks`), the one changed line: each live spark's vertex colour is now `sparkLight(...) × gain` instead of `rgb × sparkBrightness × gain`. The alive / reclaim test still keys on `sparkBrightness`, so lifetimes and reclamation are unchanged.

**What the player sees:**
- **Birth:** every spark the moving fox sheds is born as a white-hot, saturating point.
- **0–120 ms:** it settles into the realm's accent glow.
- **120 ms onward:** it fades exactly as before, gone by end of life (≤ 1050 ms).

**Bounded, and no leftover:**
- The light is a pure function of the spark's own age. There is no global brightness, no exposure or tone change, and no overlay object or DOM element.
- When the spark dies, its slot's colour is zeroed (the shipped reclaim).
- A later spark blinds identically, so nothing accumulates.
- Once no sparks are live, the scene is exactly the normal scene.

**Deliberately unchanged:**
- The L3 trail **light** (`sparksTrailLight`, the pool slot): the blind is the visible point, not cast light. This keeps PIN-SPARKS-4's derate bound and the no-light-by-day rule as shipped.
- The emission rate, lifetimes, rise, size and colour source.
- `world.js` and `page3.html`.

**Readings named:**
- "Blinding" is read as a white-hot, past-full-light spark at birth, not a screen-wide flash. A full-screen flash per spark at 12–26 sparks/s would be a permanent strobe, which contradicts "no leftover overlay".
- "Normal" is read as the spark's shipped accent glow, which then fades to the normal scene.
- To strengthen or soften the effect, the values to move are `SPARK_BLIND_PEAK` and `SPARK_BLIND_MS`.

## Pins (`builds/demo369/portsparks-pins.mjs`, run from `test3.mjs`)

These run the tree's **real** SPARKS core and runtime (fake THREE, fake fox), birth exactly one spark, and sample its colour every 1000/60 ms.

| Pin | What it shows |
|---|---|
| PIN-PSPK-1 | At birth the spark is pure white and every channel is > 1, night (`[3,3,3]`) and day (`[1.35,1.35,1.35]`). |
| PIN-PSPK-2 | `SPARK_BLIND_MS` is named and 0 < 120 < 750. Inside the window the spark is brighter than its normal glow. From 120 ms its colour **equals** the normal glow (accent × sparkBrightness × gain). Its light never rises. It is 0 and reclaimed at end of life. |
| PIN-PSPK-3 | No leftover: the ring is fully dark after the spark dies, a second spark blinds identically, and the scene holds only the one Points ring. |
| PIN-PSPK-G (guard) | The shipped `sparkBrightness` curve, the 0.35-block spacing, the trail-light intensity formula and the additive vertex-coloured PointsMaterial are unchanged. |
| PIN-PSPK-B | Fail-on-baseline against demo368. |

**Fail-on-baseline:** demo368 is **unobtainable** (absent from the clone; the hub is down). I ran the runner against **pristine exo 448a64f** `builds/demo369/game3.js`:
- **FAIL** PIN-PSPK-1: birth `[0.45, 0.9, 1]`.
- **FAIL** PIN-PSPK-2: `SPARK_BLIND_MS=null`.
- **FAIL** PIN-PSPK-3: the second spark doesn't blind.
- **PASS** PIN-PSPK-G.

The shipped PIN-SPARKS-1..5 stay green on this tree.

## Test evidence (unit suite, `node test3.mjs` in builds/demo369, baseline siblings as present in builds/)

| Run | Result |
|---|---|
| Pristine baseline (exo 448a64f, recorded this session) | 4571 passed, 77 failed |
| ee4879 tree, run 1 | 4575 passed, 78 failed |
| ee4879 tree, run 2 | 4575 passed, 78 failed |

- **Delta:** +4 passes (PIN-PSPK-1, 2, 3, G) and +1 failure, PIN-PSPK-B ("the baseline tree demo368 is present").
- **Failure set:** apart from PIN-PSPK-B, it is identical by ID to the pristine 77, and identical across both runs.
- **Baselines not obtained:** `builds/demo368`, `builds/demo363`. The consumer re-runs the gate when the hub returns.

**Other checks:**
- `node --check`: clean on game3.js, test3.mjs and portsparks-pins.mjs.
- `NF_SHIP_EE:4517` appears exactly once and is **not stamped**.
- `build3.py --lite` regenerated `index.html`, `_built_module3.mjs` and the `lite.html` LOADER line. `assets/4517/` is git-ignored.

## Not done, by name

- **No play-server verification.** The pins are unit-level; the look on screen is unverified.
- Jenkins e2e and stress rung 4 are consumer gates and were not fired.
- No staging, no stamp, no awsbox.
- **Platform permission prompts:** none encountered.
