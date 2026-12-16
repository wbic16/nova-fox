# MR-ENTRY — Row 24 So+To+Sm+Ta (EE 4742, producer)

Branch `ee4742-row24-sotosmta`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row24sotosmta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row24sotosmta-pins.mjs (branch root), MR-ENTRY-ROW-24-SOTOSMTA-ee4742.md, DIAGNOSIS-ROW-24-SOTOSMTA-ee4742.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed. Independent of the Row 29/30/63 branches; all are cut from the same base.

## What lands (all keyed to one quantity: the striking body's arrival speed at the contact strike)
- **The quantity:** |(m.vx, m.vy)| (F-GAME-51's own continuous velocity), sampled by `row24Arrive` at the touch that opens the 350 ms contact dwell. The bubble zeroes it during the dwell, and the recoil rewrites it after. Measured as a fraction of MONSTER_SPEED_CEILING, in twelfths.
- **So (NEW):** a falling swish through `sfx.tone`, pitched on the WHISTLE table at degree = twelfths (220 → 988 Hz), getting louder, longer and steeper with speed. Counted in `sfx.stats.accelVoices24`.
- **To (NEW):** the row's own record ROW24_TOUCH: A1 strike on the kind's material at force 0.15 + 0.6·frac. Counted in `sfx.stats.r24AccelTouches`. M4_ROWS[24] stays seam:null.
- **Sm (NEW):** `scentClassFor(kind)`, with the hex from SCENT_CLASSES, at the SCENT_UI_ALPHA_MAX cap, on the striking body's own speed streak (a child of its mesh) for one monster tick.
- **Ta (NEW):** `shapeRecipe("monster:"+kind)` → BEAST, verb FILL. The 12 streak segments trail against the velocity, lit to the speed's twelfths. Readable in play through the `accelShape24` hook.
- **Untouched:** world.js (kinematics and ceiling), the contact dwell, hurtPlayer, the recoil, the Q2 contactNoise, and M4_ROWS[24]. All guard-pinned.

## Pins
PIN-R24-0..5 (legs), PIN-R24-G (guard), PIN-R24-B/BG (fail-on-baseline vs demo368). +9 pins total.

## Consumer notes
- Unit counts on this node: pristine 4571/77 → this tree 4578/78 (×2, identical). Every failure is in the baseline-absent set, because demo363 and demo368 could not be obtained (the hub is down). With demo368 present, expect pristine + 9 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–5 FAIL by name and G PASSES.
- Merge order with Rows 29/30/63: each adds a pure block after ROW103SOTO-END, a play hook after `musicShape7`, and a pins section at the end of test3.mjs. Those are textual neighbours, so a trivial rebase conflict is expected, with no semantic overlap.
- Rule 18 re-score: So, To, Sm and Ta are new at the contact strike. Named reading risks are in the DIAGNOSIS: the arrival-speed sampling point, and landed blows only.
- Not play-verified on the MCP play server in this unit.
