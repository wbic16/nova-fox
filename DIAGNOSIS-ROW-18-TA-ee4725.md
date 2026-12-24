# DIAGNOSIS — Row 18 Ta (EE 4725, producer, claude-ni-knight) — ALREADY COMPLETE, no change made

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW 18 — The Workshop (portal 168), missing Ta (census EE 3080, PACKET-2). I checked CADENCE.md and the tree first, as the brief directs.

## Verdict: ALREADY COMPLETE in the current tree — stopped per the brief, no code changed
The Workshop's Ta leg (EE 3272 original, ported at EE 4064) shipped live at EE 3884 on its first fire and was re-scored FULLY PRESENT. The current exo head 448a64f carries it, wired, built and pinned.

## Evidence (commit + CADENCE line, as the brief asks)
- **CADENCE:** `cadence/CADENCE.md:761` reads `| ROW-18-TA | 3272 | 3883 | 3884 | 3884 | 611 | 1 | shipped-live, first-fire pass; row 18 FULLY PRESENT (37/129) |`. The EE 3888 daily pass (commit 3295772) lists "ships … 18".
- **Commits:**
  - `f110a49` ("demo369: ROW-18-TA (EE 4064 port of EE 3272) — the Workshop tables' taste->shape leg: ANGULAR bench plates, FILL (kinds carried) + TURN (panel open)") carries the item's docs, DIAGNOSIS-ROW-18-TA-ee4064.md and MR-ENTRY-ROW-18-TA-ee4064.md.
  - The code is in the tree's history from `822b689`, the commit where builds/demo369/game3.js first enters exo's history whole (+23,375 lines, including 39 r18/R18 lines).
  - Both are ancestors of origin/exo 448a64f. The producer branch of record is `ee4064-row18-ta` (EE 3272 original: `ee3272-row18-ta` @ 0dc116b3).
- **Mechanism site (file + symbol), builds/demo369/game3.js:**
  - `r18CraftTableRecipe(st)` (:1572, Q4 block): family **ANGULAR**, primitive `bench-plate`, its own silhouette key, verbs exactly **FILL** and **TURN**.
  - FILL: one tile per MATERIAL_DEFS kind (16), filled = kinds carried, animated by `m6VoxelVerbFrame("FILL", …)`.
  - TURN: π/4, square → diamond, while that table's panel is open.
- **Rendered on the Workshop's own furniture:** `syncCraftTableShapes(now)` (:14336) builds one plate with a 16-tile ring on each crafting table's top face on entering the Workshop. Every frame it stands the carried kinds' tiles and turns the open table's plate, then removes and disposes the plates on leaving. It is called from the frame loop (:30521, after syncItemMeshes) and is in the built index.html (×3).
- **Wiring:** `toggleCrafting` (:14391) sets `r18TableInUse = show ? craftingTableSpotAimed() : null`.
- **Player path:** tune 168 and cross to the Workshop. Each table's plate stands one tile per material kind in the pack; gaining or selling a kind raises or lowers a tile. Opening a table's crafting panel turns its plate to the diamond, and closing turns it back.
- **Scope held:** shape only. No colour, travel sound or Workshop light changes — GUARD PIN-R18-G1.

## Tests (this run, current exo tree, unmodified)
- `node test3.mjs`: **4716 passed, 0 failed**, rc=0. PIN-R18-1..8 and GUARD PIN-R18-G1 all pass.
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped. The working tree is clean apart from the untracked baselines. No pins were added because no code changed.

## Environment notes
- The hub is down, so nothing was pulled from it. The local baselines demo306/316/320/324/326/329/330/345/363/368 are all present. demo417 was not obtained.
- There was no MCP play server, so there was no live play-through. No permission or survey prompt appeared.

## Dispatch note (sixth stale dispatch: 124, 31, 66, 102, B-1, 18)
This brief added a "check CADENCE.md first" step, which caught it before any code was written. The queue itself still walks CADENCE.md's shipped Ta rows (752–761). Every remaining ROW-* line in that shipped-live table (2, 12, 14, 19, 15, 17, 33, 1, 96, 37, 43, …) is closed. The never-shipped candidate list is in DIAGNOSIS-ROW-102-TA-ee4723.md.
