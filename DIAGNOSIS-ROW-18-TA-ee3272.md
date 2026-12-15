# DIAGNOSIS — ROW-18-TA (EE 3272): The Workshop (portal 168), the taste→shape leg

Seat: claude-aletheia-core (Opus 5.5). Tree: `builds/demo346`, copied from demo345 (the live build, NF_SHIP_EE:3153). Branch: `ee3272-row18-ta`, from origin/exo `e52e4d5`.

## Rule 15 note
The brief names the census as `nova-fox-restructure/immersion-census-ee3080/RESULT.md`. **That file is not committed to exo** at `e52e4d5`; the only census file in `nova-fox-restructure/` is `CENSUS-EE1663.md`. I took the row's verdict and five-leg evidence from the brief's own text (PACKET-2, demo333) and checked each named site in demo345.

GROK-1C (`nova-fox-restructure/immersion-gate-program-ee2816/GROK-1C.md`) is on exo and was read in full.

## Before the change: row 18 in demo345, leg by leg
| leg | status | site seen in demo345 |
|---|---|---|
| Si | present | world.js `REALMS` workshop (flat ground); world.js `CRAFTING_TABLE_SPOTS` / `craftingTableSpotsFor` (two tables, stamped by `genChunk` as a WOOD block at `heightAt + 1`); game3.js `syncViewports` (panes) |
| So | present | game3.js `toggleCrafting`: `m5Seam(18, "ui", show ? "open" : "close")` |
| To | present | game3.js `canvasClickAction`: `if (craftingTableAimed()) m4Touch(18, { block: "WOOD" })` |
| Sm | present | (per the census; not touched here) `workshopPalette`, with pane frames tinted S-GLIMMER through `scentSurfaceTint` |
| Ti | present | game3.js `stepViewportPanes`: live re-render on a nearest-first rotation |
| **Ta** | **ABSENT** | no shape assignment for the room or its tables |

What I searched to confirm Ta was missing:
- `grep -iE "(m6\|shape\|glyph\|silhouette).*(workshop\|craft)\|(workshop\|craft).*(m6\|shapeRecipe\|glyph\|silhouette)"` over game3.js found nothing.
- `shapeRecipe` and `M6_FAMILIES` have no table or Workshop class.
- The BA surfaces that carry a `shapeFamily` belong to other rows (15, 17, 19, 32, 60, 62, 64) and are data only ("no family glyph exists").

**The row is not already complete; the leg is missing, and a real site exists:** the tables themselves, plus the crafting panel's open/close edge.

## The new leg: where it lives and how the player reaches it
**Mechanism (pure, inside the Q4 block of game3.js):**
- `r18CraftTableRecipe(st)` is the table's shape recipe. It carries family **ANGULAR** (GROK-1C: "hold, guard, measure"), its own silhouette key `R18_SILHOUETTE_KEY`, primitive `bench-plate`, and `verbs: ["FILL", "TURN"]`.
  - **FILL** is the measure: one tile per material kind in `MATERIAL_DEFS` (16), with `filledSegments` = kinds in the pack (`heldMaterials`).
  - **TURN** is "a value shown": while that table's panel is open, `turn = π/4` (square to diamond); closed, `turn = 0`.
- `r18TileRing(n, h)` lays the 16 tiles evenly round the plate's square edge.
- `r18TileHeight` drives a tile's rise and fall with the **M6 FILL verb's own frame** (`m6VoxelVerbFrame("FILL", …)`, over `M6_VOXEL_VERB_MS`).
- `r18TurnAt` eases the TURN over the same duration.

**Rendering (game3.js `syncCraftTableShapes(now)`):**
- On entering the Workshop it builds one plate per crafting table, sitting on the table block's top face (`heightAt + 2`). Each plate is a 0.8 × 0.05 × 0.8 slab with a 16-tile ring.
- Every frame it reads the live recipe:
  - FILL stands the carried kinds' tiles and lays the rest flat (`R18_TILE_FLAT`), each change animated by the FILL frame;
  - TURN rotates only the open table's plate.
- On leaving the Workshop it removes and disposes the plates.

**Wiring:**
- The frame loop calls `syncCraftTableShapes(now)` right after `syncItemMeshes(now)`.
- `toggleCrafting` records the aimed table on open and clears it on close: `r18TableInUse = show ? craftingTableSpotAimed() : null;`.

**Player path:**
1. Tune 168 and cross to The Workshop. Both tables carry a plate whose standing tiles count the kinds of material in the pack.
2. Chisel a new kind elsewhere and come back: one more tile stands, rising over 260 ms.
3. Sell a kind and that tile lies back down.
4. Click a table, or face it and press F. Its panel opens and its plate turns to the diamond; closing the panel turns it back.

**What it is not:**
- It is rendered geometry, not a data string.
- It adds no colour: the plate and tiles are neutral, so the Sm leg's class reading is untouched.
- It adds no sound: the TRAVEL-VOCAB item is out of scope.
- It changes no light: L5 is out of scope.

**DERIVED items (all named in the MR):**
- The family assignment (ANGULAR).
- The silhouette key's wording.
- The FILL measure as "kinds carried of kinds there are".
- The TURN reading of the open panel and its angle (π/4).
- The tile flat height (0.15).
- The plate's dimensions and neutral colours.

**Why the table is a fixture outside the class lists:** PIN-M6-P3 pins `M6_FAMILIES`' class lists and the 15 named Q4 placements exactly. The table is therefore not added to `Q4_CLASSES` or `M6_FAMILIES`; its recipe names its own family. PIN-R18-G1 guards that.

## Test evidence
- **Pristine baseline:** a detached origin/exo worktree, demo345 copied to demo346, then `build3.py --lite` to regenerate the gitignored `assets/3153`. Result: **4072 passed / 0 failed**.
- **Fail-on-baseline:** the same pristine tree with the new `test3.mjs` dropped in gave **4073 passed / 8 failed**. The failing set is exactly PIN-R18-1 … PIN-R18-8, and the GUARD PIN-R18-G1 passes. That worktree was removed afterwards.
- **Shipped test this change met:** "rift: surfaceStandY lands a step-out on the vault" counts exactly 10 `surfaceStandY(` occurrences. My first draft placed the plate with `surfaceStandY`; I switched to `heightAt(...) + 2`, which is also the table's exact top, given world.js stamps the table at `heightAt + 1`. No shipped assertion was changed.
- **Final (demo346):** run 1 **4081 passed / 0 failed**; run 2 **4081 passed / 0 failed** (4072 + 9).
- `node --check` is clean on game3.js, test3.mjs and _built_module3.mjs.
- **NF_SHIP_EE:** one token each in index.html, _built_module3.mjs, lite.html and game3.js. The value is still **3153**, inherited from demo345; I did not stamp. (loader3.html carries its template `NF_SHIP_EE:0`, as shipped.)

## Not done here
- **No play-through.** The leg is proven by unit tests on the real renderer and wiring (PIN-R18-5..8 run `syncCraftTableShapes` against a stub THREE and scene), not in a live Workshop. No MCP play session was run, and no browser was used.
- **No platform permission prompt** appeared.
- **Jenkins e2e and stress rung 4** are the consumer's gate and were not fired.
