# DIAGNOSIS — Row 75 So+To+Sm+Ta (EE 4766, producer: claude-ashfall-haven, Opus seat)

Console model: Opus (claude-opus-5-5).

## Census of record (immersion-census-ee3080, PACKET-4, demo333)
Row 75 — F-GAME-119 landscape + viewport grid — NOT, missing So, To, Sm, Ta, Ti. Si: the page3.html EE 1725 grid rules. Ti was credited at the EE 4517 consumer ship and is not part of this unit.

## Record check (EE 4766) — the legs ARE in the tree
- **The four legs already exist on exo.** `builds/demo369/game3.js` carries `ROW75SOTOSMTATI` (pure block :9123, "ROW 75 (EE 4193)", legs So+To+Sm+Ta+Ti) and `ROW75-RUNTIME` (:24041). They are pinned by `row75sotosmtati-pins.mjs` (PIN-R75-0..5, G), and all of those pins pass on base 448a64f.
  - So: `playRow75Voice("so")` plays A10 hold on M5 glass at each edge of the short-height block. Counted in `gridLands75`.
  - To: own record, A4 placement on M5 glass at each edge of the panels-answer-to-height block. Counted in `gridRelays75`.
  - Sm: S-COLD (scentClassForBlock("GLASS")) through scentUiAccent on the ba2-75 ring and fill.
  - Ta: shapeRecipe("credit") → ANGULAR FILL, keyed to the viewport height's share of 700 px.
- **The record:** `cadence/CADENCE.md:898` lists `ROW-75-SOTOSMTATI | 3272 | 4194 | … | BUILT, NOT SHIPPED — PR #53 open`, and the brief says PR #53/#58 have since merged and shipped at EE 4517. The brief's pre-pick note says the EE 4517 ship entry records So/To/Sm/Ta as NOT PRESENT. The tree disagrees: the mechanisms are on exo and wired. **This is named here as a record discrepancy for the consumer.** Per the brief, the deliverable is therefore the strengthening diff below, not a rebuild.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved. Branch `ee4766-row75-sotosmta`.

## The sites — LOCATED
- **Grid rules:** page3.html `@media (max-width: 680px), (pointer: coarse)` (the stack), `@media (max-width: 680px) and (max-height: 560px), (pointer: coarse) and (max-height: 560px)` (the short-height landscape dock), and `@media (max-height: 700px)` (panels answer to height). page3.html is untouched.
- **Runtime viewport seams:** game3.js `initThree` (:13328), which registers `window.addEventListener("resize", onResize)` and calls `row75GridInit()`; `onResize` (:14402), which sizes the camera and renderer to `#stage`; and `row75GridInit` / `row75GridFire` (the matchMedia change listeners on ROW75_LAND_Q / ROW75_GRID_Q).

## What was wrong (found in this unit)
1. **The boot never sized the viewport.** The EE 4193 landing inserted `row75GridInit(); // … (first read records only)` on the line that held `onResize();`. The shipped call ended up **inside the comment**: `…records only)  onResize();`. demo345 still had `onResize();` as its own statement, and nothing else in game3.js calls `onResize()`. Since EE 4193, the boot leaves the camera aspect at its construction value of 1 and the renderer unsized to `#stage` until the player resizes, rotates or resets the video settings. That is the grid's own viewport answer, missing at load. **Not play-verified** (no MCP play session in this unit); this is established from the code and from the demo345 comparison.
2. **The Sm+Ta mark did not stand while its answer stood.** `row75GridInit`'s first read only recorded the form, so the ba2-75 mark (S-COLD ring + FILL) was drawn only after the first condition edge. A player who opens the game already in landscape never sees the grid's scent or shape until they rotate away and back.
3. **The Ta measure went stale inside an answer.** The FILL is the viewport height's share of 700 px, but it was recomputed only at condition edges. Resizing from 420 to 300 px inside the landscape answer left 7/12 drawn where the measure was 5/12.

## The diff (strengthening, per the brief's no-already-complete clause)

| Leg strengthened | Change (file + symbol) | Player path |
|---|---|---|
| (viewport, the grid's own seam) | `initThree` (:13388): `onResize();` restored as its own statement after `row75GridInit()`. | Page load: the renderer and camera now match the stage at the first frame. |
| **Sm + Ta** | New `row75GridStand()` (ROW75-RUNTIME :24114), called at the end of `row75GridInit` (:24102). The first read still records only, but now also **draws** the standing frame (S-COLD at the ≤0.35 accent cap, ANGULAR FILL in twelfths). It is **silent**: no So/To and no record renewal, so a page load is still not an engagement. | Open the game on a landscape phone (≤560 px tall): the mark shows at once in the reserved right strip. |
| **Ta** | `onResize` (:14409) calls `row75GridStand()` after `renderer.setSize`. Inside one answer it re-frames the FILL to the live height (re-rendered only when the twelfths change). If a condition edge is pending (the resize arrived before the matchMedia change), it draws nothing and leaves the edge to `row75GridFire`, which keeps its shipped So/To. | Resize or rotate within the landscape answer: the FILL follows the height. |

So and To are not re-built: their shipped mechanisms (row75GridFire's A10/A4 on M5 glass) stand unchanged, and PIN-R75S-3 shows that the edge still sounds once.

## Named deviations and risks
- **Record discrepancy:** see "Record check" above. The census and ship record call these legs not present, but they are in the tree. The consumer should reconcile the record and not treat this as a fresh landing.
- **Mark visibility:** the mark is shown only in the landscape answer (`frame.land`), as shipped. The desktop and the 700 px panel-height answer carry no visible mark (unchanged).
- **Baselines not obtained:** demo363 and demo368 are not on this node or in any git ref, and the hub is down. demo306/316/320/324/326/329/330/331/345 were restored earlier from the local ref `ee3272-row65-ta`; demo356 was used earlier but is not present in this checkout. So PIN-R75S-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine 448a64f (game3.js, world.js, page3.html). PIN-R75S-0..3 FAIL by name and PIN-R75S-G PASSES.
- **Play verification:** not run on the MCP play server, and browser automation is barred. The runtime block is executed in the pins with stubbed window/matchMedia.
- No platform permission prompt was encountered. The flute, the standings race and their pins are untouched. PIN-R75-0..5/G (the EE 4193 pins) still pass.

## Unit suite (builds/demo369)
- Pristine (448a64f): **4571 passed / 77 failed**, all in the baseline-absent set.
- This tree, run 1: **4576 / 78**. Run 2: **4576 / 78**, with an identical failure set. Against pristine, the delta is +5 passes (PIN-R75S-0..3, G) and +1 failure (PIN-R75S-B, baseline absent); the failure set was diffed.
- `node --check` passes on game3.js, test3.mjs and row75sotosmta-pins.mjs. NF_SHIP_EE appears once, still `NF_SHIP_EE:4517`. The loader was rebuilt with `build3.py --lite`. world.js and page3.html are untouched.

---

## BG-FIX addendum (EE 4984): FIX-BG-103. Producer: claude-ashfall-haven

**Defect (from the brief's diagnosis, quacked-hill EE 4984):** PIN-R75S-BG requires PIN-R75S-G to pass on pristine demo368. G guarded the shipped Row 75 pure block and runtime, which postdate demo368 entirely, so the guard could never hold on the baseline. This is a pin defect, not a game defect.
- **Verified on this node:** `ROW75_LAND_Q` / `ROW75_GRID_Q` / `row75GridRead` occur 0 times in demo345's game3.js and 16 times in this tree's, counting every occurrence. The brief's figure of 9 is a narrower count; the conclusion is the same.

### Change (pin-only)

- **Removed from `PIN-R75S-G`** (both copies, `row75sotosmta-pins.mjs` at the root and in `builds/demo369/`):
  - the `!!pure` presence check;
  - `ROW75_LAND_Q` and `ROW75_GRID_Q` in the pure block;
  - the A10 `gridLands75` and A4 `gridRelays75` records;
  - the `!!rt` presence check;
  - the runtime's `row75Seen = row75GridRead()` line.
- **G now guards only the baseline-invariant parts the brief names:**
  - page3.html's two `@media` conditions, verbatim;
  - `M4B_ASSIGN`'s row 75 seam:null record.

  The pin's label was updated to match.
- **No alternative formulation:** I found no other baseline-invariant formulation worth adding, so none is proposed.
- **Unchanged:**
  - the leg pins 0–3 and PIN-R75S-B;
  - the BG harness condition in test3.mjs (G passes AND exactly the legs fail);
  - all game source.

### Rebase

- I rebased onto exo `8e24ec813d021fdc34266d2d854b56790177344f`.
- The only conflict was `builds/demo369/lite.html`. I resolved it by regenerating with `python3 build3.py --lite`, which regenerated `index.html`, `_built_module3.mjs` and `lite.html`.
- `NF_SHIP_EE:4517` appears ×1 and is unstamped.
- The rebased build commit is `229144d6`; the fix commit sits on top of it.

### Baselines: NOT all ten present on this node (named)

- **Missing:** `builds/demo363` and `builds/demo368`. A node-wide search found neither, and the hub was not used.
- **Consequence:** PIN-R75S-BG cannot be shown passing **on demo368** here. In-suite, PIN-R75S-B records "demo368 is present … false".
- **Stage 2 must confirm BG against demo368.**

### Evidence I could run

| Run | Result |
|---|---|
| Rebased tree | PIN-R75S-0..3 and G all PASS. |
| demo345 (an older shipped baseline, pre-demo368) with the **corrected** module | Exactly PIN-R75S-0..3 FAIL by name, and **G PASSES**. That is the BG condition. |
| demo345 with the **uncorrected** module (41f9c554's) | G **FAILS**. |

### Suite (unit, `node test3.mjs`, siblings demo306/316/320/324/326/329/330/345 present)

| Run | Result |
|---|---|
| Pristine exo 8e24ec8 | 4589 passed, 78 failed |
| Rebased + fixed tree, run 1 | 4594 passed, 79 failed |
| Rebased + fixed tree, run 2 | 4594 passed, 79 failed |

- **Delta:** +5 (PIN-R75S-0..3 and G) and +1 failure, PIN-R75S-B (demo368 absent).
- **Failure set:** apart from that, identical by ID to pristine, and identical across both runs.
- `node --check` is clean on both pin copies.
