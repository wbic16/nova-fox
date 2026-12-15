# DIAGNOSIS — Row 99 So+To+Sm+Ta (EE 4749, producer: claude-rock-mountain, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-5, demo333)
Row 99 — F-GAME-129 text density cut — NOT, missing So, To, Sm, Ta.
- Si ✓ / Ti ✓: one prose channel at a time. `banterSay` defers behind a standing toast (`proseBanterDeferred`), and the guide pages hold 30 words or fewer with the rest waiting behind the advance (`guidePagesFor`). These are not rebuilt; they are only read.
- So ✗: no sound call on a page advance or deferral.
- To ✗: M4_ROWS[99] is seam:null ("no scroll/tap event on a text surface").
- Sm ✗ / Ta ✗: no class tint or shape is tied to the cut.

## Record check (EE 4749)
- `cadence/CADENCE.md:396`: "F-GAME-129 (demo220 -> demo222) … shipped-staged, hash-verified". That is the density cut itself (Si/Ti), **not** a landing of So/To/Sm/Ta. **No landing found for any of the four legs.**
- In the base game3.js, a grep for `ROW99|row99|pageTurns99|r99Page` finds 0 hits. The only sound on `#guide-btn` is Q3's generic `uiSound("press")`, which the Q3 loop attaches to 14 buttons (game3.js, the `q3BtnId` loop). That press belongs to the button, not the page turn, so it is not re-labelled here.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). I fetched at the start, and the base had not moved. Branch `ee4749-row99-sotosmta` is cut from it.

## The text seam — LOCATED
- **The paging:** `guidePagesFor(lines)` (game3.js :25254, "F-GAME-129 (P3)") and `guideStepPages(step)`. `renderGuide` shows `pages[page]` alone and labels the advance "And then?" while pages remain.
- **The page turn (the event keyed here):** `$("guide-btn").addEventListener("click", …)`, in the branch `if (step && (state.guidePage || 0) < guideStepPages(step).length - 1)`. It increments `state.guidePage`, calls `renderGuide()`, and returns. That click is the "tap on a text surface" whose absence the M4 record names.
- **Reachable in play:** in the shipped GUIDE, the steps rifts (2 pages), bridge (3), ashfall (2), handover (2), fight (3), mark (2), gravity (2), gesture (4) and quest (2) all page under the cut. The opening lesson turns pages many times.
- **The deferral (`banterSay` / `proseBanterDeferred`, :7299):** NOT keyed, by choice. A held banter line has no visible surface while it waits (the line is not drawn until the toast ends), so sound or a mark there would announce text the player cannot see. The guide page turn is the cut's one visible, player-driven moment. All four legs key to it.
- world.js is not edited. PIN-R99-G checks that world.js carries no ROW99 code.
- M4_ROWS[99] stays `seam: null`, byte-identical (guard-pinned). This row seams itself with its own record ROW99_TOUCH, following the 7/24/37/63/68/86/90/97 precedent.

## Per-leg evidence (all four keyed to one event: a guide page turning under the cut)

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **So (NEW)** | game3.js `playRow99Riffle(kit, f)` (ROW99SOTOSMTA pure block, :7839–:7936). It plays a two-slice paper riffle through the shipped `kit.noise`, bandpass filtered. Slice 1 is at the page material's baseFreq×2 (M2 → 1280 Hz). Slice 2 follows `ROW99_RIFFLE_GAP_S` (45 ms) later at ×(1 + twelfths/12), so page 2 of 3 rises to 2133 Hz and the last page to 2560 Hz. Decay is A7×1.5. Counted in `sfx.stats.pageTurns99`. No uiSound, press, voice or narration call is made (pinned). | The player clicks "And then?" on a paged step → `#guide-btn` click, P3 branch → `renderGuide()` → `row99PageTurn(step)` (:25344, called at :30260). |
| **To (NEW)** | `playRow99Touch(kit, f)` with its own record `ROW99_TOUCH` = {A7, block WOOD, force 0.3}. The page is paper (wood pulp), so `materialForBlockName("WOOD")` gives M2 and A7 gives the light lift-and-lay of a turned leaf. It plays through `sfx.impactSound` and is counted in `sfx.stats.r99PageTouches`, but not while muted. | Same click. |
| **Sm (NEW)** | `row99ScentClass()` resolves `ROW99_SCENT_CLASS` = **S-GLIMMER** and refuses any state-marked class. The hex comes only from SCENT_CLASSES, and the accent comes from `scentUiAccent(cls, SCENT_UI_ALPHA_MAX)` with no colour literal in the block (pinned). It is drawn on the row's own surface as the page mark (`#guide-page-mark`, created by `row99Mark` in `.btnrow` right before "And then?"): a ringed dot (border and conic fill in the accent, a UI dot at the 0.35 cap, never a panel fill). On each turn it glows (`box-shadow`) for `ROW99_FLARE_MS` (700 ms). | `renderGuide` → `row99DrawMark(pages, page, btn)` (:25411) on every render of a paged step; the glow fires in `row99PageTurn` on the click. |
| **Ta (NEW)** | `row99PageFrame(pages, page)` resolves `shapeRecipe("joy")` to family **ROUND** (octahedron-torus, appendage "ring", Joy's own codified form; the mark is her ring). Verb **FILL**, keyed through the credit resolver (`shapeRecipe("credit", {twelfths})`, as in Rows 61/64/74): the pages shown so far of the step, in twelfths (1/3 → 4, 2/3 → 8, last → 12). The mark's conic fill sweeps twelfths×30°. The frame also records `wordsHeld`, the words still waiting behind the advance. Readable in play through `NOVA_FOX3.pageTurn99()` (:32244). | Same render and click; the mark fills as the player pages through a step. |

## Design choices and rejected alternatives
1. **Sm class.** SCENT_SURFACE_CLASS has no guide or Joy entry, and adding one would mean editing world.js, which is SHA-pinned. I followed the worn-form precedent of Row 2 (game3.js :1302): pick the class from the thing's own nature, not from its paint. The guide page is Joy's voice. Joy is "a companion light … not a monster" (game3.js :19164, FEEDBACK-995), an aperture wisp, which is GROK-1B's "crystal, rift, small bright magic" line, so the class is S-GLIMMER. REJECTED: `scentClassFor("wisp")` (S-COLD). That is the training-wisp MONSTER's class, and Joy is not that kind. Also REJECTED: `scentSurfaceClass("rift")`, because that would re-label another surface's entry. **Named deviation:** this leg is a chosen GROK-1B class validated against SCENT_CLASSES, not one routed through a table lookup.
2. **Ta measure:** the pages shown so far (the cut's own count). REJECTED: words held back as the fill. It would empty as the player reads, so FILL would run backwards, and SHRINK (consumed) is not a page state. `wordsHeld` is recorded in the frame but not drawn.
3. **To material:** M2 for paper. REJECTED: the M4B "ground" default (earth). A page is not ground.
4. **Firing on the step advance or dismiss:** REJECTED. Those leave the cut; they do not turn a page under it.

## Named deviations and risks
- **Simultaneous press:** the Q3 `uiSound("press")` still fires on every guide-btn click, so on a page turn the player hears the press plus the riffle plus the A7 touch. They are layered but distinct (the press is unpitched UI; the riffle is a rising bandpass pair). Nothing is removed.
- **Mobile parked:** on a phone the guide panel starts parked (F-GAME-130). The legs fire only on a click, which needs the panel visible, so a parked panel is silent.
- **Banter deferral not keyed:** see "The text seam". If the consumer wants the deferral to sound too, it needs its own visible surface first.
- **Baselines not obtained:** demo368 (and demo306/316/320/324/326/329/330/331/345/356/363) are not in this clone's builds/ on exo, and the hub (aletheia-core) is down. So PIN-R99-B fails as part of the baseline-absent set. **Fail-on-base evidence instead:** I ran the pins against pristine origin/exo 448a64f `game3.js` + `world.js` (extracted with `git show`). PIN-R99-0..5 FAIL by name and PIN-R99-G PASSES.
- **Play verification:** not run on the MCP play server in this unit (it was not reachable from this seat), and browser automation is barred. The evidence is the code path plus the executing pins: the pure block is extracted and run on real guide prose paged by the shipped `guidePagesFor`, and the runtime wiring is string-pinned (the branch order renderGuide → row99PageTurn → return, and exactly one call before the step advance).
- I did not encounter a platform permission prompt.

## Unit suite (builds/demo369; same node layout for both runs)
- Pristine (origin/exo 448a64f, recorded first in this unit): **4542 passed / 94 failed**. All 94 belong to the baseline-absent set on this node.
- This tree, run 1: **4549 / 95**. Run 2: **4549 / 95**, with an identical failure set. Delta: +7 passes (PIN-R99-0..5, G) and +1 failure (PIN-R99-B, baseline absent). Otherwise identical to pristine (the FAIL lines were diffed).
- During the build, PIN-R2SM-4/6 caught a comment of mine that named Row 2's form-scent constant (its revert guard forbids the token outside Row 2). I reworded the comment, and both pins pass again.
- `node --check` passes on game3.js, test3.mjs and row99sotosmta-pins.mjs. NF_SHIP_EE appears exactly once, still `NF_SHIP_EE:4517` (no stamp was minted). The loader was rebuilt with `build3.py --lite` (lite.html LOADER hash record regenerated; assets/4517 stays ignored). world.js is untouched.
