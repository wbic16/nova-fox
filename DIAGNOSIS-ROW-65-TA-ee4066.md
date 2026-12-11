# DIAGNOSIS: ROW-65-TA (EE 4066 port of EE 3272) — Procedural voxel grains, the missing taste→shape leg

- **Producer:** producer seat, serial run EE 4066 (true EE 3885-3887).
- **Tree:** `builds/demo369` (current exo head, live demo369, `NF_SHIP_EE:3884`).
- **Branch:** `ee4066-row65-ta`, off origin/exo `040b58fd5ac23a9b918d2720a21f0d7d23d0fd03` (the EE 3884 stamp commit).
- **Method:** port of the EE 3272 producer branch `ee3272-row65-ta` @ b7d8962 (mechanism commit 8da103f, demo356) onto demo369 by exact-string splice (every replacement asserted in port.py). Mechanism, constants and sites unchanged; comment tags read EE 4066.

## Starting state: not already complete (verified this run)
- Census row 65: NOT, missing exactly Ta. In demo369 at base there was no shape rendered from the packing class: the search for any Ta/shape mechanism on the grain surface (R65 / grainPlate / packingShape) found nothing in game3.js, world.js or test3.mjs — `sandGrainPacking` was read only by the carrier's offset choice and the To edge in `stepGrains`, and the only visible grain output was the uniform glint colour lift (a colour, not a shape). Port proceeded.

## The leg (GROK-1C terms)
- **Pure law (game3.js GRAIN-TA block, :4426-4598, placed immediately before GRAIN-CARRIER-BEGIN):** `GRAIN_PLATE_SIDE_MIN` 0.25 (:4448), `GRAIN_PLATE_SIDE_MAX` 0.8 (:4449), `GRAIN_PLATE_STEPS` 4 (:4450), `grainPlateMeasure` :4451 (measure = 1 - GRAIN_MOBILITY[pack], the same number that drives the drift), `grainPlateSide` :4455 (MIN + (MAX-MIN) x measure: class 0 loose 0.25, class 3 packed 0.80), `sandGrainPlateAt` :4459 (a plate exactly where `sandGrainGlintAt` glints, sized by that cell's `sandGrainPacking`), `grainPlateVerb` :4462 / `grainPlateStep` :4466 — verbs exactly FILL / SHRINK (HOLD at rest) of GROK-1C's five, each transition in exactly 4 steps of the carrier's 120 ms cadence. Family **ANGULAR** (hold, guard, measure): a flat square plate. No sixth verb, no new class, no new colour.
- **Renderer:** `grainPlateCellsOf` :4479 (standing sand top-face cells only — set glass excluded, no platform/roof above sand), `createGrainPlates` :4501 (ONE THREE.Mesh of flat quads named `grain-plates`, Lambert-lit with the DARK-BASE floor, coloured in the carrier's own S-EARTH glint weights `xsGrainW`), `stepGrainPlates` :4530 (120 ms gated; rescans the 5x5-chunk carrier window; plates FILL where a glint arrives and SHRINK where one leaves; at rest no writes, no upload), `grainPlateStats` :4593.
- **Wiring:** frame loop :21348 calls `stepGrainPlates(now);` immediately after `stepGrains(now);`; play hook :22710 `grainPlates: () => grainPlateStats()`.
- **Player path:** stand on or look at sand in any realm — every glinting cell wears a plate sized by its packing class: loose sand shows small flecks the wind keeps carrying (FILL downwind, SHRINK upwind, ~0.5 s each), packed sand shows broad plates that never move. The shape tells the player which ground is loose before they step on it — the same distinction the To voice (A9) sounds under the paws.
- **Scope held:** SHAPE half only — no colour change (plate colour is the carrier's existing S-EARTH weights, Sm untouched), no sound (playGrainVoice untouched), no light change. world.js untouched: the law lives in game3.js, exactly as the EE 3272 original decided (world.js stands byte-exact under its standing guards).

## Deviations from the EE 3272 original (all named)
1. Comment tags read EE 4066, not EE 3272; mechanism, constants, sites unchanged.
2. Fail-on-baseline tree is demo368 (demo369's predecessor) instead of demo345, per the serial-run template: the in-tree B check runs the pins against demo368 (PIN-GRAIN-TA-1..7 FAIL by name there).
3. PIN-GRAIN-TA-W is adapted in substance, not in name: the original checked world.js byte-identical to demo345's, which cannot hold on demo369 — its world.js carries later unrelated changes (BOSS-IMMUNITY EE 4013 restoration and SEAS-IN-EVERY-REALM EE 3454, both already shipped in demo369) and demo368's world.js predates both. The adapted W guard holds the substance: world.js carries no plate code in either tree, the plate law lives in game3.js's GRAIN-TA block, and no world.js byte guard is re-pinned. It passes on the baseline tree too.
4. The EE 3272 play screenshots / play script (nova-fox-restructure/row65-ta-ee3272/) are not re-created at producer level (no browser automation); see F-R65-NO-PLAY.

## Test evidence
- Baseline (pristine demo369 at base): **4182 passed, 0 failed**.
- Ported: **4191 passed, 0 failed, x2 runs** (+9: PIN-GRAIN-TA-1..7, PIN-GRAIN-TA-B, PIN-GRAIN-TA-W — all ok in both runs). Standalone `node grainta-pins.mjs .` on demo369: 7 passed, 0 failed.
- Fail-on-baseline: standalone pins against demo368: 0 passed, 7 failed (PIN-GRAIN-TA-1..7 FAIL by name). Full ported suite in demo368 (ported test3.mjs + grainta-pins.mjs + demo369-only pins modules supplied): PIN-GRAIN-TA-1..7 FAIL by name, PIN-GRAIN-TA-B ok, PIN-GRAIN-TA-W GUARD PASS; totals 4118 passed / 73 failed — the other failures are cross-tree noise (demo369-only items demo368 predates: rows 124/102/31/66/B1/14/12, boss-immunity, rift-retreat, EE 3454 seas). demo368 restored byte-clean afterwards (git status 0).
- `node --check` clean: game3.js, test3.mjs, grainta-pins.mjs, _built_module3.mjs. build3.py py_compile clean; `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3884 exactly once in each of game3.js, index.html, _built_module3.mjs, lite.html — unstamped.

## Flags
- F-R65-NO-PLAY: not played at producer level (no browser automation); consumer e2e read is: stand on Nova sand, read the plates against the packing classes via the `grainPlates` hook, watch loose flecks FILL/SHRINK as the wind carries the field and packed plates hold.
- DERIVED items (from EE 3272, unchanged): ANGULAR as the grains' family; side bounds 0.25 / 0.8; 4-step FILL/SHRINK pace; plate cap 2048; lift 0.004; opacity 0.85.
