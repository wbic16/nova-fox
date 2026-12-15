# MR-ENTRY — Row 68 So+To+Sm+Ta (EE 4744, producer)

Branch `ee4744-row68-sotosmta`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row68sotosmta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row68sotosmta-pins.mjs (branch root), MR-ENTRY-ROW-68-SOTOSMTA-ee4744.md, DIAGNOSIS-ROW-68-SOTOSMTA-ee4744.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed. Independent of the Row 24/29/30/63 branches; all are cut from the same base.

## What lands (the #menu-report press that opens "Where you have been", keyed to the report's own facts)
- **Ta (NEW):** realms walked in twelfths of REALMS.length → `shapeRecipe("credit")`: ANGULAR / shield-hex / FILL, drawn as a hex glyph at the head of `#report-lines`.
- **Sm (NEW):** a wander that crossed (rift crossings) wears `scentSurfaceClass("rift")` = S-GLIMMER as the panel's left rule and the glyph fill (≤0.35). A wander that never crossed wears none.
- **To (NEW):** the row's own record ROW68_TOUCH: A4 at 0.2 + 0.4·fill, on M8 (CRYSTAL) when crossed or M6 (ground) when not. Counted in `sfx.stats.r68ReportTouches`.
- **So (NEW):** one rising whistle-table note per realm walked (1–5) via `sfx.tone`. Counted in `sfx.stats.reportReads68`.
- Sounds fire only on the press that opens the report; the drawing follows every report render (including the menu open). Readable in play through the `reportShape68` hook.
- **Untouched:** M4_ROWS[68], M4B_ASSIGN[68], q6RenderReport, q6ReportCounters, surfaceRecipe("report"), telemetry.js. All guard-pinned.

## Pins
PIN-R68-0..5 (legs), PIN-R68-G (guard), PIN-R68-B/BG (fail-on-baseline vs demo368). +9 pins total.

## Consumer notes
- Unit counts on this node: pristine 4571/77 → this tree 4578/78 (×2, identical). Every failure is in the baseline-absent set, because demo363 and demo368 could not be obtained (the hub is down). With demo368 present, expect pristine + 9 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–5 FAIL by name and G PASSES.
- Merge order with Rows 24/29/30/63: each adds a pure block after ROW103SOTO-END, a play hook after `musicShape7`, and a pins section at the end of test3.mjs. Those are textual neighbours, so a trivial rebase conflict is expected, with no semantic overlap.
- Rule 18 re-score: So, To, Sm and Ta are new on the report. Named reading risk: Sm is present only once the wander has crossed (see DIAGNOSIS).
- Not play-verified on the MCP play server in this unit.
