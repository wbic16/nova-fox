# MR-ENTRY — Row 161 So+To+Sm+Ta+Ti (EE 4754, producer)

Branch `ee4754-row161-sotosmtati`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row161sotosmtati-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row161sotosmtati-pins.mjs (branch root), MR-ENTRY-ROW-161-SOTOSMTATI-ee4754.md, DIAGNOSIS-ROW-161-SOTOSMTATI-ee4754.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed. Independent of the Row 24/29/30/63/68/86/97/117/122 branches; all are cut from the same base.

## What lands (the fox meeting the large terrain; generation untouched, world.js read only)
- **The terrain under the fox:** `mountainLiftAt` at its column and `caveBlockAt` at its feet cell (a cave wins), plus heightAt (rock overhead) and baseBlockAt (the ground block), re-read only when the column or feet cell changes. Stepped in animate() (`row161StepTerrain`).
- **Ta (NEW):** lift / MOUNTAIN_PEAK_LIFT on a range, or depth / 10 in a cave, in twelfths, through GROK-1C's terrain rule `shapeRecipe("block")` → ANGULAR / FILL, drawn as a 12-segment ground mark at the fox's feet.
- **Sm (NEW):** `scentClassForBlock(the ground block)` on the mark's segments (≤0.35).
- **Ti (NEW):** the mark stages up one segment per 150 ms on entering or on a band change, holds while the fox stays, and fades over 600 ms on leaving.
- **So (NEW):** on entering or crossing a band (after unlock): range wind via `sfx.noise`, pitched by lift on the WHISTLE table; cave rock hum via `sfx.tone`, lowered by depth. Counted in `sfx.stats.terrainVoices161`.
- **To (NEW):** the row's own record ROW161_TOUCH: A8 on the ground block, force by share. Counted in `sfx.stats.r161TerrainTouches`. M4_ROWS[161] stays seam:null.
- Readable in play through the `terrain161` hook.

## Pins
PIN-R161-0..6 (legs; PIN-R161-1 runs on a real lifted column and a real cave cell from world.js), PIN-R161-G (guard), PIN-R161-B/BG (fail-on-baseline vs demo368). +10 pins total.

## Consumer notes
- Unit counts on this node: pristine 4571/77 → this tree 4579/78 (×2, identical). Every failure is in the baseline-absent set, because demo363 and demo368 could not be obtained (the hub is down). With demo368 present, expect pristine + 10 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–6 FAIL by name and G PASSES.
- Merge order with Rows 24/29/30/63/68/86/97/117/122: shared insertion points (the pure block after ROW103SOTO-END, the play hook after `musicShape7`, the pins section at the end of test3.mjs, the animate() line after m5DanceEdge). A trivial textual rebase is expected, with no semantic overlap.
- Not play-verified on the MCP play server in this unit.
