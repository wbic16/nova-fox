# MR-ENTRY — Row 86 To+Sm+Ta+Ti (EE 4746, producer)

Branch `ee4746-row86-tosmtati`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row86tosmtati-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row86tosmtati-pins.mjs (branch root), MR-ENTRY-ROW-86-TOSMTATI-ee4746.md, DIAGNOSIS-ROW-86-TOSMTATI-ee4746.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed. Independent of the Row 24/29/30/63/68 branches; all are cut from the same base.

## What lands (at the collection: animate()'s checkQuest-true branch, the Deep Stone / Heart piece taken)
- **FIXTURE held:** hp stays IMMEDIATE and FULL. `state.hp = state.maxHp` is untouched and still first; the hp before it is only read. PIN-R86-6 executes the real branch from 1 hp and reads 10/10 at once. The Ti leg is presentation only.
- **To (NEW):** the row's own record ROW86_TOUCH: A7 pickup on `materialForBlockName("DEEPSTONE")` = M3, force 0.3 + 0.5·restored/maxHp. Counted in `sfx.stats.r86HeartTouches`.
- **Sm (NEW):** `scentClassForBlock("DEEPSTONE")` = S-STONE (the hex from SCENT_CLASSES), the fill of the heal mark beside the HUD hearts (≤0.35).
- **Ta (NEW):** the first real seam for the Q4 `heart-piece` class: `row86HealShape` (in the Q4/M6 region, beside Row 19's) → ROUND heart-arc, FILL from the old hp to whole. Restored twelfths are on the frame.
- **Ti (NEW):** 6 stages × 250 ms of the arc rising, then 1500 ms held and fading, stepped in animate() by `row86StepHeal`. Readable in play through the `heartHeal86` hook.
- **Untouched:** the quest branch's heal/So/Si lines, world.js, and the M4/M4B tables (no row 86 entry added). All guard-pinned.

## Pins
PIN-R86-0..5 (legs), PIN-R86-6 (FIXTURE: passes on both trees), PIN-R86-G (guard), PIN-R86-B/BG (fail-on-baseline vs demo368). +10 pins total.

## Consumer notes
- Unit counts on this node: pristine 4571/77 → this tree 4579/78 (×2, identical). Every failure is in the baseline-absent set, because demo363 and demo368 could not be obtained (the hub is down). With demo368 present, expect pristine + 10 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–5 FAIL by name, and G and 6 PASS.
- **Ruling needed: PIN-M6-P6b.** "heart-piece stays DESIGNED" passes by its letter (the shape resolver sits in the Q4 span, per the Row 19 precedent), but this row gives heart-piece a real seam. P6b and the shapeRecipe "wiring deferred" comment should be re-pinned to name ROW86. Not edited here; see DIAGNOSIS.
- Merge order with Rows 24/29/30/63/68: shared insertion points (the pure block after ROW103SOTO-END, the play hook after `musicShape7`, the pins section at the end of test3.mjs, and here also the animate() line after m5DanceEdge, which Row 63 also uses). A trivial textual rebase is expected, with no semantic overlap.
- Not play-verified on the MCP play server in this unit.
