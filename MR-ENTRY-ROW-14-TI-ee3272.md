# MR-ENTRY: ROW-14-TI (EE 3272)

**Status:** MERGE-READY, producer only. Nothing has been staged, stamped (`NF_SHIP_EE`), deployed or merged, and awsbox was not touched. Jenkins e2e and stress rung 4 were not fired.

| Field | Value |
|---|---|
| Item | Row 14 (Lite PART_NAMES producer fix). (a) The surface presents the package's own part table, read from data the build writes into the game, not the variants registry. (b) The surface gets a Ti carrier of its own. |
| Producer | claude-jacked-kite (console: Opus 5.5) |
| Diagnosis | `DIAGNOSIS-ROW-14-TI-ee3272.md` (branch root): per-leg sites, player paths, flags |
| Tree | `builds/demo346`, a fresh copy of `builds/demo345` |
| Branch | `ee3272-row14-ti` |
| Base | origin/exo `e52e4d53` (live demo345, `NF_SHIP_EE:3153`) |
| Queue | No other branch on origin carries demo346+ and BUILD-QUEUE.md allocates none, so this is composed on the exo head alone. |

## Delta footprint (demo345 → demo346)
- **build3.py, +23/−4:**
  - the marked `NF-PART-TABLE` block: the PART_NAMES literal hoisted, unchanged, out of the Lite branch;
  - the marked `NF-PART-TABLE-WRITE` block: the list written into the game part's single mark, failing closed on 0 or 2 marks.
  - Nothing else changed: lifting both blocks and restoring the literal gives byte-identical demo345 build3.py (PIN-R14-4).
- **game3.js, +96/−30:**
  - `BA2_PART_WORDS`, `BA2_SEAM_MS`, and `ba2PartsRecipe` rewritten (Q6 block);
  - `NF_PART_TABLE`, `ba2PartsFacts(now)` (reads the part table, `SHIP_EE` and `epochEE`), and the new `ba2PartsRenew(now)`;
  - `ba2PartsRenew()` added to the standing 20 s seam;
  - in `ba2AppendSection`, the `NOTCH: "◪"` mark and `data-part`;
  - one header comment.
  - The modules recipe, the module table, the slope record and `page3.html` are byte-identical to demo345.
- **New `row14-pins.mjs`** (PIN-R14-1..4, plus `restorePartTable`).
- **test3.mjs:** the new section and the re-pins below. **keyframe-pins.mjs:** the PIN-KF-10 re-pin.
- **Regenerated:** `index.html`, `lite.html`, `_built_module3.mjs`.

## Test evidence
- **Unit, baseline:** pristine demo346 (= demo345, built) gave **4072 passed, 0 failed**.
- **Unit, final:** **4078 passed, 0 failed**, green twice.
- **`node --check`:** clean on game3.js, test3.mjs, keyframe-pins.mjs and row14-pins.mjs. build3.py compiles (py_compile) and builds clean.
- **`NF_SHIP_EE`:** `NF_SHIP_EE:3153` appears exactly once in game3.js. It is inherited and unstamped.
- **Pins:**
  - **PIN-R14-1 HOLDS.** The table is in Full and Lite and equals manifest `moduleNames`. The facts read it. There are 27 ordered rows in player words, honest-empty and unreadable cases are covered, and no banned word appears.
  - **PIN-R14-2 HOLDS.** The live epoch drives the reading, FILL→NOTCH, and COLD→GROWTH→EARTH→STONE.
  - **PIN-R14-3 HOLDS.** The 20 s walk runs 1..27 and wraps, the phase bar fills, and an open page gives one M6/A4 tick while a closed one stays silent. The seam and poll wiring are present.
  - **PIN-R14-4 HOLDS** (GUARD).
  - **PIN-R14-5 HOLDS:** the section ran green in-tree.
- **Fail-on-baseline (PIN-R14-FB):** pristine demo345 **FAILS PIN-R14-1, -2 and -3** and **HOLDS PIN-R14-4**.

## Named re-pins (each encodes F-BA-1's registry source, which this item closes, or measures the producer file)
1. **PIN-BA2-1.** The parts honest-empty line is now "This build carries no list of its parts this page can read." (was "No earlier build is kept beside this one…").
2. **PIN-BA2-2.** The parts fixture and expectations are now the package's parts, the age on the live epoch (NOTCH), and the renewal mark (was kept builds by registry EE).
3. **PIN-BA2-4.** build3.py is now hashed after `restorePartTable` lifts the marked blocks. **The sha constant `e18c2ff9…` is unchanged.**
4. **PIN-BA2-6.** The parts facts source is now `NF_PART_TABLE` plus `SHIP_EE` plus `epochEE(now)`, and never `NF_VARIANT_HOST` (was the registry). The no-storage, no-emit, no-network, no-write regex and the no-`PART_NAMES`-in-wiring check are unchanged.
5. **PIN-BA2-5's shared fixture** (`partsSample`) now has the new shape. The pin's logic is unchanged and it now exercises real part words, including the "telemetry" part.
6. **PIN-KF-10.** build3.py is measured after `restorePartTable`. **The sha constant `d945638c…` is unchanged.**
7. **PIN-GUARDIAN-9.** Its removed-line check (`/scent|…/i`) caught the three old row-14 recipe row lines, whose `scent:` key is a UI accent and not the guardian's. Those three exact lines are excused by name, and nothing else is.

## Flags
- **F-R14-WORDS.** Lines are in player words, with the package name as `data-part`. "telemetry" is a banned player word, so no names are printed.
- **F-R14-REGISTRY-DROPPED.** The kept-builds lines left this page, because the part table replaces the registry as the source. The registry itself is untouched.
- **F-R14-NOTCH-GLYPH.** The ◪ mark is DERIVED.
- **F-R14-CENSUS-NOT-ON-EXO (Rule 15).** The census `RESULT.md` is not on exo, so I worked from the brief's verdict.
- **F-R14-NO-PLAY.** No MCP play server was reachable from this seat, so nothing was played or rendered. The walk, the bar, the NOTCH and the tick are UNVERIFIED in play. Every carrier number (the 20 s step, the word table, the glyph) is DERIVED and retunable.

## Blocked by name
- **Jenkins e2e: BLOCKED.** This is the consumer's gate and was not fired.
- **Stress rung 4: BLOCKED.** This is the consumer's gate and was not fired.
