# DIAGNOSIS — Row 65 Ta (EE 4726, producer, claude-ni-knight) — ALREADY COMPLETE, no change made

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW 65 — Procedural voxel grains, missing Ta (census EE 3080, PACKET-4). I checked CADENCE.md and the tree first, as the brief directs.

## Verdict: ALREADY COMPLETE in the current tree — stopped per the brief, no code changed
The grains' Ta leg (EE 3272 original, ported at EE 4066) was built at EE 3887, shipped live at EE 3889, and re-scored FULLY PRESENT. The current exo head 448a64f carries it, wired, built and pinned. It is exactly what this brief asks for: glint plates sized by the packing class, which FILL or SHRINK as the wind carries the field, drawn on the sand the player walks on.

## Evidence (commit + CADENCE line, as the brief asks)
- **CADENCE:**
  - `cadence/CADENCE.md:806` reads `| ROW-65-TA | 3272 | 3887 | 3889 | 3889 | 615 | 2 | shipped-live; row 65 FULLY PRESENT |`.
  - The earlier snapshot line :762 ("BUILT, MERGED ON EXO, NOT SHIPPED") was superseded by :806.
  - :870 cites the ROW-65 ship line at NF_SHIP_EE:3889.
- **Commits:**
  - `f5d65df` ("demo369: ROW-65-TA (EE 4066 port of EE 3272) — the grain field's packing class drawn as shape: ANGULAR plates on the sand surface, FILL / SHRINK …") carries the item's docs, DIAGNOSIS-ROW-65-TA-ee4066.md and MR-ENTRY-ROW-65-TA-ee4066.md. It is an ancestor of origin/exo 448a64f.
  - CADENCE records the code merged on exo at a5ddc19, and it stands in the tree.
  - The EE 3272 original is `ee3272-row65-ta` @ b7d8962 (mechanism 8da103f).
- **Mechanism site (file + symbol), builds/demo369/game3.js:**
  - The GRAIN-TA block sits before GRAIN-CARRIER-BEGIN.
  - `grainPlateMeasure` / `grainPlateSide` give plate side = 0.25 (loose) → 0.80 (packed), from 1 − GRAIN_MOBILITY[packing class].
  - `sandGrainPlateAt` (:7467) places a plate exactly where `sandGrainGlintAt` glints, sized by that cell's `sandGrainPacking`.
  - `grainPlateVerb` / `grainPlateStep` use GROK-1C **FILL / SHRINK** only. The family is ANGULAR.
- **Rendered on the grains' own surface:** `createGrainPlates` (:7509) builds one mesh of flat quads named `grain-plates` on the sand top faces, in the carrier's own S-EARTH glint weights. `stepGrainPlates(now)` (:7538) runs on the 120 ms carrier cadence: plates FILL where a glint arrives and SHRINK where one leaves. It is called from the frame loop right after `stepGrains(now)` (:30503). Play hook: `grainPlates` (:32016). It is in the built index.html (×2).
- **Player path:** stand on or look at sand in any realm. Loose sand shows small flecks that FILL downwind and SHRINK upwind as the wind carries them; packed sand shows broad plates that hold.
- **Scope held:** shape only. No colour, sound or light change, and world.js is untouched (PIN-GRAIN-TA-7, PIN-GRAIN-TA-W).

## Tests (this run, current exo tree, unmodified)
- `node test3.mjs`: **4716 passed, 0 failed**, rc=0. PIN-GRAIN-TA-1..7, -B (demo368 fails 1–7 by name) and -W all pass.
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped. The working tree is clean apart from the untracked baselines. No pins were added because no code changed.

## Environment notes
- The hub is down, so nothing was pulled from it. The local baselines demo306/316/320/324/326/329/330/345/363/368 are all present. demo417 was not obtained.
- There was no MCP play server, so there was no live play-through. No permission or survey prompt appeared.

## Dispatch note (seventh stale dispatch: 124, 31, 66, 102, B-1, 18, 65)
Every unit so far is a row with a `shipped-live … FULLY PRESENT` line in CADENCE.md. A one-line pre-dispatch filter would stop this:

`grep -E "^\| ROW-<row>-.*FULLY PRESENT" cadence/CADENCE.md`

If it matches, don't dispatch the row. The never-shipped candidate list is in DIAGNOSIS-ROW-102-TA-ee4723.md.
