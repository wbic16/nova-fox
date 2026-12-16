# MR-ENTRY — Row 99 So+To+Sm+Ta (EE 4749, producer)

Branch `ee4749-row99-sotosmta`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row99sotosmta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row99sotosmta-pins.mjs (branch root), MR-ENTRY-ROW-99-SOTOSMTA-ee4749.md, DIAGNOSIS-ROW-99-SOTOSMTA-ee4749.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, stamped, staged or deployed. Independent of the Row 97 branch and the other open row branches; all are cut from the same base.

## What lands (a page of Joy's guide turning under the F-GAME-129 density cut)
- **The event:** the P3 branch of `#guide-btn`'s click, which runs while the step still has pages waiting. After `state.guidePage` advances and `renderGuide` shows the next page of 30 words or fewer, `row99PageTurn(step)` fires. It does not fire on a step advance or a dismiss, and it does not fire on the Q3 "press" that every guide-btn click already makes.
- **So (NEW):** the page turning, as a two-slice paper riffle through `sfx.noise`. Both slices are bandpass filtered. The first is at M2's baseFreq×2. The second comes 45 ms later at ×(1 + twelfths/12), so later pages sound brighter. Counted in `sfx.stats.pageTurns99`.
- **To (NEW):** the row's own record `ROW99_TOUCH`: A7 (lift-and-lay) on the page's paper (`materialForBlockName("WOOD")` = M2), force 0.3, through `sfx.impactSound`. Counted in `sfx.stats.r99PageTouches`. M4_ROWS[99] stays seam:null.
- **Sm (NEW):** S-GLIMMER (Joy is a companion light, GROK-1B's "small bright magic"). The hex comes only from SCENT_CLASSES, through `scentUiAccent` at the 0.35 cap. It is drawn as the page mark beside "And then?" (a ringed dot) and glows for 700 ms on each turn.
- **Ta (NEW):** `shapeRecipe("joy")` → ROUND (its ring), verb FILL through the credit resolver: the pages shown so far in twelfths (page 2 of 3 = 8/12). The mark's conic fill sweeps twelfths×30°. `renderGuide` draws the mark on every step that has more than one page and hides it when a step fits on one page. Readable in play through the `pageTurn99` hook.

## Pins
PIN-R99-0..5 (legs, including real guide prose paged by the shipped `guidePagesFor`), PIN-R99-G (guard), PIN-R99-B/BG (fail-on-baseline vs demo368). That adds 9 pins.

## Consumer notes
- Unit counts on this node: pristine 4542/94 → this tree 4549/95 (×2, identical). The only new failure is PIN-R99-B, which fails because demo368 is absent (the hub is down). With demo368 present, expect pristine + 9 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–5 FAIL by name and G PASSES.
- Merge order with Row 97 and the other open rows: the shared insertion points are the pure block after ROW103SOTO-END, the play hook after `musicShape7`, and the pins section at the end of test3.mjs. Expect a trivial textual rebase with no semantic overlap. The loader hash must be regenerated after any rebase.
- Rule 18 re-score: So, To, Sm and Ta are new on the page turn. The risks are listed in the DIAGNOSIS: the banter deferral is not keyed, and Sm is a chosen class rather than a table-routed one.
- This unit was not play-verified on the MCP play server.
