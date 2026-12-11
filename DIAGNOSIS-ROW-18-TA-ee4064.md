# DIAGNOSIS: ROW-18-TA (EE 4064 port of EE 3272) — The Workshop (portal 168), the missing taste→shape leg

- **Producer:** producer seat, serial run EE 4064 (true EE 3880–3883).
- **Tree:** `builds/demo369` (current exo head, live demo369, `NF_SHIP_EE:3879`).
- **Branch:** `ee4064-row18-ta`, off origin/exo `d02428caad2ed0ec9f2c1b12bea0bd2a26a154a9` (the EE 3879 stamp commit).
- **Method:** port of the EE 3272 producer branch `ee3272-row18-ta` @ 0dc116b3 (mechanism commit 504e8d6, demo346) onto demo369 by exact-string splice (every replacement asserted in port.py). Mechanism, constants and sites unchanged; comment tags read EE 4064.

## Starting state: not already complete (verified this run)
- Census row 18: NOT, missing exactly Ta. In demo369 at base there was no shape assignment for the Workshop or its crafting tables: the grep for any Ta/shape mechanism on the Workshop surface (crafting-table silhouette key / shape verb) found only other rows' M6 shape work (monsters, hardcore, atmosphere, BA surfaces); `shapeRecipe`/`M6_FAMILIES` carry no table or Workshop class, and nothing named R18/ROW-18 existed in game3.js, world.js or test3.mjs. Port proceeded.

## The leg (GROK-1C terms)
- **Pure recipe (game3.js Q4 block, :1297–1355):** `R18_SILHOUETTE_KEY`, `R18_TURN_OPEN` (π/4), `R18_TILE_FLAT` (0.15), `r18CraftTableRecipe(st)` :1307 — family **ANGULAR** ("hold, guard, measure"), primitive `bench-plate`, verbs exactly ["FILL","TURN"] of GROK-1C's five; `r18TileRing`, `r18Since`, `r18TileHeight` (driven by the M6 FILL verb's own frame, `m6VoxelVerbFrame("FILL", …)`), `r18TurnAt`.
  - **FILL** is the measure: one tile per material kind in MATERIAL_DEFS (16); `filledSegments` = kinds in the pack (`heldMaterials`).
  - **TURN** is a value shown: while that table's crafting panel is open, `turn = π/4` (square → diamond); closed, 0.
- **Renderer (game3.js, before toggleCrafting):** `r18TableInUse`, `r18Dispose()`, `syncCraftTableShapes(now)` :8524 — builds one plate per crafting table on the table block's top face (`heightAt + 2`) on entering the Workshop, a 0.8 × 0.05 × 0.8 slab with a 16-tile ring; every frame FILL stands the carried kinds' tiles (animated by the FILL frame) and TURN rotates only the open table's plate; on leaving the Workshop the plates are removed and disposed. Rendered geometry, never data-only.
- **Wiring:** `toggleCrafting` :8579 records the aimed table on open and clears it on close (`r18TableInUse = show ? craftingTableSpotAimed() : null;`); the frame loop calls `syncCraftTableShapes(now);` immediately after `syncItemMeshes(now);`.
- **Player path:** tune 168, cross to The Workshop — both tables carry a plate whose standing tiles count the material kinds in the pack. Gain/sell a kind and a tile stands/lies down over 260 ms. Click a table (or face it and press F): its panel opens and its plate turns to the diamond; closing turns it back.
- **Scope held:** SHAPE half only — no colour added (plate/tiles neutral, Sm untouched), no sound (travel-sound untouched), no light change (L5 untouched). The table is a fixture outside `Q4_CLASSES`/`M6_FAMILIES` (PIN-M6-P3 pins those lists exactly); GUARD PIN-R18-G1 holds that.

## Deviations from the EE 3272 original (all named)
1. Comment tags read EE 4064, not EE 3272; mechanism, constants, sites unchanged.
2. Pins ride inline in test3.mjs exactly as the EE 3272 original carried them (PIN-R18-1..8 + GUARD PIN-R18-G1); no separate pins file — the original had none.
3. Fail-on-baseline tree is demo368 (demo369's immediate predecessor) instead of demo345, run as the full ported test3.mjs (plus demo369-only pins modules it imports) against demo368: PIN-R18-1..8 FAIL by name, GUARD PIN-R18-G1 PASS — exactly the expected set. The run's other failures (66 total, 4116 passed) are cross-tree noise: demo369's suite pins demo369-only items (rows 124/102/31/66/B1/14/12, boss-immunity, seas EE 3454) that demo368 predates; none is a Row 18 assertion. demo368 was restored byte-clean afterwards (git status 0).
4. The pure block is spliced immediately before the ROW124 block inside Q4 (the EE 3272 original sat after m6SwiftTravel at the then-end of Q4); same Q4 placement class, all Q4-extracted pins pass.

## Test evidence
- Baseline (pristine demo369 at base): **4173 passed, 0 failed**.
- Ported: **4182 passed, 0 failed, ×2 runs** (+9: PIN-R18-1..8, PIN-R18-G1 — all ok in both runs).
- `node --check` clean: game3.js, test3.mjs, _built_module3.mjs. build3.py py_compile clean; `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3879 exactly once in each of game3.js, index.html, _built_module3.mjs, lite.html — unstamped.

## Flags
- F-R18-NO-PLAY: not played at producer level (no browser automation); consumer e2e read is: cross to the Workshop (168), read the plates' standing tiles against the pack, open a table's panel and watch that plate turn to the diamond, close and watch it return.
- DERIVED items (from EE 3272, unchanged): ANGULAR as the tables' family; the silhouette key's wording; FILL read as "kinds carried of kinds there are"; TURN read as "this table's panel is open" at π/4; the tile flat height 0.15; the plate's dimensions and neutral colours.
