# MR-ENTRY — Row 93 Sm+Ta (EE 4096, producer)

Branch `ee4096-row93-smta` — one commit, producer stage only (not merged, not shipped).

Row 93 — True proximity auto-attack — was NOT, missing exactly Sm and Ta (census PACKET-5):

- **Sm (was none):** the attack's own subject is the target the tick chose — the kind it strikes at. Now `row93StrikeScentClass(kind)` = `scentClassFor(kind)` through GROK-1B's kind table (bouncer S-METAL, mesa S-STONE, wisp S-COLD, husk S-EMBER), hex from SCENT_CLASSES, state-marked refused, no hand hex, no new table row, unnamed kinds null — fired in stepProximityAuto, on the line handing its target to tryStrike, at the tick's strike itself.
- **Ta (was none):** `row93StrikeShapeFrame` resolves the strike's shape through the M6 resolver — `shapeRecipe("monster:" + kind)` → the struck-at kind's own family (BEAST), primitive and silhouette key (the Row 83 kind-keyed precedent), verb FILL, twelfths keyed to the feature's own quantity: the proximity the tick closed — the target's distance inside proximityTarget's own radius (point-blank fills the frame; a target at the radius edge fills one twelfth; dist and range ride the frame). `row93RenderStrike` draws a glyph over the canvas wearing the frame's class hex as its fill, its fill height the frame's FILL measure, standing over ROW93_FLASH_MS = 500 (= PROX_AUTO_MS, the tick's own cadence) under `row93StepStrike` beside row92StepSwing; frame recorded in `row93StrikeLast`, on the glyph's dataset, and exposed by the `strike93` hook.

Rejected, named in DIAGNOSIS: a block-table class (the attack strikes at a kind, not a block), a surface-table class (no surface entry names a struck kind), the fox's player-form (no kind is the fox), firing only at the landed contact (Row 92's narrower site — it misses dodged and glancing swings, which are equally this row's act), the credit recipe as the Ta frame (the struck-at kind has its own monster recipe), Row 92's session-swing count as the Ta measure (the preference row's quantity; this row's is the proximity it closes), and TURN/SHRINK/NOTCH/SPLIT.

Pins: PIN-R93-0..4/G/B/BG (+8). Fail-on-baseline vs demo368: PIN-R93-0..4 FAIL by name, PIN-R93-G PASS. `node --check` clean; `build3.py --lite` rc=0; producer tree unstamped (NF_SHIP_EE:4094 ×1). Test counts and hashes: see the producer RESULT.

Named re-pin: PIN-GUARDIAN-3's byte-compare of stepProximityAuto gains an EE 4096 normalisation for the fire call (the EE 3911 Row-96 precedent in the same check; every other byte still compared). Baseline as-run at the EE 4094 base: 4431 passed, 1 failed — the one failure PIN-GUARDIAN-3's stochastic guardian reach simulation, diagnosed clause-by-clause in DIAGNOSIS (its `exact` and `fns` clauses pass at base; the delta cannot reach the simulation). Final ported tree: **4440 passed, 0 failed ×2** (baseline total 4432 + 8 pins), PIN-GUARDIAN-3 green in both runs.

Consumer: merge, unit gate, Jenkins once, stamp, archive both homes, deploy.sh only, Gumroad, wiki-sync, work measure, Rule 18 re-score of Row 93, retire branch.
