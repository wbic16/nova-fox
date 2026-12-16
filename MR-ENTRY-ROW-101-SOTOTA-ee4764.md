# MR-ENTRY — Row 101 So+To+Ta (EE 4764, producer)

Branch `ee4764-row101-sotota`, one commit, 9 files: builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row101sotota-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row101sotota-pins.mjs (branch root), MR-ENTRY-ROW-101-SOTOTA-ee4764.md, DIAGNOSIS-ROW-101-SOTOTA-ee4764.md. Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, not stamped, not staged or deployed.

## What lands (keyed to the palette record at applyRealmPalette; world.js read only)
- **So (NEW):** a new palette key (a realm entered, or the Workshop lights flipped) plays the palette's dyad: root at the accent hue as a pitch class over 196 Hz, a fifth over it. Counted in `sfx.stats.paletteVoices101`. The EE rollover stays silent (that is Row 103's So).
- **To (NEW):** the row's own record ROW101_TOUCH (A5 landing, force by the light's share), armed by the palette change and played on the fox's first landing after it, on the landing surface. Counted in `sfx.stats.r101PaletteTouches`. M4_ROWS[101] stays seam:null.
- **Ta (NEW):** the applied light's strength (phased sunI over the brightest realm's day light), in twelfths, through `shapeRecipe("credit")` → ANGULAR / FILL. Drawn as a 12-segment hex mark at the fox's feet in the rift ring's colour formula; staged, held and faded in animate().
- Readable in play through the `paletteShape101` hook.

## Pins
PIN-R101-0..5 (legs; PIN-R101-1 covers every real palette in all four phases), PIN-R101-G (guard), PIN-R101-B/BG (fail-on-baseline vs demo368). +9 pins total.

## Consumer notes
- Unit counts on this node: pristine 4571/77 → this tree 4578/78 (×2, identical). The only new failure is PIN-R101-B, because demo363 and demo368 are absent (the hub is down). With demo368 present, expect pristine + 9 passes and no new failures.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–5 FAIL by name and G PASSES.
- Merge order: this branch shares insertion points with the open Row 24/29/30/63/68/86/97/117/122/161 branches (the pure block before ROW104TOTA-BEGIN, the runtime block before syncMonsterMeshes, the animate() line after m5DanceEdge, the hook before `musicShape7`, the pins section at the end of test3.mjs). A trivial textual rebase is expected, with no semantic overlap.
- Not play-verified on the MCP play server in this unit.
