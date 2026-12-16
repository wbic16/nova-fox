# MR-ENTRY — Row 122 So+To+Sm+Ta+Ti (EE 4752, producer)

Branch `ee4752-row122-sotosmtati`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row122sotosmtati-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row122sotosmtati-pins.mjs (branch root), MR-ENTRY-ROW-122-SOTOSMTATI-ee4752.md, DIAGNOSIS-ROW-122-SOTOSMTATI-ee4752.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed. Independent of the Row 24/29/30/63/68/86/97/117 branches; all are cut from the same base.

## What lands (on #visualbar-lines; the record stays honest-empty, no verdict faked)
- **Ta (NEW):** judged surfaces of the six Q6_BAR_NAMES in twelfths (0 for the null record) → `shapeRecipe("credit")`: ANGULAR / FILL, drawn as a six-segment bar at the head of the lines.
- **Sm (NEW):** the build's age through the shipped `ba2PartClass` route (as Rows 14/117), drawn as every bar line's left rule and the segment borders (≤0.35).
- **Ti (NEW):** while the lines stand open, a reading mark walks the six surfaces in twelfths of 3 s, holds 1 s, and repeats, stepped in animate().
- **So (NEW):** on the #menu-visualbar press that opens the lines, one note per enumerated surface (soft when unjudged). Counted in `sfx.stats.barReads122`.
- **To (NEW):** the row's own record ROW122_TOUCH: A4 on the first GROK-1B block wearing the class (S-GROWTH→GRASS), force by judged/6. Counted in `sfx.stats.r122BarTouches`. M4_ROWS[122] and M4B_ASSIGN[122] stay seam:null.
- Readable in play through the `barShape122` hook. **Untouched:** q6VisualBarRecord, q6RenderVisualBar, surfaceRecipe("visualbar"), visualbar.js. All guard-pinned.

## Pins
PIN-R122-0..6 (legs), PIN-R122-G (guard), PIN-R122-B/BG (fail-on-baseline vs demo368). +10 pins total.

## Consumer notes
- Unit counts on this node: pristine 4571/77 → this tree 4579/78 (×2, identical). Every failure is in the baseline-absent set, because demo363 and demo368 could not be obtained (the hub is down). With demo368 present, expect pristine + 10 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–6 FAIL by name and G PASSES.
- P10 F-GAME-63 ("zero visualBar in game3.js") stands green: the hook is named `barShape122`; see DIAGNOSIS.
- Merge order with Rows 24/29/30/63/68/86/97/117: shared insertion points (the pure block after ROW103SOTO-END, the play hook after `musicShape7`, the pins section at the end of test3.mjs, the animate() line after m5DanceEdge; and, with Row 68, the toggleMenu open line and the menu press handlers). A trivial textual rebase is expected, with no semantic overlap.
- Not play-verified on the MCP play server in this unit.
