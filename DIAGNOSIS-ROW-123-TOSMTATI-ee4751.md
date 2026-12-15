# DIAGNOSIS — Row 123 To+Sm+Ta+Ti (EE 4751 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4751-row123-tosmtati`.

## Record check
- `cadence/CADENCE.md` line "EXE+1 R2 Graphics #8 (demo273→demo274) … shipped-staged EE 2391" is the tuning feature itself (Si/So), not these legs.
- There are no `*ROW-123*` docs at the repo root.
- `grep ROW123 game3.js` was empty before the port.

## Census of record and the live sites (demo369, this base)
Row 123 — Graphics #8, the video tuning surface (PACKET-6) — NOT, missing To, Sm, Ta, Ti.
- **VIDEO_TUNING table:** game3.js `const VIDEO_TUNING` (fov 50–110, fogScale 0.25–2, brightness 0.4–1.8, starDensity 0–1, skyBrightness 0–2, galaxyDensity 0.1–2, bobScale 0–2) with `clampVideoValue` / `videoSetting`.
- **Slider handlers:** `$("vid-fov" | "vid-fog" | "vid-bright" | "vid-stars" | "vid-sky" | "vid-galaxy" | "vid-bob").addEventListener("input", …)`. Each starts with the shipped `sfx.uiSound("preview", { value })` (So) and clamps into SETTINGS (Si).
- **The census's dead code, confirmed:** `M4_ROWS[123]` already stood seamed (`A4, mat: "blockname:GLASS", force: 0.4` — "glass panel surface", DERIVED). But all seven `m4Touch(123, {})` calls sat after `//` inside the Q3 comment on the uiSound line, so none ever ran.

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js) | player path |
|---|---|---|
| **To** | **Executed:** the dead text is removed from all seven comments (they now point to row123Tune). Each handler calls `row123Tune(key, SETTINGS.key)` on the line after its clamp, and `row123Tune` (ROW123-RUNTIME) runs `m4Touch(123, {})` as code. That is the row's own seamed record: A4 on `materialForBlockName("GLASS")` = M5, counted in `sfx.stats.m4Rows[123]`. | Esc → Video → drag any of the seven sliders → a glass panel tap with each input step. |
| **Sm** | `row123ScentClass()` = `scentClassForBlock("GLASS")` = **S-COLD** (ROW123TOSMTATI block): the panel's codified material names its scent, so touch and smell agree (the Row 100 derivation). Hex from SCENT_CLASSES; state classes refused. Drawn by `row123StepTune` as the tune123 mark's fill and glow through `scentUiAccent` (≤0.35). | A cool-glass hex mark appears at the end of the slider being moved. |
| **Ta** | `row123TuneFrame(key, value, from, seen)`: the active slider's **position across its own VIDEO_TUNING range**, (v − min)/(max − min), in twelfths, through `shapeRecipe("credit", {twelfths})` = ANGULAR (measure) / shield-hex, verb **FILL**. For example fov 80 of 50–110 = 6/12, and stars 25% = 3/12. Dataset family/verb/primitive/twelfths/scentClass/stage/key. | The hex shows how far along its range the slider stands. |
| **Ti** | The mark **settles**: from the fill it last showed (the same slider being dragged) or from empty, to the new position, in `ROW123_STAGES` 12 stages of `ROW123_STAGE_MS` 100 ms of **seen** time. It holds `ROW123_HOLD_STAGES` 8 and leaves at `ROW123_SHOW_MS` 2000 (DERIVED: named design values). `row123StepTune(now, dt)` rides `animate()` beside `row69StepForm`, adding the frame's own dt. This is not the setting's live application (Si). | While dragging, the fill chases the knob in steps. Released, it settles, holds 0.8 s, and fades away. |

Hook: `NOVA_FOX3.tune123()`.

## Rejected alternatives
1. **Uncommenting the calls in place on the uiSound line:** that works, but it would leave the comment's prose split around code, and the census named that line pattern as the defect. One executed call per handler, after the clamp (so the value is the applied one), is cleaner and pin-able.
2. **Sm by tuned domain (fog → S-WATER, stars → S-GLIMMER):** a per-slider hand mapping would be a choice, not a read, and would make one panel smell seven ways. The panel's codified material is GLASS.
3. **Ta keyed to the raw input value:** stars and galaxy use 0–100 inputs, so the position must be read across the clamped VIDEO_TUNING range to be the setting's own.

## Deviations, named
1. **The mark lives inside the active slider's `.setrow`** (appended at runtime), and moves to whichever slider is touched. page3.html is unchanged.
2. **`video-reset` sets all seven at once** with no tuning drag, so it is not wired. It is a reset, not a tuning act.
3. **No MCP play pass:** the MCP play server isn't wired into this session. A stub-DOM smoke with the real Q4, VIDEO_TUNING and world.js code gave:
   - fov 80 → 6/12, rising 0 → 29% at 0.7 s;
   - a drag to 110 → settling 29% → 65% → 100% over 1.2 s;
   - switching to stars 0.25 → the mark moved to the stars row (3/12), the fov row cleared, and it was gone after 2 s;
   - three executed `m4Touch(123)`; the glow was `rgba(200,212,224,0.35)` (S-COLD).
4. **Baselines:** the hub is down, so I used those in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing; there was no baseline-absent failure set on this node. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4723 passed, 0 failed ×2** (+7 = PIN-R123-0..3, G, B, BG). The leg pins fail by name on demo368: PIN-R123-1 detects demo368's dead-code calls. The guard passes.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp.
