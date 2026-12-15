# DIAGNOSIS — Row 30 So+Sm+Ta (EE 4737, producer: claude-ashfall-haven, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-2, demo333)
Row 30 — F-GAME-44 no dead zone in the bubble — NOT, missing So, Sm, Ta.
- Si ✓ world.js `_monsterEnterable` keeps the fox's cell clear.
- To ✓ `m4bTouch(30, {kind})` at the engaged/aggro admission edge, once per admission.
- Ti ✓ (thin) the bubble constraint on every pursuit move.
- So ✗: the aggro press `m5Seam(56)` is Row 56's (INDIRECT).
- Sm ✗: the S-DANGER aggro lerp is the danger state, not the bubble.
- Ta ✗: no shape of the bubble's own.

## Record check (EE 4737)
- `cadence/CADENCE.md` shipped-live table: no ship books row 30. The only F-GAME-44 mention is the EE 2008 "death-band mechanism fix, F-GAME-44 sibling", which touches mechanics only, not So, Sm or Ta. **No landing found for any of the three legs.**
- grep in base game3.js for `ROW30|row30|bubbleAdmits`: 0 hits before this port.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved since EE 4731. Branch `ee4737-row30-sosmta` cut from it.

## The seam and the bubble's own surface
- **The seam** is the admission block in `syncMonsterMeshes` (game3.js :17792). When a body turns engaged or aggro and is not yet in `m4bAdmitted`, it is added and `m4bTouch(30, {kind})` sounds. All three legs ride this edge.
- **The bubble's own surface** is the cell it keeps clear: the fox's monster-grid cell (`cellOfBlock`, 2×2 blocks). That is the one cell `_monsterEnterable` refuses (`world.js`, `_playerCell`).
- **The bubble's own state** is its pressure: the number of admitted bodies at its edge. At most 8 can stand there, because only the fox's own cell is refused.

## Per-leg evidence

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **So (NEW)** | game3.js `playRow30Voice(kit, kind, count)` (ROW30SOSMTA pure block, :7839), called by `row30BubbleAdmit(kind)` (ROW30-RUNTIME, :17712). It plays the shipped held envelope **A10** (M4's DERIVED E-HOLD: "the held material hums on past the contact"), meaning "the bubble holds", on the admitted kind's material. That material comes from `materialForKind`, the same rule as M4B row 30's `ctxkind`. Force is keyed to the bubble's pressure: 0.25 at one body, plus 0.05 per extra body, up to 0.6 at a full 8-cell edge. Counted in `sfx.stats.bubbleAdmits30`. Row 56's `m5Seam(56, "ui", "press")` is not called (pinned). | A monster turns engaged or aggro near the fox → `syncMonsterMeshes` admission edge → `m4bTouch(30)` (To), then `row30BubbleAdmit(m.kind)` (:17792, the same branch, once per admission). |
| **Sm (NEW)** | `row30BubbleScentClass(kind)` = `scentClassFor(kind)`: what came into the bubble is what it smells of. It agrees with the To leg's material for the same kind (GROK-1B: "touch and smell agree on what a thing is"). The hex comes only from `SCENT_CLASSES`; a state-marked class (S-DANGER) is refused, and the block has no hex literal (pinned). Drawn by `row30StepBubble()`: the fox's cell outline on the ground, coloured with the class hex at `SCENT_UI_ALPHA_MAX` (0.35, the halo-mesh cap of :11884/:22606). It shows for the admission's duration, meaning while any admitted body is alive, in the realm and engaged or aggro. | `syncMonsterMeshes` (every frame from animate()) → `row30StepBubble()` (:17779). |
| **Ta (NEW)** | `row30BubbleFrame(kind, count)` resolves `shapeRecipe("block")` through the M6 resolver. The bubble is one cell held clear, so the family is **ANGULAR** (GROK-1C: hold, guard, measure) and the primitive is cube; its footprint is what gets drawn. Verb **FILL**: twelfths = ceil(12·n/8) of the 8 neighbour cells (1 body → 2, 3 → 5, 4 → 6, 8 → 12). Drawn by `row30StepBubble`: the cell's square outline is 12 perimeter segments, 3 per side of the 2-block cell, centred at (2cx+1, 2cz+1) at the fox's feet. The first `twelfths` segments are lit at the frame alpha and the rest are faint (alpha × 0.35). It is hidden when no admitted body stands. Readable in play through `bubbleShape30` (:32240). | Same as Sm. |

## Design choices and rejected alternatives
1. **So on Row 56's press, or on the To touch itself:** REJECTED. The census refuses the press as INDIRECT. The To touch is A7 at force 0.4; So is a separate envelope (A10 hold) with its own counter and a force keyed to the bubble's pressure. This is the Row 103 grammar: two legs on one material, each with its own envelope and counter.
2. **Sm as S-DANGER, or the monster's halo:** REJECTED. S-DANGER is a state overlay and is refused by code. The monster mesh is Row 56's and Row 55's surface. This leg draws on the bubble's own cell.
3. **A new SCENT_SURFACE_CLASS row "bubble":** REJECTED. No new table rows. The kind-derived class is the codified route and agrees with the To leg's material.
4. **Ta via the "ward" class (ANGULAR shield):** REJECTED. Ward is the charm item, with its own SPLIT state. The bubble is a cell, and the GROK-1C block rule makes a voxel's shape state the cell itself with FILL.
5. **Editing world.js (`_monsterEnterable`):** NOT DONE. The constraint is the row's Si/Ti mechanism and stays byte-identical (guard-pinned).

## Named deviations and risks
- **Sm colour reads from the admitted kind:** when several kinds are admitted, the outline wears the class of the most recent admission. A reviewer could read the kind-derived class as the kind's colour rather than the bubble's. The defence is the GROK-1B touch/smell agreement with M4B row 30's own `ctxkind` material, drawn on a surface only this row owns. Named for the Rule 18 re-score.
- **Inverted gravity:** the outline is placed at `floor(pos.y − 1.01) + 1.04`, the openRift feet convention. It is not mirrored under inverted gravity.
- **Stale admissions:** the shipped `m4bAdmitted` set only releases an id on a seen falling edge, and that behaviour is untouched. The drawing counts only live, in-realm, engaged or aggro members, so a dead or departed body never holds the outline up.
- **Baselines not obtained:** demo363 and demo368 are not on this node or in any git ref, and the hub is down. demo306/316/320/324/326/329/330/331/345 were restored from the local ref `ee3272-row65-ta` (untracked); demo356 was already present. So PIN-R30-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine origin/exo 448a64f `game3.js` with the same world.js. PIN-R30-0..4 FAIL by name and PIN-R30-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, and browser automation is barred. Evidence is the code path plus executing pins: the pure block is extracted and run, and the runtime wiring is string-pinned.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369, baselines as above)
- Pristine (origin/exo 448a64f, recorded at EE 4731 on a clean restore; base unmoved since): **4571 passed / 77 failed**. All 77 belong to the baseline-absent set.
- This tree, run 1: **4577 / 78**. Run 2: **4577 / 78**, identical failure set. Delta: +6 passes (PIN-R30-0..4, G) and +1 fail (PIN-R30-B, baseline absent); otherwise identical to pristine (diffed).
- `node --check` passes on game3.js, test3.mjs and row30sosmta-pins.mjs. NF_SHIP_EE appears once, still `NF_SHIP_EE:4517`. Loader rebuilt with `build3.py --lite` (index.html, _built_module3.mjs and the lite.html hash record regenerated). world.js is untouched.
