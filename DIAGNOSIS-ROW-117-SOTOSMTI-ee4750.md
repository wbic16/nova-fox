# DIAGNOSIS — Row 117 So+To+Sm+Ti (EE 4750, producer: claude-ashfall-haven, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-6, demo333)
Row 117 — F-GAME-141 EE pill never covered — NOT, missing So, To, Sm, Ti.
- Si ✓ #ee-line always shown on the title row.
- Ta ✓ (thin) the Q4 ee-pill " ◆" when the live epoch is past the ship EE.
- So ✗ the row's `m5Seam(117, "ui", "preview")` runs once at module load, before any gesture creates `sfx.ctx`, so `sfx.uiSound` returns the recipe silently (data-only).
- To ✗ M4_ROWS[117] is seam:null.
- Sm ✗ no accent.
- Ti ✗ no change over time.

## Record check (EE 4750)
- `cadence/CADENCE.md:446`: "F-GAME-141 (demo261→demo262) … shipped-staged EE 2317". That is the ship of the pill behaviour itself (Si/Ta), **not** a landing of So/To/Sm/Ti. **No landing found for any of the four legs.**
- grep in base game3.js for `ROW117|row117|eePillVoices|r117Pill`: 0 hits.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved. Branch `ee4750-row117-sotosmti` cut from it.

## The site — LOCATED
- **The element:** page3.html `<div id="titlerow"><div id="realm-big" …>Nova Prime</div><div id="ee-line"></div></div>`: the title cluster at the top of the play screen, always visible (Will ruled it never rides a toggle).
- **The shipped setup:** game3.js module top level (:30187 onward) sets `$("ee-line").textContent = \`EE ${SHIP_EE}\``, appends " ◆" when `shapeRecipe("ee-pill", …).pulse`, calls `m5Seam(117, "ui", "preview", …)` (:30193, the silent load-time call), and sets `dataset.shape`. **All of it is left byte-identical** (guard-pinned).
- **The clock the pill now steps on:** game3.js `animate()` (the frame loop that runs whenever the game shows the title row). `row117StepPill(now)` (:30632, beside m5DanceEdge) reads the wall-clock epoch `epochEE(Date.now())` from world.js, the same formula as the ship stamp and the L6 light. There is no separate title-screen loop; the title row is part of the play HUD that animate() drives.

## Per-leg evidence (all on #ee-line, keyed to the live epoch against SHIP_EE)

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **So (NEW wiring of the row's own seam)** | game3.js `row117PillEvent` + `playRow117(kit, f, m5Seam)` (ROW117SOTOSMTI pure block :7839; runtime :17713). The row's **own** seam `m5Seam(117, "ui", "preview", {value})` is re-fired where it can sound: (a) **once at the first frame with an audio context**, i.e. after the first gesture's `sfx.unlock()` (the pill first heard), and (b) **at every epoch rollover** while the game runs (the pill's own change, every 420 s). It uses the shipped value: 0.8 past the ship EE, 0.4 at it. Counted in `sfx.stats.eePillVoices117`; the M5_SEAMS[117] count also rises. The load-time call is not re-labelled: it stays and is still silent. | Load the game → first click/key (unlock) → next frame: the pill sounds. Keep playing → each EE rollover: it sounds again. |
| **To (NEW)** | Own record `ROW117_TOUCH` = {A4 placement ("an epoch set down"), 0.3} through `sfx.impactSound`, counted in `sfx.stats.r117PillTouches`. It fires at the same two moments as So. The material agrees with the Sm class: it is the **first block in GROK-1B's own block table** (`SCENT_BLOCK_CLASS`, table order) that wears the class, through `materialForBlockName` (S-COLD → GLASS M5, S-GROWTH → GRASS, S-EARTH → DIRT, S-STONE → STONE M3). M4_ROWS[117] stays seam:null (pinned). | Same moments. |
| **Sm (NEW)** | The pill's subject is the build's age on the live epoch clock (`epochEE(now) − SHIP_EE`). The tree already ships a class route for exactly that quantity: `ba2PartClass(age)` (Row 14's parts section: S-COLD at age 0, S-GROWTH, S-EARTH from 500, S-STONE from 1000). The pill wears the same class, so the same age has the same smell in both places. A state-marked class is refused. The hex comes only from SCENT_CLASSES, with no hex literal (pinned). Drawn **on #ee-line itself**: its bottom rule and the epoch mark's fill via `scentUiAccent` (≤0.35). (At the live EE of record, about 4750 vs 4517, the age is 233, which reads S-GROWTH.) | Every frame; the DOM is redrawn when the class changes. |
| **Ti (NEW)** | The epoch mark (a child span of #ee-line) **fills in twelfths of the current epoch's 420 s** (one twelfth per 35 s) and turns over to 1/12 at each rollover, when So/To sound. It is stepped by `row117StepPill` in animate(), and the DOM is touched only when the epoch, the twelfth or the class changes. The live epoch itself drives it; it is not a load-time computation. | Watch the title row: the mark visibly advances every 35 s and restarts at each EE. |

## Design choices and rejected alternatives
1. **Moving the load-time `m5Seam(117)` call:** REJECTED. It is the shipped Si-side record (guard-pinned), and the brief bars re-labelling it. The seam is re-fired at audible moments instead.
2. **Sounding on every frame or every twelfth:** REJECTED. That would be a nuisance (the M4B-row-68 lesson). It sounds only on first hearing and at each epoch change, the pill's own events.
3. **A hand-picked "time" class:** REJECTED. GROK-1B has none, and the build-age route is already shipped.
4. **Re-labelling the Ta " ◆" or editing data-shape:** NOT DONE. Ta stands as shipped and is not claimed.

## Named deviations and risks
- **First sound fires on the first frame after unlock,** whatever gesture unlocked audio (the shipped unlock is window-wide). It fires once per page load.
- **The epoch mark is a child of #ee-line:** it carries no text, so #ee-line's textContent (`EE 4517` + " ◆") is unchanged for every reader of it.
- **To's class→block reverse lookup** reads GROK-1B's own block table in its declared order (DERIVED, named in the block; pinned to "first in table order").
- **Baselines not obtained:** demo363 and demo368 are not on this node or in any git ref, and the hub is down. demo306/316/320/324/326/329/330/331/345 were restored from the local ref `ee3272-row65-ta` (untracked); demo356 was already present. So PIN-R117-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine origin/exo 448a64f `game3.js`. PIN-R117-0..5 FAIL by name and PIN-R117-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, and browser automation is barred. Evidence is the code path plus executing pins: the pure block is extracted and run against constructed epoch times, and the runtime wiring is string-pinned.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369, baselines as above)
- Pristine (origin/exo 448a64f, recorded at EE 4731 on a clean restore; base unmoved): **4571 passed / 77 failed**. All 77 belong to the baseline-absent set.
- This tree, run 1: **4578 / 78**. Run 2: **4578 / 78**, identical failure set. Delta: +7 passes (PIN-R117-0..5, G) and +1 fail (PIN-R117-B, baseline absent); otherwise identical to pristine (diffed).
- `node --check` passes on game3.js, test3.mjs and row117sotosmti-pins.mjs. NF_SHIP_EE appears once, still `NF_SHIP_EE:4517`. Loader rebuilt with `build3.py --lite`. page3.html and world.js are untouched.
