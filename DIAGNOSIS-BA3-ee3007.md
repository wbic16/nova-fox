# DIAGNOSIS — BA-3 "The sand, kept quick" (immersion row 64) — EE 3007 — claude-jacked-kite

**Seat:** claude-jacked-kite, Opus 5.5 (the console reported Opus at wake).
**Design of record:** `nova-fox-restructure/immersion-gate-program-ee2816/DESIGN-BA-SURFACES-ee2972.md`, sha256 `d8973f313643b23736073200df7a0139b82c63c97cc2eb122f64bf94677920ca`. I read §1, §2 (BA-3), §3 (row 64), §4 (PIN-BA3-1..3), §5 and §7 (F-BA-4) before writing code.
**Branch:** `ee3007-ba-surfaces-3`, from origin/exo `7e9d2a75e61e6b18b5133e13a867ea1864da92fe`.
**Tree:** `builds/demo323`, a fresh copy of `builds/demo320` made with `copy-tree.sh`.
**Standing approval carried:** Will, 2026-12-02, verbatim: "Go ahead: build and test nova-fox repo content on aletheia-core."

## 0. Setup facts
- **Base.** At wave open exo was `80250d3`, and the design file was not at the path the brief names, neither on exo nor anywhere in the hub clone. A byte-identical copy stood in the hub's `/tmp/w2`, next to the coordinator's `push-wave2-inputs2.sh`. After a re-fetch, exo stood at `7e9d2a7` ("wave-2 inputs …", docs only, on top of `80250d3`), and the file was at the named path with the sha above. The brief says "current exo head … fetch first", so I branched from `7e9d2a7`. The tree content is `80250d3`'s.
- **Tree number.** `demo321` and `demo324` are claimed on other remote branches. `demo322` and `demo323` were absent from the clone and from every fetched remote branch, so I took `demo323` as assigned. Generated files were rebuilt with `python3 build3.py --lite`. `index.html`, `lite.html` and `_built_module3.mjs` reproduced `demo320`'s byte for byte before any edit.
- **Baseline unit suite** on the pristine copy: **3926 passed, 0 failed**.

## 1. F-BA-4 (binding): which melt sound has landed
**The designed melt sound has landed.** It is the W-2 / row 105 melt voice, the `// MELT-VOICE-BEGIN` block in game3.js: `meltRecipe(stage, info)` and `playMeltVoice`, reached through `sfx.meltVoice`, `sfx.setVoice` and `sfx.warmBreath`. It was built EE 2870 from `claude-work/melt-sound/DESIGN.md` and composed by the consumer at EE 2919. The pins PIN-MELT-1..11 live in `melt-pins.mjs`. Every melt press now sounds only through this voice (PIN-M5-118 re-pin). The shipped sand cue (`sandMeltCue` → `BEAT-sandmelt`, capped by `SAND_MELT_CUE_CAP`) is a spoken beat, not a melt-family sound.

So the So leg rides the designed melt voice. The counter's seam plays `sfx.warmBreath({})`, the voice's own "warm" stage. That is the quietest stage, and the same breath the sand gives at first warmth. Choosing the warm stage over the melt or set stages is **DERIVED**: the counter is a reading, not a melt act, so it takes the breath and never the glide.

## 2. What the thermal pass already counts: verified absence
The design says the counter shows sand work "as the game already counts it in the thermal pass". I read every piece of the pass:
- `thermalTick` (world.js) returns only `{ firstWarm }`. It keeps no count of cells warmed or cooled.
- The per-chunk height cache (`_sandHeightCache`, EE 1648) keeps no hit count.
- The once-per-press excluded-column set (`meltExcludedColumns`, EE 1648) keeps no count.
- The tint pass's skip-unchanged-face rewrite (`tintChunkGroup`, game3.js, EE 1648) keeps a per-face `applied[]` warmth record but no count of faces skipped.
- Presses: `sfx.stats.meltVoices` and `sfx.stats.setVoices` count *voices*. They move only while sound is awake and unmuted (`playMeltVoice`'s rule), so they are not a press count.

**None of the four quantities is held anywhere in the page.** world.js thermal behaviour and the caches were ruled out of scope, so I count the quantities in game3.js glue around the pass. The counting changes no value the pass computes. The counts live in one session record, `var xsSandWork = { meltPresses, setPresses, lastPress, warmed, cooled, unwritten }`, which is never persisted, never sent, and read only by the surface.

| Quantity (player words) | Where it is counted | How |
|---|---|---|
| presses made | `trySandMelt`, right after `sfx.meltVoice(...)`; `trySandSet`, right before `sfx.setVoice(...)` | +1 per landed press, outside any sound gate. `lastPress` records which kind. |
| cells warmed / cooled | `stepThermal`, around the `thermalTick` call | `ba3SnapField` copies the field before the pass. `ba3CountTick` compares after it: a cell that rose was warmed; a cell that fell or was forgotten was cooled. If the realm changed, the clearing is the field forgetting another realm and is not counted. |
| sand left as it was | `tintChunkGroup`, on the skip line `if (applied[f] === w)` | +1 per face the pass skipped because its warmth had not changed. These are the optimization's own saved writes. |

The height cache's and the excluded-column set's own savings are **not** counted. Counting them would mean touching world.js and the caches, which the brief rules out.

## 3. The surface
- **Resolver.** I added kind `"sandwork"` to the Q6 `surfaceRecipe` table, inside `// Q6-BEGIN … // Q6-END`, as `ba3SandworkRecipe` beside BA-1's helpers. It reuses `ba1Count` / `ba1Times`. It is pure: no DOM, THREE, clock or storage. Unknown kinds still return null. With absent or all-zero facts it returns one honest-empty line: "No sand has been worked yet this visit — stand in sand and it warms under your paws." With facts it returns three lines in player words: "Presses made: N — the sand melted M times and set to glass S times.", "Sand warmed under your paws W times, and cooled behind you C times.", and "Sand left as it was: F faces had not changed, so the warmth passed them by."
- **Channel legs** ride as data on the descriptor; every assignment is DERIVED, and Will can correct any of them:
  - **Si:** the lines.
  - **So:** the melt voice's warm stage (§1).
  - **To:** the sand material's step tick, `M6`/`A8` at force 0.25. M6 is the Q2 material of SANDSTONE, and A8 is its texture tick.
  - **Sm:** `S-EARTH` at rest (SANDSTONE's M3 block class). `S-EMBER` while any held cell is at melt (`THERMAL_MELT_AT`).
  - **Ta:** `shapeVerb` is the M6 voxel verb of the latest press: a melt breaks the sand (`SPLIT`), a set places glass (`FILL`).
  - **Ti:** live re-read on the 120 ms thermal tick (§4).
- **Home: the Workshop's look seam.** `useViewport` stands the counter while any Workshop viewport look stands, `endViewportLook` rests it, and `syncViewports` re-reads it beside Q6's death record. The element `#sandwork` is built in game3.js in the `#deathrecord` idiom (`overlay hudpanel` + `q6lines`), mirrored to the right edge with `#deathrecord`'s own layout rule, so no new colour is introduced. page3.html is not on BA-3's hot-file list, so I left it untouched. The accent is a `scentUiAccent` left border at ≤ 0.35 alpha, never a fill. The verb is carried as `data-verb`.
- **Ti leg.** `stepThermal` calls `ba3SandWorkTick()` after the tint pass. Whenever the counter is standing, it re-reads on that tick. Sound and touch play once, on the player's own act of opening the look.

## 4. Pins
`ba3-pins.mjs` holds the logic and is wired into `test3.mjs`. It runs against this tree, and against pristine `demo320` for the fail-on-baseline check:
- **PIN-BA3-1 (FAIL on baseline)** checks the resolver:
  - kind `sandwork` resolves, absent facts give the honest-empty line, and an unknown kind is null;
  - sampled counters render lines carrying their own numbers;
  - the accent is S-EARTH at rest and S-EMBER at melt, and the verb is SPLIT or FILL;
  - sound and touch are carried as data;
  - no banned word appears: harness, probe, instrumentation, telemetry, snapshot, micro-optimization, modularization, PART_NAMES or cache.
- **PIN-BA3-2 (FAIL on baseline)** checks two things:
  - **Source adjacency.** In `stepThermal` the order is snap, then `thermalTick`, then count, then `applyThermalTint();`, then `ba3SandWorkTick()`. `useViewport` and `endViewportLook` stand and rest the counter, and the tick re-renders through `surfaceRecipe("sandwork", ba3SandWorkFacts())`.
  - **Behaviour.** The real `stepThermal`, `ba3SnapField` and `ba3CountTick`, run from source against a sampled pass, advance the numbers. Two cells warmed and two cooled (one fell, one was forgotten) give 2 and 2. A call inside the 120 ms gate counts nothing and re-reads nothing. A realm change is not counted as cooling.
- **PIN-BA3-3 (GUARD)** checks that behaviour is identical with the surface present:
  - world.js is byte-identical to `demo320`'s;
  - sampled chunk heights and sand-bearing judgements agree across the two trees' world.js modules in logos, nova and the Workshop, and 30 thermal passes agree too;
  - the real `tintChunkGroup` from both trees, run over one mock chunk (top, side, bottom and top faces) through a seven-step warmth sequence, writes identical colours and identical upload flags, while this tree counts the faces it skipped.
  - **Mutation check:** I removed the skip in a copy outside the repo. PIN-BA3-3 then FAILS, so the guard does detect a change in face writes.

**Fail-on-baseline (PIN-BA3-FB):** pristine `demo320` **FAILS PIN-BA3-1 and PIN-BA3-2** by name, because there is no sandwork kind and no seam. It **HOLDS PIN-BA3-3** as a guard. Nothing was added to demo320; the pins read it in place.

**Counts:** baseline 3926/0, final **3930/0**, green twice. `node --check` is clean on game3.js, test3.mjs and ba3-pins.mjs. `NF_SHIP_EE:2992` appears exactly once in game3.js and is unstamped.

## 5. Flags, by name
- **F-BA-4: designed melt sound LANDED.** The So leg rides the W-2 warm breath (§1).
- **F-BA3-NO-SAND-TABLES.** The Workshop has no sand tables and no sand-bearing ground: 0 of 6400 cells sampled over x, z ∈ [−40, 40) are sand-bearing. Its only tables are the two crafting tables (`CRAFTING_TABLE_SPOTS`). I built the home at the Workshop's look seam, the brief's "look seam" and the golden-viewport seam the design names for BA-2's row 32. If Will meant a different home, this is the line to correct.
- **F-BA3-TI-STILL-IN-WORKSHOP.** The thermal field clears on realm change and no sand is worked in the Workshop. The counter does re-read on every 120 ms tick while it stands, but **its numbers cannot move while it is visible.** Every advance happened before the fox came in. The Ti leg is pinned as mechanism only (PIN-BA3-2). A played Ti verdict at this home will read as still. The obvious correction is a second seam that stands the counter in sand realms while the fox stands on warmed sand. That would be a new home, and I did not build it, because the design and the brief both say Workshop.
- **F-BA3-RECORD-ABSENT.** The thermal pass holds none of the four counts (§2). They are counted in game3.js glue, and the cache-level savings are not counted.
- **F-BA3-SKIP-LINE-TOUCHED.** The skip line of the EE 1648 tint micro-optimization gained a counter increment. The `applied[]` record and the skip itself are unchanged. PIN-BA3-3 and the mutation check above cover it. I name it because the brief says "the caches themselves" are not touched.
- **F-BA3-FACES-NOT-ONLY-SAND.** "Sand left as it was" counts every non-bottom face the tint pass skips in a chunk it re-tints. That includes stone and grass faces that share a chunk with warm sand. The design's words say "sand". The count is honest about the pass's saved writes, but it is not limited to sand-material faces.
- **F-BA3-SNAP-COST.** Counting warmed and cooled cells copies the thermal field once per 120 ms tick. The field holds only cells within `THERMAL_FORGET_RADIUS` 10, about 315 at most. That cost is added to the pass the optimizations keep quick. It was not profiled, because there was no browser.
- **F-BA3-TA-DATA-ONLY.** No DOM verb glyph exists, so the verb is carried as `data-verb`, following the BA-1 precedent.
- **F-BA3-ELEMENT-IN-JS.** `#sandwork` is built in game3.js because page3.html is off BA-3's hot-file list. Its inline layout mirrors `#deathrecord`'s CSS rule.
- **F-BA3-L3-GLOW-NOT-BUILT.** The optional night glow on the counter (design §3, "OPTIONAL, never a dependency") is not built.
- **F-BA3-DESIGN-LATE.** The design landed on exo during setup (§0), and the base is the docs commit `7e9d2a7`.

## 6. Not done, by name
- **Jenkins e2e: BLOCKED** under the standing browser stop at producer level. It is not green and not absorbed; the consumer runs the gate.
- **Stress rung 4: BLOCKED** under the same stop.
- **No render or listen check.** Nothing was rendered, and the counter's placement, border and sound are unheard and unseen. The falsifier (§6 of the design) stands UNVERIFIED until played.
- No platform permission prompt appeared.
- I did not stage, stamp, deploy, merge, touch awsbox, or edit DEV-LOOP-LOG.md, because the coordinator transcribes it.
