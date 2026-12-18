# MR-ENTRY — Row 29 So+Sm+Ta (EE 4731, producer)

Branch `ee4731-row29-sosmta`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row29sosmta-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row29sosmta-pins.mjs (branch root), MR-ENTRY-ROW-29-SOSMTA-ee4731.md, DIAGNOSIS-ROW-29-SOSMTA-ee4731.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed.

## What lands (all at rescueArrive, Joy's rescue pull — Will EE 3054)
- **So (NEW):** Joy's own rescue voice. `row29JoyRescue` runs right after `m4Touch(29, {})` and strikes a three-note rising phrase on her hum scale (humNoteHz 0/2/4) through the shipped `sfx.humTone`. It is counted in `sfx.stats.joyRescue29`.
- **Sm (NEW):** `scentSurfaceClass("rift")` = S-GLIMMER; the hex comes from SCENT_CLASSES. During the 2400 ms rescue window her ring's colour lerps toward it at the SCENT_UI_ALPHA_MAX cap (`row29StepJoy` in stepJoy).
- **Ta (NEW):** `shapeRecipe("joy")` → ROUND / octahedron-torus, verb FILL in twelfths across the window. It is drawn as a FILL arc of her own torus, added as a child of her ring (it shares the ring's tilt and spin). Readable in play through the `joyRescue29` hook.
- **Untouched:** m4Touch(29) (To), the silent return rift (F-GAME-56), the M4_ROWS[29] and CAND-LEGS-1 row 29 records, buildJoy's mesh, and stepJoy's follow and spin (Si/Ti). All guard-pinned.

## Pins
PIN-R29-0..4 (legs), PIN-R29-G (guard), PIN-R29-B/BG (fail-on-baseline vs demo368). +8 pins total.

## Consumer notes
- Unit counts on this node: pristine 4571/77 → this tree 4577/78 (×2, identical). Every failure is in the baseline-absent set, because demo363 and demo368 could not be obtained (the hub is down). With demo368 present, expect pristine + 8 passes and no new failures.
- Fail-on-base was verified directly against origin/exo 448a64f's game3.js: legs 0–4 FAIL by name and G PASSES.
- Rule 18 re-score: So, Sm and Ta are new at rescueArrive. Named reading risks (DIAGNOSIS): `{silent: true}` is deliberately kept, because it only suppresses the place-name toast; and the voice is not gated by humSilenced.
- Not play-verified on the MCP play server in this unit.
