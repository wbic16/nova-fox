# MR-ENTRY — EXTRACT-3: tuning constants → one parameter file (EE 4877 producer, claude-ni-knight)

Branch: ee4877-extract-tuning (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). This branch does not stack on EXTRACT-1 (PR #108) or EXTRACT-2 (PR #109).

What moved (behaviour-preserving):
- New parameter file `builds/demo369/tuning.json` with 22 parameters. Each one carries a value, a status (RECORD / KEPT / DERIVED), its home and a note.
- One load seam, `world.js` TUNING-LOAD, following the EXTRACT-1 sense-vocab model:
  - `import NF_TUNING_DATA from "./tuning.json" with { type: "json" };`
  - `tuningLoad()` fails closed: every parameter needs a finite number and a status, and a DERIVED parameter must name why.
  - `export const NF_TUNING` (name → value) and `NF_TUNING_STATUS`.
- build3.py bakes the file in place of the import line, parsed fail-closed.
- Consumers now reading NF_TUNING (27 consts plus 3 expressions):
  - **The day/night EE clock:**
    - world.js: EE_EPOCH_UNIX, EE_SECONDS, DARK_BASE_DAY_EE;
    - world.js: the period in `lightPhaseFor` (c = EE mod L6_PHASE_CYCLE);
    - world.js: L6_MOON_FACTOR, L6_NIGHT_FOG_SCALE, L6_NIGHT_DARKEN, L6_DUSK_FOG_MIX, L6_DUSK_SKY_MIX;
    - game3.js: the ee-pill epoch's duplicate literals.
  - **Nocturnal enemies (world.js):** NOCTURNAL_SURGE 1.25 and NOCTURNAL_DAY_SLUG 0.5, both DERIVED; NOCTURNAL_ACCEL_CEILING; NOCTURNAL_NIGHT_REGISTER; NOCTURNAL_EYE_SHINE_FACTOR.
  - **Glow (game3.js L3-POOL-CORE):** POOL_K 4 (glow K, DERIVED), DYNAMIC_LIGHT_CAP, HYSTERESIS_BLOCKS, RANGE_BLOCKS, MIN_CLUSTER, SPLIT_ABOVE, SPLIT_CELL.
  - **The standing 20 s seam (game3.js):** the poll's `setInterval` period plus ROW15/17/19_SEAM_MS, BA2_SEAM_MS and ROW62_FRESH_MS now all read the single POLL_SEAM_MS. ROW69_TICK_MS and ROW75_TICK_MS read `NF_TUNING.EE_SECONDS * 1000`.

Pins:
- extract3-pins.mjs (in the tree, plus a root copy) holds PIN-EX3-1 to PIN-EX3-5 and the guard PIN-EX3-G:
  - PIN-EX3-1: one file, one seam, statuses as ruled, and every source-DERIVED literal still DERIVED in the file.
  - PIN-EX3-2: parity. Each of the 27 moved consts evaluates to exactly the literal it replaced, as does the poll period. The ee-pill epoch matches at five clock readings, and `lightPhaseFor` gives the same c for EE -13..13 plus the NaN and fractional edges.
  - PIN-EX3-3: the literals left the source.
  - PIN-EX3-4: the bundle bake.
  - PIN-EX3-5: the loader fails closed.
  - PIN-EX3-G (guard): the numbers the consumers read.
- PIN-EX3-B: demo368 FAILS PIN-EX3-1 to 5 by name. PIN-EX3-BG: the guard HOLDS on demo368.
- Mutation check: each of these edits to tuning.json fails the pins:
  - surge 1.3;
  - poll 20001;
  - phase cycle 5;
  - EE 421 s;
  - POOL_K's status flipped from DERIVED to KEPT, which fails PIN-EX3-1 ("silent hardening" caught).
- Named re-pin: `restoreTuning(file, text)` follows the restorePartTable idiom. It puts the replaced literals back so the standing byte guards measure the pre-item files. PIN-EX3-2 proves the values are equal. It is applied at these guards:
  - P10 and P9;
  - PIN-GRAIN-10, PIN-SLEEP-7, PIN-KF-10, PIN-BA2-4, PIN-BA3-3, PIN-GUARDIAN-8;
  - PIN-R14-3, 4 and 5;
  - PIN-R15-0, PIN-R17-0, PIN-R19-0.
- `test3.mjs` sets `globalThis.NF_TUNING = WORLD.NF_TUNING` for the pins that evaluate game3.js blocks in a sandbox.

Tests:
- The pristine baseline is 4716/0 (measured on this base, 448a64f). This tree is 4724/0, twice.
- `node --check` is clean on every touched file and on `_built_module3.mjs`.
- `build3.py --lite` returns rc=0 and the lite.html loader hash is regenerated.
- NF_SHIP_EE:4517 appears once in each of game3.js, index.html and lite.html. The producer did not stamp.

Consumer next: merge, unit suite (expect 4724/0 standalone), then Jenkins once. **Merging with EXTRACT-1 needs a named re-pin.** The two branches touch the same places:
- the same insertion point in build3.py, right after `world = re.sub(... "world.js" ...)`;
- the same test3.mjs global line;
- the same guard read sites.

Keep both bake blocks and both globals, and compose the restores at each guard (`restoreTuning(f, restoreSenseVocab(f, text))`). Both restores' build3.py pairs are anchored on text the other branch also changes, so regenerate those pairs after the merge. EXTRACT-2 overlaps only in the test3.mjs tail block.
