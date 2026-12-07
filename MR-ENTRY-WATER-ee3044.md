# MR ENTRY — WATER: oceanic water (EE 3044, direction update EE 3045) — producer claude-quacked-hill (Opus seat)

- **Item:** WATER. Will, 2026-12-06, verbatim:
  - "keep the water slot"
  - "just ship water ffs - grok is hinting pretty hard"
  - (19:10 CST) **"oceanic water."**

  The rulings are the authorization. Every extrapolation is marked DERIVED in `nova-fox-restructure/enhancement-pass-ee3044/DESIGN-WATER-ee3044.md`. The **realm-edge sea** is the design's reading of "oceanic", not Will's text.
- **Seat model:** Opus 5.5 (`claude-opus-5-5`), so no Sonnet note.
- **Tree:** `builds/demo327` = demo324 + the WATER delta. No other move's tree was edited; demo324 is untouched.
- **Branch:** `ee3044-water`.
  - The build commit is rebased onto **origin/exo `f32b318`** (stamp demo324 NF_SHIP_EE:3046), the exo head at merge-ready.
  - The re-composition onto demo324 is a second commit. This MR file is committed on top.
- **Design note (written before code, then amended in place for the EE 3045 direction):** `nova-fox-restructure/enhancement-pass-ee3044/DESIGN-WATER-ee3044.md`.

## Rule 15: files
- **GROK-1B is not on exo.** `nova-fox-restructure/immersion-gate-program-ee2816/GROK-1B.md` is not committed on wbic16/nova-fox@exo; `git ls-tree -r origin/exo` has no GROK-1B path. It was not invented.
- The S-WATER values come from **the brief itself** (#6888e8, pad degree 7 → 494 Hz). They equal the shipped M3 row in world.js (`scentPadHz("S-WATER")` = 493.9 Hz).

## What ships (DESIGN §§1–5)
- **The realm-edge sea:** Delta Wood, Best Willow and Halycon Vector each carry one coastline.
  - The coast is about 64 blocks (one scroll) from the Arrival, ±14 of coast noise, in the realm's −x/−z quarter (azimuth 180 + prevailing mod 90).
  - Past the coast a 20-block smoothstep shore takes the ground down (it never rises) to a floor 4–7 deep under a sea plane at y = 12. Lowland gives a beach slope; highland gives sea cliffs. The foam line marks depth 1.
  - The sea extends without end: about 36–41% of a 512-block square around the origin, measured.
  - A 40-block land guard keeps every Arrival dry ground.
  - Delta's F-GAME-111 river is unchanged; river and sea share one strip per chunk.
  - Every other realm's terrain is identical; this is pinned against demo320's `heightAt`.
- **The material:** a named material, **`WATER`**, rather than a voxel id. A voxel id would be solid by `SOLID`, would enter the carve, place and persist paths, and would break the `max(BLOCK) === 19` pin.
  - **Q2 entry:** `IMPACT_BLOCK_MATERIAL.WATER = "M9"`.
  - **Scent entry:** `SCENT_BLOCK_CLASS.WATER = "S-WATER"`.
- **Touch timbre:** **M9 water as M4 shipped it** (bandpass 900 Hz, body 300, unpitched), now resolved by name.
  - `landingSurfaceMaterial()` gives M9 in water.
  - Wading footfalls add M9 × A8 at force 0.22, beside the verbatim `sfx.step(); humNoteFoxAction();` seam.
- **S-WATER, live:**
  - `waterScentAt` (a water cell within 6 blocks) is the class's only source; it returns null elsewhere.
  - At 4 Hz near water, river and sea strips lerp their emissive toward #6888e8 by `scentHaloK(0.55, dist)` × 0.4.
  - The **494 Hz pad** sounds once per session through the shared `scentPadPlayed` set.
  - The slot is kept as ruled; its comment no longer says "no shipped source".
- **Behaviour (DERIVED):**
  - **Wade:** ×0.8 pace.
  - **Swim:** ×0.6 pace. Buoyancy (`swimVy`) holds the feet 1.25 under the plane, so the eyes are just clear. A held jump kicks the fox up by 1.0 to climb a shore step.
  - A fall into the sea does no damage.
  - The water rule is off in flight, under inverted gravity and in the Workshop.
  - **Monsters:** surface walkers refuse cells where the sea is more than 1 deep, so they keep to the land and the foam line; the player-proximity rise never places a monster in the sea.
- **Time leg:** `waterShimmer` / `waterShimmerWith` is a swell along the realm wind at 0.5 + `waterFlow` plus a cross-ripple, giving a factor in [0.88, 1.12].
  - `stepWater` keeps its bob and breath. Its weather read moves from hard-coded `"delta"` to the standing realm, which is the same in Delta.
  - It now rewrites the vertex colours of strips within 48 blocks at most every 66 ms, from base colours stored at mesh time.
- **Night (L6):** `waterLightRecipe(c)` gives emissive intensity [0.08, 0, 0.12, 0.30] for dawn, day, dusk and night, in #6888e8.
  - Day is the shipped look. At night the sea reads under the moon.
  - Night stays below BIOLUM's moss (0.35) and the glow bucket (0.55).
  - **No light is created:** water is not an L3 pool candidate, and lit + standing ≤ 9 is untouched.

## Delta footprint (demo327 vs demo324; lines + / −)
| File | + | − | Notes |
|---|---|---|---|
| `world.js` | 133 | 3 | WATER-SEA block before `heightAt`, after the GRAIN-WORLD block; WATER block after `waterCellsForChunk`; S-WATER row comment; WATER scent row; sea branches in `waterSurfaceY` / `waterCellsForChunk`; `heightAt` composes `seaShapeHeight` for sea realms; two monster sea gates |
| `game3.js` | 67 | 5 | Q2 WATER row; `waterContactNow`; speed line factor; swim block; wading-step M9; `landingSurfaceMaterial` water resolver; mesher for sea realms (sea colour, stored base colours); `stepWater` realm read + `stepWaterLife` |
| `test3.mjs` | 172 | 4 | PIN-WATER-1..6; the two world.js sha re-pins |
| `ba3-pins.mjs` | 17 | 1 | **Outside the expected hot files, named.** PIN-BA3-3 world clause re-pin |
| `grain-pins.mjs` | 8 | 2 | **Outside the expected hot files, named.** PIN-GRAIN-10 re-pin |

- **Regenerated:**
  - `index.html` and `_built_module3.mjs` (+200 / −8 each, via `build3.py`).
  - `lite.html` (one line: its LOADER package bytes and sha follow the new sources, regenerated by `build3.py --lite`; the stage regenerates it anyway).
- **Not committed:** `assets/3046/` (GATE-RULES rule 6).
- **Stamp:** `NF_SHIP_EE:3046` (inherited from demo324) appears once in game3.js and once in index.html, and is **not stamped** by this seat.

## Re-pins (named; consumer acceptance needed)
1. **P10 F-GAME-143 and P9 EE2448:** the world.js sha moves to `c96c03c1…`. Each carries an "EE 3044 WATER sea + material law (named re-pin)" changer clause after the B-c grain clause.
2. **PIN-BA3-3 (ba3-pins.mjs), world leg:** after exo's B-c carve-out (GRAIN-WORLD stripped), world.js may differ from demo320 **only** by:
   - lines tagged `WATER (EE 3044)`, or lines inside the WATER-BEGIN/END and WATER-SEA-BEGIN/END blocks; and
   - exactly three named replaced lines: the S-WATER row's old comment, `if (realmId !== "delta") return out;`, and `return h > HEIGHT_CAP ? HEIGHT_CAP : h;`.

   The heights and thermal legs are unchanged; logos, nova and the workshop are not sea realms.
3. **PIN-GRAIN-10 (grain-pins.mjs):** world.js with the grain block stripped must hash to the pre-carrier sha **or** to the WATER world.js sha `36931793…` (the WATER build on demo323, which re-pins 1–2 and PIN-WATER bind). The carrier stays B-c's only world.js change. One blank line between the two blocks keeps the strip byte-exact.
4. **atmo-111 (not edited, flagged):** "no water surface outside delta" samples only (8, 8). It still passes because every Arrival is guarded land. Its label is now narrower than the world, so the consumer may want to re-word it.

## Test evidence
- **Assets:** the clone lacked the generated package. `build3.py --lite` regenerated `assets/3039/` on demo323, and later `assets/3046/` on demo324. Page outputs were sha-identical before and after, on the unedited tree. The hub was not used.
- **Baseline (demo327 = demo323 copy, before any edit):** **3944 passed, 0 failed.**
- **First composition (on demo323), before exo moved:**
  - Pristine demo323: **3943 passed, 7 failed**. PIN-WATER-1..5 failed as pre-registered, plus the two sha re-pins (P10 / P9), which fail on any tree whose world.js predates the change. **PIN-WATER-6 GUARD held.**
  - demo327: **3950 passed, 0 failed** on two runs.
- **Final composition (on demo324, exo `f32b318`):**
  - **Pristine demo324** (a copy with assets/3046, removed before commit): **3953 passed, 7 failed**.
    - Fail-on-baseline set: **PIN-WATER-1, 2, 3, 4, 5**, plus P10 / P9 (the sha re-pins).
    - Guards held: **PIN-WATER-6**, **PIN-GRAIN-10** and **PIN-BA3-3** (both under the re-pins), and PIN-BA3-FB.
  - **demo327:** run 1 **3960 passed, 0 failed**; run 2 **3960 passed, 0 failed**.
- **Rule 10:** the item's own unit section (PIN-WATER-1..6) is green in-suite on demo327. PIN-WATER-5 itself asserts that 1–4 and 6 are green.
- **Syntax:** `node --check` is clean on world.js, game3.js, test3.mjs, ba3-pins.mjs, grain-pins.mjs and `_built_module3.mjs`.

## Corrections during the build
1. **Direction change mid-build.** The first design (EE 3044 brief) kept water to Delta's river, to avoid superseding atmo-111. Will's "oceanic water." (EE 3045) arrived before any code, so the note was rewritten for the realm-edge sea and the pins were amended in place (PIN-WATER-3 / PIN-WATER-5 wording, named in the note).
2. **PIN-WATER-6 failed on pristine at first.** My guard demanded river cells in each pinned Delta chunk, but chunk (3, 1) has none as shipped. It now requires a non-zero total. That was a fault in my pin, not the code.
3. **Exo moved to `f32b318` (demo324, B-c grains) mid-build.**
   - The tree was re-derived as demo324 + the WATER delta by a 3-way merge (base demo323): `game3.js` was clean.
   - `world.js` had adjacent insertions at one anchor; both blocks were kept whole, grain then sea.
   - `test3.mjs` re-pin labels were combined, B-c clause first, then WATER.
   - `ba3-pins.mjs` gained the WATER clause riding B-c's carve-out.
   - PIN-GRAIN-10 then needed the named re-pin 3 above.

## Queued producer MRs (earlier in log order, not yet on exo)
- **`ee3007-m2-batch1` (demo325) and `ee3007-cand-legs-1` (demo326)** are not on exo, so they are **not composed into this tree**; composing them is the consumer's act.
- Trial 3-way merges of their deltas onto this item's first tree showed WATER overlap of **adjacent insertions only**:
  - the game3 `washHandsArmed` area, against demo325
  - the test3 tail append
  - the sha re-pin pair
- Both sides keep whole. Their other conflicts are against exo's own BA-3 and B-c, not WATER.

## Flags for the consumer and Will
- **Unseen render.** There is no browser at producer level, so all values are DERIVED and unseen. Needs a playtest:
  - the shoreline and cliffs
  - the sea colour (deep = river deep 50% toward the S-WATER anchor at 55% value)
  - the shimmer speed and amplitude
  - the night sheen
  - swimming feel (float depth, kick, ×0.6 pace)
  - the camera on deep-water floors when the fox is not swimming (only possible while flying)
- **Which realms are seas** (delta / willow / halycon) is DERIVED. One table row adds or removes a realm. Nova Prime is deliberately dry.
- **Monsters:** the scroll-open spawn (`placeOk`) can still place a surface thing on a sea cell, where it stands but cannot walk deeper. This is named as a follow-up, not hidden.
- **Underwater:** there is no underwater fog or tint. The swimmer's eyes stay above the plane by design.

## Gates
- **Jenkins e2e and stress rung 4 are BLOCKED by name** at producer level. They are not green and not absorbed; the consumer runs the gate.
- No browser automation was used anywhere.
- This seat did no staging, no stamping, no awsbox and no merge. The branch was pushed only; nothing was force-pushed.
