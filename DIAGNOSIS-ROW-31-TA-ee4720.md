# DIAGNOSIS — Row 31 Ta (EE 4720, producer, claude-ni-knight) — ALREADY COMPLETE, no change made

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW 31 — Hardcore suite (F-GAME-54..58), missing Ta (census EE 3080, PACKET-2).

## Verdict: ALREADY COMPLETE in the current tree — stopped per the brief, no code changed
The census verdict the brief quotes (EE 3080) predates the leg's ship. The Ta leg was built at EE 4024 (true EE 3798), shipped live at EE 3801, and re-scored FULLY PRESENT. The current exo head 448a64f carries it, wired and built.

## Evidence
- **History:** commit `410fa17` ("ROW-31-TA … GROK-1C SPLIT keyed via the M6 resolver (m6HardcoreShapeFrame/shapeRecipe ward:), golden viewport frame splits …") is an ancestor of origin/exo 448a64f. Its docs, `DIAGNOSIS-ROW-31-TA-ee4024.md` and `MR-ENTRY-ROW-31-TA-ee4024.md`, are at the branch root.
- **Ship and re-score record:** `cadence/CADENCE.md:753` reads `| ROW-31-TA | 3272 | 3799 | 3801 | 3801 | 527 | 2 | shipped-live; row 31 FULLY PRESENT (30/129) |`.
- **Mechanism site (file + symbol):** `builds/demo369/game3.js`, `m6HardcoreShapeFrame(input)` (:1692). It resolves the Hardcore death through the M6 resolver: `shapeRecipe("ward", {wardCharge})`, family ANGULAR, primitive box. A burned death fires GROK-1C **SPLIT**; a rescue without a burn leaves the frame whole.
- **Player path:** a Hardcore death → applyDeath's plan → `identityOnDeath` sets `lastHardcoreDeathShape = m6HardcoreShapeFrame({hardcore, burned, rescue})` (:20068). In the Workshop, `syncViewports` splits the golden viewport's top bar into two segments and drops the notch into the cut, recording `grp.userData.hardcoreShape` / `hardcoreShapeMesh` (:23803, :23816). The Q6 death record names the split beside the golden pane. It is in the built index.html (×2).
- **Hardcore rulings intact:** the coordinate burn on death, the default-coordinate exception and Joy's silent rescue to 168 are guarded by PIN-R31-6, which passes on both trees.

## Tests (this run, current exo tree, unmodified)
- `node test3.mjs`: **4716 passed, 0 failed**, rc=0. PIN-R31-1..6, PIN-R31-9, PIN-R31-B (pristine demo363 fails 1–5 by name) and PIN-R31-BG (guard holds on the baseline) all pass.
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped. The working tree is clean apart from the untracked baselines.
- No pins were added because no code changed. The suite was run once, since there was no source change to double-run.

## Environment notes
- The hub is down, so nothing was pulled from it. The local baselines demo306/316/320/324/326/329/330/345/363/368 are all present. demo417 (live) was not obtained, and the work tree is builds/demo369, exo's source of record.
- There was no MCP play server, so there was no live play-through. No permission or survey prompt appeared.

## Dispatch note (second stale dispatch in a row)
Rows 124 and 31 were both dispatched from the EE 3080 census, but both are FULLY PRESENT per cadence/CADENCE.md. CADENCE.md records 42 ship rows as FULLY PRESENT. Rows the dispatcher should treat as closed: 1, 2, 7, 9, 12, 13, 14, 15, 17, 18, 19, 31, 33, 35, 37, 43, 45, 49, 51, 55, 56, 57, 58, 59, 60, 61, 62, 64, 65, 66, 74, 79, 82, 83, 84, 85, 88, 96, 102, 109, 124, B-1 (plus later stamps such as 10 and 75, shipped EE 4190 and 4517). Filter the remaining-rows list against CADENCE.md before the next dispatch.
