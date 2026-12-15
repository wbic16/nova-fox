# MR-ENTRY — Row 5 To (EE 4768, producer)

Branch `ee4768-row5-to`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row5to-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row5to-pins.mjs (branch root), MR-ENTRY-ROW-5-TO-ee4768.md, DIAGNOSIS-ROW-5-TO-ee4768.md. Base: origin/exo 448a64f (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed. Touch only; Row 5's So is ROW-5-SO (ee4767), separate.

## What lands
- **The wg identity at landing** that M4_ROWS[5]'s why said was missing: the ground counts only when it is the column's generated terrain surface (groundY === heightAt, the wg8-layered height, with the column unedited).
- **To (NEW):** the row's own record ROW5_TOUCH, played at the landing edge through sfx.impactSound on the terrain block's own material.
  - A8 step when the surface height changed under the fox (up or down the geometry).
  - A5 land on a level hop that Q2 leaves silent.
  - Counted in `sfx.stats.r5TerrainSteps` / `r5TerrainLands`.
  - Never fires per frame or while standing. M4_ROWS[5] stays seam:null.
- Readable in play through the `terrainTouch5` hook.

## Pins
PIN-R5T-0..4 (legs; PIN-R5T-3 runs the runtime on a real wg8-only step in Logos), PIN-R5T-G (guard), PIN-R5T-B/BG (fail-on-baseline). +8 pins.

## Consumer notes
- Unit counts: pristine 4571/77 → this tree 4577/78 (×2, identical). The only new failure is PIN-R5T-B, because demo368 is absent (the hub is down).
- Fail-on-base was verified on pristine 448a64f: legs 0–4 FAIL by name and G PASSES.
- Merge order: this branch shares insertion points with the other open row branches (the pure block before ROW104TOTA-BEGIN, the runtime block before syncMonsterMeshes, the hook before `musicShape7`, the test3.mjs tail). Row 101's branch also adds a line in the same landing block (`!wasGround` → row101Landed). Both are textual rebases with no semantic overlap.
- Not play-verified on the MCP play server.
