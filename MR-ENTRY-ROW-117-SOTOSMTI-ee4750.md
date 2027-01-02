# MR-ENTRY — Row 117 So+To+Sm+Ti (EE 4750, producer)

Branch `ee4750-row117-sotosmti`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row117sotosmti-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row117sotosmti-pins.mjs (branch root), MR-ENTRY-ROW-117-SOTOSMTI-ee4750.md, DIAGNOSIS-ROW-117-SOTOSMTI-ee4750.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed. Independent of the Row 24/29/30/63/68/86/97 branches; all are cut from the same base.

## What lands (on #ee-line itself, keyed to the live epoch against SHIP_EE, stepped in animate())
- **So (NEW wiring):** the row's own `m5Seam(117, "ui", "preview", {value})` is re-fired where it sounds: once at the first frame after audio unlock, and at every epoch rollover (the shipped value: 0.8 past ship, 0.4 at it). Counted in `sfx.stats.eePillVoices117`. The silent load-time call stays as shipped.
- **To (NEW):** the row's own record ROW117_TOUCH: A4 at 0.3, at the same moments, on the first GROK-1B block wearing the pill's class (S-COLD→GLASS … S-STONE→STONE). Counted in `sfx.stats.r117PillTouches`. M4_ROWS[117] stays seam:null.
- **Sm (NEW):** the build's age on the live epoch clock through the shipped route `ba2PartClass(age)` (Row 14's), drawn as #ee-line's bottom rule and the epoch mark's fill (≤0.35).
- **Ti (NEW):** a child epoch mark on #ee-line fills in twelfths of the current 420 s epoch (one per 35 s) and turns over at each rollover. Readable in play through the `eePill117` hook.
- **Untouched:** #ee-line's text, the " ◆" Ta glyph, data-shape, the load-time m5Seam call, page3.html. All guard-pinned.

## Pins
PIN-R117-0..5 (legs), PIN-R117-G (guard), PIN-R117-B/BG (fail-on-baseline vs demo368). +9 pins total.

## Consumer notes
- Unit counts on this node: pristine 4571/77 → this tree 4578/78 (×2, identical). Every failure is in the baseline-absent set, because demo363 and demo368 could not be obtained (the hub is down). With demo368 present, expect pristine + 9 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–5 FAIL by name and G PASSES.
- Merge order with Rows 24/29/30/63/68/86/97: shared insertion points (the pure block after ROW103SOTO-END, the play hook after `musicShape7`, the pins section at the end of test3.mjs, and the animate() line after m5DanceEdge, as with Rows 63 and 86). A trivial textual rebase is expected, with no semantic overlap.
- Rule 18 re-score: So (as re-fired), To, Sm and Ti are new on #ee-line. Reading notes are in the DIAGNOSIS.
- Not play-verified on the MCP play server in this unit.
