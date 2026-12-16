# DIAGNOSIS — Row 110 So+Sm+Ta (EE 4757 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4757-row110-sosmta`.

## Record check
- `cadence/CADENCE.md` line "F-GAME-133 (demo247→demo248) … shipped-staged EE 2261" is the intent-capture feature itself (Si/To/Ti), not these legs.
- There are no `*ROW-110*` docs at the repo root.
- `grep ROW110 game3.js` was empty before the port.

## Census of record and the live sites (this base)
Row 110 — F-GAME-133, context-sensitive mouse capture (PACKET-6) — NOT, missing So, Sm, Ta.
- **The intent block (game3.js):** `INTENT_PITCH_SAT_PX` 260, `INTENT_PITCH_SAT_MS` 500, `INTENT_SPIN_PX` 5464, `INTENT_SPIN_WINDOW_MS` 1500, `INTENT_HOLDOFF_MS` 2000, and the `intentCap` accumulators.
- **`intentCaptureTry(now)`:** sets `m4CaptureCause = "intent"`; `lockPointer()`.
- **The capture edge:** the `pointerlockchange` handler → `m4CaptureContact()` → `else if (cause === "intent") m4Touch(110, {})` (To). The shared `m5Seam(85, "ui", "press")` is Row 85's voice, and `m5Seam(110, "own")` recorded none of Row 110's own.
- **The intent release:** the locked mousemove's pitch-clamp / spin surplus sets `intentCap.intentUnlock = true` and exits the lock. `pointerlockchange` reads it as `intentReleased`.

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js) | player path |
|---|---|---|
| **So** | The row's own voice through the shipped impact kit on the row's own material (`M4_ROWS[110]` `blockname:WOOD` → M2). **Capture:** `row110CaptureFire()` in `m4CaptureContact`'s "intent" branch (beside m4Touch(110)) → `sfx.impactSound(M2, "A10", 0.35)`: the world takes *hold* of the mouse. Counted `sfx.stats.r110Captures`. **Intent release:** `row110ReleaseFire()` in `pointerlockchange` right after `intentReleased` is read → `(M2, "A3", 0.25)`: the hold springs back. Counted `r110Releases`. Both fire on the lock's own answer, after a gesture, so audio is unlocked. | Move the mouse over the world (desktop, unlocked) → the game captures it with a soft held hum. Push hard into the top or bottom of the look range, or spin about two turns → it lets go with a recoil knock. |
| **Sm** | `row110ScentClass()` = `scentClassForBlock("WOOD")` = **S-GROWTH**: **keyed to the material the row's touch already carries** (M4_ROWS[110]) and routed through the shipped GROK-1B table. Hex from SCENT_CLASSES; state classes refused. Drawn on the intent110 mark (border + fill) through `scentUiAccent` (≤0.35). | While the intent holds the mouse, a small green square stands just under the crosshair. |
| **Ta** | `row110PushFrame(exitCumY, spinCumX, INTENT_PITCH_SAT_PX, INTENT_SPIN_PX)` → `shapeRecipe("block")` = ANGULAR / cube, verb **FILL**. **The quantity:** the intent capture's own live push toward release, `max(exitCumY / 260, |spinCumX| / 5464)`, in twelfths: 0 while simply playing, 6 at half the threshold, 12 at release. `row110StepCapture` rides `animate()` beside `row69StepForm`, filling the mark each frame while `pointerLocked && row110Held`, and hides it on any unlock. Dataset family/verb/primitive/twelfths/scentClass. | Push into the clamp and the square fills, showing how close you are to letting go. |

Hook: `NOVA_FOX3.intent110()`.

## Rejected alternatives
1. **A new Q3_UI voice ("intent"):** the CANDLEGS1 guard (PIN-CL1-G4) pins Q3_UI at its eleven keys, so new vocabulary is barred. The impact kit on the row's own material is the shipped route (as Row 103's So).
2. **uiSound("press") / "open" / "close":** these are Row 85's capture seam and Row 116's menu voice, so they would be neighbours re-labelled.
3. **Ta = captures counted:** a count would freeze between captures. The push toward release is the capture's own live state.
4. **Reusing Row 85's centre glyph:** that is Row 85's (auto-capture) surface. The intent mark is its own element under the crosshair.

## Deviations, named
1. **Only intent captures** (cause "intent") stand the mark and sound the hold. Auto/drag/menu re-locks are other rows' and stay silent here.
2. **The mark element is created at runtime** under the crosshair (fixed, `pointer-events: none`). page3.html is unchanged.
3. **No MCP play pass:** the MCP play server isn't wired into this session. A stub smoke with the real Q4/Q2/world.js code gave:
   - intent capture → `impactSound(M2, A10, 0.35)`, mark shown at 0%;
   - a half push → 6/12, 50%;
   - intent release → `(M2, A3, 0.25)`, mark hidden;
   - a later lock by another cause → mark stays hidden;
   - `r110Captures` 1, `r110Releases` 1; the border was `rgba(127,174,90,0.35)` (S-GROWTH).
4. **Baselines:** the hub is down, so I used those in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing; there was no baseline-absent failure set on this node. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4723 passed, 0 failed ×2** (+7 = PIN-R110-0..3, G, B, BG). The leg pins fail by name on demo368 and the guard passes. PIN-CL1-G4 (no Q3 vocabulary added) stays green.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp.
