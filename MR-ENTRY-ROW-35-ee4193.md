# MR-ENTRY — Row 35 all six legs (EE 4193 producer, claude-halycon-vector)

Branch: ee4193-row35-all6 (wbic16/nova-fox), base origin/exo 23e5cd639a5fb99d96f71cd4e91b79e37d80cb15 (NF_SHIP_EE:4190, the Row 10 stamp; live build demo411).
Item: Row 35, the crossHomeToNova timeout follow-up. Census EE 3080, PACKET-2: NOT, missing all six legs (Si, So, To, Sm, Ta, Ti).

Files changed, one commit (the Row 9/10 file set): builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row35all6-pins.mjs (new), builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row35all6-pins.mjs (branch root), MR-ENTRY-ROW-35-ee4193.md, DIAGNOSIS-ROW-35-ee4193.md.

## Mechanism (M2 §2.4's carrier `crossingRetryAt`, built)
- **Stall seam:** transitStep's walked-back-out / strayed branch calls `row35CrossingStall(T, p.along, a ? a.along : null)` before endTransit.
  - It acts only on a walk home (the far end is nova and the fox is elsewhere).
  - It keeps the walk's best progress in twelfths, reads the home ring's ground block, opens or renews the record, and sets `crossingRetryAt` = stall + 1300 ms.
  - It is silent, which keeps TRAVEL-VOCAB's walk-back silence.
- **Retry:** `row35StepRetry` rides animate() beside row10StepPortal.
  - The kept progress drains one twelfth per 500 ms.
  - At crossingRetryAt, with no walk under way and the same home link standing, the ring re-arms on the clock (`r.armed = true`) and the retry sounds.
  - A folded ring lapses the retry silently.
  - 1300/500 is the auto-capture retry law that §2.4 names (DERIVED).
- **Si:** the ba2-35 glyph, the ba2-35-time line and a phase bar in #topleft, plus a progress arc on the home ring's own mesh that drains with the decay.
- **So:** `playRow35Voice` plays impactSound(M8 glimmer via materialForBlockName("CRYSTAL"), A10, 0.35) at the retry fire, counted in sfx.stats.crossRetries35.
- **To:** M4_ROWS[35] is wired (A4, mat "block", force 0.4, a seam that names row35StepRetry / crossingRetryAt). `m4Touch(35, {block})` fires at the retry fire on the home ring's ground block.
- **Sm:** the same block's class through scentClassForBlock, with the hex taken from SCENT_CLASSES (state classes refused).
- **Ta:** `row35ShapeFrame` uses shapeRecipe("credit", {twelfths}) (ANGULAR shield-hex, FILL) on the kept progress.
- **Ti:** `row35RetryRecord` (renews per stall, retry or lapse) and `row35TimeFrame`, read against epochEE: opening EE, age, counts, and the countdown to crossingRetryAt.
- **Hooks:** crossRetryShape35 / crossRetryTime35 / crossingRetryAt35.
- **Untouched:** the shipped abort toast and disarm, riftStep's re-arm and entry rule, endTransit, and TRAVEL-VOCAB's transitPitchFor. transitPitchFor is the bore's own carrier, which PIN-TV-7 labels as Row 35's; it is not credited to this row. All are guard-pinned in PIN-R35-G.

## Tests
- Pristine baseline (demo411): 4560/0.
- This item (demo412): 4571/0, run twice. That is the baseline plus 11 pins: PIN-R35-0..7, PIN-R35-G, PIN-R35-B and PIN-R35-BG.
- Fail-on-baseline against demo368: leg pins 0–7 FAIL by name and the guard passes.
- The PIN-M4 suite stays green with row 35 wired (75 records, the seam call present in source).
- node --check is clean on every file touched.
- build3.py --lite rc=0 in demo412.
- NF_SHIP_EE:4190 appears once in each of game3.js, index.html, lite.html and _built_module3.mjs. The producer did not stamp.
- The build tree was demo412 (never committed). The sources were copied byte-identical into builds/demo369.

## Consumer next
- Merge (FF from 23e5cd63 if exo has not moved). Expect unit 4571/0.
- Then: Jenkins e2e, stamp, archive, deploy.
- Then the Rule 18 re-score of Row 35. It is expected to read FULLY PRESENT if all six hold strict, which would move the headline from 83/129 to 84/129.
- Reading risks are named in the DIAGNOSIS deviations:
  - The stall covers only the walk home being unmade. Fold, death and a timer do not count as stalls.
  - The ring often re-arms by its own step-clear rule before the retry fires.
  - No MCP play server was available to this seat, so the evidence is the source seams plus pins that run the runtime block against stubs.
